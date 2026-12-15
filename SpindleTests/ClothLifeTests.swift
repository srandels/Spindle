import XCTest
@testable import Spindle

final class ClothLifeTests: XCTestCase {
    private let frame = 1.0 / 60

    private func life(_ time: Double, firelight: Bool = false, dim: Double = 0, still: Bool = false) -> ClothLife {
        ClothLife.at(time, firelight: firelight, dim: dim, still: still)
    }

    func testLightIsNeverAFlash() {
        for firelight in [false, true] {
            let rest = life(0, firelight: firelight, still: true).light
            // From a clock that has been running for days, as a phone's has.
            let start = 900_000.0
            var last = life(start, firelight: firelight).light
            for i in 1...(60 * 3600) {
                let now = life(start + Double(i) * frame, firelight: firelight).light
                if abs(now - last) > 0.01 { return XCTFail("jumped by \(abs(now - last)) at \(i)") }
                if now < 0.8 * rest || now > rest { return XCTFail("\(now) is too far from \(rest) at \(i)") }
                last = now
            }
        }
    }

    func testLightWavers() {
        let seen = (0..<600).map { life(Double($0) * 0.1).light }
        XCTAssertGreaterThan(seen.max()! - seen.min()!, 0.05)
    }

    func testLightDoesNotRepeatWithinTenMinutes() {
        let opening = (0..<200).map { life(Double($0) * 0.1).light }
        for later in stride(from: 2.0, through: 600, by: 0.1) {
            let apart = opening.indices.map { abs(opening[$0] - life(later + Double($0) * 0.1).light) }.max()!
            if apart < 0.01 { return XCTFail("the same twenty seconds again after \(later)") }
        }
    }

    func testSwellIsAtMostAPointAndAHalf() {
        for i in 0..<36_000 {
            let swell = life(Double(i) * 0.1).swell
            if swell < 0 || swell > 1.5 { return XCTFail("\(swell) points at \(i)") }
        }
        XCTAssertGreaterThan(life(0).swell, 0)
    }

    func testStillnessIsStillButLit() {
        for firelight in [false, true] {
            let first = life(3, firelight: firelight, still: true)
            XCTAssertEqual(first, life(1_234.5, firelight: firelight, still: true))
            XCTAssertEqual(first.swell, 0)
            XCTAssertGreaterThan(first.light, 0)
        }
    }

    func testEitherSettingMakesItStill() {
        XCTAssertFalse(ClothLife.isStill(reduceMotion: false, lowPower: false))
        XCTAssertTrue(ClothLife.isStill(reduceMotion: true, lowPower: false))
        XCTAssertTrue(ClothLife.isStill(reduceMotion: false, lowPower: true))
    }

    func testNoLightOnceDark() {
        for still in [false, true] {
            XCTAssertEqual(life(7, dim: 1, still: still).light, 0)
            XCTAssertEqual(life(7, dim: 1.2, still: still).light, 0)
            XCTAssertEqual(life(7, dim: 0.5, still: still).light, life(7, still: still).light / 2, accuracy: 1e-9)
        }
    }

    func testFirelightIsDimmer() {
        for time in stride(from: 0.0, to: 60, by: 0.5) {
            XCTAssertLessThan(life(time, firelight: true).light, life(time).light)
        }
    }

    func testPhaseHasNoSeam() {
        // Each frame turns it no further than a steady breath does, through
        // its own wraps and through the shader clock's, ten minutes apart.
        let most = 2 * Double.pi / 8 * frame
        for start in [0.0, 595, 1_195, 900_000] {
            var last = life(start)
            for i in 1...(60 * 40) {
                let now = life(start + Double(i) * frame)
                XCTAssertTrue(now.phase >= 0 && now.phase < 2 * .pi)
                if abs(sin(now.phase) - sin(last.phase)) > most || abs(cos(now.phase) - cos(last.phase)) > most || abs(now.swell - last.swell) > 0.01 {
                    return XCTFail("a jump \(Double(i) * frame) seconds after \(start)")
                }
                last = now
            }
        }
    }

    // MARK: The Gallery's clock

    func testClockRunsOnlyWhenSeenAndAllowedToMove() {
        let clock = ClothClock()
        clock.run(active: true, still: false)
        XCTAssertTrue(clock.isRunning)
        clock.run(active: false, still: false)
        XCTAssertFalse(clock.isRunning, "the app has left the screen")
        clock.run(active: true, still: true)
        XCTAssertFalse(clock.isRunning, "Reduce Motion or Low Power Mode")
        clock.run(active: true, still: false)
        clock.stop()
        XCTAssertFalse(clock.isRunning, "the tapestry has been closed")
    }

    func testClockTakesUpWhereItStopped() {
        let clock = ClothClock()
        clock.run(active: true, still: false)
        clock.tick(at: 100)
        clock.tick(at: 100.03)
        XCTAssertEqual(clock.time, 0.03, accuracy: 1e-9)
        clock.run(active: false, still: false)
        clock.run(active: true, still: false)
        clock.tick(at: 900)
        XCTAssertEqual(clock.time, 0.03, accuracy: 1e-9, "no jump after an hour away")
        clock.tick(at: 900.03)
        XCTAssertEqual(clock.time, 0.06, accuracy: 1e-9)
        clock.stop()
    }

    func testClockIsNotKeptAliveByTheScreen() {
        weak var left: ClothClock?
        autoreleasepool {
            let clock = ClothClock()
            clock.run(active: true, still: false)
            left = clock
        }
        XCTAssertNil(left)
    }
}
