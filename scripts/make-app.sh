#!/bin/sh
# Builds dist/Onceover.app. Usage: scripts/make-app.sh [version]
set -eu
cd "$(dirname "$0")/.."
version="${1:-$(cat VERSION)}"
app=dist/Onceover.app

scripts/build-harper.sh
swift build -c release
bin="$(swift build -c release --show-bin-path)"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin/Onceover" "$app/Contents/MacOS/"
strip -x "$app/Contents/MacOS/Onceover"
sed "s/VERSION/$version/" Resources/Info.plist > "$app/Contents/Info.plist"
cp THIRD_PARTY.md "$app/Contents/Resources/"

# The icon, from the PNG of the design system
icons="$(mktemp -d)/AppIcon.iconset"; mkdir -p "$icons"
for size in 16 32 128 256 512; do
  sips -z $size $size design/logo/app-icon-1024.png --out "$icons/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) design/logo/app-icon-1024.png --out "$icons/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$app/Contents/Resources/AppIcon.icns"

# Ad hoc by default. With a Developer ID: SIGN_IDENTITY="Developer ID Application: ..." scripts/make-app.sh
codesign --force --options runtime --sign "${SIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
echo "$app $version"
