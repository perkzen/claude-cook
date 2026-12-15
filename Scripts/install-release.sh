#!/bin/sh
# Builds the Release app and installs it in /Applications.
set -eu
cd "$(dirname "$0")/.."

xcodegen generate
xcodebuild -project ClaudeCook.xcodeproj -scheme ClaudeCook -configuration Release \
  -destination 'platform=macOS' -derivedDataPath build build

osascript -e 'quit app "Claude Cook"' 2>/dev/null || true
rm -rf "/Applications/Claude Cook.app"
cp -R "build/Build/Products/Release/Claude Cook.app" /Applications/
open "/Applications/Claude Cook.app"
