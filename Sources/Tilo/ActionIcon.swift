import AppKit
import TiloCore

/// Template image previewing where an action puts the window.
@MainActor
enum ActionIcon {
    private static let size = NSSize(width: 20, height: 14)
    private static var cache: [WindowAction: NSImage] = [:]

    static func image(for action: WindowAction) -> NSImage {
        if let image = cache[action] { return image }
        let image = makeImage(for: action)
        image.isTemplate = true
        cache[action] = image
        return image
    }

    private static func makeImage(for action: WindowAction) -> NSImage {
        let placement = action.placement
        if case .display(let offset) = placement {
            let name = offset > 0 ? "chevron.right.square" : "chevron.left.square"
            return NSImage(systemSymbolName: name, accessibilityDescription: action.title) ?? NSImage()
        }
        let image = NSImage(size: size, flipped: true) { bounds in
            NSColor.black.withAlphaComponent(0.3).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 2, yRadius: 2).fill()
            NSColor.black.setFill()
            placement.region(in: bounds)?.fill(using: .copy)
            return true
        }
        image.accessibilityDescription = action.title
        return image
    }
}
