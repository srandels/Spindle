#!/bin/zsh
# Everything CI runs, on this Mac. Use it before opening a pull request, and in
# place of CI when GitHub has no Mac free.
cd "${0:h}/.." || exit 1
set -o pipefail
logs=$(mktemp -d)

echo "LoomKit tests"
swift test --package-path LoomKit > "$logs/loomkit.log" 2>&1
kit=$?
grep -E "error:|Executed [0-9]+ tests" "$logs/loomkit.log" | tail -5

echo "App build and tests"
xcodegen generate --quiet || exit 1
sim=$(xcrun simctl list devices available --json | python3 -c "
import json, sys
found = [d['udid'] for name, ds in sorted(json.load(sys.stdin)['devices'].items()) if 'iOS' in name for d in ds if d['name'].startswith('iPhone')]
print(found[-1] if found else '')")
[[ -n $sim ]] || { echo "No iPhone simulator is installed."; exit 1; }
xcodebuild test -project Spindle.xcodeproj -scheme Spindle -destination "platform=iOS Simulator,id=$sim" \
  -derivedDataPath .build/app CODE_SIGNING_ALLOWED=NO > "$logs/app.log" 2>&1
app=$?
grep -E "error:|Executed [0-9]+ tests" "$logs/app.log" | tail -5

if [[ $kit == 0 && $app == 0 ]]; then echo "All passed at $(git rev-parse --short HEAD)$([[ -n $(git status --porcelain) ]] && echo ' with uncommitted changes')"; else echo "FAILED. Logs: $logs"; exit 1; fi
