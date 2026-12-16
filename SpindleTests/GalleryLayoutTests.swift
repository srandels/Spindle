import XCTest
import LoomKit
@testable import Spindle

final class GalleryLayoutTests: XCTestCase {
    func testHangingsFillRowsAndFriezesTakeTheirOwn() {
        // Negative numbers stand for friezes.
        let rows = GalleryLayout.rows([1, 2, 3, -4, 5, -6, -7, 8, 9], columns: 2) { $0 < 0 }
        XCTAssertEqual(rows, [[1, 2], [3], [-4], [5], [-6], [-7], [8, 9]])
    }

    func testOrderIsKept() {
        let items = Array(1...11)
        XCTAssertEqual(GalleryLayout.rows(items, columns: 4) { _ in false }.flatMap { $0 }, items)
        XCTAssertEqual(GalleryLayout.rows(items, columns: 4) { _ in false }.map(\.count), [4, 4, 3])
        XCTAssertEqual(GalleryLayout.rows([Int](), columns: 2) { _ in false }.count, 0)
    }

    func testALongHangingShowsItsTopAtFullWidth() {
        // Seventeen registers at two threads a pixel: 120 wide, 1292 tall. Whole, it would be a sliver.
        XCTAssertEqual(GalleryLayout.shown(width: 120, height: 1292, isFrieze: false), CGRect(x: 0, y: 0, width: 120, height: 192))
    }

    func testAShortHangingIsShownWhole() {
        XCTAssertEqual(GalleryLayout.shown(width: 120, height: 152, isFrieze: false), CGRect(x: 0, y: 0, width: 120, height: 152))
    }

    func testALongFriezeShowsItsStartAtFullHeight() {
        XCTAssertEqual(GalleryLayout.shown(width: 1652, height: 89, isFrieze: true), CGRect(x: 0, y: 0, width: 222, height: 89))
        XCTAssertEqual(GalleryLayout.shown(width: 118, height: 89, isFrieze: true), CGRect(x: 0, y: 0, width: 118, height: 89))
    }

    func testACellKnowsHowWideItIsBeforeItIsLaidOut() {
        // 26 at either side of the page, and 18 between the cells.
        XCTAssertEqual(GalleryLayout.cellWidth(page: 402, columns: 2, isFrieze: false), 166)
        XCTAssertEqual(GalleryLayout.cellWidth(page: 402, columns: 2, isFrieze: true), 350)
        XCTAssertEqual(GalleryLayout.cellWidth(page: 5_000, columns: 4, isFrieze: true), Theme.pageWidth - 52)
    }

    func testAPictureIsMeasuredWithoutBeingRead() throws {
        let cloth = Weaver.weave(story: try greek.story(id: "theseus"), seed: 3, pack: greek, layout: .hanging).cloth
        let data = try XCTUnwrap(ClothImage.thumbnail(cloth: cloth, layout: .hanging, palette: greek.style.palette, picks: 480))
        XCTAssertEqual(ClothImage.size(ofThumbnail: data), CGSize(width: 240, height: 480))
        XCTAssertNil(ClothImage.size(ofThumbnail: Data([1, 2, 3])))
        XCTAssertNil(ClothImage.size(ofThumbnail: Data()))
    }
}
