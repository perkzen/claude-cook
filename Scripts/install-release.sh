#!/bin/sh
# Builds the Release app and installs it in /Applications.
set -eu
cd "$(dirname "$0")/.."

xcodegen generate
xcodebuild -project LidAwake.xcodeproj -scheme LidAwake -configuration Release \
  -destination 'platform=macOS' -derivedDataPath build build

osascript -e 'quit app "Lid Awake"' 2>/dev/null || true
rm -rf "/Applications/Lid Awake.app"
cp -R "build/Build/Products/Release/Lid Awake.app" /Applications/
open "/Applications/Lid Awake.app"
