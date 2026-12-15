#!/bin/sh
# Build a native app with Apple's command line tools. No Xcode project required.
set -eu
cd "$(dirname "$0")/.."
dest=build/Local
mkdir -p "$dest"
work=$(mktemp -d "$dest/staging.XXXXXX")
trap 'rm -rf "$work"' EXIT
app="$work/Claude Cook.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
setting() {
  awk -v key="$1:" '$1 == key {gsub(/"/, "", $2); print $2; exit}' project.yml
}
version=$(setting MARKETING_VERSION)
build=$(setting CURRENT_PROJECT_VERSION)
identifier=$(setting PRODUCT_BUNDLE_IDENTIFIER)
minimum=$(setting macOS)
: "${version:?}" "${build:?}" "${identifier:?}" "${minimum:?}"

# Swift macro plugins cannot start a second sandbox inside Homebrew's build sandbox.
case "$*" in
  --homebrew) set -- -Xfrontend -disable-sandbox ;;
  "") set -- ;;
  *) echo "Usage: $0 [--homebrew]" >&2; exit 2 ;;
esac
xcrun --sdk macosx swiftc "$@" -O -swift-version 6 -default-isolation MainActor \
  -target "$(uname -m)-apple-macosx$minimum" -module-name ClaudeCook \
  ClaudeCook/*.swift -o "$app/Contents/MacOS/Claude Cook"
cp ClaudeCook/*.png ClaudeCook/Chef.icns "$app/Contents/Resources/"
plist="$app/Contents/Info.plist"
plutil -create xml1 "$plist"
for key in CFBundleExecutable CFBundleName CFBundleDisplayName; do
  plutil -insert "$key" -string "Claude Cook" "$plist"
done
plutil -insert CFBundleIdentifier -string "$identifier" "$plist"
plutil -insert CFBundlePackageType -string APPL "$plist"
plutil -insert CFBundleIconFile -string Chef.icns "$plist"
plutil -insert CFBundleShortVersionString -string "$version" "$plist"
plutil -insert CFBundleVersion -string "$build" "$plist"
plutil -insert LSMinimumSystemVersion -string "$minimum" "$plist"
plutil -insert LSApplicationCategoryType -string public.app-category.utilities "$plist"
plutil -insert LSUIElement -bool true "$plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
if [ -e "$dest/Claude Cook.app" ]; then
  mv "$dest/Claude Cook.app" "$work/previous.app"
fi
mv "$app" "$dest/"
echo "Built $PWD/$dest/Claude Cook.app"
