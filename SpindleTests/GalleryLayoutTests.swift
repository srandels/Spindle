import XCTest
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
}
