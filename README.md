# Claude Cook

A menu bar switch that keeps a MacBook awake with the lid closed.

<p>
  <img src="docs/off.png" width="48%" alt="Waiting in light mode with normal sleep enabled">
  <img src="docs/on-dark.png" width="48%" alt="Cooking in dark mode with Stay awake enabled">
</p>

macOS has no setting for this. The switch runs `pmset -a disablesleep 1` (and `0` to
turn it back off), and always shows the system's real state, so it stays correct if
you change the setting from a terminal.

While it is on, the Mac does not sleep at all, on battery or power, and the setting
stays active after you quit Claude Cook. A bag can trap heat while work continues.
Turn off the switch next to **Claude cooking** and let your Mac sleep before packing it.

[View the cooking state in light mode](docs/on.png)

## Install

Requires macOS 26 or later. Supports Apple silicon and Intel.

### Homebrew formula (build from source)

The formula runs [the local Swift build script](https://github.com/perkzen/claude-cook/blob/main/Scripts/build-local.sh). Apple Command Line Tools 26 or later are sufficient for the script. It needs neither full Xcode nor XcodeGen.

Homebrew checks developer tools before running any source build. On macOS 27 it requires Command Line Tools 27 and, if installed, Xcode 27 or later. If Homebrew rejects older tools, you can [run the script directly](https://github.com/perkzen/claude-cook#build-from-source-with-apple-command-line-tools).

```sh
brew install --formula perkzen/tap/claude-cook
claude-cook
```

The second command opens the menu bar app. Quit any other copy first. Homebrew keeps its copy outside Applications.

To update, quit Claude Cook, run `brew upgrade --formula perkzen/tap/claude-cook`, then run `claude-cook`.

To uninstall, turn off the main switch and **Launch at login**, then quit the app. Run `brew uninstall --formula claude-cook` and optionally `brew untap perkzen/tap`. See [Permission](#permission) to remove the optional administrator rule.

### Build from source with Apple Command Line Tools

If macOS blocks the downloaded app, you can compile the Swift source locally. This option needs Apple Command Line Tools 26 or later. Run `xcode-select --install` if they are missing and wait for installation to finish. Full Xcode, Homebrew and XcodeGen are optional for this method.

Quit any running copy before starting. From a directory where you want to keep the project, run

```sh
git clone https://github.com/perkzen/claude-cook.git
cd claude-cook
./Scripts/build-local.sh
open "build/Local/Claude Cook.app"
```

The app runs from the project folder. This leaves any existing copy in Applications untouched. The local build is ad hoc signed for your Mac. It does not notarize the downloadable app or change Gatekeeper settings.

### Homebrew cask (no Xcode required)

On macOS 26 or later, install the prebuilt app into Applications with [Homebrew](https://brew.sh).

```sh
brew install --cask perkzen/tap/claude-cook
open -a "Claude Cook"
```

This installs the same ad hoc signed, unnotarized app as the DMG. macOS may block the first launch. Choose one installation method to avoid duplicate copies.

Quit the app before updating with `brew upgrade --cask perkzen/tap/claude-cook`. To remove it, turn off the main switch and **Launch at login**, quit, then run `brew uninstall --cask claude-cook`.

### Drag and drop (DMG)

No Xcode or Homebrew required.

1. Download the DMG from [GitHub Releases](https://github.com/perkzen/claude-cook/releases/latest).
2. Open it and drag Claude Cook to Applications.
3. Eject the disk image and open Claude Cook from Applications. Look for the pixel mascot in the menu bar. When the heading reads **Claude cooking**, your Mac stays awake with the lid closed.

This build is ad hoc signed and has no Apple notarization. macOS may block the downloaded app. You can also build from source below.

## Build and install with Xcode

Needs Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
Scripts/install-release.sh
```

This builds the app, copies it to `/Applications` and opens it.

## Permission

`pmset disablesleep` needs root. The first time you flip the switch, the menu offers
**Allow…**, which asks for your password once and installs `/etc/sudoers.d/claude-cook`:

```
<you> ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1
```

<img src="docs/permission.png" width="340" alt="The menu panel offering the Allow button">

The rule lets your user run exactly those two commands without a password, and nothing
else. To remove it: `sudo rm /etc/sudoers.d/claude-cook`.

## Development

`project.yml` is the source of truth; the Xcode project and `Info.plist` are generated
and not committed.

```sh
xcodegen generate
xcodebuild -project ClaudeCook.xcodeproj -scheme ClaudeCook -destination 'platform=macOS' -derivedDataPath build build
```

The pictures above are the app's own menu view, rendered on neutral backgrounds by
`Scripts/render-screenshots.sh`; run it again after changing the menu.

To build and verify a drag-and-drop DMG, run `Scripts/package-release.sh`. It installs dmgbuild in a local Python virtual environment under `build/`.

The installer artwork is drawn by `Scripts/installer-art.swift` at standard and Retina resolutions. Finder supplies the draggable icons.

For a notarized build, set `DEVELOPER_ID` to an installed Developer ID Application signing identity and `NOTARY_PROFILE` to a saved notarytool Keychain profile before running the packaging script. This submits the signed disk image to Apple and staples the ticket. Leaving both unset makes an ad hoc local build.
