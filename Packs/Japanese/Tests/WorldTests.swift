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

    /// Whether something by this name could turn up in the story: it belongs
    /// in a place the story goes to, and the story does not keep it out.
    private func couldCome(_ name: String, to story: Story) -> Bool {
        guard !story.without.contains(name) else { return false }
        let places = Set(story.scenes.map { world.place(of: $0) })
        return callers.contains { $0.actor.name == name && ($0.places.isEmpty || !$0.places.isDisjoint(with: places)) }
    }

    func testNothingComesOutOfSeason() throws {
        for story in try Japanese.pack().stories() {
            let season = try XCTUnwrap(Irezumi.storySeasons[story.id], story.id)
            for (name, seasons) in JapaneseCast.seasonal where !seasons.contains(season) {
                XCTAssertFalse(couldCome(name, to: story), "\(story.id).story is told in another season: add \(name) to its `without:`")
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
            for guest in callers where guest.places.isEmpty || guest.places.contains(place) {
                if let seasons = JapaneseCast.seasonal[guest.actor.name] {
                    XCTAssertTrue(seasons.contains(.blossom), "\(guest.actor.name) could come to \(scene.map(\.name))")
                }
            }
        }
    }

    /// What would say something in a tale that nobody meant.
    func testWhatEachTaleKeepsOut() throws {
        let never: [String: [String]] = [
            "momotaro": ["tanuki", "fox", "cat", "far-sails"], "tanabata": ["cranes", "heron", "koto", "irises", "lotus", "spinning-wheel"],
            "kaguya": ["moon", "moon-hare", "fireflies", "swallow", "crane"], "jellyfish": ["crab", "octopus"],
            "urashima": ["far-sails", "cherry-tree"], "sparrow": ["cat", "fox", "crow", "umbrella-drying"],
            "withered-trees": ["cherry-tree", "plum", "white-fox", "shrine"], "mirror": ["well", "koi-pond", "water-jar"],
            "kintaro": ["hare", "tanuki", "stepping-stones"], "fish-hook": ["fish-rack", "bream"],
        ]
        let stories = try Japanese.pack().stories()
        XCTAssertEqual(Set(never.keys), Set(stories.map(\.id)))
        for story in stories { for name in never[story.id] ?? [] { XCTAssertFalse(couldCome(name, to: story), "\(name) in \(story.id)") } }
    }

    /// Wherever the stories go, someone or something may come by.
    func testMostScenesAreSomewhere() throws {
        for story in try Japanese.pack().stories() {
            let known = story.scenes.filter { world.place(of: $0) != .open }.count
            XCTAssertGreaterThanOrEqual(Double(known), Double(story.scenes.count) * 0.7, story.id)
        }
    }

    /// A hidden detail that winks at a tale is only a wink in another one.
    func testWinksStayOutOfTheirOwnTale() throws {
        let pack = try Japanese.pack()
        for (id, story) in [("drifting-peach", "momotaro"), ("shining-stalk", "kaguya"), ("hare-in-the-moon", "kaguya"), ("puffed-sparrows", "sparrow")] {
            XCTAssertTrue(try pack.detail(id: id).keptOutOf.contains(story), id)
        }
    }
}
