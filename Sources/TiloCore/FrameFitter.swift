import CoreGraphics

/// Adapts window frames to constraints of a display. All rects have y growing downwards.
public enum FrameFitter {
    static let edgeTolerance: CGFloat = 2

    public static func isClose(_ lhs: CGRect, _ rhs: CGRect) -> Bool {
        abs(lhs.minX - rhs.minX) <= edgeTolerance && abs(lhs.maxX - rhs.maxX) <= edgeTolerance
            && abs(lhs.minY - rhs.minY) <= edgeTolerance && abs(lhs.maxY - rhs.maxY) <= edgeTolerance
    }

    /// Moves a frame between displays, keeping touched edges and relative position.
    /// With `stretch`, an axis that spans the source also spans the destination.
    public static func relocate(
        _ frame: CGRect, from source: CGRect, to destination: CGRect, stretch: Bool = true
    ) -> CGRect {
        CGRect(
            horizontal: relocate(frame.horizontal, from: source.horizontal, to: destination.horizontal, stretch),
            vertical: relocate(frame.vertical, from: source.vertical, to: destination.vertical, stretch)
        )
    }

    /// Origin for a window that refused `target`'s size (minimum sizes, terminal grids).
    /// Keeps the target's display edges and never starts outside `area`.
    public static func origin(forActualSize size: CGSize, target: CGRect, in area: CGRect) -> CGPoint {
        CGPoint(
            x: align(size.width, to: target.horizontal, in: area.horizontal),
            y: align(size.height, to: target.vertical, in: area.vertical)
        )
    }

    private static func relocate(_ span: Span, from source: Span, to destination: Span, _ stretch: Bool) -> Span {
        let touchesMin = abs(span.min - source.min) <= edgeTolerance
        let touchesMax = abs(span.max - source.max) <= edgeTolerance
        if touchesMin && touchesMax && stretch { return destination }

        let length = Swift.min(span.length, destination.length)
        let freeSpace = destination.length - length
        let sourceFreeSpace = source.length - span.length
        let ratio: CGFloat = if touchesMin {
            0
        } else if touchesMax {
            1
        } else if sourceFreeSpace > 0 {
            Swift.min(Swift.max((span.min - source.min) / sourceFreeSpace, 0), 1)
        } else {
            0.5
        }
        return Span(min: (destination.min + freeSpace * ratio).rounded(), length: length)
    }

    private static func align(_ length: CGFloat, to target: Span, in area: Span) -> CGFloat {
        let touchesMin = abs(target.min - area.min) <= edgeTolerance
        let touchesMax = abs(target.max - area.max) <= edgeTolerance
        let position = if touchesMin {
            area.min
        } else if touchesMax {
            area.max - length
        } else {
            target.min + (target.length - length) / 2
        }
        return Swift.max(Swift.min(position, area.max - length), area.min).rounded()
    }
}

private struct Span {
    var min: CGFloat
    var length: CGFloat
    var max: CGFloat { min + length }
}

extension CGRect {
    fileprivate var horizontal: Span { Span(min: minX, length: width) }
    fileprivate var vertical: Span { Span(min: minY, length: height) }

    fileprivate init(horizontal: Span, vertical: Span) {
        self.init(x: horizontal.min, y: vertical.min, width: horizontal.length, height: vertical.length)
    }
}
