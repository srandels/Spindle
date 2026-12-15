import Foundation
import LoomKit

/// The tattoo's background, in screen coordinates that run on for ever.
/// What drifts through the piece. One for a whole story, never two: a
/// tattoo that sets cherry beside maple has two seasons on one body.
enum Season: CaseIterable, Sendable { case blossom, stars, maple, snow }

struct Irezumi: Dressing {
    /// The season each story is told in, by the story's id.
    var seasons: [String: Season] = [:]
    /// Scene things that mean there is water underfoot.
    var wet: Set<String> = ["river", "sea", "boat", "island", "star-river", "ship", "fishing-boat", "basket-boat", "sea-palace", "seabed", "coral", "wani"]

    private func season(_ s: Stretch) -> Season {
        if let id = s.story, let known = seasons[id] { return known }
        // The endless loom is a cherry blossom storm: always spring.
        return .blossom
    }

    /// The season's own mark on a thread of sky, or nil where there is none.
    /// `one in` cells carries a mark.
    private func drift(_ sx: Int, _ sy: Int, _ seed: UInt64, _ season: Season, oneIn: UInt64) -> ThreadColor? {
        let px = floorDiv(sx, 19), py = floorDiv(sy, 17)
        let h = hash2(px, py, seed: seed ^ 0xB10)
        guard h % oneIn == 0 else { return nil }
        let bx = px * 19 + 6 + Int((h >> 8) % 8), by = py * 17 + 5 + Int((h >> 12) % 7)
        let ox = sx - bx, oy = sy - by
        let dx = abs(ox), dy = abs(oy), m = dx + dy
        switch season {
        case .blossom:
            if (h >> 24) % 3 == 0 {
                // A petal come loose.
                if m == 0 || (ox == 1 && oy == 0) { return .red }
                return m <= 2 ? .clay : nil
            }
            // Five petals round a bare eye, with skin left about them.
            if m == 0 { return .clay }
            if m <= 2 && !(dx == 2 || dy == 2) || (m == 2 && (h >> 20) % 2 == 0) { return .red }
            return m <= 3 ? .clay : nil
        case .maple:
            let leaf = ["...#...", ".#.#.#.", ".#####.", "#######", ".#####.", "#..#..#", "...#..."]
            let up = (h >> 20) % 2 == 0
            func on(_ x: Int, _ y: Int) -> Bool {
                let lx = x + 3, ly = (up ? y : -y) + 3
                guard lx >= 0, lx < 7, ly >= 0, ly < 7 else { return false }
                return Array(leaf[ly])[lx] == "#"
            }
            if on(ox, oy) { return .red }
            for (ax, ay) in [(1, 0), (-1, 0), (0, 1), (0, -1)] where on(ox + ax, oy + ay) { return .clay }
            return nil
        case .snow:
            // Skin left in the black, nothing drawn.
            let r = 1 + Int((h >> 20) % 2)
            return dx * dx + dy * dy <= r * r + 1 ? .clay : nil
        case .stars:
            if m == 0 { return (h >> 20) % 3 == 0 ? .red : .clay }
            if m == 1 || (m == 2 && (dx == 2 || dy == 2) && (h >> 22) % 2 == 0) { return .clay }
            return nil
        }
    }

    /// Lightning: a bare crack down the black, hard-edged on both sides.
    private func bolt(_ sx: Int, _ sy: Int, _ seed: UInt64) -> ThreadColor? {
        let cw = 150
        let c = floorDiv(sx, cw)
        let h = hash2(c, floorDiv(sy, 152), seed: seed ^ 0xB017)
        guard h % 3 != 0 else { return nil }
        let top = floorDiv(sy, 152) * 152 + 26 + Int((h >> 8) % 12), length = 44 + Int((h >> 16) % 22)
        let y = sy - top
        guard y >= 0, y < length else { return nil }
        let leg = 11, k = y / leg, f = Double(y % leg) / Double(leg)
        func corner(_ i: Int) -> Double { Double(c * cw + 40 + Int((h >> 24) % 70)) + (i % 2 == 0 ? -6 : 7) + Double(i) * 2.5 }
        let x = corner(k) + (corner(k + 1) - corner(k)) * f
        let half = 2.6 * (1 - Double(y) / Double(length)) + 0.5
        let d = abs(Double(sx) - x)
        if d < half { return .clay }
        if d < half + 1.3 { return .glaze }
        return nil
    }

    /// Stone at the foot of a scene on dry land: bare on top, black beneath,
    /// one stone in front of the next. `up` counts threads from the scene's foot.
    private func stone(_ sx: Int, up: Int, _ seed: UInt64) -> ThreadColor? {
        var best: ThreadColor? = nil
        for layer in [0, 1] {
            let w = layer == 0 ? 42 : 30
            let shifted = sx + (layer == 0 ? 0 : 11)
            let c = floorDiv(shifted, w)
            for cc in (c - 1)...(c + 1) {
                let h = hash2(cc, layer, seed: seed ^ 0x570E)
                if h % 5 == 0 { continue }
                let cx = Double(cc * w + w / 2 + Int((h >> 8) % 7) - 3)
                let half = Double(w) * 0.5 + Double((h >> 12) % 4)
                let height = layer == 0 ? 30 + Double((h >> 16) % 14) : 19 + Double((h >> 16) % 9)
                let x = Double(shifted) - cx
                // A peak off to one side: a long face and a short steep one.
                let flip: Double = (h >> 20) % 2 == 0 ? 1 : -1
                let peak = flip * (2 + Double((h >> 24) % 4))
                let fx = (x - peak) * flip
                let top = height - (fx < 0 ? -fx * 0.42 : fx * 1.1)
                let d = min(top - Double(up), (half - abs(x)) * 1.6)
                guard d >= -2.2 else { continue }
                if d < 0 { if best == nil { best = .clay }; continue }
                if d < 1.4 { best = .glaze; continue }
                // The ridge from the peak down, and the short face in shade.
                if abs(fx) < 0.6, Double(up) > height * 0.35 { best = .glaze; continue }
                if Double(up) < 5 + 2 * sin(Double(shifted) / 5) { best = bayer(shifted, up) < 0.8 ? .glaze : .slip; continue }
                if fx > 0 { best = bayer(shifted, up) < 0.55 ? .slip : .clay; continue }
                best = (Int(fx) % 7 == -4 && up % 9 < 5 && Double(up) < top - 5) ? .glaze : .clay
            }
        }
        return best
    }

    // Black is the body of the piece and bare ground is what is left out of
    // it: each bar has one hard edge and fades to skin, and thin lines of
    // skin part one bar from the next.
    private func bars(_ sx: Int, _ sy: Int, _ seed: UInt64, pitch: Int, weight: Double) -> ThreadColor {
        let wave = Int((2.4 * sin(Double(sx) / 37) + 1.2 * sin(Double(sx) / 11)).rounded())
        let y = sy + wave
        let r = floorDiv(y, pitch), ly = y - r * pitch
        let h = hash2(r, 0x1B, seed: seed)
        let period = 150 + Int(h % 70), off = Int((h >> 8) % UInt64(period)), len = period - 16 - Int((h >> 20) % 22)
        let u = mod(sx + off, period)
        guard u < len else { return .clay }
        // Rounded ends, the leading one curling under.
        let end = min(u, len - 1 - u)
        let hard = Int((Double(pitch) * 0.34 * weight).rounded())
        let fade = pitch - 3 - hard
        if end < 5 { let need = 5 - end; if ly < need / 2 || ly > hard + fade - need { return .clay } }
        if ly == 0 { return end >= 3 ? .glaze : .clay }
        if ly <= hard { return .glaze }
        let t = Double(ly - hard) / Double(fade)
        if t >= 1 { return .clay }
        if bayer(sx, sy) > t * 1.25 { return .glaze }
        return bayer(sx + 2, sy + 1) > t * 0.9 - 0.15 ? .slip : .clay
    }

    private func windBars(_ sx: Int, _ sy: Int, _ seed: UInt64) -> ThreadColor { bars(sx, sy, seed, pitch: 15, weight: 1) }

    /// How far inside a cloud (positive) or outside it (negative) a thread is, and whether it is on a curl.
    private func cloud(_ x: Int, _ y: Int, _ seed: UInt64) -> (d: Double, curl: Bool) {
        let cw = 96, ch = 50
        let gx = floorDiv(x, cw), gy = floorDiv(y, ch)
        var best = -99.0, curl = false
        for cy in (gy - 1)...(gy + 1) { for cx in (gx - 1)...(gx + 1) {
            let h = hash2(cx, cy, seed: seed ^ 0xC10D)
            if h % 4 == 0 { continue }
            let px = Double(cx * cw + 20 + Int((h >> 8) % 50)) + (mod(cy, 2) == 0 ? 0 : 40), py = Double(cy * ch + 18 + Int((h >> 16) % 16))
            let dx = Double(x) - px, dy = Double(y) - py
            // Flat underneath, heaped above, with a tail drawn out to one side.
            let flip: Double = (h >> 24) % 2 == 0 ? 1 : -1
            let lobes: [(Double, Double, Double)] = [(-14, 0, 10), (0, -6, 13), (15, -1, 10.5), (-27, 4, 6.5), (28, 4, 6.5), (40 * flip, 7, 4)]
            for (lx, ly, r) in lobes {
                var d = r - sqrt((dx - lx * flip) * (dx - lx * flip) + (dy - ly) * (dy - ly))
                d = min(d, 9.5 - dy)
                if d > best { best = d }
            }
            for (lx, ly) in [(0.0, -6.0), (-14.0, 0.0), (15.0, -1.0)] {
                let ex = dx - lx * flip, ey = dy - ly
                let cd = sqrt(ex * ex + ey * ey)
                if cd > 3.6, cd < 4.9, !(ex * flip > 0 && ey > 0) { curl = true }
                if cd < 1.2 { curl = true }
            }
        } }
        return (best, curl)
    }

    private func clouds(_ sx: Int, _ sy: Int, _ seed: UInt64) -> ThreadColor {
        let c = cloud(sx, sy, seed)
        if c.d >= 0 {
            if c.d < 1.3 { return .glaze }
            if c.curl && c.d > 2.5 { return .glaze }
            // Bare, with a little wash lying along the flat underside.
            let under = cloud(sx, sy + 4, seed).d
            return under < 1.3 && bayer(sx, sy) < 0.5 ? .slip : .clay
        }
        // Black gathers behind each cloud and thins away from it.
        if c.d > -9 { return bayer(sx, sy) > (-c.d - 2) / 8 ? .glaze : bars(sx, sy, seed, pitch: 17, weight: 0.7) }
        return bars(sx, sy, seed, pitch: 17, weight: 0.7)
    }

    /// Water: crests left bare and clawed, black in the hollow under each, spray thrown up ahead.
    private func waves(_ sx: Int, _ sy: Int, _ seed: UInt64) -> ThreadColor {
        let pitch = 22
        let r = floorDiv(sy, pitch), ly = Double(sy - r * pitch)
        let h = hash2(r, 0x3A7E, seed: seed)
        let span = 44
        let u = mod(sx + Int(h % UInt64(span)) + (mod(r, 2) == 0 ? 0 : span / 2), span)
        let hump = 10 * pow(abs(sin(Double.pi * Double(u) / Double(span))), 0.8)
        // Claws along the crest: a row of small round fingers.
        let claw = 2.2 * abs(sin(Double.pi * Double(u) / 5.5))
        let d = ly - (12 - hump) + claw - 1.1
        if d < 0 {
            // Above the crest: the pale foot of the wave behind, and spray.
            let sp = hash2(floorDiv(sx, 5), floorDiv(sy, 5), seed: seed ^ 0x59)
            if d > -7, sp % 4 == 0 {
                let ox = mod(sx, 5) - 1 - Int((sp >> 8) % 3), oy = mod(sy, 5) - 1 - Int((sp >> 12) % 3)
                if ox == 0 && oy == 0 { return .clay }
                if abs(ox) + abs(oy) == 1 { return .glaze }
            }
            return bayer(sx + 1, sy) < 0.5 + d / 14 ? .slip : .clay
        }
        if d < 1.4 { return .glaze }
        if d < 5.2 {
            // The bare lip, with a line or two following the curl.
            return (d > 3.0 && d < 4.0 && u % 11 < 7) ? .glaze : .clay
        }
        if d < 6.4 { return .glaze }
        let t = (d - 6.4) / 9
        if bayer(sx, sy) > t * 1.15 { return .glaze }
        return .slip
    }

    private func heavy(_ sx: Int, _ sy: Int, _ seed: UInt64) -> ThreadColor {
        let pitch = 23
        let wave = Int((2.5 * sin(Double(sx) / 27)).rounded())
        let y = sy + wave
        let r = floorDiv(y, pitch), ly = y - r * pitch
        let h = hash2(r, 0xDA2C, seed: seed)
        let period = 96 + Int(h % 50), off = Int((h >> 8) % UInt64(period)), len = 50 + Int((h >> 20) % 30)
        let u = mod(sx + off, period)
        if u < len {
            let end = min(u, len - 1 - u)
            if ly >= 9, ly < 11, end >= 11 - ly { return .clay }
            if ly >= 5, ly < 16, end >= 2, bayer(sx, sy) < 0.7 - Double(abs(ly - 10)) / 8 { return .slip }
        }
        return .glaze
    }

    /// `low` is how far down its scene a thread lies, 0 at the top and 1 at
    /// its foot. The piece keeps the order of the world: water or stone
    /// underfoot, wind and cloud overhead, and the season drifting between.
    private func ground(_ s: Stretch, _ mood: Mood, _ sx: Int, _ sy: Int, low: Double) -> ThreadColor {
        let seed = s.seed
        if !Set(s.names).isDisjoint(with: wet) {
            // Calm water lies low; a storm lifts it.
            let shore = (mood == .storm ? 0.26 : 0.6) + 0.05 * sin(Double(sx) / 23)
            if low > shore { return waves(sx, sy, seed) }
            if low > shore - 0.035 { return .clay }
        } else if low > 0.66, low <= 1, let rock = stone(sx, up: Int(((1 - low) * 128).rounded()), seed) {
            return rock
        }
        let season = season(s)
        switch mood {
        case .calm:
            return drift(sx, sy, seed, season, oneIn: s.story == nil ? 2 : 4) ?? windBars(sx, sy, seed)
        case .wonder:
            let c = cloud(sx, sy, seed)
            if c.d < -3, let mark = drift(sx, sy, seed, season, oneIn: s.story == nil ? 2 : 3) { return mark }
            return clouds(sx, sy, seed)
        case .storm:
            if let crack = bolt(sx, sy, seed) { return crack }
            let c = cloud(sx, sy, seed ^ 0x57)
            if c.d < -3, let mark = drift(sx, sy, seed, season, oneIn: s.story == nil ? 1 : 2) { return mark }
            if c.d < -9 { return bars(sx, sy, seed, pitch: 13, weight: 1.5) }
            return clouds(sx, sy, seed ^ 0x57)
        case .dark:
            return drift(sx, sy, seed, season, oneIn: s.story == nil ? 3 : 7) ?? heavy(sx, sy, seed)
        }
    }

    /// One thread of the piece. `along` counts picks from the start of the
    /// cloth, `across` threads over the field (224 hanging, 128 frieze), and
    /// `into` how far the pick is into the change from one mood to the next
    /// (nil when there is none).
    private func thread(_ s: Stretch, along: Int, across: Int, into: Int?) -> ThreadColor {
        let hanging = s.layout == .hanging
        let sx = hanging ? across : along, sy = hanging ? along : across
        let width = hanging ? 224 : 128
        // The piece stops short of the cloth's edge in a row of round lobes,
        // as a peony's petals end, and is at its blackest against them.
        let lobe = 20.0
        let t = (Double(mod(along, Int(lobe))) + 0.5) / lobe * 2 - 1
        let margin = 3 + Int((7 * (1 - (1 - t * t).squareRoot())).rounded())
        let fromEdge = min(across, width - 1 - across)
        if fromEdge < margin - 1 { return .clay }
        if fromEdge == margin - 1 { return .glaze }
        var mood = s.mood
        if let into {
            let turn = 6 + Int((3.5 * sin(Double(across) / 13)).rounded())
            if s.closesStory {
                // The piece closes, a band of bare ground, and it opens again.
                let ct = (Double(mod(across, Int(lobe))) + 0.5) / lobe * 2 - 1
                let scallop = Int((5 * (1 - (1 - ct * ct).squareRoot())).rounded())
                let span = hanging ? 24 : 12
                let first = span / 5 + scallop / (hanging ? 1 : 2), last = span - 1 - first
                if into == first || into == last { return .glaze }
                if into > first && into < last { return .clay }
                if into > first - 4 || into < last + 4, bayer(sx, sy) < 0.8 { return .glaze }
                mood = into < first ? s.previousMood : s.mood
            } else if into < turn { mood = s.previousMood }
        }
        let depth = fromEdge - margin
        if depth < 5, bayer(sx, sy) > Double(depth) / 5 - 0.1 { return .glaze }
        let low: Double = hanging ? Double(mod(along, 152) - 24) / 128 : Double(across) / 128
        return ground(s, mood, sx, sy, low: low)
    }

    func crossing(_ s: Stretch) -> Panel? {
        let size = Stretch.crossingSize(s.layout)
        var p = Panel(width: size.width, height: size.height, fill: .clay)
        if s.layout == .hanging {
            for y in 0..<24 { for x in 0..<224 { p[x, y] = thread(s, along: s.scene * 152 + y, across: x, into: y) } }
        } else {
            // The gap follows the scene; the next mood is not known yet, so it only closes here.
            for x in 0..<12 { for y in 0..<128 {
                p[x, y] = thread(s, along: s.scene * 236 + 224 + x, across: y, into: s.closesStory ? x : nil)
            } }
        }
        return p
    }

    func backdrop(_ s: Stretch) -> Panel? {
        var p = Panel(width: 224, height: 128, fill: .clay)
        if s.layout == .hanging {
            for y in 0..<128 { for x in 0..<224 { p[x, y] = thread(s, along: s.scene * 152 + 24 + y, across: x, into: nil) } }
        } else {
            for x in 0..<224 { for y in 0..<128 { p[x, y] = thread(s, along: s.scene * 236 + x, across: y, into: x < 12 && s.scene > 0 ? x : nil) } }
        }
        return p
    }
}

// MARK: Small helpers

/// A 4 by 4 ordered dither: shading done with thread.
func bayer(_ x: Int, _ y: Int) -> Double {
    let m = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
    return (Double(m[(y & 3) * 4 + (x & 3)]) + 0.5) / 16
}
func floorDiv(_ a: Int, _ b: Int) -> Int { Int((Double(a) / Double(b)).rounded(.down)) }
func mod(_ a: Int, _ b: Int) -> Int { ((a % b) + b) % b }
