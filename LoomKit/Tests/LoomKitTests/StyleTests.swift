import XCTest
@testable import LoomKit

final class StyleTests: XCTestCase {
    private let style = try! Style.greekBlackFigure()

    func testFriezeBandsCover178() {
        XCTAssertEqual(style.friezeBands.reduce(0) { $0 + $1.count }, 178)
        XCTAssertEqual(style.friezeBands.filter { $0.kind == .field }.map(\.count), [128])
        let fieldAt = style.friezeBands.prefix { $0.kind != .field }.reduce(0) { $0 + $1.count }
        XCTAssertEqual(fieldAt, 22)
        XCTAssertEqual(Layout.frieze.across, 178)
        XCTAssertEqual(Layout.frieze.picksPerScene, 236)
        XCTAssertEqual(Layout.frieze.flow, .right)
    }

    func testRegisterBorderIs24() {
        XCTAssertEqual(style.registerBorder.reduce(0) { $0 + $1.count }, 24)
        XCTAssertFalse(style.registerBorder.contains { $0.kind == .field })
        XCTAssertEqual(Layout.hanging.across, 240)
        XCTAssertEqual(Layout.hanging.picksPerScene, 152)
        XCTAssertEqual(Layout.hanging.flow, .down)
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

    func testOrnamentsAreBundled() {
        XCTAssertGreaterThanOrEqual(style.ornaments.names.count, 14)
    }

    // MARK: Palette

    func testGreekPaletteIsTheOneTheAppDraws() throws {
        let p = try Style.greekBlackFigure().palette
        XCTAssertEqual(p.day, [0xC2622D, 0x1B1410, 0xEAD9B5, 0x7B2A22])
        XCTAssertEqual(p.firelight, [0x140E0B, 0x8A4520, 0x6E5F45, 0x5A2018])
        XCTAssertEqual(p.hex(.slip, firelight: true), 0x6E5F45)
        XCTAssertEqual(p.hex(.red), 0x7B2A22)
        XCTAssertGreaterThan(p.contrast(.clay, .glaze, firelight: false), 3)
    }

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
