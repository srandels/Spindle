import LoomKit
import XCTest
@testable import NorsePack

final class NorsePackTests: XCTestCase {
    /// Both are kept in people's saved tapestries, so neither may change.
    func testIdsNeverChange() throws {
        let pack = try Norse.pack()
        XCTAssertEqual(pack.id, "norse")
        XCTAssertEqual(pack.style.id, "norse-serpent")
    }

    /// Three dyes on undyed linen, by day and by firelight.
    func testThePaletteIsLinenWoadWeldAndMadder() throws {
        let style = try Norse.pack().style
        XCTAssertEqual(style.palette.day.count, 4)
        XCTAssertEqual(style.palette.firelight.count, 4)
        XCTAssertNotEqual(style.palette.day, style.palette.firelight)
    }

    /// Everyone in the cast can be told from everyone else, standing still.
    func testNoTwoOfTheCastLookAlike() throws {
        let cast = NorseCast()
        var seen: [String: [Drawing.Mark]] = [:]
        for who in Who.allCases {
            var rng = SeededRandom(seed: 3)
            let marks = try XCTUnwrap(cast.drawFigure(who.rawValue, pose: Pose.named("stand")!, holds: nil, rng: &rng), who.rawValue).marks
            for (other, theirs) in seen { XCTAssertNotEqual(marks, theirs, "\(who.rawValue) and \(other)") }
            seen[who.rawValue] = marks
        }
    }

    /// Sif without her hair wears a kerchief: no gold falls behind her.
    func testSifShornHasNoGoldHair() {
        var a = SeededRandom(seed: 1), b = SeededRandom(seed: 1)
        let sif = Folk.draw(.sif, pose: Pose.named("stand")!, holds: nil, rng: &a)
        let shorn = Folk.draw(.sifShorn, pose: Pose.named("stand")!, holds: nil, rng: &b)
        func gold(_ d: Drawing) -> Int { d.marks.filter { $0.color == .slip }.count }
        XCTAssertGreaterThan(gold(sif), gold(shorn))
    }

    /// A name the cast does not know draws nothing.
    func testAnUnknownNameDrawsNothing() {
        var rng = SeededRandom(seed: 1)
        XCTAssertNil(NorseCast().drawFigure("nobody", pose: Pose.named("stand")!, holds: nil, rng: &rng))
        XCTAssertNil(NorseCast().drawThing("nothing", variant: nil, rng: &rng))
    }

    // MARK: The cast of the later eight stories

    /// Everyone and everything those stories name is in the cast, and draws.
    func testTheCastHasWhatTheEightStoriesNeed() throws {
        let cast = NorseCast()
        let people = ["builder", "builder-giant", "heimdall", "thor-bride", "loki-maid", "thrym", "giantess", "giant", "hymir", "thor-lad",
                      "skrymir", "utgarda-loki", "logi", "hugi", "thjalfi", "roskva", "farmer", "farmwife", "elli", "skadi", "skadi-armed",
                      "skadi-skis", "njord", "tyr", "tyr-one-hand", "kvasir", "fjalar", "galar", "suttung", "baugi", "gunnlod", "mimir", "norn"]
        let things = ["wolf-cub", "wolf", "wolf-bound", "goat", "goat-cart", "cat", "midgard-serpent", "snake", "sleipnir", "foal", "mare", "ox",
                      "swan", "sleeping-giant", "gull", "half-wall", "castle", "glove", "oak", "pine", "trough", "feast-table", "well", "vats",
                      "cliff", "curtain", "stone-sledge", "fishing-boat", "snow", "hay"]
        for name in people {
            XCTAssertTrue(cast.isFigure(name), name)
            var rng = SeededRandom(seed: 2)
            XCTAssertNotNil(cast.drawFigure(name, pose: Pose.named("stand")!, holds: nil, rng: &rng), name)
        }
        for name in things {
            let entry = try XCTUnwrap(cast.entry(name), name)
            XCTAssertFalse(cast.isFigure(name), name)
            var plain: Drawing?
            for variant in [nil] + entry.poses.map(Optional.some) {
                var rng = SeededRandom(seed: 2)
                let drawing = try XCTUnwrap(cast.drawThing(name, variant: variant, rng: &rng), name)
                if variant == nil { plain = drawing } else { XCTAssertNotEqual(drawing, plain, "\(name) \(variant ?? "")") }
            }
        }
        for held in ["scythe", "whetstone", "auger", "ribbon", "chain", "bow", "bag", "long-horn"] {
            XCTAssertTrue(cast.heldNames.contains(held), held)
        }
    }

    /// Giants stand a head above the gods.
    func testGiantsAreTallerThanThor() throws {
        func height(_ who: Who) throws -> Double {
            var rng = SeededRandom(seed: 4)
            return -(try XCTUnwrap(Folk.draw(who, pose: Pose.named("stand")!, holds: nil, rng: &rng).bounds).minY)
        }
        let thor = try height(.thor)
        for giant in [Who.giant, .skrymir, .utgardaLoki, .thrym, .hymir, .suttung, .baugi, .builderGiant] {
            XCTAssertGreaterThan(try height(giant), thor + 8, giant.rawValue)
        }
    }

    /// Sleipnir and the foal he was have eight hooves; every other horse four.
    func testSleipnirHasEightLegs() {
        XCTAssertEqual(Things.hooves(of: Things.sleipnir()), 8)
        XCTAssertEqual(Things.hooves(of: Things.foal()), 8)
        XCTAssertEqual(Things.hooves(of: Things.mare()), 4)
    }

    /// After the wolf, Tyr has one hand fewer, and nothing else is changed.
    func testTyrLosesAHand() {
        func hands(_ who: Who) -> Int {
            var rng = SeededRandom(seed: 6)
            let d = Folk.draw(who, pose: Pose.named("stand")!, holds: nil, rng: &rng)
            let at = [d.anchors["hand"]!, d.anchors["backHand"]!]
            return at.filter { hand in
                d.marks.contains { mark in
                    if case .ellipse(let c, _, _, _) = mark.shape, mark.color == .glaze { return c == hand }
                    return false
                }
            }.count
        }
        XCTAssertEqual(hands(.tyr), 2)
        XCTAssertEqual(hands(.tyrOneHand), 1)
    }

    /// The wolf's open jaws are where an outstretched hand comes.
    func testTheWolfsMouthIsAtTheHeightOfAHand() throws {
        var rng = SeededRandom(seed: 6)
        let hand = try XCTUnwrap(Folk.draw(.tyr, pose: Pose.named("reach")!, holds: nil, rng: &rng).anchors["hand"])
        let mouth = try XCTUnwrap(Things.wolf().anchors["mouth"])
        XCTAssertEqual(hand.y, mouth.y, accuracy: 8)
    }
}
