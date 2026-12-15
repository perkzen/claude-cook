#!/bin/sh
# Render the README loop using the app's panel and sprite sheets. Requires ffmpeg.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swiftc -swift-version 6 -default-isolation MainActor -D SCREENSHOTS -D DEMO -parse-as-library \
    ClaudeCook/Mascot.swift ClaudeCook/MenuContent.swift Scripts/render-screenshots.swift \
    Scripts/render-demo.swift -o "$tmp/render"
cp ClaudeCook/*.png "$tmp/"
"$tmp/render" "$tmp"
ffmpeg -v error -y -f concat -safe 0 -i "$tmp/frames.txt" \
    -filter_complex 'split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none:diff_mode=rectangle' \
    -fps_mode vfr -loop 0 -final_delay 4 "$tmp/claude-cook.gif"
cp "$tmp/claude-cook.gif" docs/
