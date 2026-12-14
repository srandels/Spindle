#!/bin/zsh
# Builds Spindle as it would ship, installs it on a connected iPhone or iPad
# and opens it. Waits up to half an hour for the device to be unlocked.
# Usage: scripts/phone.sh [device UDID]; without one, the first connected device.
cd "${0:h}/.." || exit 1
set -o pipefail
[[ -f Config/Local.xcconfig ]] || { echo "Set up signing first: see README.md, 'Open it in Xcode'."; exit 1; }

device=$1
if [[ -z $device ]]; then
  list=$(mktemp)
  xcrun devicectl list devices --json-output "$list" > /dev/null 2>&1
  device=$(python3 -c "
import json, sys
for d in json.load(open(sys.argv[1]))['result']['devices']:
    hw = d.get('hardwareProperties', {})
    if hw.get('reality') == 'physical' and hw.get('platform') == 'iOS' and d.get('connectionProperties', {}).get('tunnelState') != 'unavailable':
        print(hw['udid']); break" "$list")
fi
[[ -n $device ]] || { echo "No iPhone or iPad is connected."; exit 1; }

echo "Waiting for the device to be unlocked"
for i in {1..360}; do
  xcrun devicectl device info lockState --device "$device" 2>&1 | grep -q "passcodeRequired: false" && break
  [[ $i == 360 ]] && { echo "It was not unlocked within half an hour."; exit 2; }
  sleep 5
done

log=$(mktemp)
xcodegen generate --quiet || exit 1
echo "Building $(git rev-parse --short HEAD)"
xcodebuild build -configuration Release -project Spindle.xcodeproj -scheme Spindle -destination "id=$device" \
  -destination-timeout 300 -derivedDataPath .build/phone -allowProvisioningUpdates -allowProvisioningDeviceRegistration > "$log" 2>&1 \
  || { grep "error:" "$log" | sort -u | head; echo "The build failed. Log: $log"; exit 3; }

app=.build/phone/Build/Products/Release-iphoneos/Spindle.app
bundle=$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")
xcrun devicectl device install app --device "$device" "$app" > "$log" 2>&1 || { tail -5 "$log"; exit 4; }
xcrun devicectl device process launch --device "$device" "$bundle" > "$log" 2>&1 || { tail -5 "$log"; exit 5; }
echo "Installed and opened"
