// Run from the repository root. Finder uses both resolutions in a single TIFF.
import AppKit

let sheet = NSImage(contentsOfFile: "ClaudeCook/Cooking.png")!
let chef = sheet.cgImage(forProposedRect: nil, context: nil, hints: nil)!
    .cropping(to: CGRect(x: 6 * 48, y: 0, width: 48, height: 42))!

func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}

func box(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ ink: Int) {
    color(ink).setFill()
    NSRect(x: x, y: 400 - y - h, width: w, height: h).fill()
}

func title(_ text: String, y: Int, font: NSFont, ink: Int) {
    let a: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color(ink)]
    let size = text.size(withAttributes: a)
    text.draw(at: CGPoint(x: (760 - size.width) / 2, y: CGFloat(400 - y) - size.height), withAttributes: a)
}

let palette: [Character: Int] = [
    "r": 0xdf704b, "d": 0xb54d32, "o": 0xf6a44e, "y": 0xffd379,
    "g": 0x58794d, "l": 0x94ac62, "b": 0x395b48, "w": 0xfffefa,
    "c": 0xb5c9c1, "t": 0x648f85, "k": 0x5d4236, "a": 0xd5a374
]

func sprite(_ x: Int, _ bottom: Int, _ rows: [String], scale: Int = 4) {
    for (j, row) in rows.enumerated() {
        for (i, ch) in row.enumerated() {
            if let ink = palette[ch] {
                box(x + i * scale, bottom - (rows.count - j) * scale, scale, scale, ink)
            }
        }
    }
}

func draw() {
    box(0, 0, 760, 400, 0xfff8ea)
    // Woven border and countertop
    for i in 0..<76 {
        box(i * 10, 0, 10, 10, i.isMultiple(of: 2) ? 0xf0af90 : 0xf9d9bc)
        box(i * 10, 10, 10, 10, i.isMultiple(of: 2) ? 0xf9d9bc : 0xfff8ea)
        for j in 0..<4 {
            let count = i % 2 + j % 2
            box(i * 10, 360 + j * 10, 10, 10, [0xffe6ca, 0xf6b697, 0xe78462][count])
        }
    }
    box(0, 356, 760, 4, 0xc36643)
    title("Let’s get cooking.", y: 40, font: NSFont(name: "Georgia-Bold", size: 31) ?? .boldSystemFont(ofSize: 31), ink: 0x452e24)
    title("Drag Claude Cook to Applications", y: 86, font: .systemFont(ofSize: 15, weight: .medium), ink: 0x745746)
    // Dotted trail and stepped arrow between the actual Finder items.
    for i in 0..<3 { box(328 + 14 * i, 184, 7, 7, [0xf8ceac, 0xf1a880, 0xe8885c][i]) }
    box(370, 184, 56, 7, 0xd95e37)
    for i in 1...3 {
        for side in [-1, 1] { box(419 - i * 7, 184 + side * i * 7, 7, 7, 0xd95e37) }
    }
    sprite(40, 356, [
        "     ll", "    lllg", "    gggg  ll", "llg  bg  lllg", "lllg  b gggg",
        " ggggbbg  b", "   b  b ggll", "  llgbb gggg", " lggg b", "     bb",
        " rrrrrrrrrr", " dddddddddd", "  rrrrrrrd", "  rrrrrrrd", "  rrrrrrrd", "   dddddd"
    ], scale: 5)
    let tomato = ["   g g", "  lgggl", " rrdgdrr", "ryrrrrrrd", "rrrrrrrrd", "rrrrrrrdd", " ddddddd"]
    sprite(112, 356, tomato)
    sprite(142, 356, tomato, scale: 3)
    sprite(592, 356, [
        "   aa", "   kk", "   gt", "   gt", "  gwwt", " gwwwwt", " ggyygt",
        " gyyggt", " gwwwwt", " gwrwwt", " gwwwwt", " gggggt", " bbbbbb"
    ])
    sprite(646, 356, [
        " kk       a", "kakk  k  aaa", "kakk  k  aaa", " kk   k   a", "  k   k   a",
        "  k  kk  a", "  k  kk  a", "tttttttttttt", "cccccccccccc", " tttttttttt",
        " twwwwwwwtt", " tttttttttt", " tttttttttt", " tttttttttt", "  bbbbbbbb"
    ], scale: 5)
    let context = NSGraphicsContext.current!.cgContext
    context.interpolationQuality = .none
    context.draw(chef, in: CGRect(x: 305, y: 32, width: 144, height: 126))
    for (x, y) in [(280, 323), (455, 341), (205, 64), (545, 64)] {
        sprite(x, y, [" y ", "yoy", " y "])
    }
}

for scale in [1, 2] {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 760 * scale,
        pixelsHigh: 400 * scale, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
        isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    NSGraphicsContext.current!.cgContext.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    draw()
    NSGraphicsContext.current = nil
    let suffix = scale == 1 ? "" : "@2x"
    try bitmap.representation(using: .png, properties: [:])!
        .write(to: URL(fileURLWithPath: "build/kitchen\(suffix).png"))
}
