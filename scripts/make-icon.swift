// Renders the 1024px app icon to the PNG path given as argument.
import AppKit

let canvas = NSSize(width: 1024, height: 1024)
let image = NSImage(size: canvas, flipped: false) { _ in
    // macOS icon grid: 824px body centered in the canvas.
    let body = NSRect(x: 100, y: 100, width: 824, height: 824)
    let shape = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
    NSGradient(starting: .systemTeal, ending: .systemIndigo)?.draw(in: shape, angle: -90)

    let tiles = [
        NSRect(x: 230, y: 270, width: 270, height: 484),
        NSRect(x: 524, y: 524, width: 270, height: 230),
        NSRect(x: 524, y: 270, width: 270, height: 230),
    ]
    for (tile, opacity) in zip(tiles, [1, 0.7, 0.45]) {
        NSColor.white.withAlphaComponent(opacity).setFill()
        NSBezierPath(roundedRect: tile, xRadius: 36, yRadius: 36).fill()
    }
    return true
}

guard CommandLine.arguments.count == 2,
      let tiff = image.tiffRepresentation,
      let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
else { fatalError("usage: make-icon <output.png>") }
try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
