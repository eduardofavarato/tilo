import CoreGraphics

/// Where an action puts a window, independent of any concrete display.
public enum Placement: Equatable, Sendable {
    public enum Axis: Sendable {
        case horizontal, vertical
        /// Horizontal on landscape displays, vertical on portrait ones.
        case longest
    }

    /// Full-bleed strip covering a fraction of the area along one axis.
    case strip(Axis, start: Double, length: Double)
    case centered(scale: Double)
    case display(offset: Int)

    /// Exact region inside `area` (y grows downwards), or nil for display moves.
    public func region(in area: CGRect) -> CGRect? {
        switch self {
        case let .strip(axis, start, length):
            if axis.isHorizontal(in: area) {
                return CGRect(
                    x: area.minX + area.width * start, y: area.minY,
                    width: area.width * length, height: area.height
                )
            }
            return CGRect(
                x: area.minX, y: area.minY + area.height * start,
                width: area.width, height: area.height * length
            )
        case let .centered(scale):
            let margin = (1 - scale) / 2
            return area.insetBy(dx: area.width * margin, dy: area.height * margin)
        case .display:
            return nil
        }
    }

    /// `region(in:)` snapped to whole points. Rounding edges, not sizes, keeps neighbours gapless.
    public func frame(in area: CGRect) -> CGRect? {
        region(in: area).map { region in
            let minX = region.minX.rounded(), minY = region.minY.rounded()
            return CGRect(
                x: minX, y: minY,
                width: region.maxX.rounded() - minX, height: region.maxY.rounded() - minY
            )
        }
    }
}

extension Placement.Axis {
    fileprivate func isHorizontal(in area: CGRect) -> Bool {
        switch self {
        case .horizontal: true
        case .vertical: false
        case .longest: area.width >= area.height
        }
    }
}
