import CoreGraphics

public struct Display: Equatable, Sendable {
    public let frame: CGRect
    /// `frame` minus menu bar and Dock.
    public let visibleFrame: CGRect

    public init(frame: CGRect, visibleFrame: CGRect) {
        self.frame = frame
        self.visibleFrame = visibleFrame
    }
}

/// Connected displays, ordered left to right, then top to bottom.
public struct DisplayLayout: Sendable {
    public let displays: [Display]

    public init(_ displays: [Display]) {
        self.displays = displays.sorted {
            ($0.frame.minX, $0.frame.minY) < ($1.frame.minX, $1.frame.minY)
        }
    }

    /// Display showing most of `rect`, or the nearest one when it is fully off-screen.
    public func display(for rect: CGRect) -> Display? {
        let best = displays.max { $0.frame.overlapArea(with: rect) < $1.frame.overlapArea(with: rect) }
        if let best, best.frame.overlapArea(with: rect) > 0 { return best }
        return displays.min { $0.frame.centerDistance(to: rect) < $1.frame.centerDistance(to: rect) }
    }

    /// Wraps around; nil when there is no other display.
    public func neighbor(of display: Display, offset: Int) -> Display? {
        guard displays.count > 1, let index = displays.firstIndex(of: display) else { return nil }
        let count = displays.count
        return displays[((index + offset) % count + count) % count]
    }
}

extension CGRect {
    fileprivate func overlapArea(with other: CGRect) -> CGFloat {
        let overlap = intersection(other)
        return overlap.isNull ? 0 : overlap.width * overlap.height
    }

    fileprivate func centerDistance(to other: CGRect) -> CGFloat {
        hypot(midX - other.midX, midY - other.midY)
    }
}
