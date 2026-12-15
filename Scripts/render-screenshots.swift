// Renders the menu panel in each of its states into docs/, for the README.
// Run through Scripts/render-screenshots.sh.
//
// It compiles the app's real `MenuContent` against the stand-in `SleepState`
// below, so the pictures need neither root nor a changed power setting, and
// the window is drawn offscreen, so they need no screen-recording permission.

import AppKit
import SwiftUI

@Observable
final class SleepState {
    var isSleepDisabled = false
    var needsPermission = false
    var errorMessage: String?
    var launchesAtLogin = true

    init(isSleepDisabled: Bool = false, needsPermission: Bool = false) {
        self.isSleepDisabled = isSleepDisabled
        self.needsPermission = needsPermission
    }

    func refresh() {}
    func setSleepDisabled(_ disabled: Bool) {}
    func installPermission() {}
    func setLaunchesAtLogin(_ enabled: Bool) {}
}

/// A window drawn offscreen never becomes key, and controls in a window that
/// isn't key draw greyed out. This one claims it is, as the open panel would be.
/// `hasKeyAppearance` is AppKit's own, undeclared name for the question the
/// switch asks; without it the switch stays grey while it is on.
final class KeyWindow: NSWindow {
    override var isKeyWindow: Bool { true }
    override var isMainWindow: Bool { true }
    @objc var hasKeyAppearance: Bool { true }
}

@main
struct RenderScreenshots {
    static func main() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let output = URL(fileURLWithPath: CommandLine.arguments[1])

        let shots: [(String, SleepState, NSAppearance.Name)] = [
            ("off", SleepState(), .aqua),
            ("on", SleepState(isSleepDisabled: true), .aqua),
            ("on-dark", SleepState(isSleepDisabled: true), .darkAqua),
            ("permission", SleepState(needsPermission: true), .aqua),
        ]
        for (name, state, appearance) in shots {
            try render(MenuContent(state: state), appearance: appearance)
                .write(to: output.appendingPathComponent("\(name).png"))
        }
    }

    static func render(_ content: some View, appearance: NSAppearance.Name) throws -> Data {
        let panel = content
            .background(Color(nsColor: .windowBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.separator))
            .environment(\.controlActiveState, .key)
        let host = NSHostingView(rootView: panel)
        let window = KeyWindow(
            contentRect: NSRect(origin: .zero, size: host.fittingSize),
            styleMask: .borderless, backing: .buffered, defer: false
        )
        window.appearance = NSAppearance(named: appearance)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.contentView = host
        // Shown so the controls lay out and draw, but parked outside every
        // display so nothing flashes on screen.
        window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        window.orderFrontRegardless()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))

        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(host.bounds.width * 2), pixelsHigh: Int(host.bounds.height * 2),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ) else { throw CocoaError(.fileWriteUnknown) }
        bitmap.size = host.bounds.size
        host.cacheDisplay(in: host.bounds, to: bitmap)
        window.orderOut(nil)
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return png
    }
}
