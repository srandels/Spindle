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

    /// A PNG of the cloth's first `picks` picks by daylight, a pixel a thread,
    /// to be kept beside a saved cloth.
    static func thumbnail(cloth: Cloth, layout: Layout, palette: Palette, picks: Int) -> Data? {
        guard let full = make(cloth: cloth, layout: layout, palette: palette) else { return nil }
        let part = layout == .hanging ? CGRect(x: 0, y: 0, width: full.width, height: min(picks, full.height))
                                      : CGRect(x: 0, y: 0, width: min(picks, full.width), height: full.height)
        return full.cropping(to: part).flatMap(png)
    }

    static func png(_ image: CGImage) -> Data? { encode(image, as: .png) }

    /// Raised thread has too many shades for a PNG to stay small.
    static func jpeg(_ image: CGImage, quality: Double) -> Data? {
        encode(image, as: .jpeg, options: [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
    }

    private static func encode(_ image: CGImage, as type: UTType, options: CFDictionary? = nil) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, options)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }

    /// A stored thumbnail's size in pixels, without unpacking it. Nil if it cannot be read.
    static func size(ofThumbnail data: Data) -> CGSize? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let about = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = about[kCGImagePropertyPixelWidth] as? Int, let height = about[kCGImagePropertyPixelHeight] as? Int else { return nil }
        return CGSize(width: width, height: height)
    }

    /// Reads back a stored thumbnail.
    static func image(fromThumbnail data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
}
