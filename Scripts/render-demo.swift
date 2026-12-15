import AppKit
import SwiftUI

extension RenderScreenshots {
    static func renderDemo(_ output: URL) throws {
        // Capture each static panel once. Only the mascot changes between switches.
        func panel(_ cooking: Bool, _ appearance: NSAppearance.Name) throws -> NSImage {
            let view = MenuContent(state: SleepState(isSleepDisabled: cooking))
            let data = try render(view, appearance: appearance)
            guard let image = NSImage(data: data) else { throw CocoaError(.fileReadCorruptFile) }
            return image
        }
        let light = try [panel(false, .aqua), panel(true, .aqua)]
        let dark = try [panel(true, .darkAqua), panel(false, .darkAqua)]
        var manifest = ""
        var index = 0

        func frame(_ phase: Int, _ left: NSImage, _ right: NSImage, _ duration: Double) throws {
            let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1600,
                pixelsHigh: 518, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
            NSGraphicsContext.current!.imageInterpolation = .none
            for (x, backdrop, sprite) in [(0, light[phase], left), (800, dark[phase], right)] {
                backdrop.draw(in: NSRect(x: x, y: 0, width: 800, height: 518))
                // Match the 72 × 63 pt PanelMascot frame at Retina scale.
                sprite.draw(in: NSRect(x: x + 96, y: 249, width: 144, height: 126))
            }
            NSGraphicsContext.current = nil
            let name = "frame-\(index).png"
            try bitmap.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(name))
            manifest += "file '\(name)'\noption framerate 100\nduration \(duration)\n"
            index += 1
        }

        for phase in 0...1 {
            for i in Mascot.waiting.indices {
                let sleep = Mascot.waiting[i]
                let cook = Mascot.cooking[(i + 6) % Mascot.cooking.count]
                try frame(phase, phase == 0 ? sleep : cook, phase == 0 ? cook : sleep, 0.1)
            }
            for i in Mascot.wake.indices {
                let forward = Mascot.wake[i]
                let back = Mascot.wake[Mascot.wake.count - i - 1]
                try frame(1 - phase, phase == 0 ? forward : back, phase == 0 ? back : forward, 0.04)
            }
        }
        try manifest.write(to: output.appendingPathComponent("frames.txt"), atomically: true, encoding: .utf8)
    }
}
