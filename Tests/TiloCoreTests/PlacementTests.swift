import CoreGraphics
import Testing
@testable import TiloCore

@Suite struct PlacementTests {
    let landscape = CGRect(x: -1920, y: 30, width: 1920, height: 1050)
    let portrait = CGRect(x: 0, y: -400, width: 1080, height: 1900)

    @Test func halvesOnDisplayWithNegativeOrigin() {
        #expect(WindowAction.leftHalf.placement.frame(in: landscape) == CGRect(x: -1920, y: 30, width: 960, height: 1050))
        #expect(WindowAction.rightHalf.placement.frame(in: landscape) == CGRect(x: -960, y: 30, width: 960, height: 1050))
        #expect(WindowAction.centerHalf.placement.frame(in: landscape) == CGRect(x: -1440, y: 30, width: 960, height: 1050))
        #expect(WindowAction.bottomHalf.placement.frame(in: landscape) == CGRect(x: -1920, y: 555, width: 1920, height: 525))
    }

    @Test func maximizeFillsAndAlmostMaximizeIsCentered() {
        #expect(WindowAction.maximize.placement.frame(in: landscape) == landscape)
        let area = CGRect(x: 0, y: 0, width: 1000, height: 500)
        #expect(WindowAction.almostMaximize.placement.frame(in: area) == CGRect(x: 50, y: 25, width: 900, height: 450))
    }

    @Test func thirdsBecomeRowsOnPortraitDisplay() throws {
        let frame = try #require(WindowAction.lastThird.placement.frame(in: portrait))
        #expect(frame.width == portrait.width)
        #expect(frame.maxY == portrait.maxY)
        #expect(frame.height == 633)
    }

    @Test(arguments: [
        [WindowAction.firstThird, .centerThird, .lastThird],
        [.firstFourth, .secondFourth, .thirdFourth, .lastFourth],
        [.leftHalf, .rightHalf],
        [.firstThird, .lastTwoThirds],
        [.firstThreeFourths, .lastFourth],
    ])
    func stripsTileWithoutGaps(actions: [WindowAction]) throws {
        let area = CGRect(x: 7, y: 25, width: 1727, height: 1000)
        let frames = try actions.map { try #require($0.placement.frame(in: area)) }
        #expect(frames.first?.minX == area.minX)
        #expect(frames.last?.maxX == area.maxX)
        for (left, right) in zip(frames, frames.dropFirst()) { #expect(left.maxX == right.minX) }
    }

    @Test func groupsListEveryActionOnce() {
        let grouped = WindowAction.groups.flatMap { $0 }
        #expect(grouped.count == WindowAction.allCases.count)
        #expect(Set(grouped) == Set(WindowAction.allCases))
    }
}
