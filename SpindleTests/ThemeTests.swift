import XCTest
import SwiftUI
import UIKit
import LoomKit
@testable import Spindle

final class ThemeTests: XCTestCase {
    func testFontsAreRegistered() {
        XCTAssertNotNil(UIFont(name: Fell.roman, size: 12))
        XCTAssertNotNil(UIFont(name: Fell.italic, size: 12))
    }

    func testRoughRectangleIsDeterministic() {
        let rect = CGRect(x: 10, y: 20, width: 200, height: 60)
        XCTAssertEqual(RoughRectangle(seed: 5).path(in: rect), RoughRectangle(seed: 5).path(in: rect))
        XCTAssertNotEqual(RoughRectangle(seed: 5).path(in: rect), RoughRectangle(seed: 6).path(in: rect))
    }

    func testRoughRectangleStaysNearRect() {
        let rect = CGRect(x: 10, y: 20, width: 200, height: 60)
        for seed in 0..<20 {
            let box = RoughRectangle(seed: UInt64(seed), wobble: 1.6).path(in: rect).boundingRect
            XCTAssertGreaterThanOrEqual(box.minX, rect.minX - 1.61)
            XCTAssertGreaterThanOrEqual(box.minY, rect.minY - 1.61)
            XCTAssertLessThanOrEqual(box.maxX, rect.maxX + 1.61)
            XCTAssertLessThanOrEqual(box.maxY, rect.maxY + 1.61)
            XCTAssertGreaterThan(box.width, rect.width - 8)
            XCTAssertGreaterThan(box.height, rect.height - 8)
        }
    }

    func testRoughCircleDeterministic() {
        let rect = CGRect(x: 0, y: 0, width: 56, height: 56)
        XCTAssertEqual(RoughCircle(seed: 2).path(in: rect), RoughCircle(seed: 2).path(in: rect))
        XCTAssertNotEqual(RoughCircle(seed: 2).path(in: rect), RoughCircle(seed: 3).path(in: rect))
        XCTAssertFalse(RoughCircle(seed: 2).path(in: .zero).boundingRect.width > 0)
        XCTAssertFalse(RoughLine(seed: 1).path(in: CGRect(x: 0, y: 0, width: 120, height: 4)).isEmpty)
    }

    func testSpellsOutNumbers() {
        XCTAssertEqual(Spoken.number(0), "no")
        XCTAssertEqual(Spoken.number(1), "one")
        XCTAssertEqual(Spoken.number(11), "eleven")
        XCTAssertEqual(Spoken.number(21), "twenty-one")
        XCTAssertEqual(Spoken.number(45), "forty-five")
        XCTAssertEqual(Spoken.number(60), "sixty")
        XCTAssertEqual(Spoken.number(99), "ninety-nine")
        XCTAssertEqual(Spoken.number(100), "100")
        XCTAssertEqual(Spoken.number(-4), "-4")
    }

    func testMinutesPlural() {
        XCTAssertEqual(Spoken.minutes(1), "one minute")
        XCTAssertEqual(Spoken.minutes(11), "eleven minutes")
        XCTAssertEqual(Spoken.minutes(30), "thirty minutes")
    }

    /// The app around the cloth keeps the colours of the Greek one.
    func testChromeMatchesTheGreekCloth() {
        let palette = greek.style.palette
        XCTAssertEqual(Theme.clay, Color(hex: palette.hex(.clay)))
        XCTAssertEqual(Theme.glaze, Color(hex: palette.hex(.glaze)))
        XCTAssertEqual(Theme.slip, Color(hex: palette.hex(.slip)))
        XCTAssertEqual(Theme.red, Color(hex: palette.hex(.red)))
    }
}
