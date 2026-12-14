import XCTest
import LoomKit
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

    func testEntriesListTheStoriesThenLoom() throws {
        let entries = try HomeModel.entries(style: try Style.greekBlackFigure())
        XCTAssertEqual(entries.map(\.id), ["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche", "orpheus", "orpheus-sirens", "loom"])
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
