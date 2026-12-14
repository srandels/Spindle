import XCTest
@testable import LoomKit

final class ThreadColorTests: XCTestCase {
    /// Raw values are written into saved tapestries, so they must never change.
    func testRawValuesAreStable() {
        XCTAssertEqual(ThreadColor.clay.rawValue, 0)
        XCTAssertEqual(ThreadColor.glaze.rawValue, 1)
        XCTAssertEqual(ThreadColor.slip.rawValue, 2)
        XCTAssertEqual(ThreadColor.red.rawValue, 3)
        XCTAssertEqual(ThreadColor.allCases.count, 4)
    }
}
