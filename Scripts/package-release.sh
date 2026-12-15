#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
xcodegen generate
xcodebuild -project ClaudeCook.xcodeproj -scheme ClaudeCook -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath build build

app="build/Build/Products/Release/Claude Cook.app"
codesign --verify --strict "$app"
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
image="build/Claude-Cook-$version.dmg"
if [ ! -x build/dmg-env/bin/dmgbuild ]; then
  python3 -m venv build/dmg-env
  build/dmg-env/bin/python -m pip install 'dmgbuild==2.0.0'
fi
build/dmg-env/bin/dmgbuild -s Scripts/dmg-settings.py "Claude Cook" "$image"
hdiutil verify "$image"
