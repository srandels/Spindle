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

    static func plan(picks: Int, layout: LoomKit.Layout) -> Plan {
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
        return Plan(lengths: lengths, layout: layout, width: width, height: height, scale: max(longestSide / max(width, height), 1))
    }

    static func make(cloth: Cloth, layout: LoomKit.Layout, palette: Palette, firelight: Bool) -> CGImage? {
        guard let whole = ClothImage.make(cloth: cloth, layout: layout, palette: palette, firelight: firelight) else { return nil }
        let plan = plan(picks: cloth.endPick - cloth.firstPick, layout: layout), s = plan.scale
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: plan.width * s, height: plan.height * s, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        // The kiln's dark, as behind every cloth in the app.
        context.setFillColor(red: 0x12 / 255, green: 0x0D / 255, blue: 0x0A / 255, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: plan.width * s, height: plan.height * s))
        context.interpolationQuality = .none
        for (i, length) in plan.lengths.enumerated() {
            let part = layout == .hanging ? CGRect(x: 0, y: length.lowerBound, width: layout.across, height: length.count)
                                          : CGRect(x: length.lowerBound, y: 0, width: length.count, height: layout.across)
            guard let cut = whole.cropping(to: part) else { return nil }
            let at = plan.origin(i)
            // A context counts up from the bottom.
            context.draw(cut, in: CGRect(x: at.x * s, y: (plan.height - at.y - cut.height) * s, width: cut.width * s, height: cut.height * s))
        }
        return context.makeImage()
    }
}
