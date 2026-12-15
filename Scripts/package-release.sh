#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
# Distribution requires both an installed Developer ID and a notarytool profile.
if [ -n "${DEVELOPER_ID:-}${NOTARY_PROFILE:-}" ]; then
  : "${DEVELOPER_ID:?Set the Developer ID Application identity}"
  : "${NOTARY_PROFILE:?Set the notarytool keychain profile}"
fi
xcodegen generate
xcodebuild -project ClaudeCook.xcodeproj -scheme ClaudeCook -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath build build

app="build/Build/Products/Release/Claude Cook.app"
if [ -n "${DEVELOPER_ID:-}" ]; then
  codesign --force --options runtime --timestamp --sign "$DEVELOPER_ID" "$app"
fi
codesign --verify --strict "$app"
swift Scripts/installer-art.swift
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
image="build/Claude-Cook-$version.dmg"
if [ ! -x build/dmg-env/bin/dmgbuild ]; then
  python3 -m venv build/dmg-env
  build/dmg-env/bin/python -m pip install 'dmgbuild==2.0.0'
fi
build/dmg-env/bin/dmgbuild -s Scripts/dmg-settings.py "Claude Cook" "$image"
if [ -n "${DEVELOPER_ID:-}" ]; then
  codesign --timestamp --sign "$DEVELOPER_ID" "$image"
  xcrun notarytool submit "$image" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$image"
  xcrun stapler validate "$image"
fi
hdiutil verify "$image"
