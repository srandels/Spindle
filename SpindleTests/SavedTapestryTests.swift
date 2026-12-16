import XCTest
import SwiftData
import LoomKit
import Packs
@testable import Spindle

final class SavedTapestryTests: XCTestCase {
    private func finished(layout: Layout = .hanging) throws -> WovenTapestry {
        let story = try Story(id: "t", markup: "title: Short\n\n[[scene: theseus stand | ship]]\none two three\n[[scene: owl | moon]]\nfour five\n", cast: greek.cast)
        let weaver = Weaver.weave(story: story, seed: 0xFFFF_FFFF_FFFF_FFF1, pack: greek, layout: layout)
        return WovenTapestry(storyID: story.id, title: story.title, seed: 0xFFFF_FFFF_FFFF_FFF1, styleID: "greek-black-figure",
                                layout: layout, cloth: weaver.cloth, scenes: weaver.scenes)
    }

    func testRoundTripsClothAndScenes() throws {
        let container = try ModelContainer(for: SavedTapestry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        for layout in [Layout.hanging, .frieze] {
            let original = try finished(layout: layout)
            context.insert(SavedTapestry(original, palette: greek.style.palette, date: Date(timeIntervalSince1970: 1_800_000_000)))
            try context.save()
            let all = try context.fetch(FetchDescriptor<SavedTapestry>())
            let saved = try XCTUnwrap(all.first { $0.layout == layout.rawValue })
            XCTAssertEqual(try saved.cloth(), original.cloth)
            XCTAssertEqual(saved.scenes(), original.scenes)
            XCTAssertEqual(saved.clothLayout, layout)
            XCTAssertEqual(saved.clothSeed, 0xFFFF_FFFF_FFFF_FFF1)
            XCTAssertEqual(saved.title, "Short")
            XCTAssertEqual(saved.storyID, "t")
        }
    }

    func testThumbnailShowsWhereTheClothBeginsThreadForThread() throws {
        for layout in [Layout.hanging, .frieze] {
            let original = try finished(layout: layout)
            let saved = SavedTapestry(original, palette: greek.style.palette, date: .now)
            let image = try XCTUnwrap(ClothImage.image(fromThumbnail: saved.thumbnail))
            let picks = min(original.cloth.endPick, SavedTapestry.picksInPicture)
            XCTAssertEqual(image.width, layout == .hanging ? layout.across : picks)
            XCTAssertEqual(image.height, layout == .hanging ? picks : layout.across)
            // As much as a Gallery cell can show, whichever way the cloth hangs.
            let part = GalleryLayout.shown(width: layout == .hanging ? layout.across : 10_000,
                                           height: layout == .hanging ? 10_000 : layout.across, isFrieze: layout == .frieze)
            XCTAssertGreaterThanOrEqual(SavedTapestry.picksInPicture, Int(layout == .hanging ? part.height : part.width))
            XCTAssertLessThan(saved.thumbnail.count, saved.clothData.count * 4)
        }
        XCTAssertNil(ClothImage.image(fromThumbnail: Data([1, 2, 3])))
        XCTAssertNil(ClothImage.image(fromThumbnail: Data()))
    }

    func testKeepingAgainBringsTheSameTapestryUpToDate() throws {
        let container = try ModelContainer(for: SavedTapestry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        var part = try finished()
        part.isFinished = false
        part.position = 31
        SavedTapestry.keep(part, palette: greek.style.palette, in: context, now: Date(timeIntervalSince1970: 1_000))
        var whole = try finished(layout: .frieze)
        whole.id = part.id
        SavedTapestry.keep(whole, palette: greek.style.palette, in: context, now: Date(timeIntervalSince1970: 2_000))
        SavedTapestry.keep(whole, palette: greek.style.palette, in: context, now: Date(timeIntervalSince1970: 3_000))
        let all = try context.fetch(FetchDescriptor<SavedTapestry>())
        XCTAssertEqual(all.count, 1)
        XCTAssertTrue(all[0].isFinished)
        XCTAssertEqual(all[0].clothLayout, .frieze)
        XCTAssertEqual(try all[0].cloth(), whole.cloth)
        XCTAssertEqual(all[0].date, Date(timeIntervalSince1970: 2_000), "dated when the story ended")
        XCTAssertEqual(try XCTUnwrap(all[0].woven()).id, part.id)
    }

    /// The store as it was in 0.1.0, before tapestries could be unfinished.
    enum FirstVersion {
        @Model final class SavedTapestry {
            var id: UUID
            var storyID: String
            var title: String
            var date: Date
            var seed: Int64
            var styleID: String
            var layout: String
            @Attribute(.externalStorage) var clothData: Data
            var scenesData: Data
            var thumbnail: Data
            init(_ t: WovenTapestry) {
                id = t.id; storyID = t.storyID; title = t.title; date = .now; seed = 5; styleID = t.styleID
                layout = t.layout.rawValue; clothData = t.cloth.encoded(); scenesData = Data(); thumbnail = Data([1])
            }
        }
    }

    func testTapestriesKeptByTheFirstVersionStillOpen() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("default.store")
        let original = try finished()
        do {
            let old = try ModelContainer(for: FirstVersion.SavedTapestry.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(old)
            context.insert(FirstVersion.SavedTapestry(original))
            try context.save()
        }
        let container = try ModelContainer(for: SavedTapestry.self, configurations: ModelConfiguration(url: url))
        let all = try ModelContext(container).fetch(FetchDescriptor<SavedTapestry>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(try all[0].cloth(), original.cloth)
        XCTAssertTrue(all[0].isFinished)
        XCTAssertEqual(all[0].id, original.id)
    }

    /// The store as it was in 0.6.0, before a tapestry could be given away.
    enum BeforeGifts {
        @Model final class SavedTapestry {
            var id: UUID
            var storyID: String
            var title: String
            var date: Date
            var seed: Int64
            var styleID: String
            var layout: String
            @Attribute(.externalStorage) var clothData: Data
            var scenesData: Data
            var thumbnail: Data
            var thumbnailPicks: Int = 0
            var isFinished: Bool = true
            var position: Double = 0
            init(_ t: WovenTapestry, thumbnail: Data) {
                id = t.id; storyID = t.storyID; title = t.title; date = .now; seed = 5; styleID = t.styleID
                layout = t.layout.rawValue; clothData = t.cloth.encoded(); scenesData = Data(); self.thumbnail = thumbnail
                thumbnailPicks = t.cloth.endPick; isFinished = false; position = 70
            }
        }
    }

    func testTapestriesKeptBeforeGiftsStillOpen() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("default.store")
        let original = try finished()
        let thumbnail = try XCTUnwrap(ClothImage.thumbnail(cloth: original.cloth, layout: .hanging, palette: greek.style.palette, picks: 480))
        do {
            let old = try ModelContainer(for: BeforeGifts.SavedTapestry.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(old)
            context.insert(BeforeGifts.SavedTapestry(original, thumbnail: thumbnail))
            try context.save()
        }
        let container = try ModelContainer(for: SavedTapestry.self, configurations: ModelConfiguration(url: url))
        let context = ModelContext(container)
        let all = try context.fetch(FetchDescriptor<SavedTapestry>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(try all[0].cloth(), original.cloth)
        XCTAssertEqual(all[0].id, original.id)
        XCTAssertFalse(all[0].isFinished)
        XCTAssertEqual(all[0].position, 70)
        XCTAssertNil(all[0].wovenOn, "woven here, not given")
        XCTAssertNil(all[0].broughtPalette)
        XCTAssertNotNil(ClothImage.size(ofThumbnail: all[0].thumbnail), "so the Gallery shows it")
    }

    /// What 0.1.0 and everything since has written: no pack, only the story's id and the style's.
    func testAnUnfinishedClothFromBeforePacksCanBeCarriedOnWith() throws {
        let story = try greek.story(id: "theseus")
        var weaver = Weaver(seed: 7, pack: greek, layout: .hanging, story: story)
        weaver.advance(throughWord: 200)
        let saved = SavedTapestry(WovenTapestry(storyID: "theseus", title: story.title, seed: 7, styleID: "greek-black-figure", layout: .hanging,
                                                cloth: weaver.cloth, scenes: weaver.scenes, isFinished: false, position: 70),
                                  palette: greek.style.palette, date: .now)
        let entry = try XCTUnwrap(HomeModel.entry(forStory: saved.storyID, styleID: saved.styleID, in: HomeModel.entries(packs: [greek])))
        guard case .story(let found) = entry.kind else { return XCTFail("not a story") }
        let again = try XCTUnwrap(Resumption(try XCTUnwrap(saved.woven()), story: found, pack: entry.pack))
        XCTAssertEqual(again.weaver.cloth, weaver.cloth)
        XCTAssertEqual(again.position, 70)
    }

    func testKnownStyleUsesItsOwnPalette() throws {
        let packs = [greek, try pack("two", palette: .odd, stories: [:])]
        XCTAssertEqual(GalleryPalette.palette(forStyleID: "two-cloth", packs: packs), .odd)
        XCTAssertEqual(GalleryPalette.palette(forStyleID: "greek-black-figure", packs: packs), greek.style.palette)
    }

    func testAKeptClothPlaysItsOwnTraditionsMusic() throws {
        let packs = try Packs.all()
        for pack in packs { XCTAssertEqual(GalleryTuning.tuning(forStyleID: pack.style.id, packs: packs), pack.tuning, pack.id) }
        XCTAssertEqual(GalleryTuning.tuning(forStyleID: "gone", packs: packs.reversed()), packs.last?.tuning, "the first pack's")
        XCTAssertEqual(GalleryTuning.tuning(forStyleID: "gone", packs: []), .dorian)
    }

    /// A tradition can leave the app; a cloth woven in it still opens, in the first pack's colours.
    func testUnknownStyleFallsBackToDefaultPalette() throws {
        let packs = [try pack("two", palette: .odd, stories: [:]), greek]
        XCTAssertEqual(GalleryPalette.palette(forStyleID: "gone", packs: packs), .odd)
        let saved = SavedTapestry(try finished(), palette: .odd, date: .now)
        saved.styleID = "gone"
        saved.storyID = "gone"
        XCTAssertGreaterThan(try saved.cloth().endPick, 0)
        XCTAssertFalse(saved.scenes().isEmpty)
        XCTAssertNotNil(ClothImage.image(fromThumbnail: saved.thumbnail))
    }

    func testCorruptClothThrowsNotCrashes() throws {
        let saved = SavedTapestry(try finished(), palette: greek.style.palette, date: .now)
        saved.clothData = Data([1, 2, 3])
        XCTAssertThrowsError(try saved.cloth())
        saved.clothData = Data()
        XCTAssertThrowsError(try saved.cloth())
        saved.scenesData = Data([9])
        XCTAssertEqual(saved.scenes(), [])
        saved.layout = "sideways"
        XCTAssertEqual(saved.clothLayout, .hanging)
    }

    func testDateLabels() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        calendar.locale = Locale(identifier: "en_GB")
        func at(_ day: Int, _ hour: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
        }
        let now = at(14, 10) // Monday
        XCTAssertEqual(GalleryDate.label(for: at(14, 2), now: now, calendar: calendar), "Last night")
        XCTAssertEqual(GalleryDate.label(for: at(13, 21), now: now, calendar: calendar), "Last night")
        XCTAssertEqual(GalleryDate.label(for: at(14, 9), now: now, calendar: calendar), "Today")
        XCTAssertEqual(GalleryDate.label(for: at(13, 10), now: now, calendar: calendar), "Sunday")
        XCTAssertEqual(GalleryDate.label(for: at(12, 20), now: now, calendar: calendar), "Saturday")
        XCTAssertEqual(GalleryDate.label(for: at(8, 12), now: now, calendar: calendar), "Tuesday")
        XCTAssertEqual(GalleryDate.label(for: at(6, 12), now: now, calendar: calendar), "6 December")
        XCTAssertEqual(GalleryDate.label(for: at(7, 12), now: now, calendar: calendar), "7 December")
    }

    /// Until morning a cloth made this same night is tonight's; then it is last night's.
    func testTonightUntilMorning() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        calendar.locale = Locale(identifier: "en_GB")
        func label(_ day: Int, _ hour: Int, seenOn nowDay: Int, _ nowHour: Int) -> String {
            func at(_ day: Int, _ hour: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))! }
            return GalleryDate.label(for: at(day, hour), now: at(nowDay, nowHour), calendar: calendar)
        }
        XCTAssertEqual(label(13, 21, seenOn: 13, 22), "Tonight")
        XCTAssertEqual(label(13, 21, seenOn: 14, 1), "Tonight")
        XCTAssertEqual(label(14, 1, seenOn: 14, 1), "Tonight")
        XCTAssertEqual(label(14, 1, seenOn: 14, 5), "Tonight")
        XCTAssertEqual(label(13, 21, seenOn: 14, 6), "Last night")
        XCTAssertEqual(label(14, 1, seenOn: 14, 6), "Last night")
        XCTAssertEqual(label(13, 1, seenOn: 13, 22), "Last night", "the night before, seen in the evening")
        XCTAssertEqual(label(13, 1, seenOn: 14, 1), "Sunday", "the night before, seen in the small hours")
        XCTAssertEqual(label(13, 14, seenOn: 13, 22), "Today", "made by day")
        XCTAssertEqual(label(13, 14, seenOn: 14, 1), "Sunday")
    }
}
