import XCTest
@testable import Spindle

final class TonightTests: XCTestCase {
    private let ids = ["a", "b", "c", "d", "e", "f", "g"]
    private var here: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0, in calendar: Calendar? = nil) -> Date {
        (calendar ?? here).date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    func testTheStoryStaysTheSameAllNight() {
        let evening = Tonight.day(of: date(2026, 12, 14, 20), calendar: here)
        XCTAssertEqual(Tonight.day(of: date(2026, 12, 14, 5), calendar: here), evening)
        XCTAssertEqual(Tonight.day(of: date(2026, 12, 15, 0, 30), calendar: here), evening)
        XCTAssertEqual(Tonight.day(of: date(2026, 12, 15, 4, 59), calendar: here), evening)
        XCTAssertEqual(Tonight.day(of: date(2026, 12, 15, 5), calendar: here), evening + 1)
    }

    func testDaysFollowOneAnotherOverNewYearAndClockChanges() {
        XCTAssertEqual(Tonight.day(of: date(2027, 1, 1, 21), calendar: here), Tonight.day(of: date(2026, 12, 31, 21), calendar: here) + 1)
        // The clocks go forward on 14 March 2027, and back on 7 November.
        XCTAssertEqual(Tonight.day(of: date(2027, 3, 14, 5), calendar: here), Tonight.day(of: date(2027, 3, 14, 4, 59), calendar: here) + 1)
        XCTAssertEqual(Tonight.day(of: date(2027, 11, 7, 5), calendar: here), Tonight.day(of: date(2027, 11, 7, 4, 59), calendar: here) + 1)
    }

    func testTheSameEveningIsTheSameDayEverywhere() {
        var tokyo = Calendar(identifier: .japanese)
        tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        var gregorianTokyo = Calendar(identifier: .gregorian)
        gregorianTokyo.timeZone = tokyo.timeZone
        let evening = date(2026, 12, 14, 21, in: gregorianTokyo)
        XCTAssertEqual(Tonight.day(of: evening, calendar: tokyo), Tonight.day(of: date(2026, 12, 14, 21), calendar: here))
    }

    func testEveryStoryHasItsTurnBeforeAnyIsToldAgain() {
        for round in 2_900..<2_960 {
            let told = (0..<ids.count).compactMap { Tonight.pick(from: ids, day: round * ids.count + $0) }
            XCTAssertEqual(Set(told), Set(ids))
        }
    }

    func testNeverTheSameStoryTwoNightsRunning() {
        for count in 2...ids.count {
            let some = Array(ids.prefix(count))
            for day in 20_000..<21_000 { XCTAssertNotEqual(Tonight.pick(from: some, day: day), Tonight.pick(from: some, day: day + 1)) }
        }
    }

    func testTheOrderChangesFromRoundToRound() {
        let rounds = (2_900..<2_910).map { round in (0..<ids.count).map { Tonight.pick(from: ids, day: round * ids.count + $0) } }
        XCTAssertGreaterThan(Set(rounds).count, 5)
    }

    /// Two phones with the same stories agree, however each lists them.
    func testTheListsOrderDoesNotMatter() {
        for day in 20_000..<20_050 { XCTAssertEqual(Tonight.pick(from: ids, day: day), Tonight.pick(from: ids.reversed(), day: day)) }
    }

    func testOneStoryOrNone() {
        XCTAssertEqual(Tonight.pick(from: ["a"], day: 20_000), "a")
        XCTAssertNil(Tonight.pick(from: [], day: 20_000))
    }
}
