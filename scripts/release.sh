#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/variant.sh"
dmgbuild="${DMGBUILD:-dmgbuild}"
dmg="$root/dist/LocalLink-$version-$suffix.dmg"
[[ -d "$app" ]] || { echo "Run build.sh first." >&2; exit 1; }
[[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")" == "$version" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print LSMinimumSystemVersion' "$app/Contents/Info.plist")" == "$minimum" ]]
mkdir -p "$root/build" "$root/dist"
/usr/bin/codesign --verify --deep --strict "$app"
/usr/bin/lipo "$app/Contents/MacOS/LocalLink" -verify_arch x86_64 arm64
/usr/bin/swift "$root/Tools/DmgBackground.swift" "$root/build/dmg-background-$variant.png" "$minimum"
"$dmgbuild" -s "$root/Tools/dmg-settings.py" \
  -D "app=$app" -D "guide=$root/Resources/Start Here.html" \
  -D "background=$root/build/dmg-background-$variant.png" \
  "LocalLink $version $variant" "$dmg"
/usr/bin/hdiutil verify "$dmg"
(cd "$root/dist" && /usr/bin/shasum -a 256 LocalLink-"$version"-*.dmg > SHA256SUMS.txt)
echo "DMG and checksum are ready in dist/."
