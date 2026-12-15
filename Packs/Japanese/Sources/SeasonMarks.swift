import Foundation
import LoomKit

/// The season drawn otherwise than in the first place: large, loose on the
/// wind, or both together. Each drawing is worked out once and then only
/// looked up, since a cloth asks for it thread by thread.
enum SeasonMarks {
    /// A small drawing about its own middle; nil where the wind shows through.
    struct Stamp: Sendable {
        let half: Int
        let threads: [ThreadColor?]
        subscript(x: Int, y: Int) -> ThreadColor? {
            abs(x) <= half && abs(y) <= half ? threads[(y + half) * (2 * half + 1) + x + half] : nil
        }

        /// `at` gives the drawing; a rim of bare ground is added round it.
        init(_ half: Int, _ at: (Double, Double) -> ThreadColor?) {
            self.half = half
            let n = 2 * half + 1
            var cells = (0..<(n * n)).map { i in at(Double(i % n - half), Double(i / n - half)) }
            let drawn = cells
            for y in 0..<n { for x in 0..<n where drawn[y * n + x] == nil {
                for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                    let (ax, ay) = (x + dx, y + dy)
                    if ax >= 0, ax < n, ay >= 0, ay < n, drawn[ay * n + ax] != nil { cells[y * n + x] = .clay }
                }
            } }
            threads = cells
        }
    }

    /// `kind` 1 is large, 2 loose and many, 3 the two together.
    static func thread(_ sx: Int, _ sy: Int, _ seed: UInt64, _ season: Season, _ kind: Int, oneIn: UInt64) -> ThreadColor? {
        if kind != 2, let c = stamp(sx, sy, seed ^ 0xB16, set(season, large: true), across: 46, down: 40, oneIn: kind == 1 ? max(oneIn * 2 / 3, 1) : oneIn) { return c }
        if kind != 1, let c = stamp(sx, sy, seed ^ 0x10C, set(season, large: false), across: 16, down: 14, oneIn: kind == 2 ? max(oneIn * 3 / 4, 1) : oneIn + 1) { return c }
        return nil
    }

    private static func stamp(_ sx: Int, _ sy: Int, _ seed: UInt64, _ stamps: [Stamp], across: Int, down: Int, oneIn: UInt64) -> ThreadColor? {
        let cy = floorDiv(sy, down), shifted = sx + (mod(cy, 2) == 0 ? 0 : across / 2), cx = floorDiv(shifted, across)
        let h = hash2(cx, cy, seed: seed)
        guard h % oneIn == 0 else { return nil }
        let s = stamps[Int((h >> 40) % UInt64(stamps.count))]
        let px = cx * across + s.half + Int((h >> 8) % UInt64(across - 2 * s.half)), py = cy * down + s.half + Int((h >> 20) % UInt64(down - 2 * s.half))
        return s[shifted - px, sy - py]
    }

    private static func set(_ season: Season, large: Bool) -> [Stamp] {
        switch season {
        case .blossom: return large ? blossoms : petals
        case .maple: return large ? leaves : smallLeaves
        case .snow: return large ? crystals : flakes
        case .stars: return large ? stars : sparks
        }
    }

    // MARK: Spring

    /// A cherry blossom seen from the front, its petals notched.
    private static let blossoms: [Stamp] = [0.0, 36].map { turn in
        Stamp(10) { x, y in
            let d = (x * x + y * y).squareRoot()
            if d < 1.6 { return .red }
            let a = (atan2(x, -y) * 180 / .pi - turn + 720 + 36).truncatingRemainder(dividingBy: 72) - 36
            // How far out this petal reaches at this angle, with a nick at its tip.
            let reach = 8.6 - abs(abs(a) - 14) * 0.13 - (abs(a) < 5 ? 1.8 : 0)
            if d > reach + 1.2 { return nil }
            if d > reach || (abs(a) > 33.5 && d > 2.5) { return .glaze }
            if d > 2.6, d < 5.4, abs(a) < 26, Int(abs(a) / 8) % 2 == 0 { return .red }
            return .clay
        }
    }

    private static let petals: [Stamp] = [-40.0, 10, 55].map { turn in
        Stamp(4) { x, y in
            let t = turn * .pi / 180, u = x * cos(t) + y * sin(t), v = -x * sin(t) + y * cos(t)
            let d = (u * u / 9 + v * v / 2.6).squareRoot()
            return d < 1 ? (u > 1.4 ? .clay : .red) : nil
        }
    }

    // MARK: Autumn

    private static let leaves: [Stamp] = [-24.0, 160, 70].map { turn in
        Stamp(11) { x, y in
            let t = turn * .pi / 180, u = x * cos(t) + y * sin(t), v = -x * sin(t) + y * cos(t)
            let d = (u * u + v * v).squareRoot()
            // The stalk, and seven points.
            if abs(u) < 0.8, v > 0, v < 9.5 { return .glaze }
            let a = atan2(u, -v) * 180 / .pi
            guard abs(a) < 150 else { return d < 2 ? .red : nil }
            let n = (a / 46).rounded(), off = abs(a - n * 46)
            let long = [10.0, 9.2, 7, 5][min(Int(abs(n)), 3)]
            let reach = long - off * (long - 3) / 15
            if d > max(reach, 2.4) { return nil }
            if off < 5.5 * min(1, 2 / max(d, 0.5)), d < long - 2.5, d > 0.8 { return .clay }
            return .red
        }
    }

    /// Small maple leaves, with other leaves among them.
    private static let smallLeaves: [Stamp] = [
        Stamp(4) { x, y in
            let rows = ["...#...", ".#.#.#.", "..###..", "#######", "..###..", ".#.#.#.", "...#..."]
            guard abs(x) <= 3, abs(y) <= 3 else { return nil }
            return Array(rows[Int(y) + 3])[Int(x) + 3] == "#" ? .red : nil
        },
        fallen(30), fallen(-50),
    ]

    /// A plain long leaf, blue-grey, with its rib.
    private static func fallen(_ turn: Double) -> Stamp {
        Stamp(5) { x, y in
            let t = turn * .pi / 180, u = x * cos(t) + y * sin(t), v = -x * sin(t) + y * cos(t)
            let d = u * u / 19 + v * v / 4.4
            return d < 1 ? (abs(v) < 0.5 && u < 2 ? .clay : .slip) : nil
        }
    }

    // MARK: Winter

    /// Flakes as they were drawn by those who first looked at them through a glass.
    private static let crystals: [Stamp] = [0, 1].map { kind in
        Stamp(9) { x, y in
            let d = (x * x + y * y).squareRoot()
            if d > 8.6 { return nil }
            var near = d - 1.8
            for i in 0..<3 {
                let t = Double(i) * .pi / 3, u = abs(x * sin(t) - y * cos(t)), v = abs(x * cos(t) + y * sin(t))
                near = min(near, max(v - 0.62, u - 7.4))
                // Barbs, or a bar across each arm.
                if kind == 0 { near = min(near, max(abs(u - 4 - v) - 0.6, v - 2.4)) } else { near = min(near, max(abs(u - 5) - 0.7, v - 1.8)) }
            }
            // Black close about it, so that it stands out on bare ground too.
            return near <= 0 ? .clay : near < 1.5 ? .glaze : nil
        }
    }

    private static let flakes: [Stamp] = [1.0, 1.8, 2.7].map { r in
        Stamp(4) { x, y in x * x + y * y <= r * r + 0.5 ? .clay : nil }
    }

    // MARK: Summer nights

    private static let stars: [Stamp] = [
        Stamp(9) { x, y in
            // Four long points and four short.
            let a = abs(x), b = abs(y), far = max(a, b), near = min(a, b)
            if a + b < 1.5 { return .red }
            if near < 2.2 - far * 0.27 { return .clay }
            return abs(a - b) < 0.6 && a < 4.5 ? .clay : nil
        },
        // Three joined by a line, as on the old charts of the sky.
        Stamp(10) { x, y in
            let at = [(-7.0, 4.0), (0.0, -5.0), (7.0, 3.0)]
            for (i, p) in at.enumerated() {
                let d = ((x - p.0) * (x - p.0) + (y - p.1) * (y - p.1)).squareRoot()
                if d < 2.4 { return i == 1 && d < 1.3 ? .red : .clay }
            }
            for i in 0..<2 {
                let (p, q) = (at[i], at[i + 1])
                let t = ((x - p.0) * (q.0 - p.0) + (y - p.1) * (q.1 - p.1)) / ((q.0 - p.0) * (q.0 - p.0) + (q.1 - p.1) * (q.1 - p.1))
                if t > 0, t < 1, abs((x - p.0) * (q.1 - p.1) - (y - p.1) * (q.0 - p.0)) / ((q.0 - p.0) * (q.0 - p.0) + (q.1 - p.1) * (q.1 - p.1)).squareRoot() < 0.6 { return .clay }
            }
            return nil
        },
    ]

    private static let sparks: [Stamp] = [
        Stamp(2) { x, y in abs(x) + abs(y) < 1.5 ? .clay : nil },
        Stamp(3) { x, y in abs(x) + abs(y) < 0.5 ? .red : (x == 0 || y == 0) && abs(x) + abs(y) < 3 ? .clay : nil },
        Stamp(2) { x, y in x == 0 && y == 0 ? .clay : nil },
    ]
}
