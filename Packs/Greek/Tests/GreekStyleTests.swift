import LoomKit
import XCTest
@testable import GreekPack

final class GreekStyleTests: XCTestCase {
    private let style = try! Style.greekBlackFigure()

    func testFriezeBandsCover178() {
        XCTAssertEqual(style.friezeBands.reduce(0) { $0 + $1.count }, 178)
        XCTAssertEqual(style.friezeBands.filter { $0.kind == .field }.map(\.count), [128])
        let fieldAt = style.friezeBands.prefix { $0.kind != .field }.reduce(0) { $0 + $1.count }
        XCTAssertEqual(fieldAt, 22)
    }

    func testRegisterBorderIs24() {
        XCTAssertEqual(style.registerBorder.reduce(0) { $0 + $1.count }, 24)
        XCTAssertFalse(style.registerBorder.contains { $0.kind == .field })
    }

    func testSelvedgeIs8() {
        XCTAssertEqual(style.selvedge.count, 8)
        XCTAssertEqual(Array(style.selvedge.prefix(3)), [.glaze, .glaze, .glaze])
    }

    func testBorderTilesHaveTheRightHeights() {
        for mood in Mood.allCases {
            XCTAssertEqual(style.meander(for: mood).height, 14)
            XCTAssertEqual(style.rays(for: mood).height, 12)
        }
    }

    func testBorderVariantsDifferForStorm() {
        XCTAssertNotEqual(style.meander(for: .storm), style.meander(for: .calm))
        XCTAssertNotEqual(style.rays(for: .storm), style.rays(for: .calm))
        XCTAssertEqual(style.meander(for: .wonder), style.meander(for: .calm))
    }

    func testPaletteIsTheOneTheAppDraws() {
        let p = style.palette
        XCTAssertEqual(p.day, [0xC2622D, 0x1B1410, 0xEAD9B5, 0x7B2A22])
        XCTAssertEqual(p.firelight, [0x140E0B, 0x8A4520, 0x6E5F45, 0x5A2018])
        XCTAssertEqual(p.hex(.slip, firelight: true), 0x6E5F45)
        XCTAssertEqual(p.hex(.red), 0x7B2A22)
        XCTAssertGreaterThan(p.contrast(.clay, .glaze, firelight: false), 3)
    }

    // MARK: Charts

    func testThereAreFourteenCharts() {
        XCTAssertEqual(style.ornaments.names, [
            "bull", "crown", "flower", "labyrinth", "loom", "owl", "pomegranate",
            "ship", "spider", "star", "sword", "thread", "torch", "wheat",
        ])
    }

    func testChartsFitInTheField() throws {
        for name in style.ornaments.names {
            let m = try XCTUnwrap(style.ornaments[name])
            XCTAssertLessThanOrEqual(m.height, 76, name)
            XCTAssertLessThanOrEqual(m.width, 80, name)
        }
    }
}
