import LoomKit
import XCTest
@testable import JapanesePack

/// What may turn up round the stories, and what may not.
final class JapaneseWorldTests: XCTestCase {
    private let world = JapaneseCast().surroundings
    private let cast = JapaneseCast()
    private var callers: [Guest] { world.guests + world.companions }

    func testThereIsAWorld() {
        XCTAssertGreaterThanOrEqual(Set(world.guests.map(\.actor.name)).count, 20)
        XCTAssertTrue((6...8).contains(world.companions.count))
        XCTAssertTrue((2...3).contains(world.companions.filter { $0.weight == 1 }.count), "a few are rare")
        XCTAssertGreaterThanOrEqual(world.vignettes.count, 18)
        XCTAssertEqual(Set(world.vignettes.map { $0.map(\.name) }).count, world.vignettes.count, "no small scene twice")
        for scene in world.vignettes { XCTAssertTrue((1...3).contains(scene.count)) }
    }

    /// A stranger in a scene reads as somebody the story is about.
    func testNobodyWalksIn() {
        for guest in callers { XCTAssertFalse(cast.isFigure(guest.actor.name) || guest.actor.name == "net-mender", guest.actor.name) }
    }

    func testNothingComesOutOfSeason() throws {
        for (id, season) in Irezumi.storySeasons {
            let out = try XCTUnwrap(world.keptOut[id], id)
            for guest in callers {
                if let seasons = JapaneseCast.seasonal[guest.actor.name], !seasons.contains(season) {
                    XCTAssertTrue(out.contains(guest.actor.name), "\(guest.actor.name) in \(id)")
                }
            }
        }
    }

    /// The endless loom is always spring, and no list keeps anything out of
    /// it: so whatever comes to its places must belong to spring.
    func testTheLoomStaysInSpring() {
        let scenes = world.vignettes + JapaneseCast.calm.map { [ActorSpec(name: $0)] }
        for scene in scenes {
            for actor in scene { if let seasons = JapaneseCast.seasonal[actor.name] { XCTAssertTrue(seasons.contains(.blossom), actor.name) } }
            let place = world.place(of: SceneSpec(actors: scene, firstWord: 0, wordCount: 1))
            for guest in callers where guest.places.isEmpty || place.map(guest.places.contains) ?? false {
                if let seasons = JapaneseCast.seasonal[guest.actor.name] {
                    XCTAssertTrue(seasons.contains(.blossom), "\(guest.actor.name) could come to \(scene.map(\.name))")
                }
            }
        }
    }

    /// What would say something in a tale that nobody meant.
    func testWhatEachTaleKeepsOut() {
        let never: [String: [String]] = [
            "momotaro": ["tanuki", "fox", "cat", "far-sails"], "tanabata": ["cranes", "heron", "koto"],
            "kaguya": ["moon", "moon-hare", "fireflies", "swallow", "crane"], "jellyfish": ["crab", "octopus"],
            "urashima": ["far-sails", "cherry-tree"], "sparrow": ["cat", "fox", "crow", "umbrella-drying"],
            "withered-trees": ["cherry-tree", "plum", "white-fox", "shrine"], "mirror": ["well", "koi-pond", "water-jar"],
            "kintaro": ["hare", "tanuki", "stepping-stones"], "fish-hook": ["fish-rack", "bream"],
        ]
        XCTAssertEqual(Set(never.keys), Set(world.keptOut.keys))
        for (id, names) in never { for name in names { XCTAssertTrue(world.keptOut[id]?.contains(name) ?? false, "\(name) in \(id)") } }
    }

    /// Wherever the stories go, someone or something may come by.
    func testMostScenesAreSomewhere() throws {
        for story in try Japanese.pack().stories() {
            let known = story.scenes.filter { world.place(of: $0) != nil }.count
            XCTAssertGreaterThanOrEqual(Double(known), Double(story.scenes.count) * 0.7, story.id)
        }
    }
}
