import CoreGraphics
import Testing
@testable import TiloCore

@Suite struct FrameFitterTests {
    let small = CGRect(x: 0, y: 30, width: 1000, height: 800)
    let large = CGRect(x: 1000, y: -200, width: 2000, height: 1600)

    @Test func maximizedWindowFillsDestination() {
        #expect(FrameFitter.relocate(small, from: small, to: large) == large)
    }

    @Test func maximizedWindowKeepsSizeWithoutStretch() {
        let moved = FrameFitter.relocate(small, from: small, to: large, stretch: false)
        #expect(moved == CGRect(x: 1000, y: -200, width: 1000, height: 800))
    }

    @Test func rightAlignedFullHeightWindowKeepsItsEdges() {
        let frame = CGRect(x: 600, y: 30, width: 400, height: 800)
        #expect(FrameFitter.relocate(frame, from: small, to: large) == CGRect(x: 2600, y: -200, width: 400, height: 1600))
    }

    @Test func floatingWindowKeepsRelativePosition() {
        let frame = CGRect(x: 250, y: 230, width: 500, height: 400)
        #expect(FrameFitter.relocate(frame, from: small, to: large) == CGRect(x: 1750, y: 400, width: 500, height: 400))
    }

    @Test func oversizedWindowShrinksToDestination() {
        let frame = CGRect(x: 1100, y: -100, width: 1800, height: 1200)
        #expect(FrameFitter.relocate(frame, from: large, to: small) == small)
    }

    @Test func windowWiderThanTargetStaysOnItsEdge() {
        let target = CGRect(x: 750, y: 30, width: 250, height: 800)
        let origin = FrameFitter.origin(forActualSize: CGSize(width: 400, height: 800), target: target, in: small)
        #expect(origin == CGPoint(x: 600, y: 30))
    }

    @Test func windowWiderThanCenterTargetIsClampedToArea() {
        let target = CGRect(x: 250, y: 30, width: 250, height: 800)
        let origin = FrameFitter.origin(forActualSize: CGSize(width: 900, height: 800), target: target, in: small)
        #expect(origin == CGPoint(x: 0, y: 30))
    }
}
