// Renders the menu panel in each of its states into docs/, for the README.
// Run through Scripts/render-screenshots.sh.
//
// It compiles the app's real `MenuContent` against the stand-in `SleepState`
// below, so the pictures need neither root nor a changed power setting. The
// window sits outside every display and the tool captures only its own
// window, so nothing flashes and no screen-recording permission is needed.

import AppKit
import SwiftUI

@Observable
final class SleepState {
    var isSleepDisabled = false
    var needsPermission = false
    var errorMessage: String?
    var launchesAtLogin = true
    var keepsScreenOn = true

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

        #if DEMO
        try renderDemo(output)
        #else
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
        #endif
    }

    static func render(_ content: some View, appearance: NSAppearance.Name) throws -> Data {
        let backdrop = appearance == .darkAqua
            ? Color(red: 0.13, green: 0.14, blue: 0.15)
            : Color(red: 0.91, green: 0.90, blue: 0.87)
        let scene = content
            .glassEffect(.regular, in: .rect(cornerRadius: 18))
            .shadow(color: .black.opacity(0.13), radius: 10, y: 5)
            .frame(minHeight: 195)
            .padding(32)
            .background(backdrop)
            .environment(\.controlActiveState, .key)
        let host = NSHostingView(rootView: scene)
        let window = KeyWindow(
            contentRect: NSRect(origin: .zero, size: host.fittingSize),
            styleMask: .borderless, backing: .buffered, defer: false
        )
        window.appearance = NSAppearance(named: appearance)
        window.contentView = host
        // Shown so the window server composites it, but parked outside every
        // display so nothing flashes on screen.
        window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        window.orderFrontRegardless()
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        defer { window.orderOut(nil) }

        guard let image = capture(windowNumber: CGWindowID(window.windowNumber)) else {
            throw CocoaError(.fileWriteUnknown)
        }
        guard let png = NSBitmapImageRep(cgImage: image)
            .representation(using: .png, properties: [:])
        else { throw CocoaError(.fileWriteUnknown) }
        return png
    }

    /// Glass is composited by the window server, so drawing the view into a
    /// bitmap leaves it out; the picture has to come from the window server.
    /// A process may capture its own windows without screen-recording
    /// permission. `CGWindowListCreateImage` is hidden from Swift in current
    /// SDKs but still exported, hence the lookup by name.
    static func capture(windowNumber: CGWindowID) -> CGImage? {
        typealias Capture = @convention(c) (CGRect, UInt32, CGWindowID, UInt32) -> Unmanaged<CGImage>?
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGWindowListCreateImage")
        else { return nil }
        let capture = unsafeBitCast(symbol, to: Capture.self)
        let includingWindow: UInt32 = 1 << 3
        let boundsIgnoreFraming: UInt32 = 1 << 0
        return capture(.null, includingWindow, windowNumber, boundsIgnoreFraming)?
            .takeRetainedValue()
    }
}
