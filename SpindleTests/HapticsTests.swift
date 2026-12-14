import XCTest
@testable import Spindle

final class HapticsTests: XCTestCase {
    func testRateLimitEightPerSecond() {
        let haptics = LoomHaptics(clock: { 0 })
        var allowed = 0
        for i in 0..<100 where haptics.shouldTick(now: Double(i) * 0.01) { allowed += 1 }
        XCTAssertEqual(allowed, 8)
    }

    func testAllowsTickAfterGap() {
        let haptics = LoomHaptics(clock: { 0 })
        for _ in 0..<20 { _ = haptics.shouldTick(now: 5) }
        XCTAssertFalse(haptics.shouldTick(now: 5.5))
        XCTAssertTrue(haptics.shouldTick(now: 6.01))
    }

    func testNeverMoreThanEightInAnySecond() {
        let haptics = LoomHaptics(clock: { 0 })
        var times: [Double] = []
        for i in 0..<1000 where haptics.shouldTick(now: Double(i) * 0.005) { times.append(Double(i) * 0.005) }
        for start in times {
            XCTAssertLessThanOrEqual(times.filter { $0 >= start && $0 < start + 1 }.count, 8)
        }
    }

    func testHandlingEventsNeverThrowsWithoutHardware() {
        let haptics = LoomHaptics(clock: { 1 })
        haptics.handle(Array(repeating: .enteredRegion(RegionID(scene: 0, region: 0)), count: 30))
        haptics.stop()
    }
}
