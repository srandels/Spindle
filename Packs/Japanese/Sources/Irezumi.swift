import Foundation
import LoomKit

/// The tattoo's background, in screen coordinates that run on for ever.
/// What drifts through the piece. One for a whole story, never two: a
/// tattoo that sets cherry beside maple has two seasons on one body.
enum Season: CaseIterable, Sendable { case blossom, stars, maple, snow }

/// What one night has decided about the background, and keeps from the first
/// scene to the last. Each is a number of kinds a tattooer might choose
/// among; the season is the story's own and is not decided here.
struct Weather: Hashable, Sendable {
    /// Drifting bars, broad bars, fine ones, bars that curl at the end, and the stacked bands of mist in old picture scrolls.
    let wind: Int
    /// Heaped, long and trailing, small puffs, great rolls.
    let cloud: Int
    /// Clawed, overlapping scales, long swells, great claws.
    let water: Int
    /// How the season is drawn: as ever, large, loose on the wind, or mixed.
    let mark: Int
    /// Where the piece stops: petals, needles, a fading dawn, a straight cut, wide petals.
    let edge: Int
    /// Broken stone, round boulders, or far hills.
    let foot: Int
    /// How much black.
    let weight: Double

    init(seed: UInt64) {
        let night = Night(seed: seed)
        wind = night.choice(0x31, of: 5); cloud = night.choice(0x32, of: 4); water = night.choice(0x33, of: 4)
        mark = night.choice(0x34, of: 4); edge = night.choice(0x35, of: 5); foot = night.choice(0x36, of: 3)
        weight = [1, 0.75, 1.25][night.choice(0x37, of: 3)]
    }
}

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
    private func drift(_ sx: Int, _ sy: Int, _ seed: UInt64, _ season: Season, _ kind: Int, oneIn: UInt64) -> ThreadColor? {
        if kind > 0 { return SeasonMarks.thread(sx, sy, seed, season, kind, oneIn: oneIn) }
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
    private func stone(_ sx: Int, up: Int, _ seed: UInt64, _ kind: Int) -> ThreadColor? {
        if kind == 1 { return boulders(sx, up: up, seed) }
        if kind == 2 { return hills(sx, up: up, seed) }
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

    /// Boulders worn round by water, one before the next.
    private func boulders(_ sx: Int, up: Int, _ seed: UInt64) -> ThreadColor? {
        var best: ThreadColor? = nil
        for layer in [0, 1] {
            let w = layer == 0 ? 40 : 27, shifted = sx + layer * 13, c = floorDiv(shifted, w)
            for cc in (c - 1)...(c + 1) {
                let h = hash2(cc, layer, seed: seed ^ 0xB0D)
                if h % 6 == 0 { continue }
                let cx = Double(cc * w + w / 2 + Int((h >> 8) % 9) - 4)
                let rx = Double(w) * 0.52 + Double((h >> 12) % 4), ry = layer == 0 ? 22 + Double((h >> 16) % 12) : 11 + Double((h >> 16) % 8)
                let dx = (Double(shifted) - cx) / rx, dy = Double(up) / ry
                // Squarer than a circle, as boulders are.
                let d = (1 - pow(pow(abs(dx), 2.6) + pow(dy, 2.6), 1 / 2.6)) * min(rx, ry)
                guard d >= -2.2 else { continue }
                if d < 0 { if best == nil { best = .clay }; continue }
                if d < 1.4 { best = .glaze; continue }
                let flip: Double = (h >> 20) % 2 == 0 ? 1 : -1
                let shade = dx * flip * 0.8 - dy * 0.5
                if shade > 0.28 { best = bayer(shifted, up) < (shade - 0.28) * 1.7 ? .glaze : .slip } else { best = .clay }
                if abs(d - 5) < 0.55, dx * flip < -0.1, dy > 0.3 { best = .slip }
            }
        }
        return best
    }

    /// Low hills going away, the nearest darkest, with mist between them.
    private func hills(_ sx: Int, up: Int, _ seed: UInt64) -> ThreadColor? {
        let x = Double(sx), a = Double(seed % 628) / 100
        let near = 9 + 4 * sin(x / 29 + a) + 1.5 * sin(x / 11 + a * 2)
        let middle = 20 + 6 * sin(x / 37 + a * 3) + 2 * sin(x / 13)
        let far = 31 + 7 * sin(x / 43 + a * 5) + 2 * sin(x / 17 + 1)
        let y = Double(up)
        for (top, dense) in [(near, 1.2), (middle, 0.75), (far, 0.3)] {
            let d = top - y
            if d < -1.6 { continue }
            if d < 0 { return .clay }
            if d < 1.4 { return .glaze }
            let depth = d / 11
            if bayer(sx, up) > depth / dense { return dense > 1 ? .glaze : .slip }
            return dense > 1 ? .slip : .clay
        }
        return nil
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

    /// The night's own wind. `weight` thins the bars behind cloud and thickens them in a storm.
    private func wind(_ sx: Int, _ sy: Int, _ seed: UInt64, _ w: Weather, pitch: Int = 15, weight: Double = 1) -> ThreadColor {
        let weight = weight * w.weight
        switch w.wind {
        case 1: return bars(sx, sy, seed, pitch: pitch * 8 / 5, weight: weight * 1.15)
        case 2: return bars(sx, sy, seed, pitch: max(pitch * 2 / 3, 9), weight: weight)
        case 3: return curled(sx, sy, seed, pitch: pitch + 6, weight: weight)
        case 4: return mist(sx, sy, seed, pitch: pitch + 5, weight: weight)
        default: return bars(sx, sy, seed, pitch: pitch, weight: weight)
        }
    }

    /// Bars that roll up at the end like a wave.
    private func curled(_ sx: Int, _ sy: Int, _ seed: UInt64, pitch: Int, weight: Double) -> ThreadColor {
        let wave = Int((2 * sin(Double(sx) / 41)).rounded())
        let y = sy + wave, r = floorDiv(y, pitch), ly = Double(y - r * pitch)
        let h = hash2(r, 0xC0A1, seed: seed)
        let period = 132 + Int(h % 50), len = period - 14 - Int((h >> 20) % 16)
        var u = mod(sx + Int((h >> 8) % UInt64(period)), period)
        guard u < len else { return .clay }
        if h % 2 == 0 { u = len - 1 - u }
        let reach = Double(pitch) * 0.42
        // The roll: a turn and a half of black on bare ground.
        let cx = reach + 1, cy = reach
        let dx = Double(u) - cx, dy = ly - cy, d = (dx * dx + dy * dy).squareRoot()
        if Double(u) < cx || d <= reach {
            if d > reach { return .clay }
            let turn = (atan2(dy, dx) / (2 * .pi) + 1).truncatingRemainder(dividingBy: 1)
            let coil = (d / reach * 1.9 - turn + 2).truncatingRemainder(dividingBy: 1)
            return coil < 0.52 ? .glaze : .clay
        }
        let hard = 2 + Double(pitch) * 0.26 * weight
        if len - u < 5, ly > hard * 0.6 { return .clay }
        if ly < hard { return .glaze }
        let t = (ly - hard) / (Double(pitch) - 4 - hard)
        if t >= 1 { return .clay }
        if bayer(sx, sy) > t * 1.3 { return .glaze }
        return bayer(sx + 2, sy + 1) > t - 0.1 ? .slip : .clay
    }

    /// Bands of mist with round ends, laid over the black one on another.
    private func mist(_ sx: Int, _ sy: Int, _ seed: UInt64, pitch: Int, weight: Double) -> ThreadColor {
        let thick = Double(pitch) * 0.36 / max(weight, 0.5).squareRoot()
        for row in [1, 0, -1] {
            let r = floorDiv(sy, pitch) + row
            let h = hash2(r, 0x3157, seed: seed)
            let period = 128 + Int(h % 60), len = Double(64 + Int((h >> 20) % 48))
            let x = Double(mod(sx + Int((h >> 8) % UInt64(period)), period)) - 4
            let y = Double(sy - r * pitch) - Double(pitch) / 2
            // Two strokes to a band, the second set back and lower.
            for (dx, dy, l) in [(0.0, 0.0, len), (len * 0.34, thick * 1.5, len * 0.55)] {
                let a = thick, b = max(l - thick, thick)
                let nx = min(max(x - dx, a), b)
                let d = thick - ((x - dx - nx) * (x - dx - nx) + (y - dy) * (y - dy)).squareRoot()
                if d >= 0 {
                    if d < 1.3 { return .glaze }
                    return (y - dy > thick * 0.3 && bayer(sx, sy) < 0.4) ? .slip : .clay
                }
            }
        }
        // Between them the black thins a little, as ink does.
        return bayer(sx, sy) < 0.16 + 0.2 * sin(Double(sy) / 9 + Double(sx) / 61) ? .slip : .glaze
    }

    /// How far inside a cloud (positive) or outside it (negative) a thread is, and whether it is on a curl.
    private func cloud(_ x: Int, _ y: Int, _ seed: UInt64, _ kind: Int) -> (d: Double, curl: Bool) {
        let shape = Self.cloudShapes[kind]
        let cw = shape.across, ch = shape.down
        let gx = floorDiv(x, cw), gy = floorDiv(y, ch)
        var best = -99.0, curl = false
        for cy in (gy - 1)...(gy + 1) { for cx in (gx - 1)...(gx + 1) {
            let h = hash2(cx, cy, seed: seed ^ 0xC10D)
            if h % 4 == 0 { continue }
            let px = Double(cx * cw + 20 + Int((h >> 8) % UInt64(cw / 2 + 2))) + (mod(cy, 2) == 0 ? 0 : Double(cw * 5 / 12)), py = Double(cy * ch + ch * 18 / 50 + Int((h >> 16) % UInt64(ch / 3)))
            let dx = Double(x) - px, dy = Double(y) - py
            // Flat underneath, heaped above, with a tail drawn out to one side.
            let flip: Double = (h >> 24) % 2 == 0 ? 1 : -1
            for (lx, ly, r) in shape.lobes {
                // The last lobe is the tail, always to the same side.
                let at = lx == shape.lobes[shape.lobes.count - 1].0 ? lx : lx * flip
                var d = r - sqrt((dx - at) * (dx - at) + (dy - ly) * (dy - ly))
                d = min(d, shape.flat - dy)
                if d > best { best = d }
            }
            for (lx, ly) in shape.curls {
                let ex = dx - lx * flip, ey = dy - ly
                let cd = sqrt(ex * ex + ey * ey)
                if cd > 3.6, cd < 4.9, !(ex * flip > 0 && ey > 0) { curl = true }
                if cd < 1.2 { curl = true }
                if shape.wide, cd > 7.6, cd < 9, !(ex * flip > 0 && ey > 0) { curl = true }
            }
        } }
        return (best, curl)
    }

    private struct CloudShape {
        let across: Int, down: Int, flat: Double
        let lobes: [(Double, Double, Double)]
        let curls: [(Double, Double)]
        var wide = false
    }
    private static let cloudShapes = [
        CloudShape(across: 96, down: 50, flat: 9.5, lobes: [(-14, 0, 10), (0, -6, 13), (15, -1, 10.5), (-27, 4, 6.5), (28, 4, 6.5), (40, 7, 4)],
                   curls: [(0, -6), (-14, 0), (15, -1)]),
        // Drawn out along the wind.
        CloudShape(across: 138, down: 36, flat: 6.5, lobes: [(-30, 2, 6), (-14, -1, 8), (4, -3, 9), (21, 0, 7), (36, 2.5, 5), (-44, 4, 3.6), (50, 4, 3)],
                   curls: [(4, -3), (-14, -1)]),
        // Many and small.
        CloudShape(across: 58, down: 34, flat: 7, lobes: [(-8, 1, 7), (3, -2, 9), (13, 2, 6), (21, 4, 3.4)], curls: [(3, -2)]),
        // Few and great.
        CloudShape(across: 148, down: 72, flat: 15, lobes: [(-24, 1, 16), (0, -10, 20), (25, -1, 17), (-45, 7, 9), (46, 7, 9), (62, 11, 5)],
                   curls: [(0, -10), (-24, 1), (25, -1)], wide: true),
    ]

    private func clouds(_ sx: Int, _ sy: Int, _ seed: UInt64, _ w: Weather) -> ThreadColor {
        let c = cloud(sx, sy, seed, w.cloud)
        if c.d >= 0 {
            if c.d < 1.3 { return .glaze }
            if c.curl && c.d > 2.5 { return .glaze }
            // Bare, with a little wash lying along the flat underside.
            let under = cloud(sx, sy + 4, seed, w.cloud).d
            return under < 1.3 && bayer(sx, sy) < 0.5 ? .slip : .clay
        }
        // Black gathers behind each cloud and thins away from it.
        if c.d > -9 { return bayer(sx, sy) > (-c.d - 2) / 8 ? .glaze : wind(sx, sy, seed, w, pitch: 17, weight: 0.7) }
        return wind(sx, sy, seed, w, pitch: 17, weight: 0.7)
    }

    /// Water: crests left bare and clawed, black in the hollow under each, spray thrown up ahead.
    private func waves(_ sx: Int, _ sy: Int, _ seed: UInt64, _ kind: Int) -> ThreadColor {
        switch kind {
        case 1: return scales(sx, sy)
        case 2: return swells(sx, sy, seed)
        case 3: return clawed(sx, sy, seed, 1.7)
        default: return clawed(sx, sy, seed, 1)
        }
    }

    /// The blue sea waves of old cloth: scale upon scale.
    private func scales(_ sx: Int, _ sy: Int) -> ThreadColor {
        let h = 10, across = 40, r = 20.6
        let row = floorDiv(sy, h)
        for n in stride(from: row + 2, through: row, by: -1) {
            let cx = floorDiv(sx + (mod(n, 2) == 0 ? 0 : across / 2), across) * across + across / 2 - (mod(n, 2) == 0 ? 0 : across / 2)
            let dx = Double(sx - cx), dy = Double(sy - n * h)
            let d = r - (dx * dx + dy * dy).squareRoot()
            if d < 0 { continue }
            if d < 1.3 { return .glaze }
            if d < 4.2 { return .clay }
            if d < 5.6 { return .glaze }
            if d < 9.6 { return bayer(sx, sy) < 0.75 ? .slip : .glaze }
            if d < 11 { return .glaze }
            if d < 13.6 { return .clay }
            return .glaze
        }
        return .glaze
    }

    /// Long swells, with a whorl where two run together.
    private func swells(_ sx: Int, _ sy: Int, _ seed: UInt64) -> ThreadColor {
        let a = Double(seed % 628) / 100, x = Double(sx)
        let cw = 92, ch = 44
        let gx = floorDiv(sx, cw), gy = floorDiv(sy, ch)
        let h = hash2(gx, gy, seed: seed ^ 0x50E1)
        let ex = Double(sx - gx * cw - 24 - Int(h % 44)), ey = Double(sy - gy * ch - 22)
        let d = (ex * ex + ey * ey * 1.9).squareRoot()
        if h % 3 != 0, d < 14 {
            if d > 12.6 { return .glaze }
            let turn = (atan2(ey * 1.38, ex) / (2 * .pi) + 1).truncatingRemainder(dividingBy: 1)
            let coil = (d / 5 - turn + 2).truncatingRemainder(dividingBy: 1)
            return coil < 0.5 ? .glaze : .clay
        }
        let y = Double(sy) + 5 * sin(x / 25 + a) + 2 * sin(x / 12 + a * 2)
        let ly = (y / 15 - (y / 15).rounded(.down)) * 15
        if ly < 3.4 { return .clay }
        if ly < 4.8 { return .glaze }
        if ly < 6.4 { return .clay }
        let t = (ly - 6.4) / 8.6
        return bayer(sx, sy) > t * 1.1 ? .glaze : .slip
    }

    private func clawed(_ sx: Int, _ sy: Int, _ seed: UInt64, _ big: Double) -> ThreadColor {
        let pitch = Int(22 * big)
        let r = floorDiv(sy, pitch), ly = Double(sy - r * pitch)
        let h = hash2(r, 0x3A7E, seed: seed)
        let span = Int(44 * big)
        let u = mod(sx + Int(h % UInt64(span)) + (mod(r, 2) == 0 ? 0 : span / 2), span)
        let hump = 10 * big * pow(abs(sin(Double.pi * Double(u) / Double(span))), 0.8)
        // Claws along the crest: a row of small round fingers.
        let claw = 2.2 * big * abs(sin(Double.pi * Double(u) / (5.5 * big)))
        let d = ly - (12 * big - hump) + claw - 1.1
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
        let t = (d - 6.4) / (9 * big)
        if bayer(sx, sy) > t * 1.15 { return .glaze }
        return .slip
    }

    private func heavy(_ sx: Int, _ sy: Int, _ seed: UInt64, _ w: Weather) -> ThreadColor {
        if w.wind == 3 {
            // Only the curls of the wind are left bare, and the rest is dark.
            let cx = floorDiv(sx, 58), cy = floorDiv(sy, 40), c = hash2(cx, cy, seed: seed ^ 0xC0A2)
            let dx = Double(sx - cx * 58 - 12 - Int(c % 34)), dy = Double(sy - cy * 40 - 12 - Int((c >> 8) % 16)), d = (dx * dx + dy * dy).squareRoot()
            if c % 3 != 0, d < 9 {
                let turn = (atan2(dy, dx) / (2 * .pi) + 1).truncatingRemainder(dividingBy: 1)
                return (d / 4.4 - turn + 2).truncatingRemainder(dividingBy: 1) < 0.36 ? .clay : .glaze
            }
            if c % 3 != 0, dy > 7, dy < 9, dx > 0, dx < 26 { return .clay }
        }
        if w.wind == 4 { return mist(sx, sy, seed, pitch: 34, weight: 2.4) }
        let pitch = [23, 31, 17, 27][min(w.wind, 3)]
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
    private func ground(_ s: Stretch, _ mood: Mood, _ sx: Int, _ sy: Int, low: Double, _ w: Weather) -> ThreadColor {
        let seed = s.seed
        if !Set(s.names).isDisjoint(with: wet) {
            // Calm water lies low; a storm lifts it.
            let shore = (mood == .storm ? 0.26 : 0.6) + 0.05 * sin(Double(sx) / 23)
            if low > shore { return waves(sx, sy, seed, w.water) }
            if low > shore - 0.035 { return .clay }
        } else if low > 0.66, low <= 1, let rock = stone(sx, up: Int(((1 - low) * 128).rounded()), seed, w.foot) {
            return rock
        }
        let season = season(s)
        switch mood {
        case .calm:
            return drift(sx, sy, seed, season, w.mark, oneIn: s.story == nil ? 2 : 4) ?? wind(sx, sy, seed, w)
        case .wonder:
            let c = cloud(sx, sy, seed, w.cloud)
            if c.d < -3, let mark = drift(sx, sy, seed, season, w.mark, oneIn: s.story == nil ? 2 : 3) { return mark }
            return clouds(sx, sy, seed, w)
        case .storm:
            if let crack = bolt(sx, sy, seed) { return crack }
            let c = cloud(sx, sy, seed ^ 0x57, w.cloud)
            if c.d < -3, let mark = drift(sx, sy, seed, season, w.mark, oneIn: s.story == nil ? 1 : 2) { return mark }
            if c.d < -9 { return wind(sx, sy, seed, w, pitch: 13, weight: 1.5) }
            return clouds(sx, sy, seed ^ 0x57, w)
        case .dark:
            return drift(sx, sy, seed, season, w.mark, oneIn: s.story == nil ? 3 : 7) ?? heavy(sx, sy, seed, w)
        }
    }

    /// One thread of the piece. `along` counts picks from the start of the
    /// cloth, `across` threads over the field (224 hanging, 128 frieze), and
    /// `into` how far the pick is into the change from one mood to the next
    /// (nil when there is none).
    private func thread(_ s: Stretch, along: Int, across: Int, into: Int?, _ w: Weather) -> ThreadColor {
        let hanging = s.layout == .hanging
        let sx = hanging ? across : along, sy = hanging ? along : across
        let width = hanging ? 224 : 128
        // The piece stops short of the cloth's edge in a row of round lobes,
        // as a peony's petals end, and is at its blackest against them.
        // Other nights it ends otherwise, as other pieces do.
        let lobe = w.edge == 4 ? 38.0 : 20.0
        let t = (Double(mod(along, Int(lobe))) + 0.5) / lobe * 2 - 1
        let margin: Int
        switch w.edge {
        case 1: margin = 3 + (mod(along, 8) < 4 ? mod(along, 8) : 7 - mod(along, 8)) * 5 / 2
        case 2, 3: margin = 4
        default: margin = 3 + Int(((w.edge == 4 ? 10 : 7) * (1 - (1 - t * t).squareRoot())).rounded())
        }
        let fromEdge = min(across, width - 1 - across)
        if fromEdge < margin - 1 { return .clay }
        if fromEdge == margin - 1 { return w.edge == 2 ? .clay : .glaze }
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
        if w.edge == 2, depth < 15 {
            // It thins to nothing, like ink let run.
            if bayer(sx, sy) > (Double(depth) + 1) / 15 { return .clay }
            if depth < 11, bayer(sx + 1, sy + 2) > Double(depth) / 11 { return .slip }
        }
        if w.edge == 3 { if depth < 3 { return .clay }; if depth < 5 { return .glaze } }
        if w.edge != 2, depth < 5, bayer(sx, sy) > Double(depth) / 5 - 0.1 { return .glaze }
        let low: Double = hanging ? Double(mod(along, 152) - 24) / 128 : Double(across) / 128
        return ground(s, mood, sx, sy, low: low, w)
    }

    func crossing(_ s: Stretch) -> Panel? {
        let size = Stretch.crossingSize(s.layout)
        var p = Panel(width: size.width, height: size.height, fill: .clay)
        let w = Weather(seed: s.seed)
        if s.layout == .hanging {
            for y in 0..<24 { for x in 0..<224 { p[x, y] = thread(s, along: s.scene * 152 + y, across: x, into: y, w) } }
            if s.scene == 0 { sign(&p, s) }
        } else {
            // The gap follows the scene; the next mood is not known yet, so it only closes here.
            for x in 0..<12 { for y in 0..<128 {
                p[x, y] = thread(s, along: s.scene * 236 + 224 + x, across: y, into: s.closesStory ? x : nil, w)
            } }
        }
        return p
    }

    func backdrop(_ s: Stretch) -> Panel? {
        var p = Panel(width: 224, height: 128, fill: .clay)
        let w = Weather(seed: s.seed)
        if s.layout == .hanging {
            for y in 0..<128 { for x in 0..<224 { p[x, y] = thread(s, along: s.scene * 152 + 24 + y, across: x, into: nil, w) } }
        } else {
            for x in 0..<224 { for y in 0..<128 { p[x, y] = thread(s, along: s.scene * 236 + x, across: y, into: x < 12 && s.scene > 0 ? x : nil, w) } }
        }
        return p
    }

    // MARK: The weaver's mark

    /// The mark in a round crest, as a family's is worn: vermilion, where a
    /// painter would set his seal. Nil outside the crest.
    private func crest(_ dx: Int, _ dy: Int, _ mark: Motif) -> ThreadColor? {
        let d = (Double(dx * dx + dy * dy)).squareRoot(), half = WeaversMark.size / 2
        if d > 13 { return nil }
        if abs(dx) <= half, abs(dy) <= half, mark.isSet(x: dx + half, y: dy + half) { return .red }
        return d > 10.4 && d < 11.8 ? .glaze : .clay
    }

    /// At the head of a hanging cloth, in the middle, or beside the middle if the running thread comes in there.
    private func sign(_ p: inout Panel, _ s: Stretch) {
        let mark = WeaversMark.motif(seed: s.seed)
        var cx = 112
        if abs(s.threadIn - cx) < 15 { cx += s.threadIn < cx ? 30 : -30 }
        for y in 0..<24 { for x in (cx - 13)...(cx + 13) { if let c = crest(x - cx, y - 12, mark) { p[x, y] = c } } }
    }

    /// A frieze has no room between its scenes, so there the crest stands in
    /// the bare ground over the first one, where a scroll begins.
    func edge(_ s: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? {
        guard s.layout == .frieze, side == .leading, s.scene == 0, count == 25, abs(j - 20) <= 13 else { return nil }
        let mark = WeaversMark.motif(seed: s.seed)
        return (0..<count).map { crest(j - 20, $0 - 12, mark) ?? .clay }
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
