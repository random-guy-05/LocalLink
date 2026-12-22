#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/variant.sh"
arches="${LOCALLINK_ARCHS:-$(uname -m)}"
build="$root/build/$variant"
mkdir -p "$build" "$root/dist"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
slices=()
for arch in $arches; do
  case "$arch" in arm64|x86_64) ;; *) echo "Unsupported architecture: $arch" >&2; exit 1 ;; esac
  binary="$build/LocalLink-$arch"
  /usr/bin/xcrun swiftc "$root"/Sources/*.swift -parse-as-library -O -module-name LocalLink \
    -file-prefix-map "$root=/LocalLink" -debug-prefix-map "$root=/LocalLink" \
    -target "$arch-apple-macosx$minimum" -D "$define" -o "$binary"
  slices+=("$binary")
done
/usr/bin/lipo -create "${slices[@]}" -output "$app/Contents/MacOS/LocalLink"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>LocalLink</string>
<key>CFBundleIdentifier</key><string>local.locallink.viewer</string>
<key>CFBundleName</key><string>LocalLink</string>
<key>CFBundleDisplayName</key><string>LocalLink</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>9</string>
<key>CFBundleIconFile</key><string>LocalLink</string>
<key>LSMinimumSystemVersion</key><string>$minimum</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSScreenCaptureUsageDescription</key><string>Share this Mac’s screen and system sound with your paired LocalLink viewer.</string>
<key>NSLocalNetworkUsageDescription</key><string>Connect directly to your other Mac for encrypted screen, sound, and input streaming.</string>
</dict></plist>
PLIST
cp "$root/Resources/Start Here.html" "$app/Contents/Resources/"
icons="$build/LocalLink.iconset"
mkdir -p "$icons" "$root/assets"
/usr/bin/swift "$root/Tools/Icon.swift" "$build/icon.png"
cp "$build/icon.png" "$root/assets/icon.png"
for size in 16 32 128 256 512; do
  /usr/bin/sips -z "$size" "$size" "$build/icon.png" --out "$icons/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  /usr/bin/sips -z "$double" "$double" "$build/icon.png" --out "$icons/icon_${size}x${size}@2x.png" >/dev/null
done
/usr/bin/iconutil -c icns "$icons" -o "$app/Contents/Resources/LocalLink.icns"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --deep --strict "$app"
/usr/bin/lipo -info "$app/Contents/MacOS/LocalLink"
for arch in $arches; do
  minos="$(/usr/bin/xcrun vtool -arch "$arch" -show-build "$app/Contents/MacOS/LocalLink" | /usr/bin/awk '$1 == "minos" { print $2 }')"
  [[ "$minos" == "$minimum" ]] || { echo "Incorrect $arch deployment target: $minos" >&2; exit 1; }
done
echo "Built LocalLink $version ($variant, macOS $minimum+) at $app"
