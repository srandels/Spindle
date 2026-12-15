import LoomKit
import XCTest
@testable import GreekPack

/// What changes from night to night on a Greek cloth, and what never does.
final class GreekNightTests: XCTestCase {
    func testBordersDifferBetweenNights() throws {
        let pack = try Greek.pack()
        let story = try pack.story(id: "arion")
        var seen = Set<String>()
        for seed in 1...24 as ClosedRange<UInt64> {
            var weaver = Weaver(seed: seed, pack: pack, layout: .hanging, story: story)
            while weaver.cloth.endPick < 170 { weaver.tick() }
            // The second register's border has no weaver's mark in it.
            seen.insert((152..<170).map { y in (0..<240).map { "\(weaver.cloth.color(pick: y, at: $0).rawValue)" }.joined() }.joined())
        }
        XCTAssertGreaterThan(seen.count, 15)
    }

    func testEveryoneInTheWorldCanBeMet() {
        let cast = GreekCast(), world = cast.surroundings
        let met = Set((world.guests + world.companions).map(\.actor.name) + world.vignettes.flatMap { $0.map(\.name) })
        for name in ["hare", "fox", "lion", "pegasus", "hippocamp", "sphinx", "shepherd", "fisher", "potter", "piper", "spinner", "child",
                     "olive-picker", "water-carrier", "krater", "fountain", "well", "vine", "oak", "palm", "bats", "asphodel"] {
            XCTAssertNotNil(cast.entry(name), name)
            XCTAssertTrue(met.contains(name), "\(name) is drawn and never comes")
        }
    }

    /// The owl is Athena's and the goose is Baucis's: no other comes by.
    func testNobodyTakesAnotherPart() throws {
        let pack = try Greek.pack()
        for (id, name) in [("arachne", "owl"), ("baucis", "goose")] {
            let story = try pack.story(id: id)
            for seed in 1...4 as ClosedRange<UInt64> {
                let weaver = Weaver.weave(story: story, seed: seed, pack: pack, layout: .hanging)
                for (told, woven) in zip(story.scenes, weaver.scenes) {
                    XCTAssertLessThanOrEqual(woven.regions.filter { $0.name == name }.count, told.actors.filter { $0.name == name }.count, "\(id), night \(seed)")
                }
            }
        }
    }
}
