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

    func testReleaseReturnsToZeroInThreeSeconds() {
        var model = ClothTouchModel()
        model.dragged(byPicks: 200, maxLookBack: 300)
        model.step(dt: 5)
        XCTAssertEqual(model.lookBack, 200, "it waits while the finger is down")
        model.released()
        for _ in 0..<15 { model.step(dt: 0.1) }
        XCTAssertGreaterThan(model.lookBack, 0)
        XCTAssertLessThan(model.lookBack, 200)
        for _ in 0..<15 { model.step(dt: 0.1) }
        XCTAssertEqual(model.lookBack, 0)
    }

    func testTouchOffRegionEmitsNothing() {
        var model = ClothTouchModel()
        XCTAssertEqual(model.touchesChanged([view(10, pick: 450)], geometry: geometry, scenes: scenes), [])
        XCTAssertTrue(model.glow.isEmpty)
        XCTAssertEqual(model.ripples.count, 1)
    }

    func testFirelightDisablesGlowAndEvents() {
        var model = ClothTouchModel()
        model.firelight = true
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
