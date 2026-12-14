import Foundation
import LoomKit

/// A panel as an image file, for looking at on a computer.
public struct PanelPicture {
    public let width: Int
    public let height: Int
    /// Red, green and blue for each pixel, row by row.
    private let rgb: [UInt8]

    /// `scale` is how many pixels wide and tall a thread is.
    public init(_ panel: Panel, palette: Palette, firelight: Bool = false, scale: Int = 1) {
        width = panel.width * scale
        height = panel.height * scale
        var rgb = [UInt8]()
        rgb.reserveCapacity(width * height * 3)
        for y in 0..<panel.height {
            var row = [UInt8]()
            row.reserveCapacity(width * 3)
            for x in 0..<panel.width {
                let hex = palette.hex(panel[x, y], firelight: firelight)
                for _ in 0..<scale { row += [UInt8(hex >> 16 & 0xFF), UInt8(hex >> 8 & 0xFF), UInt8(hex & 0xFF)] }
            }
            for _ in 0..<scale { rgb += row }
        }
        self.rgb = rgb
    }

    /// A PNG if the name ends in `.png`, otherwise a PPM.
    public func write(to file: URL) throws {
        try Data(file.pathExtension.lowercased() == "png" ? png() : ppm()).write(to: file)
    }

    func ppm() -> [UInt8] {
        Array("P6\n\(width) \(height)\n255\n".utf8) + rgb
    }

    /// 8-bit RGB, not compressed: a PNG is allowed to store its rows as they are.
    func png() -> [UInt8] {
        var rows = [UInt8]()
        rows.reserveCapacity((width * 3 + 1) * height)
        for y in 0..<height {
            rows.append(0)  // no filter
            rows += rgb[(y * width * 3)..<((y + 1) * width * 3)]
        }

        // The zlib wrapping: a header, stored blocks of at most 65,535 bytes, a checksum.
        var packed: [UInt8] = [0x78, 0x01]
        packed.reserveCapacity(rows.count + rows.count / 10_000 + 16)
        var at = 0
        repeat {
            let count = min(rows.count - at, 0xFFFF)
            packed += [at + count == rows.count ? 1 : 0, UInt8(count & 0xFF), UInt8(count >> 8), UInt8(~count & 0xFF), UInt8(~count >> 8 & 0xFF)]
            packed += rows[at..<(at + count)]
            at += count
        } while at < rows.count
        packed += bytes(Checksum.adler32(rows))

        return [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
            + chunk("IHDR", bytes(UInt32(width)) + bytes(UInt32(height)) + [8, 2, 0, 0, 0])
            + chunk("IDAT", packed)
            + chunk("IEND", [])
    }

    private func chunk(_ kind: String, _ body: [UInt8]) -> [UInt8] {
        let named = Array(kind.utf8) + body
        return bytes(UInt32(body.count)) + named + bytes(Checksum.crc32(named))
    }

    private func bytes(_ value: UInt32) -> [UInt8] {
        [UInt8(value >> 24), UInt8(value >> 16 & 0xFF), UInt8(value >> 8 & 0xFF), UInt8(value & 0xFF)]
    }
}

/// The two checksums a PNG carries.
public enum Checksum {
    private static let table: [UInt32] = (0..<256).map { n in
        (0..<8).reduce(UInt32(n)) { c, _ in c & 1 == 1 ? 0xEDB8_8320 ^ (c >> 1) : c >> 1 }
    }

    public static func crc32(_ bytes: [UInt8]) -> UInt32 {
        ~bytes.reduce(0xFFFF_FFFF) { c, byte in table[Int((c ^ UInt32(byte)) & 0xFF)] ^ (c >> 8) }
    }

    public static func adler32(_ bytes: [UInt8]) -> UInt32 {
        var a: UInt32 = 1, b: UInt32 = 0
        for byte in bytes {
            a = (a + UInt32(byte)) % 65_521
            b = (b + a) % 65_521
        }
        return b << 16 | a
    }
}
