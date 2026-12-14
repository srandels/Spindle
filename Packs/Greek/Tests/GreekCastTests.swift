import LoomKit
import XCTest
@testable import GreekPack

final class GreekCastTests: XCTestCase {
    /// Anything in the Greek cast, figure or not, as a script would ask for it.
    private func draw(_ name: String, pose: String?, holds: String?, rng: inout SeededRandom) -> Drawing? {
        let cast = GreekCast()
        guard cast.isFigure(name) else { return cast.drawThing(name, variant: pose, rng: &rng) }
        return cast.drawFigure(name, pose: pose.flatMap(cast.pose(named:)) ?? Pose.named("stand")!, holds: holds, rng: &rng)
    }

    func testEveryEntryDraws() {
        for entry in GreekCast().entries {
            for pose in [nil] + entry.poses.map({ Optional($0) }) {
                var rng = SeededRandom(seed: 3)
                let label = "\(entry.name) \(pose ?? "-")"
                guard let d = draw(entry.name, pose: pose, holds: nil, rng: &rng) else { XCTFail(label); continue }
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
        for entry in GreekCast().entries {
            var rng = SeededRandom(seed: 3)
            let d = draw(entry.name, pose: nil, holds: nil, rng: &rng)!
            let feet = d.anchors["feet"]!
            XCTAssertLessThanOrEqual(d.bounds!.maxY, feet.y + 6, entry.name)
        }
    }

    func testAliasesMatchRoles() {
        for pose in Pose.names {
            var a = SeededRandom(seed: 9), b = SeededRandom(seed: 9)
            let theseus = draw("theseus", pose: pose, holds: "thread", rng: &a)
            let hero = draw("hero", pose: pose, holds: "thread", rng: &b)
            XCTAssertNotNil(theseus, pose)
            XCTAssertEqual(theseus, hero, pose)
            XCTAssertNotNil(theseus?.anchors["thread"], pose)
        }
        XCTAssertEqual(GreekCast().entry("ariadne")?.category, .figure)
        XCTAssertEqual(GreekCast().entry("theseus")?.canHold, true)
        XCTAssertEqual(GreekCast().entry("ship")?.canHold, false)
    }

    func testUnknownNameIsNil() {
        var rng = SeededRandom(seed: 1)
        XCTAssertNil(draw("kraken", pose: nil, holds: nil, rng: &rng))
        XCTAssertNil(GreekCast().entry("kraken"))
    }

    func testUnknownPoseFallsBack() {
        var a = SeededRandom(seed: 4), b = SeededRandom(seed: 4), c = SeededRandom(seed: 4)
        let odd = draw("ariadne", pose: "cartwheel", holds: "anvil", rng: &a)
        let plain = draw("ariadne", pose: "stand", holds: nil, rng: &b)
        XCTAssertNotNil(odd)
        XCTAssertEqual(odd, plain)
        XCTAssertNotNil(draw("ship", pose: "cartwheel", holds: "anvil", rng: &c))
    }

    func testAFigureIsNotDrawnAsAThingNorAThingAsAFigure() {
        let cast = GreekCast()
        var rng = SeededRandom(seed: 4)
        XCTAssertNil(cast.drawThing("theseus", variant: nil, rng: &rng))
        XCTAssertNil(cast.drawFigure("ship", pose: Pose.named("stand")!, holds: nil, rng: &rng))
        XCTAssertFalse(cast.isFigure("ship"))
        XCTAssertFalse(cast.isFigure("kraken"))
    }

    func testEveryHeldThingIsNamed() {
        XCTAssertEqual(GreekCast().heldNames, Set(Held.allCases.map(\.rawValue)))
    }

    func testEveryCalmNameIsInTheCastAndIsNotAFigure() {
        XCTAssertEqual(GreekCast.calm, ["dolphin", "bird", "owl", "deer", "ship", "tree", "olive", "waves", "stars", "moon"])
        for name in GreekCast.calm {
            XCTAssertNotNil(GreekCast().entry(name), name)
            XCTAssertFalse(GreekCast().isFigure(name), name)
        }
    }

    func testChariotCanBeDriven() {
        var a = SeededRandom(seed: 4), b = SeededRandom(seed: 4)
        let empty = draw("chariot", pose: nil, holds: nil, rng: &a)!
        let driven = draw("chariot", pose: "driven", holds: nil, rng: &b)!
        XCTAssertGreaterThan(driven.marks.count, empty.marks.count)
        XCTAssertLessThan(driven.bounds!.minY, empty.bounds!.minY)
    }

    func testCategories() {
        XCTAssertEqual(GreekCast().entry("ship")?.category, .setPiece)
        XCTAssertEqual(GreekCast().entry("sun")?.category, .sky)
        XCTAssertEqual(GreekCast().entry("waves")?.category, .ground)
        XCTAssertEqual(GreekCast().entry("bull")?.category, .creature)
        XCTAssertEqual(GreekCast().entry("ariadne")?.category, .figure)
    }

    func testEntryNamesAreUnique() {
        let names = GreekCast().entries.map(\.name)
        XCTAssertEqual(Set(names).count, names.count)
    }

    func testAtLeastFortyFiveEntries() {
        XCTAssertGreaterThanOrEqual(GreekCast().entries.count, 45)
        for name in ["theseus", "ariadne", "minos", "aegeus", "persephone", "demeter", "hades", "zeus", "arachne",
                     "athena", "hermes", "dionysus", "minotaur", "bull", "horse", "chariot", "owl", "spider", "dolphin",
                     "bird", "snake", "cerberus", "deer", "ship", "labyrinth", "loom", "tapestry", "tree", "olive",
                     "pomegranate-tree", "column", "temple", "throne", "gate", "rock", "mountain", "cave", "waves",
                     "wheat-field", "flowers", "reeds", "sun", "moon", "stars", "clouds"] + Role.allCases.map(\.rawValue) {
            XCTAssertNotNil(GreekCast().entry(name), name)
        }
    }

    func testDrawingIsSeeded() {
        var a = SeededRandom(seed: 11), b = SeededRandom(seed: 11)
        XCTAssertEqual(draw("olive", pose: nil, holds: nil, rng: &a), draw("olive", pose: nil, holds: nil, rng: &b))
    }

    func testCastForTheTwoVoiceStories() {
        XCTAssertEqual(GreekCast.role("philemon"), .elder)
        XCTAssertEqual(GreekCast.role("baucis"), .crone)
        XCTAssertEqual(GreekCast.role("echo"), .maiden)
        XCTAssertEqual(GreekCast.role("narcissus"), .youth)
        XCTAssertEqual(GreekCast.role("hera"), .queen)
        for name in ["hut", "pool", "table", "twin-trees", "narcissus-flower"] {
            XCTAssertEqual(GreekCast().entry(name)?.category, .setPiece, name)
        }
        XCTAssertEqual(GreekCast().entry("goose")?.category, .creature)
    }

    func testElderIsAnOldManWithAStaff() {
        var a = SeededRandom(seed: 3), b = SeededRandom(seed: 3)
        let elder = draw("elder", pose: "stand", holds: nil, rng: &a)!
        let youth = draw("youth", pose: "stand", holds: nil, rng: &b)!
        XCTAssertGreaterThan(elder.marks.count, youth.marks.count, "beard and staff")
        XCTAssertFalse(Role.elder.isWoman)
    }

    func testTwinTreesAreTwoTrunksWide() {
        var rng = SeededRandom(seed: 1)
        let twins = draw("twin-trees", pose: nil, holds: nil, rng: &rng)!.bounds!
        XCTAssertGreaterThan(twins.maxX - twins.minX, 60)
        XCTAssertGreaterThan(-twins.minY, 90, "as tall as a person")
    }

    func testCastForTheOrpheusStories() {
        XCTAssertEqual(GreekCast.role("orpheus"), .youth)
        XCTAssertEqual(GreekCast.role("eurydice"), .maiden)
        XCTAssertEqual(GreekCast.role("charon"), .elder)
        XCTAssertEqual(GreekCast.role("jason"), .hero)
    }

    func testCastForTheShortAndLongStories() {
        XCTAssertEqual(GreekCast.role("arion"), .youth)
        XCTAssertEqual(GreekCast.role("periander"), .king)
        XCTAssertEqual(GreekCast.role("aethra"), .queen)
        XCTAssertEqual(GreekCast.role("pittheus"), .elder)
        XCTAssertEqual(GreekCast.role("psyche"), .maiden)
        XCTAssertEqual(GreekCast.role("eros"), .eros)
        XCTAssertEqual(GreekCast.role("aphrodite"), .goddess)
        XCTAssertNotNil(Held(rawValue: "lyre"))
        XCTAssertNotNil(Held(rawValue: "lamp"))
        XCTAssertNotNil(Held(rawValue: "box"))
    }

    func testErosHasWingsBehindHim() {
        var a = SeededRandom(seed: 3), b = SeededRandom(seed: 3)
        let eros = draw("eros", pose: "stand", holds: nil, rng: &a)!.bounds!
        let youth = draw("youth", pose: "stand", holds: nil, rng: &b)!.bounds!
        XCTAssertLessThan(eros.minX, youth.minX - 12, "wings reach out behind the shoulders")
        XCTAssertFalse(Role.eros.isWoman)
    }
}
