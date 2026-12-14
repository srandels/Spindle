import CoreGraphics
import LoomKit

/// Finished cloth, drawn once into images of 64 picks each and kept while it
/// is near the screen.
final class TileCache {
    let tilePicks: Int
    let limit: Int

    private struct Key: Hashable {
        let index: Int
        let endPick: Int
    }

    private var tiles: [Int: CGImage] = [:]
    private var partial: (key: Key, image: CGImage)?
    private var signature: [Double] = []

    init(tilePicks: Int = 64, limit: Int = 24) {
        self.tilePicks = tilePicks
        self.limit = max(limit, 1)
    }

    var count: Int { tiles.count }

    /// The image of a whole tile, or nil while any of its picks is unwoven or
    /// has been let go.
    func image(tile index: Int, cloth: Cloth, layout: Layout, seed: UInt64, threadSize: CGFloat, scale: CGFloat,
               firelight: Bool = false) -> CGImage? {
        guard index >= 0 else { return nil }
        check(layout: layout, seed: seed, threadSize: threadSize, scale: scale, firelight: firelight)
        let first = index * tilePicks
        guard cloth.firstPick <= first, cloth.endPick >= first + tilePicks else { return nil }
        if let cached = tiles[index] { return cached }
        guard let made = TileCache.render(picks: first..<(first + tilePicks), cloth: cloth, layout: layout, seed: seed,
                                          threadSize: threadSize, scale: scale, firelight: firelight) else { return nil }
        tiles[index] = made
        while tiles.count > limit {
            // Let go of the tile furthest from the one just asked for.
            guard let furthest = tiles.keys.max(by: { abs($0 - index) < abs($1 - index) }), furthest != index else { break }
            tiles[furthest] = nil
        }
        return made
    }

    /// The image of the woven part of the tile still on the loom: picks from
    /// the tile's start up to `endPick`. Redrawn only when a pick is added.
    func partialImage(tile index: Int, endPick: Int, cloth: Cloth, layout: Layout, seed: UInt64, threadSize: CGFloat,
                      scale: CGFloat, firelight: Bool = false) -> CGImage? {
        check(layout: layout, seed: seed, threadSize: threadSize, scale: scale, firelight: firelight)
        let first = max(index * tilePicks, cloth.firstPick)
        let end = min(endPick, cloth.endPick, (index + 1) * tilePicks)
        guard index >= 0, end > first else { return nil }
        let key = Key(index: index, endPick: end)
        if let partial, partial.key == key { return partial.image }
        guard let made = TileCache.render(picks: first..<end, cloth: cloth, layout: layout, seed: seed,
                                          threadSize: threadSize, scale: scale, firelight: firelight) else { return nil }
        partial = (key, made)
        return made
    }

    /// Forgets every tile that includes `pick` or anything after it.
    func invalidate(from pick: Int) {
        for index in tiles.keys where (index + 1) * tilePicks > pick { tiles[index] = nil }
        partial = nil
    }

    private func check(layout: Layout, seed: UInt64, threadSize: CGFloat, scale: CGFloat, firelight: Bool) {
        let now = [layout == .hanging ? 0 : 1, Double(seed % 1_000_003), Double(threadSize), Double(scale), firelight ? 1 : 0]
        if now != signature {
            tiles.removeAll()
            partial = nil
            signature = now
        }
    }

    /// Draws picks as threads: each a block of its colour, set very slightly
    /// off true, with a shadow under its lower and right edges.
    static func render(picks: Range<Int>, cloth: Cloth, layout: Layout, seed: UInt64, threadSize: CGFloat, scale: CGFloat,
                       firelight: Bool) -> CGImage? {
        let across = layout.across
        let px = max(threadSize * scale, 1)
        let along = Int((CGFloat(picks.count) * px).rounded())
        let cross = Int((CGFloat(across) * px).rounded())
        let width = layout == .hanging ? cross : along
        let height = layout == .hanging ? along : cross
        guard width > 0, height > 0,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        // Work with y running down, like the cloth.
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)

        func components(_ thread: ThreadColor, shade: CGFloat) -> (CGFloat, CGFloat, CGFloat) {
            let hex = Theme.hex(thread, firelight: firelight)
            return (CGFloat((hex >> 16) & 0xFF) / 255 * shade, CGFloat((hex >> 8) & 0xFF) / 255 * shade, CGFloat(hex & 0xFF) / 255 * shade)
        }
        func rect(pick: Int, at: Int, dAlong: CGFloat, dAcross: CGFloat, inset: CGFloat) -> CGRect {
            let a = CGFloat(pick - picks.lowerBound) * px + dAlong
            let c = CGFloat(at) * px + dAcross
            return layout == .hanging ? CGRect(x: c, y: a, width: px - inset, height: px - inset)
                                      : CGRect(x: a, y: c, width: px - inset, height: px - inset)
        }

        // The shadow layer: every thread, true to the grid, a little darker.
        for thread in ThreadColor.allCases {
            let (r, g, b) = components(thread, shade: 0.8)
            context.setFillColor(red: r, green: g, blue: b, alpha: 1)
            for pick in picks {
                for at in 0..<across where cloth.color(pick: pick, at: at) == thread {
                    context.fill(rect(pick: pick, at: at, dAlong: 0, dAcross: 0, inset: 0))
                }
            }
        }
        // The threads themselves, each a hair off true.
        let inset: CGFloat = px >= 3 ? 1 : 0
        if px >= 2 {
            for thread in ThreadColor.allCases {
                let (r, g, b) = components(thread, shade: 1)
                context.setFillColor(red: r, green: g, blue: b, alpha: 1)
                for pick in picks {
                    for at in 0..<across where cloth.color(pick: pick, at: at) == thread {
                        let offset = threadOffset(pick: pick, at: at, seed: seed)
                        context.fill(rect(pick: pick, at: at, dAlong: CGFloat(offset.along) * px, dAcross: CGFloat(offset.across) * px, inset: inset))
                    }
                }
            }
        }
        return context.makeImage()
    }
}
