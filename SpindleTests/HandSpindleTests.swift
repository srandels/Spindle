import XCTest
import LoomKit
@testable import Spindle

final class HandSpindleTests: XCTestCase {
    private func threads(_ winding: Int) -> [ThreadColor?] {
        (-HandSpindle.halfLength...HandSpindle.halfLength).flatMap { x in
            (-HandSpindle.halfWidth...HandSpindle.halfWidth).map { HandSpindle.thread(x: x, y: $0, winding: winding) }
        }
    }

    func testItHasAShaftACopAndAWhorl() {
        XCTAssertEqual(HandSpindle.thread(x: 18, y: 0, winding: 0), .clay)
        XCTAssertEqual(HandSpindle.thread(x: 12, y: 0, winding: 0), .red)
        XCTAssertEqual(Set(threads(0).compactMap { $0 }), Set(ThreadColor.allCases))
        XCTAssertNil(HandSpindle.thread(x: -18, y: 3, winding: 0))
        XCTAssertNil(HandSpindle.thread(x: HandSpindle.halfLength + 1, y: 0, winding: 0))
    }

    /// The shaft must not be lost against the dark ground in either light.
    func testTheWoodShowsInBothLights() throws {
        let palette = greek.style.palette, shaft = try XCTUnwrap(HandSpindle.thread(x: 18, y: 0, winding: 0))
        // By day the ground is glaze; by firelight the same ground is woven in clay.
        XCTAssertGreaterThan(palette.contrast(shaft, .glaze, firelight: false), 3)
        XCTAssertGreaterThan(palette.contrast(HandSpindle.byFirelight(shaft), .clay, firelight: true), 2.5)
    }

    /// Only the wound thread moves as it turns; the outline keeps still.
    func testTurningMovesTheWindingAndNothingElse() {
        for winding in -9...9 {
            XCTAssertEqual(threads(winding).map { $0 == nil }, threads(0).map { $0 == nil })
            XCTAssertEqual(threads(winding), threads(winding + HandSpindle.turn))
        }
        XCTAssertNotEqual(threads(0), threads(1))
    }
}
