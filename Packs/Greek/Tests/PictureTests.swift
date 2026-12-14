import Foundation
import LoomKit
import PreviewKit
import XCTest

final class PictureTests: XCTestCase {
    private let palette = try! Palette(day: [0x010203, 0x111213, 0x212223, 0x313233], firelight: [0xA1A2A3, 0xB1B2B3, 0xC1C2C3, 0xD1D2D3])

    private func panel() -> Panel {
        var panel = Panel(width: 2, height: 2, fill: .clay)
        panel[1, 0] = .glaze
        panel[0, 1] = .slip
        return panel
    }

    private func written(_ panel: Panel, _ name: String, scale: Int = 1, firelight: Bool = false) throws -> [UInt8] {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString)-\(name)")
        defer { try? FileManager.default.removeItem(at: file) }
        try PanelPicture(panel, palette: palette, firelight: firelight, scale: scale).write(to: file)
        return [UInt8](try Data(contentsOf: file))
    }

    private func number(_ bytes: [UInt8], at i: Int) -> Int { bytes[i..<(i + 4)].reduce(0) { $0 << 8 | Int($1) } }

    func testPNGHasSignatureAndSize() throws {
        let png = try written(panel(), "t.png")
        XCTAssertEqual(Array(png.prefix(8)), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
        XCTAssertEqual(String(decoding: png[12..<16], as: UTF8.self), "IHDR")
        XCTAssertEqual(number(png, at: 16), 2)
        XCTAssertEqual(number(png, at: 20), 2)
        XCTAssertEqual(Array(png[24..<29]), [8, 2, 0, 0, 0], "8 bits, RGB")
    }

    /// Unpacks the stored blocks by hand. Big enough to need more than one.
    func testPNGHoldsEveryPixel() throws {
        let scale = 100
        let png = try written(panel(), "t.png", scale: scale, firelight: true)
        var at = 8, packed: [UInt8] = [], kinds: [String] = []
        while at < png.count {
            let length = number(png, at: at), body = Array(png[(at + 4)..<(at + 8 + length)])
            XCTAssertEqual(number(png, at: at + 8 + length), Int(Checksum.crc32(body)))
            kinds.append(String(decoding: body.prefix(4), as: UTF8.self))
            if kinds.last == "IDAT" { packed += body.dropFirst(4) }
            at += 12 + length
        }
        XCTAssertEqual(kinds.first, "IHDR")
        XCTAssertEqual(kinds.last, "IEND")

        XCTAssertEqual((Int(packed[0]) << 8 | Int(packed[1])) % 31, 0, "the zlib header checks itself")
        var rows: [UInt8] = [], blocks = 0, last = false
        at = 2
        while !last {
            last = packed[at] == 1
            let length = Int(packed[at + 1]) | Int(packed[at + 2]) << 8
            XCTAssertEqual(Int(packed[at + 3]) | Int(packed[at + 4]) << 8, length ^ 0xFFFF)
            rows += packed[(at + 5)..<(at + 5 + length)]
            at += 5 + length
            blocks += 1
        }
        XCTAssertGreaterThan(blocks, 1)
        XCTAssertEqual(number(packed, at: at), Int(Checksum.adler32(rows)))

        let side = 2 * scale, stride = 1 + side * 3
        XCTAssertEqual(rows.count, stride * side)
        func pixel(_ x: Int, _ y: Int) -> [UInt8] { Array(rows[(y * stride + 1 + x * 3)...].prefix(3)) }
        XCTAssertEqual(pixel(0, 0), [0xA1, 0xA2, 0xA3])
        XCTAssertEqual(pixel(scale, 0), [0xB1, 0xB2, 0xB3])
        XCTAssertEqual(pixel(scale - 1, side - 1), [0xC1, 0xC2, 0xC3])
        XCTAssertEqual(pixel(side - 1, side - 1), [0xA1, 0xA2, 0xA3])
    }

    func testChecksums() {
        XCTAssertEqual(Checksum.crc32(Array("123456789".utf8)), 0xCBF4_3926)
        XCTAssertEqual(Checksum.adler32(Array("Wikipedia".utf8)), 0x11E6_0398)
    }

    func testAnyOtherEndingIsAPPM() throws {
        XCTAssertEqual(try written(panel(), "t.ppm"), Array("P6\n2 2\n255\n".utf8) + [1, 2, 3, 0x11, 0x12, 0x13, 0x21, 0x22, 0x23, 1, 2, 3])
    }
}
