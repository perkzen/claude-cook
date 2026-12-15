<p align="center">
  <img src="docs/banner.png" width="100%" alt="Claude Cook — a pixel chef flipping an egg beside a closed MacBook in a midnight kitchen">
</p>

<h1 align="center">Close the lid. Let Claude cook.</h1>

<p align="center">
  A macOS menu bar switch that keeps your MacBook awake with the lid closed.<br>
  For long builds, coding agents, and the download that’s been at 99% for an hour.
</p>

<p align="center">
  <a href="#install"><strong>Install with Homebrew</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/perkzen/claude-cook/releases/latest">Download DMG</a> &nbsp; · &nbsp;
  <a href="#permission">How permissions work</a>
</p>

<p align="center">
  <img src="docs/claude-cook.gif" width="100%" alt="Claude Cook in light and dark mode. Claude wakes up, swaps his nightcap for a chef’s hat, flips an egg, and goes back to sleep.">
</p>

## Install

**macOS 26 or later** · Apple silicon and Intel · No Claude account required

With [Homebrew](https://brew.sh) and Apple Command Line Tools installed, run the following to build Claude Cook from source and open it.

```sh
brew install --formula perkzen/tap/claude-cook
claude-cook
```

Look for the pixel chef in your menu bar. There’s no Dock icon. The [formula](https://github.com/perkzen/homebrew-tap/blob/main/Formula/claude-cook.rb) keeps the app inside Homebrew and leaves Applications untouched.

**Homebrew says Xcode is outdated?** [Build directly with Command Line Tools](#build-from-source-with-apple-command-line-tools). The script works with version 26 or later, even when Homebrew requires newer tools.

<details>
<summary><strong>Drag and drop the DMG</strong> · No developer tools needed</summary>

1. Download the DMG from the [latest release](https://github.com/perkzen/claude-cook/releases/latest).
2. Open it and drag **Claude Cook** to **Applications**.
3. Eject the disk image and open Claude Cook from Applications.

The DMG and Homebrew cask contain the same ad hoc signed app. Apple hasn’t notarized it, so macOS may block the first launch. You can build from source instead.

</details>

<details>
<summary><strong>Install the prebuilt app with Homebrew Cask</strong></summary>

```sh
brew install --cask perkzen/tap/claude-cook
open -a "Claude Cook"
```

This puts the same unnotarized app as the DMG in Applications. Choose either the cask or the formula to avoid duplicate copies.

</details>

## Let Claude cook

Start a task, click the mascot, and flip **Let Claude cook**. If the panel asks for approval, click **Allow…**, authenticate, then flip the switch again.

- **Chef hat on** means your Mac stays awake, even on battery. You can close the lid.
- **Nightcap on** means normal sleep settings apply. Flip the switch back when the work is done.

The switch affects the whole Mac. Claude Cook doesn’t connect to Claude or track your jobs, so it won’t switch itself off when a task finishes. You can enable **Launch at login** in the panel. When you flip the switch, Claude swaps his nightcap for a chef’s hat. With **Reduce Motion** enabled, the hats change instantly and the mascot stays still.

> [!IMPORTANT]
> **Quitting Claude Cook leaves the sleep setting in place.** Switch it off before putting your Mac in a bag. A running Mac can drain its battery and trap heat inside the bag.

## Permission

Claude Cook uses the macOS `pmset` command to change system sleep settings. It reads the current setting at launch and whenever you open the panel.

<details>
<summary><strong>What does Allow… grant?</strong></summary>

<p>
  <img src="docs/permission.png" width="360" alt="One-time approval prompt with the Allow button">
</p>

With administrator approval, Claude Cook installs a rule at `/etc/sudoers.d/claude-cook`. Any process running as your user can then run these two commands as root without another password prompt.

```text
<you> ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1
```

You can inspect the [permission code](ClaudeCook/SleepControl.swift) before granting access.

</details>

If you’ve already removed the app and your Mac still won’t sleep, restore normal sleep from Terminal.

```sh
sudo /usr/bin/pmset -a disablesleep 0
```

## Update or uninstall

Quit Claude Cook before updating. Before uninstalling, **turn off the main switch and Launch at login**, then quit.

| Installed with | Update | Uninstall |
| --- | --- | --- |
| Homebrew formula | `brew upgrade --formula perkzen/tap/claude-cook` | `brew uninstall --formula claude-cook` |
| Homebrew cask | `brew upgrade --cask perkzen/tap/claude-cook` | `brew uninstall --cask claude-cook` |
| DMG | Replace the app with the [latest release](https://github.com/perkzen/claude-cook/releases/latest) | Move Claude Cook from Applications to Trash |
| Local build | Pull the latest source and rebuild | Move the app from `build/Local` to Trash |

Removing the app leaves the permission rule behind. If you granted access, remove it separately after restoring normal sleep.

```sh
sudo rm /etc/sudoers.d/claude-cook
```

If you no longer use the Homebrew tap, run `brew untap perkzen/tap`.

## Build from source with Apple Command Line Tools

Install Command Line Tools 26 or later with `xcode-select --install` if needed. Quit any other copy, then run these commands from the directory where you want to keep the project.

```sh
git clone https://github.com/perkzen/claude-cook.git
cd claude-cook
./Scripts/build-local.sh
open "build/Local/Claude Cook.app"
```

The [build script](Scripts/build-local.sh) compiles Swift locally and signs the app for your Mac. It leaves Applications and Gatekeeper settings untouched. Full Xcode and XcodeGen are optional for this path.

<details>
<summary><strong>Development and release packaging</strong></summary>

For Xcode development, install [XcodeGen](https://github.com/yonaskolb/XcodeGen) with `brew install xcodegen`. Edit [project.yml](project.yml) to change the project configuration. XcodeGen generates the Xcode project and Info.plist.

```sh
xcodegen generate
xcodebuild -project ClaudeCook.xcodeproj -scheme ClaudeCook -destination 'platform=macOS' -derivedDataPath build build
```

| Script | Purpose |
| --- | --- |
| [install-release.sh](Scripts/install-release.sh) | Build a release, replace the copy in Applications, and launch it. |
| [render-demo.sh](Scripts/render-demo.sh) | Rebuild the animated panel comparison with Swift and FFmpeg. |
| [render-screenshots.sh](Scripts/render-screenshots.sh) | Render the real SwiftUI panel with sample states, including [light mode while cooking](docs/on.png). |
| [installer-art.swift](Scripts/installer-art.swift) | Draw the installer background at standard and Retina resolutions. |
| [package-release.sh](Scripts/package-release.sh) | Build and verify a drag-and-drop DMG using a Python virtual environment under `build/`. |

For a notarized release, set `DEVELOPER_ID` to an installed Developer ID Application signing identity and `NOTARY_PROFILE` to a saved notarytool Keychain profile. The packaging script submits the disk image to Apple and staples the ticket. Leave both unset for an ad hoc build.

</details>

---

<sub>Claude Cook is an independent macOS utility. It isn’t affiliated with Anthropic.</sub>
