import XCTest
@testable import LoomKit

final class CastTests: XCTestCase {
    func testEveryEntryDraws() {
        for entry in Cast.entries {
            for pose in [nil] + entry.poses.map({ Optional($0) }) {
                var rng = SeededRandom(seed: 3)
                let label = "\(entry.name) \(pose ?? "-")"
                guard let d = Cast.draw(entry.name, pose: pose, holds: nil, rng: &rng) else { XCTFail(label); continue }
                XCTAssertFalse(d.marks.isEmpty, label)
                let b = d.bounds!
                XCTAssertLessThanOrEqual(b.maxX - b.minX, 224, label)
                XCTAssertLessThanOrEqual(b.maxY - b.minY, 128, label)
                XCTAssertGreaterThan(b.maxY - b.minY, 6, label)
                XCTAssertNotNil(d.anchors["feet"], label)
            }
        }
    }

    func testNothingSinksFarBelowItsGroundLine() {
        for entry in Cast.entries {
            var rng = SeededRandom(seed: 3)
            let d = Cast.draw(entry.name, pose: nil, holds: nil, rng: &rng)!
            let feet = d.anchors["feet"]!
            XCTAssertLessThanOrEqual(d.bounds!.maxY, feet.y + 6, entry.name)
        }
    }

    func testAliasesMatchRoles() {
        for pose in Pose.names {
            var a = SeededRandom(seed: 9), b = SeededRandom(seed: 9)
            let theseus = Cast.draw("theseus", pose: pose, holds: "thread", rng: &a)
            let hero = Cast.draw("hero", pose: pose, holds: "thread", rng: &b)
            XCTAssertNotNil(theseus, pose)
            XCTAssertEqual(theseus, hero, pose)
            XCTAssertNotNil(theseus?.anchors["thread"], pose)
        }
        XCTAssertEqual(Cast.entry("ariadne")?.category, .figure)
        XCTAssertEqual(Cast.entry("theseus")?.canHold, true)
        XCTAssertEqual(Cast.entry("ship")?.canHold, false)
    }

    func testUnknownNameIsNil() {
        var rng = SeededRandom(seed: 1)
        XCTAssertNil(Cast.draw("kraken", pose: nil, holds: nil, rng: &rng))
        XCTAssertNil(Cast.entry("kraken"))
    }

    func testUnknownPoseFallsBack() {
        var a = SeededRandom(seed: 4), b = SeededRandom(seed: 4), c = SeededRandom(seed: 4)
        let odd = Cast.draw("ariadne", pose: "cartwheel", holds: "anvil", rng: &a)
        let plain = Cast.draw("ariadne", pose: "stand", holds: nil, rng: &b)
        XCTAssertNotNil(odd)
        XCTAssertEqual(odd, plain)
        XCTAssertNotNil(Cast.draw("ship", pose: "cartwheel", holds: "anvil", rng: &c))
    }

    func testChariotCanBeDriven() {
        var a = SeededRandom(seed: 4), b = SeededRandom(seed: 4)
        let empty = Cast.draw("chariot", pose: nil, holds: nil, rng: &a)!
        let driven = Cast.draw("chariot", pose: "driven", holds: nil, rng: &b)!
        XCTAssertGreaterThan(driven.marks.count, empty.marks.count)
        XCTAssertLessThan(driven.bounds!.minY, empty.bounds!.minY)
    }

    func testCategories() {
        XCTAssertEqual(Cast.entry("ship")?.category, .setPiece)
        XCTAssertEqual(Cast.entry("sun")?.category, .sky)
        XCTAssertEqual(Cast.entry("waves")?.category, .ground)
        XCTAssertEqual(Cast.entry("bull")?.category, .creature)
        XCTAssertEqual(Cast.entry("ariadne")?.category, .figure)
    }

    func testEntryNamesAreUnique() {
        let names = Cast.entries.map(\.name)
        XCTAssertEqual(Set(names).count, names.count)
    }

    func testAtLeastFortyFiveEntries() {
        XCTAssertGreaterThanOrEqual(Cast.entries.count, 45)
        for name in ["theseus", "ariadne", "minos", "aegeus", "persephone", "demeter", "hades", "zeus", "arachne",
                     "athena", "hermes", "dionysus", "minotaur", "bull", "horse", "chariot", "owl", "spider", "dolphin",
                     "bird", "snake", "cerberus", "deer", "ship", "labyrinth", "loom", "tapestry", "tree", "olive",
                     "pomegranate-tree", "column", "temple", "throne", "gate", "rock", "mountain", "cave", "waves",
                     "wheat-field", "flowers", "reeds", "sun", "moon", "stars", "clouds"] + Role.allCases.map(\.rawValue) {
            XCTAssertNotNil(Cast.entry(name), name)
        }
    }

    func testDrawingIsSeeded() {
        var a = SeededRandom(seed: 11), b = SeededRandom(seed: 11)
        XCTAssertEqual(Cast.draw("olive", pose: nil, holds: nil, rng: &a), Cast.draw("olive", pose: nil, holds: nil, rng: &b))
    }
}
