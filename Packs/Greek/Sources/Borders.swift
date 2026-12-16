import Foundation
import LoomKit

/// The borders of a Greek cloth. Vase painters had a dozen of them and
/// changed them from pot to pot, so each night takes its own: a main pattern,
/// a second that comes now and then, the lines around them, and the edges.
struct GreekBorders: Dressing {
    enum Pattern: Int, CaseIterable {
        case key, runningDog, ivy, lotus, plait, tongues, checks, zigzag, palmettes, net
    }

    static func patterns(on night: Night) -> (main: Pattern, second: Pattern) {
        let all = Pattern.allCases
        let main = night.choice(1, of: all.count)
        // Never the same twice over.
        let second = (main + 1 + night.choice(2, of: all.count - 1)) % all.count
        return (all[main], all[second])
    }

    private static func pattern(_ s: Stretch) -> Pattern {
        let night = patterns(on: Night(seed: s.seed))
        return s.scene % 3 == 2 ? night.second : night.main
    }

    // MARK: Between two scenes

    func crossing(_ s: Stretch) -> Panel? {
        // On a frieze the gap between scenes stays open ground.
        guard s.layout == .hanging else { return nil }
        let (W, H) = Stretch.crossingSize(.hanging)
        var p = Panel(width: W, height: H, fill: .clay)
        let pattern = Self.pattern(s), frame = Night(seed: s.seed).choice(3, of: 4)
        for x in 0..<W {
            // Fourteen rows of pattern, with the lines above mirrored below.
            for y in 0..<14 { p[x, 4 + y] = Self.thread(pattern, x: x, y: y, mood: s.mood) }
            for (i, colour) in Self.lines(frame, at: x).enumerated() {
                p[x, i] = colour
                p[x, 21 - i] = colour
            }
        }
        if s.scene == 0 { Self.sign(&p, seed: s.seed) }
        return p
    }

    /// The weaver's mark, in an open square in the middle of the first border.
    private static func sign(_ p: inout Panel, seed: UInt64) {
        let mark = WeaversMark.motif(seed: seed), x0 = (p.width - WeaversMark.size) / 2, y0 = 4
        for y in (y0 - 2)...(y0 + WeaversMark.size + 1) {
            for x in (x0 - 5)...(x0 + WeaversMark.size + 4) {
                let side = x == x0 - 4 || x == x0 + WeaversMark.size + 3
                p[x, y] = side ? .red : .clay
            }
        }
        for y in 0..<WeaversMark.size { for x in 0..<WeaversMark.size where mark.isSet(x: x, y: y) { p[x0 + x, y0 + y] = .glaze } }
    }

    /// Four rows from the outside in.
    private static func lines(_ frame: Int, at x: Int) -> [ThreadColor] {
        switch frame {
        case 1: return [.glaze, .glaze, x % 4 < 2 ? .glaze : .clay, .clay]
        case 2: return [.red, .glaze, .glaze, .clay]
        case 3: return [.glaze, x % 6 < 2 ? .slip : .glaze, .glaze, .clay]
        default: return [.glaze, .glaze, .red, .clay]
        }
    }

    // MARK: The edges

    func edge(_ s: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? {
        let night = Night(seed: s.seed), p = s.scene * s.layout.picksPerScene + j
        switch s.layout {
        case .hanging:
            guard count == 8 else { return nil }
            switch night.choice(4, of: 5) {
            case 1: return [.glaze, .glaze, p % 8 < 4 ? .red : .glaze, p % 8 < 4 ? .red : .glaze, .glaze, .clay, .clay, .clay]
            case 2: return [.glaze, .glaze, .clay, p % 6 < 3 ? .glaze : .clay, p % 6 < 3 ? .clay : .glaze, .clay, .glaze, .clay]
            case 3: return (0..<5).map { (p + $0) % 8 < 4 ? .glaze : .red } + [.glaze, .clay, .clay]
            case 4: return [.glaze, .glaze, .glaze, .glaze, p % 5 == 0 ? .slip : .glaze, .glaze, .clay, .clay]
            default: return [.glaze, .glaze, .glaze, .clay, .red, .clay, .clay, .clay]
            }
        case .frieze:
            let frame = night.choice(3, of: 4)
            let lines = Self.lines(frame, at: p), pattern = Self.pattern(s)
            switch side {
            case .leading:
                guard count == 22 else { return nil }
                return Array(lines) + (0..<14).map { Self.thread(pattern, x: p, y: $0, mood: s.mood) } + lines.reversed()
            case .trailing:
                guard count == 28 else { return nil }
                // Outer edge first: the foot of the pot, then its rays, then the field's line.
                let foot: [ThreadColor] = [.glaze, .glaze, .glaze, .glaze, .glaze, .glaze, .clay, .slip, .clay, .clay]
                let rays = (0..<12).map { Self.ray(night.choice(5, of: 3), x: p, up: $0) }
                return foot + rays + [.clay, .clay, .clay, .glaze, .glaze, .red]
            }
        }
    }

    /// What stands on the foot of a pot, 12 threads high: `up` is 0 at the bottom.
    private static func ray(_ kind: Int, x: Int, up: Int) -> ThreadColor {
        switch kind {
        case 1:  // tall rays with short ones between
            let a = abs(mod(x, 16) - 8), b = abs(mod(x + 8, 16) - 8)
            return a * 3 <= 12 - up || (up < 5 && b * 2 <= 5 - up) ? .glaze : .clay
        case 2:  // closed buds on a line
            let a = Double(abs(mod(x, 12) - 6)), u = Double(up)
            if up < 1 { return .glaze }
            let wide = u < 5 ? 0.9 : 3.6 * sin(.pi * min(1, (u - 4) / 8.5))
            return a <= wide ? (up > 6 && a < 1 ? .red : .glaze) : .clay
        default:
            let a = abs(mod(x, 12) - 6)
            return a * 2 <= 12 - up ? .glaze : .clay
        }
    }

    // MARK: The patterns

    private static let keyChart = ["#######.", "#.....#.", "#.###.#.", "#.#.#.#.", "#.#...#.", "#.#####.", "#......."].map(Array.init)
    private static let dogChart = [
        "......######....",
        "....##########..",
        "...####....####.",
        "..###........##.",
        "..##....###...##",
        ".###...#####..##",
        ".##....##..#..##",
        "###....##.....##",
        "##.....###...##.",
        "##......######..",
        "##........##....",
        "###.............",
        "################",
        "################",
    ].map(Array.init)

    /// One thread of a border 14 high. Storm and dark run the other way.
    static func thread(_ pattern: Pattern, x raw: Int, y: Int, mood: Mood) -> ThreadColor {
        let x = mood == .storm || mood == .dark ? -1 - raw : raw
        let fx = Double(x), fy = Double(y) - 6.5
        switch pattern {
        case .key:
            return keyChart[y / 2][mod(x, 16) / 2] == "#" ? .glaze : .clay
        case .runningDog:
            return dogChart[y][mod(x, 16)] == "#" ? .glaze : .clay
        case .ivy:
            // A stem that wanders, and a leaf in each bend.
            let stem = 3.2 * sin(fx * .pi / 16)
            if abs(fy - stem) < 0.9 { return .glaze }
            let bend = mod(x, 32) < 16, cx = Double(mod(x, 16)) - 8, cy = fy - (bend ? -2.6 : 2.6)
            let u = bend ? cy : -cy
            // Heart-shaped, its point toward the stem's far side.
            let leaf = u < 0 ? pow(abs(cx) - 1.9, 2) + u * u < 5.2 : abs(cx) < 4.1 - u * 1.3
            if leaf, abs(fy - stem) > 1.9 { return abs(cx) < 0.6 && u < 1 ? .red : .glaze }
            return .clay
        case .lotus:
            // Buds and open flowers by turns, on looped stalks.
            let cx = Double(mod(x, 14)) - 6.5, open = mod(x, 28) < 14
            if y >= 11 {
                let loop = pow((Double(mod(x + 7, 14)) - 6.5) / 7, 2)
                return abs(Double(y) - 11 - 2.4 * (1 - loop)) < 0.8 ? .glaze : .clay
            }
            if open {
                let spread = 1.3 + (10 - Double(y)) * 0.42
                if abs(abs(cx) - spread) < 1.1 { return .glaze }
                return abs(cx) < 1.1 && y < 10 ? .red : .clay
            }
            return abs(cx) < 3 * sin(.pi * (Double(y) + 0.8) / 12) ? .glaze : .clay
        case .plait:
            // Two cords that cross, with an eye in each loop.
            let a = 4.2 * cos(fx * .pi / 10), over = mod(x, 20) < 10
            let onA = abs(fy - a) < 1.6, onB = abs(fy + a) < 1.6
            if onA && onB { return over ? .glaze : .red }
            if onA { return .glaze }
            if onB { return .red }
            let ex = Double(mod(x + 5, 10)) - 5
            return ex * ex + fy * fy < 2 ? .glaze : .clay
        case .tongues:
            let t = mod(x, 10), edge = min(t, 8 - t)
            if t > 8 { return .clay }
            if y < 1 || y > 12 { return .clay }
            let round = y > 9 ? y - 9 : 0
            if edge < round { return .clay }
            return edge == round || y == 1 ? .glaze : (mod(x, 20) < 10 ? .glaze : .red)
        case .checks:
            let on = (mod(x, 8) < 4) != (mod(y + 1, 8) < 4)
            if y == 0 || y == 13 { return .glaze }
            return on ? .glaze : (mod(x, 8) % 4 == 1 && mod(y + 1, 8) % 4 == 1 ? .red : .clay)
        case .zigzag:
            let d = abs(mod(x, 16) - 8)
            let v = Double(y) - 1.5 - Double(d) * 0.9
            if v > -1 && v < 1.4 { return .glaze }
            if v > 2.6 && v < 4.6 { return .red }
            if d == 0 && y > 11 || d == 8 && y < 4 { return .glaze }
            return .clay
        case .palmettes:
            // Fans, one up and one down, on a line that runs between.
            let down = mod(x, 32) >= 16, cx = Double(mod(x, 16)) - 7.5
            let h = down ? fy + 5.8 : 5.8 - fy
            let r = (cx * cx + h * h).squareRoot(), a = atan2(cx, h) * 180 / .pi
            if r < 2.2 { return .red }
            if r < 3.2 { return .clay }
            let reach = 11 - abs(a) / 16
            if r < reach, abs(a) < 80 { return abs(a / 22 - (a / 22).rounded()) < 0.33 ? .glaze : .clay }
            return abs(h) < 1 ? .glaze : .clay
        case .net:
            let a = mod(x + y, 14), b = mod(x - y, 14)
            if a < 2 || b < 2 { return .glaze }
            return (6...9).contains(a) && (6...9).contains(b) ? .red : .clay
        }
    }

    private static func mod(_ a: Int, _ b: Int) -> Int { ((a % b) + b) % b }
}
