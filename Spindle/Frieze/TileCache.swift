import CoreGraphics
import Foundation
import LoomKit

/// Finished cloth, drawn once into images of 64 picks each and kept while it
/// is near the screen. The tile on the loom is added to pick by pick, never
/// drawn again, and tiles just out of sight are made ready in the background.
final class TileCache {
    static let standardTilePicks = 64

    let tilePicks: Int
    let limit: Int

    /// The tile being woven: a canvas that keeps what is already drawn.
    private struct Loom {
        let index: Int
        let first: Int
        var end: Int
        let context: CGContext
        var image: CGImage
    }

    private struct FigureKey: Hashable {
        let id: RegionID
        let woven: Int
        let slip: UInt32
    }

    /// Everything that changes how every tile looks.
    private struct Signature: Equatable {
        let layout: Layout
        let seed: UInt64
        let palette: Palette
        let threadSize: CGFloat
        let scale: CGFloat
        let firelight: Bool
    }

    private var tiles: [Int: CGImage] = [:]
    private var loom: Loom?
    private var figures: [FigureKey: CGImage] = [:]
    private var signature: Signature?
    private var pending: Set<Int> = []
    /// Changes whenever the tiles are thrown away, so that late work is ignored.
    private var generation = 0

    private static let queue = DispatchQueue(label: "spindle.tiles", qos: .userInitiated)

    init(tilePicks: Int = TileCache.standardTilePicks, limit: Int = 24) {
        self.tilePicks = tilePicks
        self.limit = max(limit, 1)
    }

    var count: Int { tiles.count }

    /// The image of a whole tile, or nil while any of its picks is unwoven or
    /// has been let go.
    func image(tile index: Int, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat, scale: CGFloat,
               firelight: Bool = false) -> CGImage? {
        guard index >= 0 else { return nil }
        check(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        let first = index * tilePicks
        guard cloth.firstPick <= first, cloth.endPick >= first + tilePicks else { return nil }
        if let cached = tiles[index] { return cached }
        let made: CGImage?
        if let loom, loom.index == index, loom.first == first {
            // It was on the loom until now: finish it rather than begin again.
            made = weave(tile: index, from: first, to: first + tilePicks, cloth: cloth, layout: layout, seed: seed, palette: palette,
                         threadSize: threadSize, scale: scale, firelight: firelight)
            self.loom = nil
        } else {
            made = TileCache.render(picks: first..<(first + tilePicks), cloth: cloth, layout: layout, seed: seed, palette: palette,
                                    threadSize: threadSize, scale: scale, firelight: firelight)
        }
        guard let made else { return nil }
        keep(made, index: index, near: index)
        return made
    }

    /// The tile still on the loom, woven up to `endPick`. The image has the
    /// size of a whole tile; what lies beyond `endPick` is not drawn and is for
    /// the caller to clip away.
    func partialImage(tile index: Int, endPick: Int, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat,
                      scale: CGFloat, firelight: Bool = false) -> CGImage? {
        check(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        let first = max(index * tilePicks, cloth.firstPick)
        let end = min(endPick, cloth.endPick, (index + 1) * tilePicks)
        guard index >= 0, end > first else { return nil }
        return weave(tile: index, from: first, to: end, cloth: cloth, layout: layout, seed: seed, palette: palette,
                     threadSize: threadSize, scale: scale, firelight: firelight)
    }

    private func weave(tile index: Int, from first: Int, to end: Int, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette,
                       threadSize: CGFloat, scale: CGFloat, firelight: Bool) -> CGImage? {
        let start = index * tilePicks
        if var loom, loom.index == index, loom.first == first, loom.end <= end {
            if loom.end < end {
                TileCache.draw(picks: loom.end..<end, tileStart: start, tileEnd: start + tilePicks, in: loom.context, cloth: cloth, layout: layout, seed: seed, palette: palette,
                               threadSize: threadSize, scale: scale, firelight: firelight)
                guard let image = loom.context.makeImage() else { return nil }
                loom.end = end
                loom.image = image
                self.loom = loom
            }
            return loom.image
        }
        guard let context = TileCache.canvas(picks: tilePicks, layout: layout, threadSize: threadSize, scale: scale) else { return nil }
        TileCache.draw(picks: first..<end, tileStart: start, tileEnd: start + tilePicks, in: context, cloth: cloth, layout: layout, seed: seed, palette: palette,
                       threadSize: threadSize, scale: scale, firelight: firelight)
        guard let image = context.makeImage() else { return nil }
        loom = Loom(index: index, first: first, end: end, context: context, image: image)
        return image
    }

    /// Makes the finished tiles on either side of `visible` ready, away from
    /// the main thread, so that scrolling onto them costs nothing.
    func prepare(around visible: ClosedRange<Int>, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat,
                 scale: CGFloat, firelight: Bool, reach: Int = 4) {
        guard visible.count + 2 * reach <= limit else { return }
        let middle = (visible.lowerBound + visible.upperBound) / 2
        for step in 1...reach {
            for index in [visible.lowerBound - step, visible.upperBound + step] {
                let first = index * tilePicks
                guard index >= 0, tiles[index] == nil, !pending.contains(index), loom?.index != index,
                      cloth.firstPick <= first, cloth.endPick >= first + tilePicks else { continue }
                pending.insert(index)
                let asked = generation, picks = first..<(first + tilePicks)
                TileCache.queue.async { [weak self] in
                    let made = TileCache.render(picks: picks, cloth: cloth, layout: layout, seed: seed, palette: palette,
                                                threadSize: threadSize, scale: scale, firelight: firelight)
                    DispatchQueue.main.async {
                        guard let self, self.generation == asked else { return }
                        self.pending.remove(index)
                        if let made, self.tiles[index] == nil { self.keep(made, index: index, near: middle) }
                    }
                }
            }
        }
    }

    /// The shape of one figure, one pixel a thread: its own threads are slip
    /// and the ground is clear. Only what has been woven is there.
    func figure(_ id: RegionID, region: Region, cloth: Cloth, layout: Layout, palette: Palette, woven: Int) -> CGImage? {
        let start = layout == .hanging ? region.y : region.x
        let length = layout == .hanging ? region.height : region.width
        let end = min(max(woven, start), start + length)
        let slip = palette.hex(.slip)
        let key = FigureKey(id: id, woven: end, slip: slip)
        if let known = figures[key] { return known }
        guard region.width > 0, region.height > 0, end > start else { return nil }
        var bytes = [UInt8](repeating: 0, count: region.width * region.height * 4)
        for pick in max(start, cloth.firstPick)..<max(end, cloth.firstPick) where pick < cloth.endPick {
            let across = layout == .hanging ? region.x..<(region.x + region.width) : region.y..<(region.y + region.height)
            for at in across where at >= 0 && at < cloth.across && cloth.color(pick: pick, at: at) != .clay {
                let x = layout == .hanging ? at - region.x : pick - start
                let y = layout == .hanging ? pick - start : at - region.y
                let i = (y * region.width + x) * 4
                bytes[i] = UInt8((slip >> 16) & 0xFF)
                bytes[i + 1] = UInt8((slip >> 8) & 0xFF)
                bytes[i + 2] = UInt8(slip & 0xFF)
                bytes[i + 3] = 255
            }
        }
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let made = CGImage(width: region.width, height: region.height, bitsPerComponent: 8, bitsPerPixel: 32,
                                 bytesPerRow: region.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                 provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent) else { return nil }
        if figures.count > 12 { figures.removeAll() }
        figures[key] = made
        return made
    }

    /// Forgets every tile that includes `pick` or anything after it.
    func invalidate(from pick: Int) {
        for index in tiles.keys where (index + 1) * tilePicks > pick { tiles[index] = nil }
        loom = nil
        figures.removeAll()
        pending.removeAll()
        generation += 1
    }

    private func keep(_ image: CGImage, index: Int, near centre: Int) {
        tiles[index] = image
        while tiles.count > limit {
            // Let go of the tile furthest from what is being looked at.
            guard let furthest = tiles.keys.max(by: { abs($0 - centre) < abs($1 - centre) }), furthest != index else { break }
            tiles[furthest] = nil
        }
    }

    private func check(layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat, scale: CGFloat, firelight: Bool) {
        let now = Signature(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        if now != signature {
            tiles.removeAll()
            loom = nil
            figures.removeAll()
            pending.removeAll()
            generation += 1
            signature = now
        }
    }

    private static func canvas(picks: Int, layout: Layout, threadSize: CGFloat, scale: CGFloat) -> CGContext? {
        let px = max(threadSize * scale, 1)
        // Up to a whole pixel, and one over: see `draw`.
        let along = Int((CGFloat(picks) * px).rounded(.up)) + 1
        let cross = Int((CGFloat(layout.across) * px).rounded())
        let width = layout == .hanging ? cross : along
        let height = layout == .hanging ? along : cross
        guard width > 0, height > 0,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        // Work with y running down, like the cloth.
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        return context
    }

    static func render(picks: Range<Int>, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat, scale: CGFloat,
                       firelight: Bool) -> CGImage? {
        guard let context = canvas(picks: picks.count, layout: layout, threadSize: threadSize, scale: scale) else { return nil }
        draw(picks: picks, tileStart: picks.lowerBound, tileEnd: picks.upperBound, in: context, cloth: cloth, layout: layout, seed: seed, palette: palette,
             threadSize: threadSize, scale: scale, firelight: firelight)
        return context.makeImage()
    }

    /// Draws picks as threads: each a block of its colour, set very slightly
    /// off true, with a shadow under its lower and right edges.
    ///
    /// The last pick of a tile is drawn a little long. Threads are rarely a
    /// whole number of pixels, and this is what hides the join with the next tile.
    private static func draw(picks: Range<Int>, tileStart: Int, tileEnd: Int, in context: CGContext, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette,
                             threadSize: CGFloat, scale: CGFloat, firelight: Bool) {
        let px = max(threadSize * scale, 1)
        let inset: CGFloat = px >= 3 ? 1 : 0
        let colours = ThreadColor.allCases
        var shadows = [[CGRect]](repeating: [], count: colours.count)
        var threads = shadows
        // One look at each thread, then one fill for each colour.
        for pick in picks {
            let a = CGFloat(pick - tileStart) * px
            let long = pick == tileEnd - 1 ? px + 2 : px
            for at in 0..<layout.across {
                let c = CGFloat(at) * px
                let slot = Int(cloth.color(pick: pick, at: at).rawValue)
                shadows[slot].append(layout == .hanging ? CGRect(x: c, y: a, width: px, height: long) : CGRect(x: a, y: c, width: long, height: px))
                if px >= 2 {
                    let offset = threadOffset(pick: pick, at: at, seed: seed)
                    let a = a + CGFloat(offset.along) * px, c = c + CGFloat(offset.across) * px
                    let side = px - inset
                    threads[slot].append(layout == .hanging ? CGRect(x: c, y: a, width: side, height: side) : CGRect(x: a, y: c, width: side, height: side))
                }
            }
        }
        // The shadow layer: every thread, true to the grid, a little darker.
        // Then the threads themselves, each a hair off true.
        for (layer, shade) in [(shadows, 0.8), (threads, 1.0)] {
            for thread in colours where !layer[Int(thread.rawValue)].isEmpty {
                let hex = palette.hex(thread, firelight: firelight)
                context.setFillColor(red: CGFloat((hex >> 16) & 0xFF) / 255 * shade, green: CGFloat((hex >> 8) & 0xFF) / 255 * shade,
                                     blue: CGFloat(hex & 0xFF) / 255 * shade, alpha: 1)
                context.fill(layer[Int(thread.rawValue)])
            }
        }
    }
}
