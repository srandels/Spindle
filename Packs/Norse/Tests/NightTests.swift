import LoomKit
import XCTest
@testable import NorsePack

/// What a night may change, and what it never may.
final class NightTests: XCTestCase {
    private let cast = NorseCast()

    /// Someone standing on a panel 104 threads high and more, feet on the last row.
    private func portrait(_ name: String, _ night: Night, pose: String = "stand") throws -> Panel {
        var rng = SeededRandom(seed: 5), panel = Panel(width: 160, height: 140, fill: .clay)
        let drawing = try XCTUnwrap(cast.drawFigure(name, pose: XCTUnwrap(Pose.named(pose)), holds: nil, look: night.look(for: name), rng: &rng), name)
        panel.draw(drawing.transformed(scale: 1, mirrored: false, dx: 80, dy: 139))
        return panel
    }

    private func count(_ p: Panel, _ c: ThreadColor, rows: Range<Int>) -> Int {
        rows.reduce(0) { n, y in n + (0..<p.width).filter { p[$0, y] == c }.count }
    }

    /// Thor has his red beard and blue tunic every night, Sif her gold hair,
    /// and Odin the same broad hat.
    func testWhoTheyAreNeverChanges() throws {
        for seed in 0..<24 as Range<UInt64> {
            let night = Night(seed: seed)
            let thor = try portrait("thor", night), sif = try portrait("sif", night), shorn = try portrait("sif-shorn", night)
            XCTAssertGreaterThan(count(thor, .red, rows: 30..<70), 60, "night \(seed)")
            XCTAssertGreaterThan(count(thor, .glaze, rows: 60..<100), 250, "night \(seed)")
            XCTAssertGreaterThan(count(sif, .slip, rows: 30..<110), count(shorn, .slip, rows: 30..<110) + 200, "night \(seed)")
            XCTAssertEqual(Attire(.odin, night.look(for: "odin")).hair, 0)
            XCTAssertEqual(Attire(.loki, night.look(for: "loki")).beard, 0)
        }
    }

    /// Some people are in the cast twice, under two names, and the two have
    /// looks of their own. Neither may change its clothes.
    func testOnePersonUnderTwoNamesKeepsTheirClothes() {
        for who in Attire.twice {
            for seed in 0..<30 as Range<UInt64> {
                let attire = Attire(who, Night(seed: seed).look(for: who.rawValue))
                XCTAssertEqual(attire.dye, 0, who.rawValue)
                XCTAssertEqual(attire.cape, 0, who.rawValue)
            }
        }
    }

    /// Everyone else's clothes do change, and are the same all night.
    func testClothesDifferFromNightToNight() throws {
        for name in ["odin", "thor", "loki", "freyja", "idun", "frey", "farmer", "farmwife", "spinner", "harper", "child"] {
            var different: [Panel] = []
            for seed in 0..<12 as Range<UInt64> {
                let panel = try portrait(name, Night(seed: seed))
                XCTAssertEqual(panel, try portrait(name, Night(seed: seed)), name)
                if !different.contains(panel) { different.append(panel) }
            }
            XCTAssertGreaterThanOrEqual(different.count, 9, name)
        }
    }

    /// Ships, halls and beasts have more than one shape to them.
    func testThingsDifferFromNightToNight() throws {
        for name in ["longship", "hall", "horse", "mountain", "curtain", "sea", "sun", "stars", "goat", "rock", "fire", "loom", "sheep", "cow", "birch"] {
            var different: [Drawing] = []
            for seed in 0..<24 as Range<UInt64> {
                var rng = SeededRandom(seed: 5)
                let drawing = try XCTUnwrap(cast.drawThing(name, variant: nil, look: Night(seed: seed).look(for: name), rng: &rng), name)
                if !different.contains(drawing) { different.append(drawing) }
            }
            XCTAssertGreaterThanOrEqual(different.count, 2, name)
        }
    }

    /// However a smith builds, he has fire, bellows and an anvil, and stands
    /// no wider than the first forge.
    func testEverySmithyHasRoomForItsSmith() throws {
        let first = try XCTUnwrap(Things.forge().bounds)
        var different: [Drawing] = []
        for seed in 0..<40 as Range<UInt64> {
            let forge = Things.forge(Night(seed: seed).look(for: "forge")), b = try XCTUnwrap(forge.bounds)
            XCTAssertLessThanOrEqual(b.maxX - b.minX, first.maxX - first.minX)
            if !different.contains(forge) { different.append(forge) }
        }
        XCTAssertGreaterThanOrEqual(different.count, 8)
    }

    /// Those no story names are in no story, so they can be anyone.
    func testNeighboursAreInNoStory() throws {
        let strangers = Set(Who.neighbours.map(\.rawValue) + NorseCast.neighbours + NorseCast.yard)
        for story in try Norse.pack().stories() {
            for scene in story.scenes { XCTAssertTrue(strangers.isDisjoint(with: scene.actors.map(\.name)), story.id) }
        }
    }

    /// Creatures that would say something the story does not mean.
    func testWhatWouldMeanSomethingStaysAway() throws {
        let out = Dictionary(uniqueKeysWithValues: try Norse.pack().stories().map { ($0.id, Set($0.without)) })
        XCTAssertTrue(out["fenrir"]!.isSuperset(of: ["fox", "dog"]), "the wolf's kin")
        XCTAssertTrue(out["fishing"]!.contains("whale"), "only the Serpent is in that sea")
        XCTAssertTrue(out["idun"]!.isSuperset(of: ["geese", "gull", "squirrel", "rowan"]), "birds, nuts and red fruit are the story")
        XCTAssertTrue(out["hammer"]!.isSuperset(of: ["geese", "gull", "owl"]), "the bird is Loki")
        XCTAssertTrue(out["mead"]!.isSuperset(of: ["barrels", "cauldron"]), "there are three vessels")
        XCTAssertTrue(out["mimir"]!.isSuperset(of: ["squirrel", "elk", "owl"]), "the Ash has its own")
        XCTAssertTrue(out["wall"]!.isSuperset(of: ["elk", "cow", "reindeer"]), "a strange beast with hooves would be Loki")
        for guest in cast.surroundings.guests + cast.surroundings.companions {
            XCTAssertFalse(["wolf", "raven", "eagle", "falcon", "snake", "mare", "goat"].contains(guest.actor.name), "\(guest.actor.name) is always someone's")
        }
    }

    /// The loom sets these charts into any story's open ground, where nothing
    /// can be kept out, so they are patterns and never pictures of a thing.
    func testOrnamentsAreOnlyPatterns() throws {
        XCTAssertEqual(Set(try Norse.pack().style.ornaments.names), ["lozenge", "lozenges", "lozenge-field", "lozenge-row", "chevrons", "twig", "teeth"])
    }

    /// Nobody walks into a scene but at a feast.
    func testPeopleComeOnlyToAFeast() {
        for guest in cast.surroundings.guests where cast.isFigure(guest.actor.name) { XCTAssertEqual(guest.places, [.town]) }
    }
}
