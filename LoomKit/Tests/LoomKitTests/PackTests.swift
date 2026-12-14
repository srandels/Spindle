import XCTest
@testable import LoomKit

final class PackTests: XCTestCase {
    /// A pack over a folder of its own holding these files, by path: "Stories/a.story".
    private func pack(_ files: [String: String]) throws -> Pack {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("pack-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        for (path, text) in files {
            let file = folder.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(text.utf8).write(to: file)
        }
        return Pack(id: "meadow", name: "Meadow tales", summary: "For tests.", style: .test,
                    cast: TestCast(), calmCast: TestCast.calm, resources: folder)
    }

    private func script(_ title: String, _ header: String = "") -> String {
        "title: \(title)\n\(header)\n[[scene: walker stand stick | hare]] One two three. [[scene: hill]] Four five."
    }

    func testStoriesAreFoundByFolderAndOrdered() throws {
        let pack = try pack(["Stories/b.story": script("Zeta", "order: 2\n"), "Stories/a.story": script("Beta", "order: 9\n"),
                             "Stories/c.story": script("Alpha")])
        XCTAssertEqual(pack.storyIDs(), ["a", "b", "c"])
        XCTAssertEqual(pack.stories().map(\.id), ["b", "a", "c"])
    }

    func testStoriesWithoutAnOrderGoByTitleAndThenByID() throws {
        let pack = try pack(["Stories/a.story": script("Same"), "Stories/b.story": script("Early"), "Stories/c.story": script("Same"),
                             "Stories/d.story": script("Two", "order: 4\n"), "Stories/e.story": script("One", "order: 4\n")])
        XCTAssertEqual(pack.stories().map(\.id), ["e", "d", "b", "a", "c"])
    }

    func testIgnoresFilesThatAreNotStories() throws {
        let pack = try pack(["Stories/a.story": script("A"), "Stories/.DS_Store": "x", "Stories/README.md": "x", "Stories/notes.txt": "x",
                             "Stories/._a.story": "x", "Stories/.story": "x"])
        XCTAssertEqual(pack.storyIDs(), ["a"])
    }

    func testBrokenStoryIsLeftOutOfStories() throws {
        let pack = try pack(["Stories/a.story": script("A"), "Stories/bad.story": "source: Nobody\n\nWords."])
        XCTAssertEqual(pack.storyIDs(), ["a", "bad"])
        XCTAssertEqual(pack.stories().map(\.id), ["a"])
        XCTAssertThrowsError(try pack.story(id: "bad")) { XCTAssertEqual($0 as? StoryError, .missingTitle) }
    }

    func testAStoryThatIsNotThereThrows() throws {
        let pack = try pack(["Stories/a.story": script("A"), "secret.story": script("Outside")])
        for id in ["nonesuch", "", "../secret", "A"] {
            XCTAssertThrowsError(try pack.story(id: id), id) { XCTAssertEqual($0 as? StoryError, .missingResources) }
        }
    }

    func testAStoryIsReadWithThePacksCast() throws {
        let story = try pack(["Stories/a.story": script("A")]).story(id: "a")
        XCTAssertEqual(story.id, "a")
        XCTAssertEqual(story.warnings, [])
        XCTAssertEqual(story.scenes[0].actors.map(\.name), ["walker", "hare"])
    }

    func testSameStoryIDInTwoPacks() throws {
        let one = try pack(["Stories/a.story": script("From one")]), two = try pack(["Stories/a.story": script("From two")])
        XCTAssertEqual(try one.story(id: "a").title, "From one")
        XCTAssertEqual(try two.story(id: "a").title, "From two")
        XCTAssertEqual(one.stories().map(\.title) + two.stories().map(\.title), ["From one", "From two"])
    }

    func testStoriesAreFoundByToneAndByCharacter() throws {
        let pack = try pack(["Stories/a.story": script("A", "order: 2\ntones: calm, fun\ncharacters: Wren, the Shepherd\n"),
                             "Stories/b.story": script("B", "order: 1\ntones: calm\ncharacters: The shepherd, Hare\n")])
        XCTAssertEqual(pack.stories(tone: .calm).map(\.id), ["b", "a"])
        XCTAssertEqual(pack.stories(tone: .fun).map(\.id), ["a"])
        XCTAssertEqual(pack.stories(tone: .dramatic), [])
        XCTAssertEqual(pack.stories(featuring: "the shepherd").map(\.id), ["b", "a"])
        XCTAssertEqual(pack.stories(featuring: "nobody"), [])
        XCTAssertEqual(pack.characters(), ["The shepherd", "Hare", "Wren"], "once each, as first written")
    }

    func testRecordingNeedsAudioAndTimings() throws {
        XCTAssertNil(try pack(["Stories/a.story": script("A")]).recording(for: "a"))
        XCTAssertNil(try pack(["Narration/a.m4a": "x"]).recording(for: "a"))
        XCTAssertNil(try pack(["Narration/a.timings.json": "x", "Narration/a.credits.json": "x"]).recording(for: "a"))

        let plain = try pack(["Narration/a.m4a": "x", "Narration/a.timings.json": "x"])
        let recording = try XCTUnwrap(plain.recording(for: "a"))
        XCTAssertEqual(recording.audio.lastPathComponent, "a.m4a")
        XCTAssertEqual(recording.timings.lastPathComponent, "a.timings.json")
        XCTAssertNil(recording.credits)
        XCTAssertNil(plain.recording(for: "b"))

        let credited = try pack(["Narration/a.m4a": "x", "Narration/a.timings.json": "x", "Narration/a.credits.json": "x"])
        XCTAssertEqual(credited.recording(for: "a")?.credits?.lastPathComponent, "a.credits.json")
    }

    func testWellFormedIDs() {
        for good in ["theseus-stone", "a", "7-sages"] { XCTAssertTrue(Pack.isWellFormedID(good), good) }
        for bad in ["", "Theseus", "a b", "a_b", "é", "a.b", "a/b", "٣"] { XCTAssertFalse(Pack.isWellFormedID(bad), bad) }
    }

    func testMissingStoriesFolderGivesNoStories() throws {
        let pack = try pack([:])
        XCTAssertEqual(pack.storyIDs(), [])
        XCTAssertEqual(pack.stories(), [])
    }

    func testAPackIsWovenInItsOwnStyleAndCast() throws {
        let pack = try pack(["Stories/a.story": script("A")])
        let story = try pack.story(id: "a")
        for layout in [Layout.hanging, .frieze] {
            let woven = Weaver.weave(story: story, seed: 9, pack: pack, layout: layout)
            let plain = Weaver.weave(story: story, seed: 9, style: pack.style, cast: pack.cast, calmCast: pack.calmCast, layout: layout)
            XCTAssertEqual(woven.cloth, plain.cloth)
            XCTAssertEqual(woven.scenes, plain.scenes)

            var loom = Weaver(seed: 9, pack: pack, layout: layout, story: nil)
            for _ in 0..<(12 * layout.picksPerScene) { loom.tick() }
            XCTAssertEqual(loom.scenes.reduce(into: Set<String>()) { $0.formUnion($1.regions.map(\.name)) }, ["hare", "lark"])
        }
    }
}
