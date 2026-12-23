import CoreGraphics
import Testing
@testable import TiloCore

@Suite struct DisplayLayoutTests {
    static func display(x: CGFloat, y: CGFloat = 0) -> Display {
        let frame = CGRect(x: x, y: y, width: 1000, height: 800)
        return Display(frame: frame, visibleFrame: frame)
    }

    let left = display(x: -1000)
    let main = display(x: 0)
    let right = display(x: 1000, y: 200)
    var layout: DisplayLayout { DisplayLayout([main, right, left]) }

    @Test func neighborsFollowPhysicalOrderAndWrap() {
        #expect(layout.neighbor(of: main, offset: 1) == right)
        #expect(layout.neighbor(of: main, offset: -1) == left)
        #expect(layout.neighbor(of: right, offset: 1) == left)
        #expect(layout.neighbor(of: left, offset: -1) == right)
    }

    @Test func singleDisplayHasNoNeighbor() {
        #expect(DisplayLayout([main]).neighbor(of: main, offset: 1) == nil)
    }

    @Test func picksDisplayWithLargestOverlap() {
        #expect(layout.display(for: CGRect(x: -300, y: 0, width: 400, height: 400)) == left)
    }

    @Test func offscreenWindowUsesNearestDisplay() {
        #expect(layout.display(for: CGRect(x: 5000, y: 0, width: 100, height: 100)) == right)
    }
}
