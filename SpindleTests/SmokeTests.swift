import XCTest
import LoomKit
@testable import Spindle

final class SmokeTests: XCTestCase {
    func testLoomKitLinks() {
        XCTAssertEqual(ThreadColor.allCases.count, 4)
    }
}
