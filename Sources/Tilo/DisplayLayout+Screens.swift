import AppKit
import TiloCore

extension DisplayLayout {
    /// NSScreen has y growing upwards from the primary display; Accessibility uses the opposite.
    @MainActor
    static var current: DisplayLayout {
        let screens = NSScreen.screens
        let primaryHeight = screens.first?.frame.maxY ?? 0
        func flip(_ rect: CGRect) -> CGRect {
            CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
        }
        return DisplayLayout(screens.map {
            Display(frame: flip($0.frame), visibleFrame: flip($0.visibleFrame))
        })
    }
}
