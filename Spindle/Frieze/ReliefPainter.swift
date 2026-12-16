import CoreGraphics
import Foundation
import LoomKit

/// Turns strands into lit pixels: lays them in a map of heights, then lights
/// it from the upper left.
///
/// It works in bands a few threads high and uses the same memory for each, so
/// a large picture takes no more room than a small one.
struct ReliefPainter {
    /// The most that the map of heights may take.
    private static let mostBandBytes = 11 << 20
    /// How far up and to the left something can throw its shadow from, in threads.
    private static let shadowReach = 2.5
    private static let light = SIMD3<Float>(-0.50, -0.62, 0.60) / Float(0.9944).squareRoot()
    /// Which way a strand must run to shine: along neither the light nor the eye.
    private static let gleam = SIMD2<Float>(-0.30, -0.36)

    /// Its colour, as light, and how much it shines.
    private typealias Paint = SIMD4<Float16>
    private static let bytesPerPixel = MemoryLayout<Float>.stride + MemoryLayout<SIMD4<Float16>>.stride

    /// Where each working pixel along one side of the picture lies.
    private struct Axis {
        /// The first pixel.
        let first: Int
        /// The thread it is in, across or along from the picture's start, and where in that thread.
        var cell: [Int] = []
        var within: [Float] = []

        init(_ range: Range<Int>, size: Double) {
            first = range.lowerBound
            for i in range {
                let k = ((Double(i) + 0.5) / size).rounded(.down)
                cell.append(Int(k))
                within.append(Float((Double(i) + 0.5 - k * size) / size))
            }
        }
    }

    /// Slow chance over the picture, looked up rather than worked out for each pixel.
    private struct Drift {
        private let table: [Float]
        private let width: Int
        private var across: [(Int, Float)] = []
        private var along: [(Int, Float)] = []

        init(_ relief: Relief, across a: Axis, by fa: Double, from offset: Double, along p: Axis, start: Int, by fp: Double) {
            let x = zip(a.cell, a.within).map { (Double($0) + Double($1)) * fa + offset }
            let y = zip(p.cell, p.within).map { (Double($0 + start) + Double($1)) * fp }
            let x0 = Int(x[0].rounded(.down)), x1 = Int(x[x.count - 1].rounded(.down)) + 1
            let y0 = Int(y[0].rounded(.down)), y1 = Int(y[y.count - 1].rounded(.down)) + 1
            let w = x1 - x0 + 1
            width = w
            table = (y0...y1).flatMap { j in (x0...x1).map { relief.chance($0, j) } }
            across = x.map { v in let i = v.rounded(.down); return (Int(i) - x0, smooth(Float(v - i))) }
            along = y.map { v in let i = v.rounded(.down); return ((Int(i) - y0) * w, smooth(Float(v - i))) }
        }

        func at(_ a: Int, _ p: Int) -> Float {
            let (i, f) = across[a], (j, g) = along[p], o = i + j
            return (table[o] * (1 - f) + table[o + 1] * f) * (1 - g) + (table[o + width] * (1 - f) + table[o + width + 1] * f) * g
        }
    }

    private let relief: Relief
    private let threads: Threads
    private let start: Int
    private let part: Relief.PixelRect
    private let hanging: Bool
    /// Working pixels to a picture's pixel, each way.
    private let fine: Int
    /// Working pixels to a thread.
    private let size: Double
    /// Every working pixel of the part and of what can reach into it.
    private let xs: Range<Int>
    private let ys: Range<Int>
    private let columns: Axis
    private let rows: Axis
    private let wavers: Drift
    private let drifts: Drift
    private let streaks: Drift
    private let lots: [Float]
    private let ground: [SIMD3<Float>]

    static func fineness(_ pixelsPerThread: CGFloat) -> Int { max(2, Int((8 / pixelsPerThread).rounded(.up))) }

    private static func margin(_ size: Double) -> Int { Int((shadowReach * size).rounded(.up)) + 1 }

    private static func bandRows(columns: Int, fine: Int, margin: Int) -> Int {
        max(mostBandBytes / (columns * bytesPerPixel), margin + 1 + fine)
    }

    static func bandBytes(width: Int, pixelsPerThread: CGFloat) -> Int {
        let fine = fineness(pixelsPerThread), margin = margin(Double(pixelsPerThread) * Double(fine)), columns = width * fine + margin + 1
        return bandRows(columns: columns, fine: fine, margin: margin) * columns * bytesPerPixel
    }

    init(relief: Relief, threads: Threads, start: Int, part: Relief.PixelRect) {
        self.relief = relief
        self.threads = threads
        self.start = start
        self.part = part
        hanging = relief.layout == .hanging
        fine = ReliefPainter.fineness(relief.pixelsPerThread)
        size = Double(relief.pixelsPerThread) * Double(fine)
        let margin = ReliefPainter.margin(size)
        xs = (part.x * fine - margin)..<((part.x + part.width) * fine + 1)
        ys = (part.y * fine - margin)..<((part.y + part.height) * fine + 1)
        columns = Axis(xs, size: size)
        rows = Axis(ys, size: size)
        let across = hanging ? columns : rows, along = hanging ? rows : columns
        wavers = Drift(relief, across: across, by: 0.5, from: 0, along: along, start: start, by: 0.12)
        drifts = Drift(relief, across: across, by: 0.12, from: 9, along: along, start: start, by: 0.5)
        streaks = Drift(relief, across: across, by: 0.035, from: 3, along: along, start: start, by: 1.1)
        // Pairs of threads dyed alike, one pick at a time.
        lots = threads.picks.flatMap { pick in (0...(threads.across / 2)).map { relief.chance($0, pick) } }
        ground = ThreadColor.allCases.map { linear(relief.palette.hex($0, firelight: relief.firelight)) }
    }

    func paint(_ strands: [Strand], into bytes: UnsafeMutablePointer<UInt8>, bytesPerRow: Int) {
        let width = xs.count, margin = ReliefPainter.margin(size)
        let held = min(ReliefPainter.bandRows(columns: width, fine: fine, margin: margin), ys.count)
        let heights = UnsafeMutablePointer<Float>.allocate(capacity: width * held), paints = UnsafeMutablePointer<Paint>.allocate(capacity: width * held)
        defer {
            heights.deallocate()
            paints.deallocate()
        }
        // The rows held now, and the next of the picture's rows to light.
        var top = ys.lowerBound, bottom = ys.lowerBound, next = part.y
        while next < part.y + part.height {
            // What the next rows need from these is moved up, not drawn again.
            let keepFrom = min(max(next * fine - margin, top), bottom)
            if keepFrom > top {
                heights.update(from: heights + (keepFrom - top) * width, count: (bottom - keepFrom) * width)
                paints.update(from: paints + (keepFrom - top) * width, count: (bottom - keepFrom) * width)
                top = keepFrom
            }
            let new = bottom..<min(top + held, ys.upperBound)
            let h = heights - top * width - xs.lowerBound, c = paints - top * width - xs.lowerBound
            for y in new { layGround(y, h + y * width, c + y * width) }
            for strand in strands { lay(strand, rows: new, h, c, width: width) }
            bottom = new.upperBound
            while next < part.y + part.height, (next + 1) * fine + 1 <= bottom {
                light(next, h, c, width: width, into: bytes + next * bytesPerRow)
                next += 1
            }
        }
    }

    // MARK: Laying

    /// How much thread running this way on the screen shines.
    private func shine(_ way: SIMD2<Float>) -> Float {
        let along = (way * ReliefPainter.gleam).sum(), across = max(1 - along * along, 0), p2 = across * across, p4 = p2 * p2
        return p4 * p4 * p2
    }

    /// cos(πx) for x between -½ and ½.
    private func arch(_ x: Float) -> Float {
        let s = x * x
        return 1 + s * (-4.93480 + s * (4.05871 + s * (-1.33526 + s * 0.23533)))
    }

    /// One row of the ground, an over-and-under weave with streaks where the
    /// dye lot changes. Under raised thread it is dark and flat.
    private func layGround(_ y: Int, _ heights: UnsafeMutablePointer<Float>, _ paints: UnsafeMutablePointer<Paint>) {
        let row = y - ys.lowerBound, pairs = threads.across / 2 + 1
        let weft = shine(hanging ? SIMD2(1, 0) : SIMD2(0, 1)) * 0.15, warp = shine(hanging ? SIMD2(0, 1) : SIMD2(1, 0)) * 0.15
        for x in xs {
            let column = x - xs.lowerBound
            let a = hanging ? column : row, p = hanging ? row : column
            let at = hanging ? columns.cell[column] : rows.cell[row], pick = (hanging ? rows.cell[row] : columns.cell[column]) + start
            guard at >= 0 else {
                heights[x] = 0
                paints[x] = .zero
                continue
            }
            let slot = Int(threads.colour(at, pick))
            guard slot == 0 else {
                heights[x] = 0.35
                paints[x] = Paint(SIMD4(ground[slot] * 0.55, 0))
                continue
            }
            var u = (hanging ? columns.within[column] : rows.within[row]) + (wavers.at(a, p) - 0.5) * 0.35
            var v = (hanging ? rows.within[row] : columns.within[column]) + (drifts.at(a, p) - 0.5) * 0.45
            let i = u.rounded(.down), j = v.rounded(.down)
            u -= i + 0.5
            v -= j + 0.5
            let warpAt = at + Int(i), weftAt = pick + Int(j)
            let isOver = (warpAt + weftAt) & 1 == 0, across = isOver ? v : u, along = isOver ? u : v
            let lot = lots[(weftAt - threads.picks.lowerBound) * pairs + min(max(warpAt, 0) / 2, pairs - 1)]
            let streak = 0.86 + 0.2 * streaks.at(a, p) + 0.12 * (lot - 0.5)
            heights[x] = 0.42 * max(0, 1 - 3.68 * across * across).squareRoot() * (0.55 + 0.45 * arch(along))
            paints[x] = Paint(SIMD4(ground[0] * ((isOver ? 1.05 : 0.88) * streak), isOver ? weft : warp))
        }
    }

    /// One strand, over whatever lies lower: a twisted cord, bowed up in the
    /// middle, its ends going down into the cloth.
    private func lay(_ strand: Strand, rows band: Range<Int>, _ heights: UnsafeMutablePointer<Float>, _ paints: UnsafeMutablePointer<Paint>, width: Int) {
        func screen(_ v: SIMD2<Float>) -> SIMD2<Float> { hanging ? v : SIMD2(v.y, v.x) }
        let p = screen(strand.from), q = screen(strand.to), r = strand.radius
        let cellX = hanging ? strand.at : strand.pick - start, cellY = hanging ? strand.pick - start : strand.at
        func pixel(_ cell: Int, _ within: Float) -> Int { Int(((Double(cell) + Double(within)) * size).rounded(.down)) }
        let y0 = max(pixel(cellY, min(p.y, q.y) - r) - 1, band.lowerBound), y1 = min(pixel(cellY, max(p.y, q.y) + r) + 2, band.upperBound)
        guard y0 < y1 else { return }
        let x0 = max(pixel(cellX, min(p.x, q.x) - r) - 1, xs.lowerBound, hanging ? 0 : xs.lowerBound), x1 = min(pixel(cellX, max(p.x, q.x) + r) + 2, xs.upperBound)
        guard x0 < x1 else { return }
        let d = q - p, length = max((d * d).sum().squareRoot(), 1e-3), way = d / length
        let paint = SIMD4(strand.colour, strand.shine * shine(way)), r2 = r * r
        for y in y0..<y1 where hanging || y >= 0 {
            let row = y - ys.lowerBound, wy = Float(rows.cell[row] - cellY) + rows.within[row] - p.y
            for x in x0..<x1 {
                let column = x - xs.lowerBound, wx = Float(columns.cell[column] - cellX) + columns.within[column] - p.x
                let s = wx * way.x + wy * way.y, e = wy * way.x - wx * way.y, over = max(-s, s - length, 0), far = e * e + over * over
                if far >= r2 { continue }
                let f = min(max(s / length, 0), 1)
                var h = strand.z0 + (strand.z1 - strand.z0) * f + strand.bow * arch(f - 0.5) + (r2 - far).squareRoot() * 1.1
                let o = y * width + x
                if h + 0.05 <= heights[o] { continue }
                if !strand.isLoose, staysOpen(column, row) { continue }
                var colour = paint
                if strand.isTwisted {
                    let twist = sinf(s * 5.2 + e / r * 1.5) * 0.5 + 0.5
                    h += 0.05 * twist
                    colour *= SIMD4(SIMD3(repeating: 0.86 + 0.22 * twist), 1)
                }
                if h > heights[o] {
                    heights[o] = h
                    paints[o] = Paint(colour)
                }
            }
        }
    }

    /// A gap one thread wide keeps all but a sliver beside each raised thread.
    private func staysOpen(_ column: Int, _ row: Int) -> Bool {
        let at = hanging ? columns.cell[column] : rows.cell[row], pick = (hanging ? rows.cell[row] : columns.cell[column]) + start
        guard threads.isGap(at, pick) else { return false }
        let u = hanging ? columns.within[column] : rows.within[row], v = hanging ? rows.within[row] : columns.within[column]
        return (u > 0.1 || threads.colour(at - 1, pick) == 0) && (u < 0.9 || threads.colour(at + 1, pick) == 0)
            && (v > 0.1 || threads.colour(at, pick - 1) == 0) && (v < 0.9 || threads.colour(at, pick + 1) == 0)
    }

    // MARK: Light

    /// Lights one row of the picture, with the shadow each raised thread throws.
    private func light(_ y: Int, _ heights: UnsafeMutablePointer<Float>, _ paints: UnsafeMutablePointer<Paint>, width: Int, into out: UnsafeMutablePointer<UInt8>) {
        let light = ReliefPainter.light, slope = Float(size) * 0.5
        // Places towards the light, and how high the cloth must be there to stand in its way.
        let towards: [(offset: Int, rise: Float)] = (1...10).map { k in
            let d = Float(k) * 0.3
            return (Int(light.y / 0.8 * d * Float(size)) * width + Int(light.x / 0.8 * d * Float(size)), d * 0.62)
        }
        let firstX = hanging ? 0 : xs.lowerBound, firstY = hanging ? ys.lowerBound : 0, share = 1 / Float(fine * fine)
        for px in part.x..<(part.x + part.width) {
            var sum = SIMD3<Float>.zero
            for wy in (y * fine)..<((y + 1) * fine) {
                for wx in (px * fine)..<((px + 1) * fine) {
                    let o = wy * width + wx, here = heights[o]
                    let dx = heights[o + 1] - heights[wx > firstX ? o - 1 : o], dy = heights[o + width] - heights[wy > firstY ? o - width : o]
                    var n = SIMD3(-dx * slope, -dy * slope, 1.15)
                    n /= (n * n).sum().squareRoot()
                    let facing = max((n * light).sum(), 0) / light.z
                    var shade: Float = 0
                    for step in towards { shade = max(shade, (heights[o + step.offset] - here - step.rise) * 1.6) }
                    shade = min(shade, 1)
                    let paint = SIMD4<Float>(paints[o]), colour = SIMD3(paint.x, paint.y, paint.z)
                    var gloss: Float = 0
                    if paint.w > 0 {
                        let g = max(n.z * 0.75 - n.x * 0.35 - n.y * 0.4, 0), g2 = g * g, g4 = g2 * g2
                        gloss = paint.w * g4 * g4 * g
                    }
                    let column = wx - xs.lowerBound, row = wy - ys.lowerBound
                    if shade > 0, hanging ? threads.isGap(columns.cell[column], rows.cell[row] + start) : threads.isGap(rows.cell[row], columns.cell[column] + start) {
                        shade *= 0.35
                    }
                    sum += colour * ((0.36 + 0.66 * min(facing, 1.7)) * (1 - 0.62 * shade))
                    sum += (colour * 0.5 + SIMD3(0.10, 0.083, 0.06)) * (gloss * 0.8 * (1 - shade))
                }
            }
            sum *= share
            for k in 0..<3 { out[px * 4 + k] = UInt8(min(powf(max(sum[k], 0), 1 / 2.2), 1) * 255 + 0.5) }
            out[px * 4 + 3] = 255
        }
    }
}
