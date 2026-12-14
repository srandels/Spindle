import XCTest
import LoomKit
@testable import Spindle

final class HomeModelTests: XCTestCase {
    func testCaptionRoundsToMinutes() {
        XCTAssertEqual(HomeModel.caption(wordCount: 1_300), "ten minutes")
        XCTAssertEqual(HomeModel.caption(wordCount: 1_170), "nine minutes")
        XCTAssertEqual(HomeModel.caption(wordCount: 60), "one minute")
        XCTAssertEqual(HomeModel.caption(wordCount: 0), "one minute")
        XCTAssertEqual(HomeModel.caption(wordCount: 2_800), "twenty-two minutes")
    }

    func testEntriesListTheStoriesThenLoom() throws {
        let entries = try HomeModel.entries(style: try Style.greekBlackFigure())
        XCTAssertEqual(entries.map(\.id), ["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche", "loom"])
        XCTAssertEqual(entries.last?.caption, "Music, no story")
        XCTAssertEqual(entries.last?.title, "The endless loom")
        for entry in entries.dropLast() {
            XCTAssertTrue(entry.caption.hasSuffix("minutes"), entry.caption)
            XCTAssertFalse(entry.title.isEmpty)
            XCTAssertFalse(entry.source.isEmpty)
            if case .endlessLoom = entry.kind { XCTFail("\(entry.id) should be a story") }
        }
        for entry in entries {
            XCTAssertEqual(entry.preview.cloth.endPick, 3 * Layout.hanging.picksPerScene)
            XCTAssertEqual(entry.preview.layout, .hanging)
            XCTAssertFalse(entry.preview.showsGrowingEdge)
        }
    }

    func testAFailureToLoadIsSaidPlainly() {
        XCTAssertEqual(HomeModel.loadFailureMessage, "The stories could not be opened. Close Spindle and open it again.")
    }

    func testPreviewsAreDeterministic() throws {
        let style = try Style.greekBlackFigure()
        let a = try HomeModel.entries(style: style), b = try HomeModel.entries(style: style)
        XCTAssertEqual(a.map(\.preview.cloth), b.map(\.preview.cloth))
    }
}
