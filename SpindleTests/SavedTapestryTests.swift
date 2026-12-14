import XCTest
import SwiftData
import LoomKit
@testable import Spindle

final class SavedTapestryTests: XCTestCase {
    private func finished(layout: Layout = .hanging) throws -> FinishedTapestry {
        let story = try Story(id: "t", markup: "title: Short\n\n[[scene: theseus stand | ship]]\none two three\n[[scene: owl | moon]]\nfour five\n")
        let weaver = Weaver.weave(story: story, seed: 0xFFFF_FFFF_FFFF_FFF1, style: try Style.greekBlackFigure(), layout: layout)
        return FinishedTapestry(storyID: story.id, title: story.title, seed: 0xFFFF_FFFF_FFFF_FFF1, styleID: "greek-black-figure",
                                layout: layout, cloth: weaver.cloth, scenes: weaver.scenes)
    }

    func testRoundTripsClothAndScenes() throws {
        let container = try ModelContainer(for: SavedTapestry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        for layout in [Layout.hanging, .frieze] {
            let original = try finished(layout: layout)
            context.insert(SavedTapestry(original, date: Date(timeIntervalSince1970: 1_800_000_000)))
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

    func testThumbnailIsASmallPictureOfTheWholeCloth() throws {
        for layout in [Layout.hanging, .frieze] {
            let original = try finished(layout: layout)
            let saved = SavedTapestry(original, date: .now)
            let image = try XCTUnwrap(ClothImage.image(fromThumbnail: saved.thumbnail))
            let picks = original.cloth.endPick
            XCTAssertEqual(image.width, (layout == .hanging ? layout.across : picks) / 2)
            XCTAssertEqual(image.height, (layout == .hanging ? picks : layout.across) / 2)
            XCTAssertLessThan(saved.thumbnail.count, saved.clothData.count * 4)
        }
        XCTAssertNil(ClothImage.image(fromThumbnail: Data([1, 2, 3])))
        XCTAssertNil(ClothImage.image(fromThumbnail: Data()))
    }

    func testCorruptClothThrowsNotCrashes() throws {
        let saved = SavedTapestry(try finished(), date: .now)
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
}
