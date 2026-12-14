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
}
