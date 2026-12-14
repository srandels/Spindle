import XCTest
@testable import LoomKit

final class StyleTests: XCTestCase {
    func testBandsCoverAllRowsOnce() throws {
        let style = try Style.greekBlackFigure()
        var next = 0
        for band in style.bands {
            XCTAssertEqual(band.firstRow, next)
            XCTAssertGreaterThan(band.rowCount, 0)
            next += band.rowCount
        }
        XCTAssertEqual(next, 130)
    }

    func testFieldIsEightyRows() throws {
        let style = try Style.greekBlackFigure()
        XCTAssertEqual(style.fieldRows, 22..<102)
        XCTAssertEqual(style.bands.filter { $0.kind == .field }.count, 1)
    }

    func testGroundRowAndAccent() throws {
        let style = try Style.greekBlackFigure()
        XCTAssertEqual(style.groundRow, 102)
        XCTAssertEqual(style.accentEvery, 4)
        XCTAssertEqual(style.id, "greek-black-figure")
    }

    func testEveryBundledMotifFitsField() throws {
        let style = try Style.greekBlackFigure()
        XCTAssertEqual(style.motifs.names.count, 14)
        for name in style.motifs.names {
            let motif = try XCTUnwrap(style.motifs[name])
            XCTAssertLessThanOrEqual(motif.height, style.fieldRows.count - 4, name)
        }
    }

    func testBorderTilesHaveBandHeights() throws {
        let style = try Style.greekBlackFigure()
        for mood in Mood.allCases {
            let borders = style.borderVariants(for: mood)
            XCTAssertEqual(borders.top.height, 14, mood.rawValue)
            XCTAssertEqual(borders.bottom.height, 12, mood.rawValue)
        }
    }

    func testBorderVariantsDifferForStorm() throws {
        let style = try Style.greekBlackFigure()
        XCTAssertNotEqual(style.borderVariants(for: .storm).top, style.borderVariants(for: .calm).top)
        XCTAssertNotEqual(style.borderVariants(for: .storm).bottom, style.borderVariants(for: .calm).bottom)
        XCTAssertEqual(style.borderVariants(for: .wonder).top, style.borderVariants(for: .calm).top)
    }

    func testDensityByMood() throws {
        let style = try Style.greekBlackFigure()
        XCTAssertEqual(style.density(for: .calm), 1.4)
        XCTAssertEqual(style.density(for: .wonder), 2.0)
        XCTAssertEqual(style.density(for: .storm), 3.0)
        XCTAssertEqual(style.density(for: .dark), 0.8)
    }

    func testMoodRoundTripsRawValue() {
        for mood in Mood.allCases {
            XCTAssertEqual(Mood(rawValue: mood.rawValue), mood)
        }
        XCTAssertNil(Mood(rawValue: "angry"))
    }
}
