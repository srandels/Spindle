import LoomKit
import XCTest
@testable import JapanesePack

/// The figures the second eight stories brought with them.
final class JapaneseCastTests: XCTestCase {
    private let cast = JapaneseCast()

    private func drawing(_ name: String, _ pose: String? = nil, holds: String? = nil) -> Drawing? {
        var rng = SeededRandom(seed: 5)
        if cast.isFigure(name) { return cast.drawFigure(name, pose: Pose.named(pose ?? "stand")!, holds: holds, rng: &rng) }
        return cast.drawThing(name, variant: pose, rng: &rng)
    }

    private static let people = ["kaguya", "emperor", "samurai", "fisherman", "old-fisherman", "sea-princess", "sea-king", "kintaro",
                                 "mother", "daughter", "little-girl", "villager", "neighbour", "sparrow-lady", "hunter", "fisher"]

    func testThePeopleOfTheNewStories() {
        var seen: [Drawing] = []
        for name in Self.people {
            XCTAssertTrue(cast.isFigure(name), name)
            guard let d = drawing(name) else { XCTFail("\(name) is not drawn"); continue }
            XCTAssertFalse(seen.contains(d), "\(name) looks like someone else")
            seen.append(d)
        }
    }

    func testWhatTheyHold() {
        for held in ["axe", "bow", "bowl", "box", "branch", "hoe", "hook", "jewel", "letter", "mallet", "mirror", "rod"] {
            XCTAssertTrue(cast.heldNames.contains(held), held)
            XCTAssertNotEqual(drawing("hunter", holds: held), drawing("hunter"), held)
        }
    }

    func testTheCreaturesAndTheirPoses() {
        let poses: [String: [String]] = [
            "white-dog": ["sit", "stride", "stand"], "bear": ["stand", "sit", "ridden"], "hare": [], "deer": [], "sparrow": [],
            "swallow": [], "turtle": ["stand", "ridden"], "jellyfish": ["walk", "ridden", "soft"], "octopus": [], "bream": [],
            "wani": ["swim", "ridden"], "fishes": [],
        ]
        for (name, list) in poses {
            XCTAssertEqual(cast.entry(name)?.category, .creature, name)
            XCTAssertEqual(cast.entry(name)?.poses, list, name)
            let each = (list.isEmpty ? [nil] : list.map(Optional.some)).compactMap { drawing(name, $0) }
            XCTAssertEqual(each.count, max(list.count, 1), name)
        }
        XCTAssertNotEqual(drawing("white-dog", "sit"), drawing("dog", "sit"), "Shiro has no spots")
    }

    func testThePlacesAndThings() {
        for name in ["bamboo-grove", "shining-bamboo", "tiny-girl", "hall", "screen", "fire", "ship", "fishing-boat", "basket-boat",
                     "sea-palace", "coral", "well-tree", "smoke-box", "mirror-stand", "gold", "mortar", "small-box", "big-box",
                     "inn", "maple", "cherry-tree", "fallen-pine", "smoking-mountain"] {
            XCTAssertEqual(cast.entry(name)?.category, .setPiece, name)
            XCTAssertNotNil(drawing(name), name)
        }
        XCTAssertLessThan(drawing("moon-carriage")?.bounds?.maxY ?? 0, -15, "it never touches the ground")
        XCTAssertEqual(cast.entry("seabed")?.category, .ground)
        XCTAssertEqual(cast.entry("snowfield")?.category, .ground)
        XCTAssertNotEqual(drawing("cherry-tree", "bare"), drawing("cherry-tree", "bloom"))
        XCTAssertNotEqual(drawing("big-box", "shut"), drawing("big-box", "open"))
    }

    /// Whoever rides, rides on something: no stool is drawn under them.
    func testRidersSitOnWhatTheyRide() {
        var a = SeededRandom(seed: 5), b = SeededRandom(seed: 5)
        let sit = Pose.named("sit")!
        XCTAssertNotEqual(Person.draw(.fisherman, pose: sit, holds: nil, rng: &a),
                          Person.draw(.fisherman, pose: sit, holds: nil, stool: false, rng: &b))
    }

    /// Water stands underfoot where there is water, and nowhere else.
    func testWaterOnlyWhereThereIsWater() {
        let wet = Irezumi().wet
        for name in ["ship", "fishing-boat", "basket-boat", "sea-palace", "seabed", "coral", "wani"] { XCTAssertTrue(wet.contains(name), name) }
        for name in wet { XCTAssertNotNil(cast.entry(name), name) }
        for name in ["hall", "screen", "bamboo-grove", "snowfield", "maple", "turtle", "jellyfish"] { XCTAssertFalse(wet.contains(name), name) }
    }

    /// One season to a story: nothing that belongs to another stands in it.
    func testNothingIsOutOfSeason() throws {
        let only: [String: Season] = ["cherry-tree": .blossom, "maple": .maple, "snowfield": .snow]
        let pack = try Japanese.pack()
        for story in pack.stories() {
            let season = try XCTUnwrap(Irezumi.storySeasons[story.id], "\(story.id) has no season")
            for (i, scene) in story.scenes.enumerated() {
                for actor in scene.actors {
                    if let belongs = only[actor.name] { XCTAssertEqual(belongs, season, "\(story.id), scene \(i + 1): \(actor.name)") }
                }
            }
        }
    }
}
