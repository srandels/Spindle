#!/bin/zsh
# Builds a tagged version of Spindle for TestFlight and checks it.
# Usage: scripts/testflight.sh v0.2.0            builds and checks; nothing leaves this Mac
#        scripts/testflight.sh v0.2.0 --upload   also sends it to App Store Connect
# Uploading needs the owner's yes each time (docs/workflow.md). It signs in with the
# App Store Connect key named in Config/Local.xcconfig, or with the Apple account in
# Xcode if none is named. The key itself stays in ~/private_keys, never in here.
cd "${0:h}/.." || exit 1
set -o pipefail
repo=$PWD tag=$1
fail() { echo "Stopped: $1" >&2; exit 1; }

[[ $tag == v<->.<->.<-> ]] || fail "give a version tag, such as v0.2.0"
[[ $# == 1 || ( $# == 2 && $2 == --upload ) ]] || fail "the only option is --upload"
upload=$([[ $2 == --upload ]] && echo yes)
[[ -f Config/Local.xcconfig ]] || fail "set up signing first: see README.md, 'Open it in Xcode'"
team=$(sed -nE 's/^DEVELOPMENT_TEAM *= *([A-Z0-9]+).*/\1/p' Config/Local.xcconfig)
[[ -n $team ]] || fail "DEVELOPMENT_TEAM is empty in Config/Local.xcconfig"

setting() { sed -nE "s/^$1 *= *([A-Za-z0-9-]+).*/\1/p" Config/Local.xcconfig; }
key_id=$(setting ASC_KEY_ID) issuer=$(setting ASC_ISSUER_ID) signin=()
if [[ -n $key_id ]]; then
  key=$HOME/private_keys/AuthKey_$key_id.p8
  [[ -n $issuer ]] || fail "ASC_ISSUER_ID is empty in Config/Local.xcconfig"
  [[ -f $key ]] || fail "there is no key at $key"
  [[ $(stat -f %Lp "$key") == 600 ]] || fail "others on this Mac can read the key: chmod 600 $key"
  signin=(-authenticationKeyPath "$key" -authenticationKeyID "$key_id" -authenticationKeyIssuerID "$issuer")
  echo "Signing in with the key $key_id"
else
  echo "Signing in with the Apple account in Xcode"
fi

git fetch --quiet origin main || fail "could not reach GitHub"
git rev-parse --quiet --verify "refs/tags/$tag" > /dev/null || fail "there is no tag $tag here"
git merge-base --is-ancestor "$tag^{commit}" origin/main || fail "$tag is not on main"

# A clean copy of the tag, so nothing unfinished in this folder can get in.
work=$(mktemp -d)
trap 'git -C "$repo" worktree remove --force "$work/src" 2>/dev/null; rm -rf "$work/src"' EXIT
git worktree add --quiet --detach "$work/src" "$tag" || fail "could not copy $tag"
cp Config/Local.xcconfig "$work/src/Config/"
cd "$work/src" || exit 1
xcodegen generate --quiet || fail "xcodegen could not make the project"

echo "Building $tag ($(git rev-parse --short HEAD))"
archive=$work/Spindle.xcarchive
xcodebuild archive -project Spindle.xcodeproj -scheme Spindle -configuration Release \
  -destination "generic/platform=iOS" -archivePath "$archive" -allowProvisioningUpdates $signin > "$work/archive.log" 2>&1 \
  || { grep "error:" "$work/archive.log" | sort -u | head; fail "the build failed. Log: $work/archive.log"; }

plist=$archive/Products/Applications/Spindle.app/Info.plist
read_key() { plutil -extract "$1" raw "$plist" 2>/dev/null; }
version=$(read_key CFBundleShortVersionString) build=$(read_key CFBundleVersion)
echo "Version $version, build $build, $(read_key CFBundleIdentifier)"
wrong=()
[[ v$version == $tag ]] || wrong+="the app says $version but the tag is $tag: set MARKETING_VERSION in project.yml"
[[ $(read_key ITSAppUsesNonExemptEncryption) == false ]] || wrong+="the encryption question is not answered in project.yml"
plutil -extract CFBundleIcons xml1 -o - "$plist" > /dev/null 2>&1 || wrong+="there is no app icon"
# The extensions inside (project.yml) must say the same version and build as the app.
for appex in $archive/Products/Applications/Spindle.app/PlugIns/*.appex(N); do
  for key in CFBundleShortVersionString CFBundleVersion; do
    [[ $(plutil -extract $key raw "$appex/Info.plist" 2>/dev/null) == $(read_key $key) ]] \
      || wrong+="${appex:t} has a different $key from the app: take it from the settings at the top of project.yml"
  done
done
for other in $(git tag --list 'v*' --merged origin/main); do
  [[ $other == $tag ]] && continue
  used=$(git show "$other:project.yml" | sed -nE 's/.*CURRENT_PROJECT_VERSION: *"?([0-9]+)"?.*/\1/p')
  [[ -n $used && $used -ge $build ]] && wrong+="build $build is not higher than $other's, $used: raise CURRENT_PROJECT_VERSION"
done
(( $#wrong )) && { printf 'Apple would refuse this: %s\n' $wrong >&2; exit 1; }
echo "Ready for TestFlight. Archive: $archive"
[[ -n $upload ]] || { echo "Not uploaded. Add --upload to send it."; exit 0; }

cat > "$work/export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>teamID</key><string>$team</string>
  <key>signingStyle</key><string>automatic</string>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PLIST
echo "Uploading"
xcodebuild -exportArchive -archivePath "$archive" -exportOptionsPlist "$work/export.plist" \
  -exportPath "$work/export" -allowProvisioningUpdates $signin > "$work/upload.log" 2>&1 \
  || { grep -E "error:|ERROR" "$work/upload.log" | sort -u | head; fail "the upload failed. Log: $work/upload.log"; }
echo "Uploaded $version ($build). Apple takes a few minutes to process it before it appears under TestFlight."
