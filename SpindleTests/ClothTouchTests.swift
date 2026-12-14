import XCTest
import LoomKit
@testable import Spindle

final class ClothTouchTests: XCTestCase {
    // A hanging cloth in a 240 × 600 pt view: one point a thread, the cloth 500 picks long so far.
    private let geometry = ClothGeometry(layout: .hanging, viewSize: CGSize(width: 240, height: 600), edgePick: 500, lookBack: 0)
    private let scenes = [WovenScene(index: 3, picks: 400..<552, firstWord: 0, wordCount: 10,
                                     regions: [Region(name: "theseus", x: 50, y: 430, width: 40, height: 60),
                                               Region(name: "ship", x: 120, y: 430, width: 80, height: 60)])]
    private let theseus = RegionID(scene: 3, region: 0)

    /// The view point over a place in the cloth.
    private func view(_ x: CGFloat, pick: Double) -> CGPoint { CGPoint(x: x, y: geometry.position(ofPick: pick)) }

    func testGeometry() {
        XCTAssertEqual(geometry.threadSize, 1)
        // Once the cloth is longer than nine-tenths of the view, its edge rests there.
        let long = ClothGeometry(layout: .hanging, viewSize: CGSize(width: 240, height: 600), edgePick: 700, lookBack: 0)
        XCTAssertEqual(long.position(ofPick: 700), 540)
        XCTAssertEqual(long.clothPoint(CGPoint(x: 60, y: 480)).y, 640, accuracy: 0.001)
        let frieze = ClothGeometry(layout: .frieze, viewSize: CGSize(width: 800, height: 356), edgePick: 500, lookBack: 10)
        XCTAssertEqual(frieze.threadSize, 2)
        XCTAssertEqual(frieze.position(ofPick: 500), 720 + 20)
        XCTAssertEqual(frieze.clothPoint(CGPoint(x: 740, y: 100)).x, 500, accuracy: 0.001)
        XCTAssertEqual(frieze.clothPoint(CGPoint(x: 740, y: 100)).y, 50, accuracy: 0.001)
    }

    func testNewClothStartsAtTheLeadingEdgeAndGrowsToNineTenths() {
        let size = CGSize(width: 240, height: 600)
        let start = ClothGeometry(layout: .hanging, viewSize: size, edgePick: 0, lookBack: 0)
        XCTAssertEqual(start.position(ofPick: 0), 0, "a hanging cloth hangs from the top")
        let early = ClothGeometry(layout: .hanging, viewSize: size, edgePick: 100, lookBack: 0)
        XCTAssertEqual(early.position(ofPick: 0), 0)
        XCTAssertEqual(early.position(ofPick: 100), 100)
        let later = ClothGeometry(layout: .hanging, viewSize: size, edgePick: 700, lookBack: 0)
        XCTAssertEqual(later.position(ofPick: 700), 540)
        XCTAssertEqual(later.position(ofPick: 160), 0)
        let frieze = ClothGeometry(layout: .frieze, viewSize: CGSize(width: 800, height: 356), edgePick: 50, lookBack: 0)
        XCTAssertEqual(frieze.position(ofPick: 0), 0)
        XCTAssertEqual(frieze.pick(atPosition: 100), 50, accuracy: 0.001)
    }

    func testAlignedClothStartsOnAWholePixel() {
        let size = CGSize(width: 393, height: 852)
        for step in 0..<40 {
            let loose = ClothGeometry(layout: .hanging, viewSize: size, edgePick: 900 + Double(step) * 0.37, lookBack: 12.3)
            let aligned = loose.aligned(to: 3)
            let start = aligned.position(ofPick: 0) * 3
            XCTAssertEqual(start, start.rounded(), accuracy: 0.001)
            XCTAssertLessThanOrEqual(abs(aligned.nudge), 1.0 / 6 + 0.0001)
            XCTAssertEqual(aligned.pick(atPosition: aligned.position(ofPick: 500)), 500, accuracy: 0.0001)
        }
    }

    func testAClothOnItsSideStillShowsAWholeScene() {
        let side = ClothGeometry(layout: .hanging, viewSize: CGSize(width: 852, height: 393), edgePick: 500, lookBack: 0)
        XCTAssertGreaterThan(side.length / side.threadSize, 152)
        XCTAssertGreaterThan(side.margin, 100)
        let rect = side.viewRect(x: 0, y: 0, width: 240, height: 1)
        XCTAssertEqual(rect.midX, 426, accuracy: 0.01, "it hangs in the middle")
        XCTAssertEqual(side.clothPoint(CGPoint(x: 426, y: 10)).x, 120, accuracy: 0.01)
        let aligned = side.aligned(to: 3).margin * 3
        XCTAssertEqual(aligned, aligned.rounded(), accuracy: 0.001)
        // The right way round it fills the screen, on every device.
        for size in [CGSize(width: 393, height: 852), CGSize(width: 402, height: 874), CGSize(width: 820, height: 1180)] {
            XCTAssertEqual(ClothGeometry(layout: .hanging, viewSize: size, edgePick: 0, lookBack: 0).margin, 0)
            let turned = CGSize(width: size.height, height: size.width)
            XCTAssertEqual(ClothGeometry(layout: .frieze, viewSize: turned, edgePick: 0, lookBack: 0).margin, 0)
        }
    }

    func testTurningKeepsThePlaceLookedAt() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes)
        model.dragged(byPicks: 152, maxLookBack: 300)
        model.turned(scale: 236.0 / 152)
        XCTAssertEqual(model.lookBack, 236, accuracy: 0.001)
        XCTAssertTrue(model.touches.isEmpty)
        XCTAssertTrue(model.glow.isEmpty)
    }

    func testTouchOnRegionSetsGlowAndEmitsEnter() {
        var model = ClothTouchModel()
        let events = model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes)
        XCTAssertEqual(events, [.enteredRegion(theseus)])
        XCTAssertEqual(model.glow[theseus], 1)
        // Holding still says nothing more.
        XCTAssertEqual(model.touchesChanged([view(62, pick: 451)], geometry: geometry, scenes: scenes), [])
    }

    func testGlowDecaysToZeroInTwoSeconds() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes)
        model.step(dt: 1)
        XCTAssertEqual(model.glow[theseus], 1, "held under a finger, it stays lit")
        _ = model.touchesChanged([], geometry: geometry, scenes: scenes)
        model.step(dt: 1)
        XCTAssertEqual(model.glow[theseus] ?? 0, 0.5, accuracy: 0.001)
        model.step(dt: 1.01)
        XCTAssertNil(model.glow[theseus])
    }

    func testCrossingEdgeEmitsEvent() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes)
        let events = model.touchesChanged([view(100, pick: 450)], geometry: geometry, scenes: scenes)
        XCTAssertEqual(events, [.crossedRegionEdge(theseus)])
        // Lifting the finger is not a crossing.
        _ = model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes)
        XCTAssertEqual(model.touchesChanged([], geometry: geometry, scenes: scenes), [])
    }

    func testDragClampsToRange() {
        var model = ClothTouchModel()
        model.dragged(byPicks: 10_000, maxLookBack: 300)
        XCTAssertEqual(model.lookBack, 300)
        model.dragged(byPicks: -10_000, maxLookBack: 300)
        XCTAssertEqual(model.lookBack, 0)
        model.dragged(byPicks: 40, maxLookBack: -5)
        XCTAssertEqual(model.lookBack, 0)
    }

    func testReleaseRestsThenReturnsInThreeSeconds() {
        var model = ClothTouchModel()
        model.dragged(byPicks: 200, maxLookBack: 300)
        model.step(dt: 5)
        XCTAssertEqual(model.lookBack, 200, "it waits while the finger is down")
        model.released()
        for _ in 0..<24 { model.step(dt: 0.1) }
        XCTAssertEqual(model.lookBack, 200, "there is a moment to look before it goes home")
        for _ in 0..<16 { model.step(dt: 0.1) }
        XCTAssertGreaterThan(model.lookBack, 0)
        XCTAssertLessThan(model.lookBack, 200)
        for _ in 0..<17 { model.step(dt: 0.1) }
        XCTAssertEqual(model.lookBack, 0)
        XCTAssertFalse(model.isMoving)
    }

    func testFlickGlidesOnAndSlowsTheSameAtAnyFrameRate() {
        func glide(_ dt: Double) -> Double {
            var model = ClothTouchModel()
            model.dragged(byPicks: 100, maxLookBack: 2_000)
            model.released(velocity: 600)
            for _ in 0..<Int((1.0 / dt).rounded()) { model.step(dt: dt) }
            return model.lookBack
        }
        XCTAssertEqual(glide(1.0 / 60), 100 + 600 * 0.5 * (1 - exp(-2)), accuracy: 0.5)
        XCTAssertEqual(glide(1.0 / 60), glide(1.0 / 120), accuracy: 0.5)
    }

    func testGlideStopsAtTheBeginningAndAFingerCatchesIt() {
        var model = ClothTouchModel()
        model.dragged(byPicks: 100, maxLookBack: 150)
        model.released(velocity: 1_000)
        for _ in 0..<60 { model.step(dt: 1.0 / 60) }
        XCTAssertEqual(model.lookBack, 150)
        model.dragged(byPicks: -100, maxLookBack: 1_000)
        model.released(velocity: 500)
        model.step(dt: 0.1)
        _ = model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes)
        let caught = model.lookBack
        model.step(dt: 0.5)
        XCTAssertEqual(model.lookBack, caught)
    }

    /// The view is 600 picks long and the edge rests at 540.
    func testWhatIsLookedAtStaysStillWhileTheClothGrows() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes)
        model.dragged(byPicks: 100, maxLookBack: 260)
        func top(_ edge: Double) -> Double {
            ClothGeometry(layout: .hanging, viewSize: CGSize(width: 240, height: 600), edgePick: edge, lookBack: model.lookBack).pick(atPosition: 0)
        }
        let before = top(800)
        model.clothGrew(from: 800, to: 850, firstPick: 0)
        XCTAssertEqual(top(850), before, accuracy: 0.001)
        model.released()
        model.clothGrew(from: 850, to: 860, firstPick: 0)
        XCTAssertEqual(top(860), before, accuracy: 0.001, "and while it rests after the finger lifts")
        model.clothGrew(from: 860, to: 860, firstPick: 250)
        XCTAssertEqual(top(860), 250, accuracy: 0.001, "never past the oldest cloth still held")
    }

    func testShortClothHasNothingToLookBackAt() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes)
        XCTAssertEqual(model.hiddenPicks(edge: 500), 0)
        XCTAssertEqual(model.hiddenPicks(edge: 700), 160, accuracy: 0.001)
    }

    func testAtTheEdgeTheClothIsFollowedEvenUnderAFinger() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes)
        model.clothGrew(from: 800, to: 850, firstPick: 0)
        XCTAssertEqual(model.lookBack, 0)
    }

    func testRippleSpreadsFromTheFingerAndGlowComesUpSoftly() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes)
        XCTAssertEqual(model.ripples.first?.reach, 0)
        XCTAssertNil(model.shownGlow[theseus])
        model.step(dt: 0.1)
        let early = model.ripples.first?.reach ?? 0
        XCTAssertGreaterThan(early, 0)
        XCTAssertLessThan(model.shownGlow[theseus] ?? 0, 0.7)
        // Sliding a little is the same finger: its ripple does not start again.
        _ = model.touchesChanged([view(70, pick: 450)], geometry: geometry, scenes: scenes)
        model.step(dt: 0.8)
        XCTAssertEqual(model.ripples.first?.reach ?? 0, ClothTouchModel.rippleReach, accuracy: 0.001)
        XCTAssertGreaterThan(model.shownGlow[theseus] ?? 0, 0.95)
    }

    func testTouchOffRegionEmitsNothing() {
        var model = ClothTouchModel()
        XCTAssertEqual(model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes), [])
        XCTAssertTrue(model.glow.isEmpty)
        XCTAssertEqual(model.ripples.count, 1)
    }

    func testWhereTouchOnlyMovesTheClothNothingAnswers() {
        var model = ClothTouchModel()
        model.answers = false
        XCTAssertEqual(model.touchesChanged([view(60, pick: 450)], geometry: geometry, scenes: scenes), [])
        XCTAssertTrue(model.glow.isEmpty)
        XCTAssertTrue(model.ripples.isEmpty)
        model.dragged(byPicks: 50, maxLookBack: 300)
        XCTAssertEqual(model.lookBack, 50)
    }

    func testRippleFadesAfterFingerLifts() {
        var model = ClothTouchModel()
        _ = model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes)
        _ = model.touchesChanged([], geometry: geometry, scenes: scenes)
        XCTAssertEqual(model.ripples.count, 1)
        model.step(dt: 0.45)
        XCTAssertEqual(model.ripples.first?.strength ?? 0, 0.5, accuracy: 0.01)
        model.step(dt: 0.5)
        XCTAssertTrue(model.ripples.isEmpty)
    }
}
