import CoreGraphics
import Foundation
import LoomKit

/// Cloth drawn as thread with thickness: a flat over-and-under ground, and
/// everything that is not ground standing up from it.
///
/// What each thread looks like comes from the colours near it, the seed, the
/// pick and the place across, and never from where a picture begins. So any
/// two pictures of one stretch of cloth are the same, however it is cut up.
struct Relief: Sendable {
    /// Picks either side that can change how a thread looks.
    static let reach = 20
    /// Picks either side whose threads or shadows can lie over a place.
    private static let overlap = 13
    /// Picks worked out at a time, whatever is asked for.
    private static let stretch = 64

    /// Whole pixels, from the top left of the picture.
    struct PixelRect: Equatable, Sendable {
        var x, y, width, height: Int
    }

    let layout: Layout
    let seed: UInt64
    let palette: Palette
    let firelight: Bool
    let pixelsPerThread: CGFloat

    /// Draws `part` of a picture whose first pixel is the start of pick
    /// `start`. Nothing outside `part` is touched. `context` is sRGB, 8 bits,
    /// `noneSkipLast`, as `TileCache.canvas` makes; its transform is ignored.
    func draw(_ part: PixelRect, start: Int, cloth: Cloth, into context: CGContext) {
        guard let data = context.data, cloth.endPick > cloth.firstPick, pixelsPerThread > 0 else { return }
        let x0 = max(part.x, 0), y0 = max(part.y, 0)
        let x1 = min(part.x + part.width, context.width), y1 = min(part.y + part.height, context.height)
        guard x0 < x1, y0 < y1 else { return }
        let hanging = layout == .hanging
        let along = hanging ? y0..<y1 : x0..<x1
        let step = max(Int(CGFloat(Relief.stretch) * pixelsPerThread), 1)
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        for from in stride(from: along.lowerBound, to: along.upperBound, by: step) {
            let to = min(from + step, along.upperBound)
            let first = start + Int((CGFloat(from) / pixelsPerThread).rounded(.down)), last = start + Int((CGFloat(to) / pixelsPerThread).rounded(.up))
            let threads = Threads(cloth: cloth, picks: (first - Relief.reach)..<(last + Relief.reach))
            let strands = self.strands(in: threads, picks: (first - Relief.overlap)..<(last + Relief.overlap))
            let piece = hanging ? PixelRect(x: x0, y: from, width: x1 - x0, height: to - from)
                : PixelRect(x: from, y: y0, width: to - from, height: y1 - y0)
            ReliefPainter(relief: self, threads: threads, start: start, part: piece)
                .paint(strands, into: bytes, bytesPerRow: context.bytesPerRow)
        }
    }

    /// A picture of these picks alone. Nil if none is held.
    func image(picks: Range<Int>, cloth: Cloth) -> CGImage? {
        guard picks.lowerBound < cloth.endPick, picks.upperBound > cloth.firstPick, !picks.isEmpty else { return nil }
        let cross = Int((CGFloat(layout.across) * pixelsPerThread).rounded()), along = Int((CGFloat(picks.count) * pixelsPerThread).rounded())
        let width = layout == .hanging ? cross : along, height = layout == .hanging ? along : cross
        guard width > 0, height > 0,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        draw(PixelRect(x: 0, y: 0, width: width, height: height), start: picks.lowerBound, cloth: cloth, into: context)
        return context.makeImage()
    }

    /// The most memory `draw` works in for a part this wide.
    func scratchBytes(width: Int) -> Int {
        ReliefPainter.bandBytes(width: width, pixelsPerThread: pixelsPerThread) + Relief.listBytes
    }

    /// Room for what is worked out about each thread, and the strands: 104
    /// picks of 240 threads at about 25 bytes, and 90 picks of strands.
    private static let listBytes = 104 * 240 * 25 + 90 * 240 * MemoryLayout<Strand>.stride * 3 / 2

    // MARK: Chance

    /// Always the same number for the same place in the same cloth, 0 to 1.
    func chance(_ a: Int, _ b: Int) -> Float {
        var random = Chance(state: (UInt64(bitPattern: Int64(a)) &* 0xD6E8FEB86659FD93) ^ (UInt64(bitPattern: Int64(b)) &* 0xA0761D6478BD642F)
            ^ (seed &* 0xE7037ED1A0B428DB))
        return random.next()
    }

    /// Chance that changes slowly from place to place.
    private func drift(_ x: Double, _ y: Double) -> Float {
        let i = x.rounded(.down), j = y.rounded(.down)
        let f = smooth(Float(x - i)), g = smooth(Float(y - j)), a = Int(i), b = Int(j)
        return (chance(a, b) * (1 - f) + chance(a + 1, b) * f) * (1 - g) + (chance(a, b + 1) * (1 - f) + chance(a + 1, b + 1) * f) * g
    }

    /// A run of numbers belonging to one thread.
    private func chances(at: Int, pick: Int, _ use: UInt64) -> Chance {
        Chance(state: (seed &* 0x9E3779B97F4A7C15) ^ (UInt64(bitPattern: Int64(pick)) &* 0xC2B2AE3D27D4EB4F) ^ (UInt64(at) &* 0x165667B19E3779F9) ^ use)
    }

    // MARK: Strands

    /// Every thread that stands up from the ground in these picks, in the
    /// order they are laid. Where two are equally high the first one shows.
    private func strands(in threads: Threads, picks: Range<Int>) -> [Strand] {
        let colours = ThreadColor.allCases.map { linear(palette.hex($0, firelight: firelight)) }
        // Dark thread is glossier, or its rows are lost at arm's length.
        let sheen = colours.map { 0.6 + 1.5 * max(0, 1 - ($0 * SIMD3(0.21, 0.72, 0.07)).sum() * 14) }
        var made: [Strand] = []
        made.reserveCapacity(picks.count * threads.across / 2)
        for pick in picks {
            for at in 0..<threads.across where threads.colour(at, pick) != 0 {
                if threads.isWide(at, pick) {
                    addFloat(at, pick, threads, colours, sheen, to: &made)
                } else {
                    addCord(at, pick, threads, colours, sheen, to: &made)
                }
            }
        }
        for pick in picks {
            for at in 1..<(threads.across - 1) where threads.colour(at, pick) != 0 { addLooseEnds(at, pick, threads, colours, to: &made) }
        }
        return made
    }

    /// Brocade: a thread lies along its own pick, tied down at staggered
    /// places. Where the shape meets the ground a wrapped cord, soumak, draws
    /// its outline.
    private func addFloat(_ at: Int, _ pick: Int, _ threads: Threads, _ colours: [SIMD3<Float>], _ sheen: [Float], to made: inout [Strand]) {
        let c = threads.colour(at, pick), slot = Int(c), span = 6
        var random = chances(at: at, pick: pick, 1)
        let stagger = pick * 2 + Int(chance(pick, 77) * 1.6)
        func isTied(_ x: Int) -> Bool { ((x + stagger) % span + span) % span == 0 }
        let begins = at == 0 || threads.colour(at - 1, pick) != c
        if begins || isTied(at) {
            var end = at + 1
            while end < threads.across, threads.colour(end, pick) == c, !isTied(end) { end += 1 }
            let deep = threads.depth(min((at + end) / 2, threads.across - 1), pick)
            let z = 0.2 + 1.25 * (1 - expf(-(deep - 0.6) / 2.4)) + (slot == 2 ? 0.2 : 0)
            let stops = end >= threads.across || threads.colour(end, pick) != c
            let y = 0.5 + random.next(-0.07, 0.07)
            let tone = random.next(0.84, 1.14) * (0.92 + 0.16 * drift(Double(at) * 0.05 + 70, Double(pick) * 0.9))
            let y1 = y + random.next(-0.06, 0.06)
            made.append(Strand(at: at, pick: pick, from: SIMD2(begins ? 0.42 : 0.32, y), to: SIMD2(Float(end - at) - (stops ? 0.42 : 0.32), y1),
                               radius: random.next(0.46, 0.53), z0: z, z1: z, bow: 0.42, colour: colours[slot] * tone, shine: sheen[slot]))
        }
        if threads.touchesGround(at, pick), threads.mass(at, pick) > 12 {
            let angle = threads.edgeAngle(at, pick) + .pi / 2, way = SIMD2(cosf(angle), sinf(angle)) * 0.55, middle = SIMD2<Float>(0.5, 0.5)
            made.append(Strand(at: at, pick: pick, from: middle - way, to: middle + way, radius: 0.42, z0: 1, z1: 1, bow: 0.12,
                               colour: colours[slot] * random.next(0.95, 1.15), shine: sheen[slot]))
        }
    }

    /// A line one or two threads wide is a cord that follows the line.
    private func addCord(_ at: Int, _ pick: Int, _ threads: Threads, _ colours: [SIMD3<Float>], _ sheen: [Float], to made: inout [Strand]) {
        let c = threads.colour(at, pick), slot = Int(c)
        var random = chances(at: at, pick: pick, 1)
        let angle = threads.lineAngle(at, pick) + random.next(-0.09, 0.09)
        let way = SIMD2(cosf(angle), sinf(angle))
        let middle = SIMD2(random.next(0.2, 0.8), random.next(0.2, 0.8))
        /// How far the thread runs before its colour ends.
        func run(_ side: Float) -> Float {
            var k: Float = 0
            while k < 1.5 {
                let p = middle + way * side * (k + 0.25)
                if threads.colour(at + Int(p.x.rounded(.down)), pick + Int(p.y.rounded(.down))) != c { return max(k - 0.1, 0) + random.next(-0.15, 0.05) }
                k += 0.25
            }
            return k
        }
        let from = middle - way * run(-1), to = middle + way * run(1)
        let z = 0.37 + 1.5 * (1 - expf(-(threads.depth(at, pick) - 0.6) / 2.4)) + (slot == 2 ? 0.3 : 0)
        let tone = random.next(0.82, 1.16) * (0.9 + 0.2 * drift(Double(at) * 0.12 + 70, Double(pick) * 0.12))
        made.append(Strand(at: at, pick: pick, from: from, to: to, radius: 0.46, z0: z, z1: z, bow: 0.3, colour: colours[slot] * tone, shine: sheen[slot]))
    }

    /// Stray fibres along an edge and, now and then, a thread that has come
    /// loose and curls over the ground. Never on a small detail.
    private func addLooseEnds(_ at: Int, _ pick: Int, _ threads: Threads, _ colours: [SIMD3<Float>], to made: inout [Strand]) {
        guard let out = threads.wayOut(at, pick), threads.mass(at, pick) >= 24 else { return }
        var random = chances(at: at, pick: pick, 2)
        let isLoose = random.next() < 0.006, isFuzz = random.next() < 0.3
        guard isLoose || isFuzz else { return }
        let slot = Int(threads.colour(at, pick))
        var angle = atan2f(out.y, out.x) + random.next(-1.2, 1.2)
        var p = SIMD2<Float>(0.5, 0.5)
        let turn = random.next(0.02, 0.24) * (random.next() < 0.5 ? -1 : 1)
        let steps = isLoose ? Int(random.next(6, 17)) : Int(random.next(3, 6))
        let length: Float = isLoose ? 0.42 : 0.3, radius: Float = isLoose ? 0.27 : 0.085
        let colour = colours[slot] * (isLoose ? 1.25 : 1.6) + (slot == 1 ? SIMD3(0.012, 0.009, 0.006) : .zero)
        func height(_ f: Float) -> Float { (isLoose ? 1 : 0.6) + 0.9 * sinf(f * .pi) * (isLoose ? 1 : 0.3) - 0.35 * f }
        for k in 0..<steps {
            let f = Float(k) / Float(steps), q = p + SIMD2(cosf(angle), sinf(angle)) * length
            made.append(Strand(at: at, pick: pick, from: p, to: q, radius: radius * (1 - 0.35 * f), z0: height(f), z1: height(f + 1 / Float(steps)),
                               bow: 0, colour: colour, shine: 0.7, isTwisted: isLoose, isLoose: isLoose))
            p = q
            angle += turn * (0.5 + f)
        }
        guard isLoose else { return }
        for _ in 0..<4 {
            let a = angle + random.next(-0.8, 0.8)
            made.append(Strand(at: at, pick: pick, from: p, to: p + SIMD2(cosf(a), sinf(a)) * random.next(0.6, 1.2), radius: 0.09, z0: 0.65, z1: 0.5,
                               bow: 0, colour: colour * 1.15, shine: 0.5, isTwisted: false))
        }
    }
}

/// One length of thread. Places are in threads, across and then along the
/// picks, from the near corner of the thread it belongs to.
struct Strand {
    var at: Int
    var pick: Int
    var from: SIMD2<Float>
    var to: SIMD2<Float>
    var radius: Float
    /// How high it lies at each end, and how much higher in the middle.
    var z0: Float
    var z1: Float
    var bow: Float
    var colour: SIMD3<Float>
    var shine: Float
    var isTwisted = true
    /// Lies over everything, gaps included.
    var isLoose = false
}

/// Numbers that look like chance and are always the same for one beginning.
struct Chance {
    var state: UInt64

    mutating func next() -> Float {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return Float((z ^ (z >> 31)) >> 40) / Float(1 << 24)
    }

    mutating func next(_ low: Float, _ high: Float) -> Float { low + (high - low) * next() }
}

func smooth(_ f: Float) -> Float { f * f * (3 - 2 * f) }

/// 0xRRGGBB as light, which can be added up.
func linear(_ hex: UInt32) -> SIMD3<Float> {
    func one(_ shift: UInt32) -> Float { powf(Float(hex >> shift & 0xFF) / 255, 2.2) }
    return SIMD3(one(16), one(8), one(0))
}

/// What can be read off the grid of thread colours about each thread.
///
/// Picks that are not held look like the nearest one that is.
struct Threads {
    let across: Int
    let picks: Range<Int>
    private let colours: [UInt8]
    /// Threads to the nearest one of another colour, up to 8. 0 for the ground.
    private let depths: [Float]
    /// How many of the 81 threads about this one share its colour.
    private let masses: [UInt8]
    /// Ground with raised thread on both sides, which must stay open.
    private let gaps: [Bool]
    /// Which way the colours change, smoothed: xx, xy and yy.
    private let slopes: [SIMD3<Float>]

    init(cloth: Cloth, picks: Range<Int>) {
        let w = cloth.across, h = picks.count
        var grid = [UInt8](repeating: 0, count: w * h)
        for y in 0..<h {
            let pick = min(max(picks.lowerBound + y, cloth.firstPick), cloth.endPick - 1)
            for x in 0..<w { grid[y * w + x] = cloth.color(pick: pick, at: x).rawValue }
        }
        var depths = [Float](repeating: 0, count: w * h), masses = [UInt8](repeating: 0, count: w * h), gaps = [Bool](repeating: false, count: w * h)
        var slopes = [SIMD3<Float>](repeating: .zero, count: w * h)
        grid.withUnsafeBufferPointer { g in
            func at(_ x: Int, _ y: Int) -> UInt8 { g[min(max(y, 0), h - 1) * w + min(max(x, 0), w - 1)] }
            for y in 0..<h {
                for x in 0..<w {
                    let c = g[y * w + x]
                    if c == 0 {
                        gaps[y * w + x] = (at(x - 1, y) != 0 && at(x + 1, y) != 0) || (at(x, y - 1) != 0 && at(x, y + 1) != 0)
                    } else {
                        var nearest = 64, mass = 0
                        for j in max(y - 7, 0)...min(y + 7, h - 1) {
                            for i in max(x - 7, 0)...min(x + 7, w - 1) {
                                let dx = i - x, dy = j - y
                                if g[j * w + i] != c { nearest = min(nearest, dx * dx + dy * dy) } else if abs(dx) <= 4, abs(dy) <= 4 { mass += 1 }
                            }
                        }
                        depths[y * w + x] = Float(nearest).squareRoot()
                        masses[y * w + x] = UInt8(mass)
                    }
                    func same(_ i: Int, _ j: Int) -> Float { at(x + i, y + j) == c ? 1 : 0 }
                    let dx = same(1, 0) - same(-1, 0) + 0.5 * (same(1, 1) - same(-1, 1) + same(1, -1) - same(-1, -1))
                    let dy = same(0, 1) - same(0, -1) + 0.5 * (same(1, 1) - same(1, -1) + same(-1, 1) - same(-1, -1))
                    slopes[y * w + x] = SIMD3(dx * dx, dx * dy, dy * dy)
                }
            }
        }
        across = w
        self.picks = picks
        colours = grid
        self.depths = depths
        self.masses = masses
        self.gaps = gaps
        self.slopes = Threads.blurred(slopes, width: w, height: h)
    }

    private static func blurred(_ from: [SIMD3<Float>], width w: Int, height h: Int) -> [SIMD3<Float>] {
        let reach = 5
        var weights = (-reach...reach).map { expf(-Float($0 * $0) / (2 * 2.2 * 2.2)) }
        let total = weights.reduce(0, +)
        weights = weights.map { $0 / total }
        var rows = from, both = from
        for y in 0..<h {
            for x in 0..<w {
                var sum = SIMD3<Float>.zero
                for i in -reach...reach { sum += weights[i + reach] * from[y * w + min(max(x + i, 0), w - 1)] }
                rows[y * w + x] = sum
            }
        }
        for y in 0..<h {
            for x in 0..<w {
                var sum = SIMD3<Float>.zero
                for i in -reach...reach { sum += weights[i + reach] * rows[min(max(y + i, 0), h - 1) * w + x] }
                both[y * w + x] = sum
            }
        }
        return both
    }

    private func index(_ at: Int, _ pick: Int) -> Int {
        min(max(pick - picks.lowerBound, 0), picks.count - 1) * across + min(max(at, 0), across - 1)
    }

    func colour(_ at: Int, _ pick: Int) -> UInt8 { colours[index(at, pick)] }
    func depth(_ at: Int, _ pick: Int) -> Float { depths[index(at, pick)] }
    func mass(_ at: Int, _ pick: Int) -> Int { Int(masses[index(at, pick)]) }
    func isGap(_ at: Int, _ pick: Int) -> Bool { gaps[index(at, pick)] }

    /// More than two threads wide here, or beside somewhere that is.
    func isWide(_ at: Int, _ pick: Int) -> Bool {
        let c = colour(at, pick)
        for j in -1...1 {
            for i in -1...1 where at + i >= 0 && at + i < across && colour(at + i, pick + j) == c && depth(at + i, pick + j) > 1.3 { return true }
        }
        return false
    }

    func touchesGround(_ at: Int, _ pick: Int) -> Bool {
        (at > 0 && colour(at - 1, pick) == 0) || (at < across - 1 && colour(at + 1, pick) == 0) || colour(at, pick - 1) == 0 || colour(at, pick + 1) == 0
    }

    /// Towards the ground beside this thread; nil if there is none, or as much one way as the other.
    func wayOut(_ at: Int, _ pick: Int) -> SIMD2<Float>? {
        var out = SIMD2<Float>.zero
        for (i, j) in [(1, 0), (-1, 0), (0, 1), (0, -1)] where colour(at + i, pick + j) == 0 { out += SIMD2(Float(i), Float(j)) }
        return out == .zero ? nil : out
    }

    /// The way across an edge, from the threads about it.
    func edgeAngle(_ at: Int, _ pick: Int) -> Float {
        let s = slopes[index(at, pick)]
        return 0.5 * atan2f(2 * s.y, s.x - s.z)
    }

    /// The lie of a thin line, from its own threads only.
    func lineAngle(_ at: Int, _ pick: Int) -> Float {
        let c = colour(at, pick)
        var sum = SIMD2<Float>.zero, xx: Float = 0, yy: Float = 0, xy: Float = 0, n: Float = 0
        for j in -2...2 {
            for i in -2...2 where at + i >= 0 && at + i < across && colour(at + i, pick + j) == c {
                let u = Float(i), v = Float(j)
                sum += SIMD2(u, v)
                xx += u * u
                yy += v * v
                xy += u * v
                n += 1
            }
        }
        return 0.5 * atan2f(2 * (xy - sum.x * sum.y / n), (xx - sum.x * sum.x / n) - (yy - sum.y * sum.y / n))
    }
}
