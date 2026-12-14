import XCTest
import LoomKit
import Packs
@testable import Spindle

final class HomeModelTests: XCTestCase {
    func testCaptionRoundsToMinutes() {
        // The recordings run at about 180 words a minute: Theseus and the stone 3:12, Baucis 7:20, Psyche 14:06.
        XCTAssertEqual(HomeModel.caption(wordCount: 573), "three minutes")
        XCTAssertEqual(HomeModel.caption(wordCount: 1_300), "seven minutes")
        XCTAssertEqual(HomeModel.caption(wordCount: 2_572), "fourteen minutes")
        XCTAssertEqual(HomeModel.caption(wordCount: 60), "one minute")
        XCTAssertEqual(HomeModel.caption(wordCount: 0), "one minute")
        XCTAssertEqual(HomeModel.caption(wordCount: 4_000), "twenty-two minutes")
    }

    func testEntriesListEveryPacksStoriesThenLoom() throws {
        let packs = try Packs.all()
        let entries = HomeModel.entries(packs: packs)
        XCTAssertEqual(entries.map(\.id), packs.flatMap { pack in pack.stories().map { "\(pack.id)/\($0.id)" } } + ["loom"])
        XCTAssertEqual(entries.last?.caption, "Music, no story")
        XCTAssertEqual(entries.last?.title, "The endless loom")
        XCTAssertEqual(entries.last?.source, "")
        XCTAssertEqual(entries.last?.pack.id, packs.first?.id)
        XCTAssertEqual(entries.first?.storyID, packs.first?.stories().first?.id)
        for entry in entries.dropLast() {
            XCTAssertTrue(entry.caption.hasSuffix("minutes"), entry.caption)
            XCTAssertFalse(entry.title.isEmpty)
            XCTAssertFalse(entry.source.isEmpty)
            if case .endlessLoom = entry.kind { XCTFail("\(entry.id) should be a story") }
        }
        for entry in entries {
            XCTAssertEqual(entry.preview.cloth.endPick, 3 * Layout.hanging.picksPerScene)
            XCTAssertEqual(entry.preview.layout, .hanging)
            XCTAssertEqual(entry.preview.palette, entry.pack.style.palette)
            XCTAssertFalse(entry.preview.showsGrowingEdge)
        }
    }

    func testEntriesFromTwoPacksKeepBothStories() throws {
        let one = try pack("one", stories: ["a": script("First")]), two = try pack("two", palette: .odd, stories: ["a": script("Second")])
        let entries = HomeModel.entries(packs: [one, two])
        XCTAssertEqual(entries.map(\.id), ["one/a", "two/a", "loom"])
        XCTAssertEqual(entries.map(\.title), ["First", "Second", "The endless loom"])
        XCTAssertEqual(entries.map(\.pack.id), ["one", "two", "one"])
        XCTAssertEqual(entries[1].preview.palette, .odd)
    }

    func testPacksInRegistryOrderThenStoryOrder() throws {
        let one = try pack("one", stories: ["a": script("A", order: 2), "b": script("B", order: 1)]), two = try pack("two", stories: ["c": script("C")])
        XCTAssertEqual(HomeModel.entries(packs: [one, two]).map(\.id), ["one/b", "one/a", "two/c", "loom"])
    }

    func testBrokenStoryIsSkipped() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("Good"), "b": "no title here"])])
        XCTAssertEqual(entries.map(\.id), ["one/a", "loom"])
        XCTAssertFalse(HomeModel.storiesAreMissing(from: entries))
    }

    func testNoStoriesAtAllIsAFailure() throws {
        XCTAssertTrue(HomeModel.storiesAreMissing(from: []))
        XCTAssertTrue(HomeModel.storiesAreMissing(from: HomeModel.entries(packs: [try pack("one", stories: [:])])))
        XCTAssertEqual(HomeModel.entries(packs: []).count, 0)
    }

    func testSourceLine() throws {
        XCTAssertEqual(HomeModel.sourceLine(packName: "Greek myths", source: "After Ovid", packCount: 1), "After Ovid")
        XCTAssertEqual(HomeModel.sourceLine(packName: "Greek myths", source: "After Ovid", packCount: 2), "Greek myths · After Ovid")
        XCTAssertEqual(HomeModel.sourceLine(packName: "Greek myths", source: "", packCount: 2), "Greek myths")
        XCTAssertEqual(HomeModel.entries(packs: [try pack("one", stories: ["a": script("A")])]).map(\.source), ["After A", ""])
    }

    func testLoomUsesTheDefaultPack() throws {
        let one = try pack("one", stories: ["a": script("A")]), two = try pack("two", stories: ["b": script("B")])
        let loom = try XCTUnwrap(HomeModel.entries(packs: [one, two]).last)
        XCTAssertEqual(loom.id, HomeModel.loomID)
        XCTAssertEqual(loom.pack.id, "one")
    }

    // MARK: Carrying on with a saved cloth

    /// Cloths are kept under the story's own id, as they were before there were packs.
    func testACarriedOnClothFindsItsStory() throws {
        let entries = HomeModel.entries(packs: try Packs.all())
        XCTAssertEqual(HomeModel.entry(forStory: "theseus", styleID: "greek-black-figure", in: entries)?.id, "greek/theseus")
        XCTAssertEqual(HomeModel.entry(forStory: "orpheus", styleID: "greek-black-figure", in: entries)?.id, "greek/orpheus")
    }

    func testACarriedOnClothFindsTheStoryOfItsOwnPack() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("First")]), try pack("two", stories: ["a": script("Second")])])
        XCTAssertEqual(HomeModel.entry(forStory: "a", styleID: "two-cloth", in: entries)?.id, "two/a")
    }

    func testAClothWhoseStoryOrStyleIsGoneHasNothingToCarryOnWith() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("First")])])
        XCTAssertNil(HomeModel.entry(forStory: "gone", styleID: "one-cloth", in: entries))
        XCTAssertNil(HomeModel.entry(forStory: "a", styleID: "gone", in: entries))
        XCTAssertNil(HomeModel.entry(forStory: "loom", styleID: "one-cloth", in: entries))
    }

    func testAFailureToLoadIsSaidPlainly() {
        XCTAssertEqual(HomeModel.loadFailureMessage, "The stories could not be opened. Close Spindle and open it again.")
    }

    func testPreviewsAreDeterministic() throws {
        let packs = try Packs.all()
        XCTAssertEqual(HomeModel.entries(packs: packs).map(\.preview.cloth), HomeModel.entries(packs: packs).map(\.preview.cloth))
    }
}
