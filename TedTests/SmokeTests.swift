import XCTest
import LoomKit
@testable import Ted

final class SmokeTests: XCTestCase {
    func testLoomKitLinks() {
        XCTAssertEqual(ThreadColor.allCases.count, 4)
    }
}
