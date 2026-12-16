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

    /// A word or two on what kind of story it is, and no more.
    func testCaptionSaysTheMood() {
        XCTAssertEqual(HomeModel.caption(wordCount: 1_300, tones: [.fun]), "seven minutes, fun")
        XCTAssertEqual(HomeModel.caption(wordCount: 1_300, tones: [.fun, .tender]), "seven minutes, fun and tender")
        XCTAssertEqual(HomeModel.caption(wordCount: 1_300, tones: [.wondrous, .tender, .dramatic]), "seven minutes, wondrous and tender")
        XCTAssertEqual(HomeModel.caption(wordCount: 1_300, tones: []), "seven minutes")
    }

    /// An iPad has room for two columns and pictures worth looking at, held
    /// either way; a phone stays as it was, and so does an app sharing the screen.
    func testPagesWithRoomHaveLargerPicturesInTwoColumns() {
        func page(_ w: CGFloat, _ h: CGFloat, large: Bool = false) -> HomePage { HomePage(size: CGSize(width: w, height: h), largestLetters: large) }
        XCTAssertEqual(page(393, 800), HomePage(columns: 1, picture: 78, tonight: 140))
        XCTAssertEqual(page(800, 393), HomePage(columns: 2, picture: 78, tonight: 100))
        for upright in [page(820, 1140), page(744, 1090)] { XCTAssertEqual(upright, HomePage(columns: 2, picture: 150, tonight: 200)) }
        for onItsSide in [page(1180, 780), page(1133, 700)] { XCTAssertEqual(onItsSide, HomePage(columns: 2, picture: 150, tonight: 150)) }
        XCTAssertEqual(page(400, 1140).columns, 1)
        XCTAssertEqual(page(400, 1140).picture, 78)
        XCTAssertEqual(page(820, 1140, large: true), HomePage(columns: 1, picture: 150, tonight: 200), "the largest letters need the whole width")
    }

    func testEachPackListsItsStoriesThenItsLoom() throws {
        let packs = try Packs.all()
        let entries = HomeModel.entries(packs: packs)
        XCTAssertEqual(entries.filter { $0.storyID != nil }.map(\.id), packs.flatMap { pack in pack.stories().map { "\(pack.id)/\($0.id)" } })
        XCTAssertEqual(entries.first?.storyID, packs.first?.stories().first?.id)
        for entry in entries {
            XCTAssertFalse(entry.title.isEmpty)
            if case .endlessLoom = entry.kind {
                XCTAssertEqual(entry.title, "The endless loom")
                XCTAssertEqual(entry.caption, "Music, no story")
                XCTAssertEqual(entry.source, "")
                XCTAssertNil(entry.storyID)
            } else {
                XCTAssertTrue(entry.caption.contains(" minutes, "), entry.caption)
                XCTAssertFalse(entry.source.isEmpty)
            }
        }
    }

    func testEveryPackHasItsOwnLoomWithADistinctID() throws {
        let packs = try Packs.all()
        let entries = HomeModel.entries(packs: packs)
        let looms = entries.filter { $0.storyID == nil }
        XCTAssertEqual(looms.map(\.pack.id), packs.map(\.id))
        XCTAssertEqual(looms.map(\.id), ["loom"] + packs.dropFirst().map { "\($0.id)/loom" })
        XCTAssertEqual(Set(entries.map(\.id)).count, entries.count)
    }

    /// Home opens at once however many stories there are: nothing is drawn until a row is seen.
    func testEntriesWeaveNothing() throws {
        let drawn = Tally()
        let packs = try Packs.all().map { pack in
            Pack(id: pack.id, name: pack.name, summary: pack.summary, style: pack.style, cast: TallyingCast(cast: pack.cast, drawn: drawn),
                 calmCast: pack.calmCast, resources: pack.resources)
        }
        let entries = HomeModel.entries(packs: packs)
        XCTAssertGreaterThan(entries.count, packs.count)
        XCTAssertEqual(drawn.count, 0)
        _ = HomePreviews.weave(try XCTUnwrap(entries.first))
        XCTAssertGreaterThan(drawn.count, 0, "weaving does draw, so the count above means something")
    }

    func testEntriesFromTwoPacksKeepBothStories() throws {
        let one = try pack("one", stories: ["a": script("First")]), two = try pack("two", palette: .odd, stories: ["a": script("Second")])
        let entries = HomeModel.entries(packs: [one, two])
        XCTAssertEqual(entries.map(\.id), ["one/a", "loom", "two/a", "two/loom"])
        XCTAssertEqual(entries.map(\.title), ["First", "The endless loom", "Second", "The endless loom"])
        XCTAssertEqual(entries.map(\.pack.id), ["one", "one", "two", "two"])
    }

    func testPacksInRegistryOrderThenStoryOrder() throws {
        let one = try pack("one", stories: ["a": script("A", order: 2), "b": script("B", order: 1)]), two = try pack("two", stories: ["c": script("C")])
        XCTAssertEqual(HomeModel.entries(packs: [one, two]).map(\.id), ["one/b", "one/a", "loom", "two/c", "two/loom"])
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

    /// Only tonight's story says its tradition: the rest stand under its name.
    func testSourceLine() throws {
        XCTAssertEqual(HomeModel.sourceLine(packName: "Greek myths", source: "After Ovid", packCount: 1), "After Ovid")
        XCTAssertEqual(HomeModel.sourceLine(packName: "Greek myths", source: "After Ovid", packCount: 2), "Greek myths · After Ovid")
        XCTAssertEqual(HomeModel.sourceLine(packName: "Greek myths", source: "", packCount: 2), "Greek myths")
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("A")]), try pack("two", stories: ["b": script("B")])])
        XCTAssertEqual(entries.map(\.source), ["After A", "", "After B", ""])
    }

    // MARK: Traditions

    private func threePacks() throws -> [Pack] {
        [try pack("one", stories: ["a": script("A", order: 1), "b": script("B", order: 2)]), try pack("two", stories: ["c": script("C")]),
         try pack("three", stories: ["d": script("D")])]
    }

    func testGroupsKeepPackOrderAndEndWithTheirLoom() throws {
        let packs = try threePacks()
        let groups = HomeModel.groups(from: HomeModel.entries(packs: packs), packs: packs, filter: "")
        XCTAssertEqual(groups.map(\.id), ["one", "two", "three"])
        XCTAssertEqual(groups.map { $0.entries.map(\.id) }, [["one/a", "one/b", "loom"], ["two/c", "two/loom"], ["three/d", "three/loom"]])
    }

    func testFilterLeavesOneGroup() throws {
        let packs = try threePacks()
        let groups = HomeModel.groups(from: HomeModel.entries(packs: packs), packs: packs, filter: "two")
        XCTAssertEqual(groups.map(\.id), ["two"])
        XCTAssertEqual(groups.first?.entries.map(\.id), ["two/c", "two/loom"])
    }

    func testNoGroupIsEmpty() throws {
        XCTAssertTrue(HomeModel.groups(from: [], packs: try threePacks(), filter: "").isEmpty)
    }

    /// A tradition can leave the app while the device still remembers it was chosen.
    func testUnknownFilterIsAll() throws {
        let packs = try threePacks()
        XCTAssertEqual(HomeModel.filter(remembered: "gone", packs: packs), "")
        XCTAssertEqual(HomeModel.filter(remembered: "", packs: packs), "")
        XCTAssertEqual(HomeModel.filter(remembered: "two", packs: packs), "two")
        XCTAssertEqual(HomeModel.filter(remembered: "two", packs: []), "")
        let entries = HomeModel.entries(packs: packs)
        XCTAssertEqual(HomeModel.groups(from: entries, packs: packs, filter: "gone").map(\.id), ["one", "two", "three"])
    }

    /// Tonight's story is put forward and keeps its place in the list too.
    func testTonightStaysInItsTraditionsList() throws {
        let packs = try threePacks()
        let entries = HomeModel.entries(packs: packs)
        for day in 20_000..<20_008 {
            let tonight = try XCTUnwrap(HomeModel.tonight(from: entries, day: day))
            for filter in ["", tonight.pack.id] {
                let shown = HomeModel.groups(from: entries, packs: packs, filter: filter).flatMap(\.entries)
                XCTAssertEqual(shown.filter { $0.id == tonight.id }.count, 1)
            }
        }
    }

    func testTheFilterNamesATraditionInAWord() {
        XCTAssertEqual(HomeModel.filterName("Greek myths"), "Greek")
        XCTAssertEqual(HomeModel.filterName("Japanese tales"), "Japanese")
        XCTAssertEqual(HomeModel.filterName("West African folk tales"), "West African folk")
        XCTAssertEqual(HomeModel.filterName("Tales"), "Tales")
        XCTAssertEqual(HomeModel.filterName("Tales of the Dreaming"), "Tales of the Dreaming")
    }

    // MARK: Tonight's story

    func testTonightIsAStoryAndNeverTheLoom() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("A"), "b": script("B"), "c": script("C")])])
        for day in 20_000..<20_006 {
            XCTAssertNotNil(try XCTUnwrap(HomeModel.tonight(from: entries, day: day)).storyID)
        }
    }

    func testWithNoStoriesNothingIsPutForward() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: [:])])
        XCTAssertNil(HomeModel.tonight(from: entries, day: 20_000))
    }

    private func kept(_ storyID: String, finished: Bool, style: String = "one-cloth") throws -> SavedTapestry {
        let one = try pack("one", stories: ["a": script("A")])
        let weaver = Weaver.weave(story: try one.story(id: "a"), seed: 1, pack: one, layout: .hanging)
        return SavedTapestry(WovenTapestry(storyID: storyID, title: storyID, seed: 1, styleID: style, layout: .hanging, cloth: weaver.cloth,
                                           scenes: weaver.scenes, isFinished: finished), palette: greek.style.palette, date: .now)
    }

    func testTheNewestUnfinishedStoryCanBeCarriedOn() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("A"), "b": script("B")])])
        let newestFirst = [try kept("a", finished: true), try kept("gone", finished: false), try kept("b", finished: false), try kept("a", finished: false)]
        let found = try XCTUnwrap(HomeModel.toCarryOn(from: newestFirst, in: entries))
        XCTAssertEqual(found.entry.id, "one/b")
        XCTAssertEqual(found.saved.id, newestFirst[2].id)
    }

    func testNothingToCarryOnWhenAllAreFinished() throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": script("A")])])
        XCTAssertNil(HomeModel.toCarryOn(from: [try kept("a", finished: true)], in: entries))
        XCTAssertNil(HomeModel.toCarryOn(from: [], in: entries))
    }

    // MARK: Last night's tapestry

    func testLastNightsTapestryIsPutForwardInTheMorningUntilItHasBeenSeen() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        func at(_ day: Int, _ hour: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))! }
        func cloth(_ day: Int, _ hour: Int, finished: Bool = true) throws -> SavedTapestry {
            let saved = try kept("a", finished: finished)
            saved.date = at(day, hour)
            return saved
        }
        func found(_ newestFirst: [SavedTapestry], _ day: Int, _ hour: Int, seen: Date = .distantPast) -> UUID? {
            HomeModel.lastNight(from: newestFirst, now: at(day, hour), seen: seen, calendar: calendar)?.id
        }
        let late = try cloth(14, 1), early = try cloth(13, 21)
        XCTAssertEqual(found([late, early], 14, 8), late.id, "the newest")
        XCTAssertEqual(found([early], 14, 17), early.id)
        XCTAssertNil(found([early], 14, 18), "gone by evening")
        XCTAssertNil(found([late], 14, 2), "not in the night itself")
        XCTAssertNil(found([early], 15, 8), "nor a day later")
        XCTAssertNil(found([late, early], 14, 8, seen: late.date), "once looked at, it goes, and no older one takes its place")
        XCTAssertEqual(found([late, early], 14, 8, seen: early.date), late.id)
        let morning = try cloth(14, 7)
        XCTAssertEqual(found([morning, late], 14, 8), late.id, "a story told at breakfast does not hide it")
        XCTAssertNil(found([try cloth(13, 21, finished: false)], 14, 8), "an unfinished one is carried on with instead")
        let gift = try cloth(13, 21)
        gift.wovenOn = at(1, 12)
        XCTAssertNil(found([gift], 14, 8), "not woven here")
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
}

private final class Tally: @unchecked Sendable {
    private let lock = NSLock()
    private var number = 0
    var count: Int { lock.withLock { number } }
    func add() { lock.withLock { number += 1 } }
}

/// Another cast, noting every time something is drawn from it.
private struct TallyingCast: Cast {
    let cast: any Cast
    let drawn: Tally
    var entries: [CastEntry] { cast.entries }
    var heldNames: Set<String> { cast.heldNames }
    func pose(named name: String) -> Pose? { cast.pose(named: name) }
    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        drawn.add()
        return cast.drawFigure(name, pose: pose, holds: holds, rng: &rng)
    }
    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        drawn.add()
        return cast.drawThing(name, variant: variant, rng: &rng)
    }
}
