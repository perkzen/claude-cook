import SwiftUI

enum Mascot {
    static let waiting = frames("Waiting", width: 48)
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

    var body: some View {
        let frames = cooking ? Mascot.cooking : Mascot.waiting
        TimelineView(.animation(minimumInterval: 0.1, paused: reduceMotion)) { tick in
            let index = Int(tick.date.timeIntervalSinceReferenceDate * 10) % frames.count
            Image(nsImage: frames[reduceMotion ? 6 : index])
                .resizable()
                .interpolation(.none)
                .frame(width: 72, height: 63)
                .accessibilityHidden(true)
        }
    }
}
