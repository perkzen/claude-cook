#!/bin/sh
# Redraws the README's pictures of the menu panel into docs/.
set -eu
cd "$(dirname "$0")/.."

tool=$(mktemp -d)/render-screenshots
swiftc -swift-version 6 -default-isolation MainActor -parse-as-library \
  ClaudeCook/MenuContent.swift Scripts/render-screenshots.swift -o "$tool"
mkdir -p docs
"$tool" docs
