#!/bin/sh
# Builds a universal (arm64 + x86_64), signed build/Tilo.app.
set -eu
cd "$(dirname "$0")/.."
IDENTITY="${TILO_SIGNING_IDENTITY:-Tilo Local Signing}"
APP=build/Tilo.app

swift build -c release --product Tilo --arch arm64 --arch x86_64
BIN=$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)

rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/AppIcon.iconset
cp "$BIN/Tilo" "$APP/Contents/MacOS/Tilo"
cp Info.plist "$APP/Contents/Info.plist"

swift scripts/make-icon.swift build/icon.png
for size in 16 32 128 256 512; do
  sips -z $size $size build/icon.png --out "build/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z $double $double build/icon.png --out "build/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf build/AppIcon.iconset build/icon.png

codesign --force --options runtime --sign "$IDENTITY" "$APP"
codesign --verify --strict "$APP"
echo "built $APP"
