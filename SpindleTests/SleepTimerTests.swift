import XCTest
@testable import Spindle

final class SleepTimerTests: XCTestCase {
    func testOffNeverFades() {
        var timer = SleepTimer(setting: .off)
        timer.start(now: 0)
        timer.storyEnded(now: 100)
        XCTAssertEqual(timer.fade(now: 1_000_000), 0)
        XCTAssertFalse(timer.isExpired(now: 1_000_000))
    }

    func testThirtyMinutes() {
        var timer = SleepTimer(setting: .minutes30)
        timer.start(now: 50)
        XCTAssertEqual(timer.fade(now: 50 + 29 * 60 + 59), 0)
        XCTAssertEqual(timer.fade(now: 50 + 30 * 60 + 30), 0.5, accuracy: 0.001)
        XCTAssertFalse(timer.isExpired(now: 50 + 30 * 60 + 59))
        XCTAssertTrue(timer.isExpired(now: 50 + 31 * 60))
    }

    func testEndOfStoryFadesAfterStoryEnds() {
        var timer = SleepTimer(setting: .endOfStory)
        timer.start(now: 0)
        XCTAssertEqual(timer.fade(now: 10_000), 0, "never, until the story ends")
        timer.storyEnded(now: 700)
        XCTAssertEqual(timer.fade(now: 700), 0)
        XCTAssertEqual(timer.fade(now: 715), 0.25, accuracy: 0.001)
        XCTAssertTrue(timer.isExpired(now: 760))
    }

    func testUnstartedTimerDoesNothing() {
        let timer = SleepTimer(setting: .minutes15)
        XCTAssertEqual(timer.fade(now: 5_000), 0)
    }

    func testLabelsAndCycle() {
        XCTAssertEqual(SleepSetting.allCases.map(\.label), ["Off", "15 minutes", "30 minutes", "45 minutes", "60 minutes", "End of story"])
        XCTAssertEqual(SleepSetting.off.next, .minutes15)
        XCTAssertEqual(SleepSetting.endOfStory.next, .off)
        XCTAssertEqual(SleepSetting.minutes30.buttonLabel, "Sleep in 30 minutes")
        XCTAssertEqual(SleepSetting.off.buttonLabel, "Sleep timer off")
    }
}
