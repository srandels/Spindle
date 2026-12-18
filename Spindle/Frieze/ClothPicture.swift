import CoreGraphics
import Foundation
import LoomKit

/// A whole cloth as a picture to give away. It is far longer than it is wide,
/// so it is cut between scenes and the lengths are hung side by side.
enum ClothPicture {
    struct Plan {
        /// Which picks each length holds, counted from the cloth's first.
        let lengths: [Range<Int>]
        let layout: LoomKit.Layout
        /// In threads, margins and all.
        let width: Int
        let height: Int
        /// Pixels to a thread.
        let scale: Int

        /// Where a length's first thread goes, in threads from the top left.
        func origin(_ i: Int) -> (x: Int, y: Int) {
            let along = ClothPicture.margin, aside = ClothPicture.margin + i * (layout.across + ClothPicture.margin)
            return layout == .hanging ? (aside, along) : (along, aside)
        }
    }

    private static let margin = 16
    private static let longestSide = 4096
    /// Width over height to come near to: a little taller than wide.
    private static let shape = 0.8

    /// `longest` is the picture's longest side in pixels to come near to; it is
    /// never less than a pixel a thread.
    static func plan(picks: Int, layout: LoomKit.Layout, longest: Int = longestSide) -> Plan {
        let scene = layout.picksPerScene, scenes = max((picks + scene - 1) / scene, 1)
        func size(_ count: Int) -> (width: Int, height: Int) {
            let each = (scenes + count - 1) / count
            let along = min(each * scene, picks) + 2 * margin, aside = count * (layout.across + margin) + margin
            return layout == .hanging ? (aside, along) : (along, aside)
        }
        func miss(_ count: Int) -> Double {
            let s = size(count)
            return abs(log(Double(s.width) / Double(s.height) / shape))
        }
        let count = (1...scenes).min { miss($0) < miss($1) } ?? 1
        let each = (scenes + count - 1) / count * scene
        let lengths = stride(from: 0, to: max(picks, 1), by: each).map { $0..<min($0 + each, picks) }
        let (width, height) = size(lengths.count)
        return Plan(lengths: lengths, layout: layout, width: width, height: height, scale: max(longest / max(width, height), 1))
    }

    static func make(cloth: Cloth, layout: LoomKit.Layout, seed: UInt64, palette: Palette, firelight: Bool,
                     longest: Int = longestSide) -> CGImage? {
        guard cloth.endPick > cloth.firstPick else { return nil }
        let plan = plan(picks: cloth.endPick - cloth.firstPick, layout: layout, longest: longest), s = plan.scale
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: plan.width * s, height: plan.height * s, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue),
              let pixels = context.data else { return nil }
        // The kiln's dark, as behind every cloth in the app.
        context.setFillColor(red: 0x12 / 255, green: 0x0D / 255, blue: 0x0A / 255, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: plan.width * s, height: plan.height * s))
        let relief = Relief(layout: layout, seed: seed, palette: palette, firelight: firelight, pixelsPerThread: CGFloat(s))
        for (i, length) in plan.lengths.enumerated() {
            let at = plan.origin(i), hanging = layout == .hanging
            let width = (hanging ? layout.across : length.count) * s, height = (hanging ? length.count : layout.across) * s
            // A window onto the picture's own pixels, so that nothing is drawn twice or held beside it.
            guard let window = CGContext(data: pixels + at.y * s * context.bytesPerRow + at.x * s * 4, width: width, height: height, bitsPerComponent: 8,
                                         bytesPerRow: context.bytesPerRow, space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
            relief.draw(.init(x: 0, y: 0, width: width, height: height), start: cloth.firstPick + length.lowerBound, cloth: cloth, into: window)
        }
        return context.makeImage()
    }
}
