import CoreGraphics
import Foundation
import LoomKit

/// Finished cloth, drawn once into images of 64 picks each and kept while it
/// is near the screen. The tile on the loom is added to pick by pick, never
/// drawn again, and tiles just out of sight are made ready in the background.
///
/// Raised thread takes longer to draw than a frame lasts, so it is always made
/// in the background. Until a tile's relief is ready the tile is shown flat,
/// which is quick. Nobody ever waits, and there is never a hole in the cloth.
///
/// Used from the main thread only.
final class TileCache {
    static let standardTilePicks = 64

    let tilePicks: Int
    let limit: Int
    /// The most bytes of pictures to hold, whatever the screen's size.
    let budget: Int

    private struct Tile {
        let image: CGImage
        let isRelief: Bool
        var bytes: Int { image.bytesPerRow * image.height }
    }

    /// The tile being woven: a canvas that keeps what is already drawn.
    private struct Loom {
        let index: Int
        let first: Int
        var end: Int
        /// Where raised thread stops. What was woven too fast to be drawn so at
        /// once lies flat from here to `end`, until it is made in the background.
        var reliefEnd: Int
        var context: CGContext
        var image: CGImage
        var isRelief: Bool { reliefEnd == end }
    }

    /// The most picks of raised thread to draw while the caller waits.
    private static let mostPicksAtOnce = 4

    private struct FigureKey: Hashable {
        let id: RegionID
        let woven: Int
        let slip: UInt32
    }

    /// Everything that changes how every tile looks.
    private struct Signature: Equatable, Sendable {
        let layout: Layout
        let seed: UInt64
        let palette: Palette
        let threadSize: CGFloat
        let scale: CGFloat
        let firelight: Bool

        var pixelsPerThread: CGFloat { max(threadSize * scale, 1) }
        var relief: Relief { Relief(layout: layout, seed: seed, palette: palette, firelight: firelight, pixelsPerThread: pixelsPerThread) }
    }

    private var tiles: [Int: Tile] = [:]
    private var loom: Loom?
    /// Relief being made for the tile on the loom.
    private var loomWork: Operation?
    private var figures: [FigureKey: CGImage] = [:]
    private var signature: Signature?
    /// Relief being made or waiting its turn. What is made by work no longer here is thrown away.
    private var pending: [Int: Operation] = [:]
    /// Flat tiles being made for just out of sight, so that a flick faster than
    /// the relief still comes to cloth that is there.
    private var pendingFlat: [Int: Operation] = [:]
    /// The tiles last said to be on screen, which are never let go.
    private(set) var visible: ClosedRange<Int>?
    /// What was on screen when the rest was let go: until that changes, nothing beside it is made.
    private var keptOnly: ClosedRange<Int>?
    /// Called when a tile's relief takes the place of its flat picture.
    var onArrival: (() -> Void)?

    /// Two at once: each needs room to work in, and the phone has other things to do.
    static let queue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "spindle.tiles"
        queue.maxConcurrentOperationCount = 2
        queue.qualityOfService = .userInitiated
        return queue
    }()

    /// Flat tiles are quick to draw, and never wait behind relief.
    private static let flatQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "spindle.tiles.flat"
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInitiated
        return queue
    }()

    init(tilePicks: Int = TileCache.standardTilePicks, limit: Int = 24, budget: Int = 64 << 20) {
        self.tilePicks = tilePicks
        self.limit = max(limit, 1)
        self.budget = budget
    }

    deinit {
        pending.values.forEach { $0.cancel() }
        pendingFlat.values.forEach { $0.cancel() }
        loomWork?.cancel()
    }

    var count: Int { tiles.count }
    var bytes: Int { tiles.values.reduce(0) { $0 + $1.bytes } }
    func isRelief(tile index: Int) -> Bool {
        if let tile = tiles[index] { return tile.isRelief }
        return loom?.index == index && loom?.isRelief == true
    }

    /// Whether every tile in `visible` that has been asked for is relief.
    func isReady(_ visible: ClosedRange<Int>) -> Bool {
        let held = visible.filter { tiles[$0] != nil || loom?.index == $0 }
        return !held.isEmpty && held.allSatisfy { isRelief(tile: $0) }
    }

    /// The image of a whole tile, or nil while any of its picks is unwoven or
    /// has been let go. Flat at first; its relief follows.
    func image(tile index: Int, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat, scale: CGFloat,
               firelight: Bool = false) -> CGImage? {
        guard index >= 0 else { return nil }
        check(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        let first = index * tilePicks
        guard cloth.firstPick <= first, cloth.endPick >= first + tilePicks else { return nil }
        if let held = tiles[index] { return held.image }
        let made: CGImage?
        var isRelief = false
        if let loom, loom.index == index, loom.first == first {
            // It was on the loom until now: finish it rather than begin again.
            made = weave(tile: index, from: first, to: first + tilePicks, cloth: cloth, layout: layout, seed: seed, palette: palette,
                         threadSize: threadSize, scale: scale, firelight: firelight)
            isRelief = self.loom?.isRelief ?? false
            leaveLoom()
        } else {
            made = TileCache.render(picks: first..<(first + tilePicks), cloth: cloth, layout: layout, seed: seed, palette: palette,
                                    threadSize: threadSize, scale: scale, firelight: firelight)
        }
        guard let made else { return nil }
        keep(Tile(image: made, isRelief: isRelief), index: index, near: index)
        if !isRelief { makeRelief(index, cloth: cloth, isSeen: true) }
        return made
    }

    /// The tile still on the loom, woven up to `endPick`. The image has the
    /// size of a whole tile; what lies beyond `endPick` is for the caller to
    /// clip away. `cloth` should go on for `Relief.reach` picks past `endPick`,
    /// if there is to be more, or the last threads will look as if it ended there.
    func partialImage(tile index: Int, endPick: Int, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat,
                      scale: CGFloat, firelight: Bool = false) -> CGImage? {
        check(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        let first = max(index * tilePicks, cloth.firstPick)
        let end = min(endPick, cloth.endPick, (index + 1) * tilePicks)
        guard index >= 0, end > first else { return nil }
        return weave(tile: index, from: first, to: end, cloth: cloth, layout: layout, seed: seed, palette: palette,
                     threadSize: threadSize, scale: scale, firelight: firelight)
    }

    /// Adds to the tile on the loom, or begins one. A few picks are drawn as
    /// raised thread at once; more are drawn flat, and their relief is made in
    /// the background.
    private func weave(tile index: Int, from first: Int, to end: Int, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette,
                       threadSize: CGFloat, scale: CGFloat, firelight: Bool) -> CGImage? {
        guard let look = signature else { return nil }
        let start = index * tilePicks
        var now: Loom
        if let loom, loom.index == index, loom.first == first, loom.end <= end + 1 {
            now = loom
        } else {
            leaveLoom()
            guard let context = TileCache.canvas(picks: tilePicks, layout: layout, threadSize: threadSize, scale: scale),
                  let blank = context.makeImage() else { return nil }
            now = Loom(index: index, first: first, end: first, reliefEnd: first, context: context, image: blank)
        }
        if now.end < end {
            if now.isRelief, end - now.end <= TileCache.mostPicksAtOnce {
                let part = TileCache.pixels(of: (now.end - start)..<(end - start), of: tilePicks, in: now.context, look: look)
                look.relief.draw(part, start: start, cloth: cloth, into: now.context)
                now.reliefEnd = end
            } else {
                TileCache.draw(picks: now.end..<end, tileStart: start, tileEnd: start + tilePicks, in: now.context, cloth: cloth, layout: layout,
                               seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
            }
            guard let image = now.context.makeImage() else { return nil }
            now.end = end
            now.image = image
        }
        loom = now
        if !now.isRelief, loomWork == nil { makeLoomRelief(now, cloth: cloth, look: look) }
        return now.image
    }

    /// The pixels these picks of a tile touch. The last pick goes on to the picture's end.
    private static func pixels(of picks: Range<Int>, of tilePicks: Int, in context: CGContext, look: Signature) -> Relief.PixelRect {
        let px = look.pixelsPerThread, length = look.layout == .hanging ? context.height : context.width
        let from = Int((CGFloat(picks.lowerBound) * px).rounded(.down))
        let to = picks.upperBound == tilePicks ? length : min(Int((CGFloat(picks.upperBound) * px).rounded(.up)), length)
        return look.layout == .hanging ? .init(x: 0, y: from, width: context.width, height: to - from)
            : .init(x: from, y: 0, width: to - from, height: context.height)
    }

    private func makeLoomRelief(_ loom: Loom, cloth: Cloth, look: Signature) {
        let start = loom.index * tilePicks, picks = tilePicks
        let work = BlockOperation()
        work.queuePriority = .veryHigh
        work.addExecutionBlock { [weak self, unowned work] in
            guard !work.isCancelled, let context = TileCache.canvas(picks: picks, layout: look.layout, threadSize: look.threadSize, scale: look.scale) else { return }
            let part = TileCache.pixels(of: (loom.first - start)..<(loom.end - start), of: picks, in: context, look: look)
            look.relief.draw(part, start: start, cloth: cloth, into: context)
            guard !work.isCancelled, let image = context.makeImage() else { return }
            DispatchQueue.main.async { [weak work] in
                guard let self, let work, self.loomWork === work else { return }
                self.loomWork = nil
                // What was woven meanwhile is added the next time the tile is asked for.
                self.loom = Loom(index: loom.index, first: loom.first, end: loom.end, reliefEnd: loom.end, context: context, image: image)
                self.onArrival?()
            }
        }
        loomWork = work
        TileCache.queue.addOperation(work)
    }

    private func leaveLoom() {
        loom = nil
        loomWork?.cancel()
        loomWork = nil
    }

    /// Makes the finished tiles on either side of `visible` ready, as many as
    /// there is room for, so that scrolling onto them costs nothing. Work for
    /// tiles that are no longer near is given up. Nothing past `woven` is made.
    func prepare(around visible: ClosedRange<Int>, cloth: Cloth, layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat,
                 scale: CGFloat, firelight: Bool, reach: Int = 4, woven: Int = .max) {
        check(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        self.visible = visible
        if keptOnly != visible { keptOnly = nil }
        let room = min(limit, budget / max(tileBytes, 1)) - visible.count
        let reach = keptOnly == nil ? max(min(reach, room / 2), 0) : 0
        let near = (visible.lowerBound - reach)...(visible.upperBound + reach)
        giveUp { !near.contains($0) }
        for index in visible where pending[index] != nil { pending[index]?.queuePriority = .veryHigh }
        trim(near: (visible.lowerBound + visible.upperBound) / 2)
        for index in visible where tiles[index]?.isRelief == false { makeRelief(index, cloth: cloth, isSeen: true) }
        guard reach > 0 else { return }
        for step in 1...reach {
            for index in [visible.lowerBound - step, visible.upperBound + step]
            where !isRelief(tile: index) && loom?.index != index && (index + 1) * tilePicks <= woven {
                makeFlat(index, cloth: cloth)
                makeRelief(index, cloth: cloth, isSeen: false)
            }
        }
    }

    /// Asks for a finished tile's relief, unless it has been asked for.
    private func makeRelief(_ index: Int, cloth: Cloth, isSeen: Bool) {
        let first = index * tilePicks, picks = tilePicks
        guard index >= 0, pending[index] == nil, let look = signature, cloth.firstPick <= first, cloth.endPick >= first + picks else { return }
        let work = BlockOperation()
        work.queuePriority = isSeen ? .veryHigh : .normal
        work.addExecutionBlock { [weak self, unowned work] in
            guard !work.isCancelled, let context = TileCache.canvas(picks: picks, layout: look.layout, threadSize: look.threadSize, scale: look.scale) else { return }
            look.relief.draw(.init(x: 0, y: 0, width: context.width, height: context.height), start: first, cloth: cloth, into: context)
            guard !work.isCancelled, let made = context.makeImage() else { return }
            DispatchQueue.main.async { [weak work] in
                guard let self, let work, self.pending[index] === work else { return }
                self.arrive(made, index: index)
            }
        }
        pending[index] = work
        TileCache.queue.addOperation(work)
    }

    private func makeFlat(_ index: Int, cloth: Cloth) {
        let first = index * tilePicks, picks = tilePicks
        guard index >= 0, tiles[index] == nil, pendingFlat[index] == nil, let look = signature,
              cloth.firstPick <= first, cloth.endPick >= first + picks else { return }
        let work = BlockOperation()
        work.addExecutionBlock { [weak self, unowned work] in
            guard !work.isCancelled,
                  let made = TileCache.render(picks: first..<(first + picks), cloth: cloth, layout: look.layout, seed: look.seed, palette: look.palette,
                                              threadSize: look.threadSize, scale: look.scale, firelight: look.firelight) else { return }
            DispatchQueue.main.async { [weak work] in
                guard let self, let work, self.pendingFlat[index] === work else { return }
                self.pendingFlat[index] = nil
                // It may have been needed, or its relief made, before this was ready.
                guard self.tiles[index] == nil else { return }
                self.keep(Tile(image: made, isRelief: false), index: index, near: self.visible.map { ($0.lowerBound + $0.upperBound) / 2 } ?? index)
            }
        }
        pendingFlat[index] = work
        TileCache.flatQueue.addOperation(work)
    }

    /// Stops making these tiles.
    private func giveUp(_ isUnwanted: (Int) -> Bool) {
        for index in pending.keys where isUnwanted(index) { pending.removeValue(forKey: index)?.cancel() }
        for index in pendingFlat.keys where isUnwanted(index) { pendingFlat.removeValue(forKey: index)?.cancel() }
    }

    private func arrive(_ image: CGImage, index: Int) {
        pending[index] = nil
        let wasShown = tiles[index] != nil
        keep(Tile(image: image, isRelief: true), index: index, near: visible.map { ($0.lowerBound + $0.upperBound) / 2 } ?? index)
        if wasShown { onArrival?() }
    }

    /// Lets go of everything that is not on screen, and makes none of it again
    /// until the cloth has moved, or `comeBack`.
    func letGo(except visible: ClosedRange<Int>) {
        keptOnly = visible
        for index in tiles.keys where !visible.contains(index) { tiles[index] = nil }
        giveUp { !visible.contains($0) }
        if let loom, !visible.contains(loom.index) { leaveLoom() }
        figures.removeAll()
    }

    /// There is room again: what is beside the screen may be made ready.
    func comeBack() { keptOnly = nil }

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
        startAfresh()
    }

    /// Drops the tile on the loom and everything being made.
    private func startAfresh() {
        leaveLoom()
        figures.removeAll()
        giveUp { _ in true }
    }

    /// What one tile takes in memory, as it is drawn now.
    private var tileBytes: Int {
        guard let signature else { return 0 }
        let size = TileCache.size(picks: tilePicks, layout: signature.layout, threadSize: signature.threadSize, scale: signature.scale)
        return size.width * 4 * size.height
    }

    private func keep(_ tile: Tile, index: Int, near centre: Int) {
        tiles[index] = tile
        trim(near: centre, keeping: index)
    }

    /// Lets go of the tiles furthest from what is being looked at, until the rest are within bounds.
    private func trim(near centre: Int, keeping kept: Int? = nil) {
        var held = bytes
        while tiles.count > limit || held > budget {
            let spare = tiles.keys.filter { $0 != kept && visible?.contains($0) != true }
            guard let furthest = spare.max(by: { abs($0 - centre) < abs($1 - centre) }) else { break }
            held -= tiles[furthest]?.bytes ?? 0
            tiles[furthest] = nil
            giveUp { $0 == furthest }
        }
    }

    private func check(layout: Layout, seed: UInt64, palette: Palette, threadSize: CGFloat, scale: CGFloat, firelight: Bool) {
        let now = Signature(layout: layout, seed: seed, palette: palette, threadSize: threadSize, scale: scale, firelight: firelight)
        if now != signature {
            tiles.removeAll()
            visible = nil
            startAfresh()
            signature = now
        }
    }

    private static func size(picks: Int, layout: Layout, threadSize: CGFloat, scale: CGFloat) -> (width: Int, height: Int) {
        let px = max(threadSize * scale, 1)
        // Up to a whole pixel, and one over: see `draw`.
        let along = Int((CGFloat(picks) * px).rounded(.up)) + 1, cross = Int((CGFloat(layout.across) * px).rounded())
        return layout == .hanging ? (cross, along) : (along, cross)
    }

    private static func canvas(picks: Int, layout: Layout, threadSize: CGFloat, scale: CGFloat) -> CGContext? {
        let (width, height) = size(picks: picks, layout: layout, threadSize: threadSize, scale: scale)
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
