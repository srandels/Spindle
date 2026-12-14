import CoreGraphics
import Foundation
import LoomKit

/// A whole cloth at one pixel a thread, for small pictures of finished work.
enum ClothImage {
    static func make(cloth: Cloth, layout: Layout, firelight: Bool = false) -> CGImage? {
        let picks = cloth.endPick - cloth.firstPick
        guard picks > 0 else { return nil }
        let width = layout == .hanging ? layout.across : picks
        let height = layout == .hanging ? picks : layout.across
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        var table: [[UInt8]] = []
        for thread in ThreadColor.allCases {
            let hex = Theme.hex(thread, firelight: firelight)
            table.append([UInt8((hex >> 16) & 0xFF), UInt8((hex >> 8) & 0xFF), UInt8(hex & 0xFF)])
        }
        for p in 0..<picks {
            for a in 0..<layout.across {
                let rgb = table[Int(cloth.color(pick: cloth.firstPick + p, at: a).rawValue)]
                let x = layout == .hanging ? a : p, y = layout == .hanging ? p : a
                let i = (y * width + x) * 4
                bytes[i] = rgb[0]
                bytes[i + 1] = rgb[1]
                bytes[i + 2] = rgb[2]
            }
        }
        guard let provider = CGDataProvider(data: Data(bytes) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }
}
