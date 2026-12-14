import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import LoomKit

/// A whole cloth at one pixel a thread, for small pictures of finished work.
enum ClothImage {
    static func make(cloth: Cloth, layout: Layout, palette: Palette, firelight: Bool = false) -> CGImage? {
        let picks = cloth.endPick - cloth.firstPick
        guard picks > 0 else { return nil }
        let width = layout == .hanging ? layout.across : picks
        let height = layout == .hanging ? picks : layout.across
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        var table: [[UInt8]] = []
        for thread in ThreadColor.allCases {
            let hex = palette.hex(thread, firelight: firelight)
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

    /// A small PNG of the whole cloth by daylight, at one pixel for every
    /// `threadsPerPixel` threads, to be kept beside a saved cloth.
    static func thumbnail(cloth: Cloth, layout: Layout, palette: Palette, threadsPerPixel: Int = 2) -> Data? {
        guard let full = make(cloth: cloth, layout: layout, palette: palette) else { return nil }
        let width = max(full.width / max(threadsPerPixel, 1), 1), height = max(full.height / max(threadsPerPixel, 1), 1)
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        context.interpolationQuality = .high
        context.draw(full, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let small = context.makeImage() else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, small, nil)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }

    /// Reads back a stored thumbnail.
    static func image(fromThumbnail data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
}
