import XCTest
@testable import LoomKit

final class StyleTests: XCTestCase {
    func testLayouts() {
        XCTAssertEqual(Layout.frieze.across, 178)
        XCTAssertEqual(Layout.frieze.picksPerScene, 236)
        XCTAssertEqual(Layout.frieze.flow, .right)
        XCTAssertEqual(Layout.hanging.across, 240)
        XCTAssertEqual(Layout.hanging.picksPerScene, 152)
        XCTAssertEqual(Layout.hanging.flow, .down)
    }

    func testAMoodWithoutItsOwnBorderHasTheCalmOne() {
        XCTAssertNotEqual(Style.test.meander(for: .storm), Style.test.meander(for: .calm))
        XCTAssertNotEqual(Style.test.rays(for: .storm), Style.test.rays(for: .calm))
        for mood in [Mood.wonder, .dark] {
            XCTAssertEqual(Style.test.meander(for: mood), Style.test.meander(for: .calm))
            XCTAssertEqual(Style.test.rays(for: mood), Style.test.rays(for: .calm))
        }
    }

    // MARK: Palette

    func testPaletteNeedsFourOfEach() {
        XCTAssertThrowsError(try Palette(day: [1, 2, 3], firelight: [1, 2, 3, 4])) { XCTAssertEqual($0 as? PaletteError, .wrongCount) }
        XCTAssertThrowsError(try Palette(day: [1, 2, 3, 4], firelight: [1, 2, 3, 4, 5])) { XCTAssertEqual($0 as? PaletteError, .wrongCount) }
    }

    func testContrastIsTheWCAGRatio() throws {
        let p = try Palette(day: [0x000000, 0xFFFFFF, 0x777777, 0xFF0000], firelight: [0x808080, 0x808080, 0, 0])
        XCTAssertEqual(p.contrast(.clay, .glaze, firelight: false), 21, accuracy: 1e-9)
        XCTAssertEqual(p.contrast(.glaze, .clay, firelight: false), 21, accuracy: 1e-9, "either way round")
        XCTAssertEqual(p.contrast(.slip, .glaze, firelight: false), 4.48, accuracy: 0.005)
        XCTAssertEqual(p.contrast(.red, .glaze, firelight: false), 4.0, accuracy: 0.005)
        XCTAssertEqual(p.contrast(.clay, .glaze, firelight: true), 1, accuracy: 1e-9)
    }
}
