import SwiftUI

enum Mascot {
    static let waiting = frames("Waiting", width: 48)
    static let wake = frames("Wake", width: 48)
    static let cooking = frames("Cooking", width: 48)
    static let menuWaiting = frames("MenuWaiting", width: 20)
    static let menuCooking = frames("MenuCooking", width: 20)

    private static func frames(_ name: String, width: Int) -> [NSImage] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let sheet = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else { preconditionFailure("Missing sprite sheet \(name)") }

        return stride(from: 0, to: sheet.width, by: width).map { x in
            let rect = CGRect(x: x, y: 0, width: width, height: sheet.height)
            let image = NSImage(cgImage: sheet.cropping(to: rect)!, size: rect.size)
            image.isTemplate = name.hasPrefix("Menu")
            return image
        }
    }
}

struct PanelMascot: View {
    let cooking: Bool
    #if SCREENSHOTS
    private let reduceMotion = true
    #else
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    #endif

    // A nil position means the panel just opened. Start in the current state
    // without replaying a switch the user didn't make.
    @State private var position: Int?
    @State private var loopFrame = 0

    private var image: NSImage {
        if reduceMotion { return cooking ? Mascot.cooking[6] : Mascot.waiting[6] }
        let current = position ?? (cooking ? Mascot.wake.count : -1)
        if Mascot.wake.indices.contains(current) { return Mascot.wake[current] }
        let loop = current < 0 ? Mascot.waiting : Mascot.cooking
        return loop[loopFrame % loop.count]
    }

    var body: some View {
        Image(nsImage: image)
            .resizable()
            .interpolation(.none)
            .frame(width: 72, height: 63)
            #if DEMO
            .hidden() // The demo renderer draws each sprite onto the empty tile.
            #endif
            .accessibilityHidden(true)
            .onDisappear { position = nil }
            .task(id: reduceMotion ? nil : cooking) {
                guard !reduceMotion else {
                    position = nil
                    return
                }
                let target = cooking ? Mascot.wake.count : -1
                var current = position ?? target
                // Cancellation leaves the last displayed frame in place so
                // another toggle can reverse the hop from that point.
                do {
                    while current != target {
                        current += cooking ? 1 : -1
                        position = current
                        if current != target {
                            try await Task.sleep(for: .milliseconds(40))
                        }
                    }
                    position = target
                    loopFrame = 0
                    let count = cooking ? Mascot.cooking.count : Mascot.waiting.count
                    while !Task.isCancelled {
                        try await Task.sleep(for: .milliseconds(100))
                        loopFrame = (loopFrame + 1) % count
                    }
                } catch is CancellationError {
                    return
                } catch {
                    position = target
                }
            }
    }
}
