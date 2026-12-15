# Claude Cook

A menu bar switch that keeps a MacBook awake with the lid closed.

<p>
  <img src="docs/off.png" width="340" alt="The menu panel with the switch off">
  <img src="docs/on.png" width="340" alt="The menu panel with the switch on, warning not to put the Mac in a bag">
  <img src="docs/on-dark.png" width="340" alt="The menu panel with the switch on, in dark mode">
</p>

macOS has no setting for this. The switch runs `pmset -a disablesleep 1` (and `0` to
turn it back off), and always shows the system's real state, so it stays correct if
you change the setting from a terminal.

While it is on, the Mac does not sleep at all, on battery or power, and the setting
survives a reboot. Don't put the Mac in a bag with it on: it will get hot and drain
the battery.

## Install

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

The pictures above are the app's own menu view, captured over a stand-in wallpaper by
`Scripts/render-screenshots.sh`; run it again after changing the menu.
