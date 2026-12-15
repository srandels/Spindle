import XCTest
@testable import Spindle

final class ProgressThreadTests: XCTestCase {
    func testSaysHowMuchIsToldOnceThatIsAMinute() {
        XCTAssertNil(ProgressThread.told(progress: 0, remaining: 480))
        XCTAssertNil(ProgressThread.told(progress: 0.05, remaining: 456), "twenty-four seconds are no minutes")
        XCTAssertEqual(ProgressThread.told(progress: 0.1, remaining: 432), "one minute told")
        XCTAssertEqual(ProgressThread.told(progress: 0.375, remaining: 300), "three minutes told")
        XCTAssertNil(ProgressThread.told(progress: 1, remaining: 0))
    }
}
