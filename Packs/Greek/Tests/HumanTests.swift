import LoomKit
import XCTest
@testable import GreekPack

final class HumanTests: XCTestCase {
    private func draw(_ role: Role, _ pose: String, _ holds: Held? = nil, seed: UInt64 = 1) -> Drawing {
        var rng = SeededRandom(seed: seed)
        return Human.draw(role: role, pose: Pose.named(pose)!, holds: holds, rng: &rng)
    }

    /// Rasterises a drawing onto a panel big enough to hold it, feet at (100, 150).
    private func raster(_ d: Drawing) -> Panel {
        var p = Panel(width: 220, height: 170, fill: .clay)
        p.draw(d.transformed(scale: 1, mirrored: false, dx: 100, dy: 150))
        return p
    }

    private func count(_ p: Panel, _ c: ThreadColor, rows: Range<Int>? = nil) -> Int {
        var n = 0
        for y in rows ?? 0..<p.height { for x in 0..<p.width where p[x, y] == c { n += 1 } }
        return n
    }

    func testEveryRoleInEveryPoseDraws() {
        for role in Role.allCases {
            for name in Pose.names {
                let d = draw(role, name)
                let label = "\(role.rawValue) \(name)"
                XCTAssertFalse(d.marks.isEmpty, label)
                let b = d.bounds!
                XCTAssertGreaterThan(b.maxY - b.minY, 40, label)
                XCTAssertLessThan(b.maxY - b.minY, 135, label)
                XCTAssertNotNil(d.anchors["feet"], label)
                XCTAssertNotNil(d.anchors["head"], label)
                XCTAssertNotNil(d.anchors["hand"], label)
                XCTAssertNotNil(d.anchors["backHand"], label)
            }
        }
    }

    func testStandingHeight() {
        let b = draw(.youth, "stand").bounds!
        XCTAssertEqual(b.minY, -104, accuracy: 8)
        XCTAssertEqual(b.maxY, 0, accuracy: 3)
    }

    func testSittingIsShorterThanStanding() {
        let stand = draw(.king, "stand").bounds!, sit = draw(.king, "sit").bounds!
        XCTAssertLessThan(sit.maxY - sit.minY, (stand.maxY - stand.minY) - 15)
    }

    func testWomenUseSlipAndMenDoNot() {
        // Men carry only incised slip lines; women's skin is slip.
        let maiden = count(raster(draw(.maiden, "stand")), .slip)
        let hero = count(raster(draw(.hero, "stand")), .slip)
        XCTAssertGreaterThan(maiden, 60)
        XCTAssertLessThan(hero, 100)
        XCTAssertGreaterThan(maiden, hero * 3)
    }

    func testMinotaurHasHorns() {
        func topWidth(_ p: Panel) -> Int {
            let rows = (0..<p.height).filter { y in (0..<p.width).contains { p[$0, y] != .clay } }
            guard let top = rows.first else { return 0 }
            var minX = p.width, maxX = 0
            for y in top..<(top + 12) {
                for x in 0..<p.width where p[x, y] != .clay { minX = min(minX, x); maxX = max(maxX, x) }
            }
            return maxX - minX
        }
        XCTAssertGreaterThan(topWidth(raster(draw(.minotaur, "stand"))), topWidth(raster(draw(.hero, "stand"))))
    }

    func testHeldItemExtendsBounds() {
        let bare = draw(.hero, "stand").bounds!, armed = draw(.hero, "stand", .spear).bounds!
        XCTAssertLessThan(armed.minY, bare.minY - 5)
    }

    func testEveryHeldThingAddsMarks() {
        let bare = draw(.maiden, "reach").marks.count
        for held in Held.allCases {
            XCTAssertGreaterThan(draw(.maiden, "reach", held).marks.count, bare, held.rawValue)
        }
    }

    func testThreadAnchorOnlyWhenHoldingThread() {
        XCTAssertNotNil(draw(.maiden, "reach", .thread).anchors["thread"])
        XCTAssertNil(draw(.maiden, "reach", .flower).anchors["thread"])
        XCTAssertNil(draw(.maiden, "reach").anchors["thread"])
    }

    func testJitterChangesDrawingAndIsSeeded() {
        let base = Pose.named("stride")!
        var a = SeededRandom(seed: 5), b = SeededRandom(seed: 5), c = SeededRandom(seed: 6)
        let ja = base.jittered(by: 7, using: &a), jb = base.jittered(by: 7, using: &b), jc = base.jittered(by: 7, using: &c)
        XCTAssertEqual(ja, jb)
        XCTAssertNotEqual(ja, jc)
        XCTAssertNotEqual(ja, base)
        for (x, y) in zip(ja.angles, base.angles) { XCTAssertLessThanOrEqual(abs(x - y), 7.0001) }
    }

    func testUnknownPoseNameIsNil() {
        XCTAssertEqual(Pose.names, ["stand", "stride", "reach", "grapple", "kneel", "sit", "carry", "fall"])
        for name in Pose.names { XCTAssertNotNil(Pose.named(name), name) }
        XCTAssertNil(Pose.named("dance"))
    }
}
