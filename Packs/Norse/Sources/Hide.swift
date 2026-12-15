import Foundation
import LoomKit

/// What one night has settled about its serpent: its skin, its wools, how it
/// coils, what head it has, and what is strewn about it. Choice 0 of each is
/// how the serpent was first drawn.
struct Hide: Equatable {
    /// Down the middle of the body.
    enum Skin: Int, CaseIterable { case pellets, line, ladder, plait, scales, beads, slant, halves }
    /// The body's wool, and the wool of what is on it.
    enum Dye: Int, CaseIterable {
        case madder, woad, weld, linen
        var field: ThreadColor { [.red, .glaze, .slip, .clay][rawValue] }
        var detail: ThreadColor { [.slip, .slip, .red, .red][rawValue] }
    }
    /// How a half gets from one side of the crossing to the other: sharply as
    /// a rune band, in round loops, with a ripple, or straight as a rafter.
    enum Coil: Int, CaseIterable { case sharp, round, ripple, rafter }
    /// Where the crossings fall.
    enum Knot: Int, CaseIterable { case middle, even, ends, gathered }
    /// What lies between the two halves where they run side by side.
    enum Between: Int, CaseIterable { case bare, dots, lozenges, zigzag, bars }
    enum Head: Int, CaseIterable { case turnedUp, fromAbove, slender, open }
    enum Marks: Int, CaseIterable { case mixed, lozenges, sprigs, dots, firs, rings, herd, chevrons }
    /// The band woven under their feet.
    enum Ground: Int, CaseIterable { case bare, teeth, stripes, lozenges, blocks, pellets, waves }
    enum Cord: Int, CaseIterable { case twist, blocks, pales }

    var skin = Skin.pellets, dye = Dye.madder, coil = Coil.sharp, knot = Knot.middle, between = Between.bare
    var head = Head.turnedUp, marks = Marks.mixed, spacing = 0, ground = Ground.bare, cord = Cord.twist

    init(seed: UInt64) {
        let night = Night(seed: seed)
        func pick<T: CaseIterable>(_ slot: Int) -> T { let all = Array(T.allCases); return all[night.choice(slot, of: all.count)] }
        (skin, dye, coil, knot, between) = (pick(0x51), pick(0x52), pick(0x53), pick(0x54), pick(0x55))
        (head, marks, ground, cord) = (pick(0x56), pick(0x57), pick(0x59), pick(0x5A))
        spacing = night.choice(0x58, of: 3)
    }

    /// How wide the body is. A pattern needs a thread more than pellets do.
    var width: Double { skin == .pellets ? 6 : 7 }

    /// The thread at `along` the body and `off` its middle, inside its edges.
    func thread(along s: Double, off t: Double) -> ThreadColor {
        let m = s - (s / 6).rounded(.down) * 6, lit: Bool
        switch skin {
        case .pellets: lit = false
        case .line: lit = abs(t) < 0.8
        case .ladder: lit = m < 2
        case .plait:
            let a = s * 2 * .pi / 11, other: ThreadColor = dye == .woad ? .red : .glaze
            if abs(t + 1.7 * sin(a)) < 0.75 { return cos(a) > 0 ? detail : other }
            if abs(t - 1.7 * sin(a)) < 0.75 { return cos(a) > 0 ? other : detail }
            return dye.field
        case .scales: let n = s + abs(t) * 1.1; lit = n - (n / 6).rounded(.down) * 6 < 1.7
        case .beads:
            let d = ((m - 3) / 2.5) * ((m - 3) / 2.5) + (t / 2.3) * (t / 2.3)
            if d < 0.16 { return dye == .woad ? .red : .glaze }
            lit = d < 1
        case .slant: let n = s + t; lit = n - (n / 6).rounded(.down) * 6 < 2.6
        case .halves: lit = t > 0.2
        }
        return lit ? detail : dye.field
    }

    private var detail: ThreadColor { dye.detail }

    /// Where along a crossing the halves change sides, from 0 to 1. Always an
    /// odd number, so that each half leaves by the side it did not come in at,
    /// and always more in a wilder mood.
    func knees(_ mood: Mood) -> [Double] {
        func even(_ n: Int, _ a: Double = 0.1, _ b: Double = 0.9) -> [Double] { (0..<n).map { a + (b - a) * Double($0) / Double(n - 1) } }
        switch (knot, mood) {
        case (.middle, _): return SerpentDrawing.knees(mood)
        case (.even, .calm): return even(3, 0.2, 0.8)
        case (.even, .wonder): return even(5, 0.12, 0.88)
        case (.even, .storm): return even(7)
        case (.ends, .calm): return [0.12, 0.5, 0.88]
        case (.ends, .wonder): return [0.1, 0.19, 0.5, 0.81, 0.9]
        case (.ends, .storm): return [0.1, 0.19, 0.28, 0.5, 0.72, 0.81, 0.9]
        case (.gathered, .calm): return even(3, 0.4, 0.6)
        case (.gathered, .wonder): return even(5, 0.31, 0.69)
        case (.gathered, .storm): return even(7, 0.2, 0.8)
        case (_, .dark): return even(9)
        }
    }

    /// From 1 to -1 and back as `u` goes from 0 to 1, over each knee in turn.
    func swing(_ u: Double, _ knees: [Double], sharp: Double) -> Double {
        switch coil {
        case .sharp: return SerpentDrawing.swing(u, knees, sharp: sharp)
        case .round: return SerpentDrawing.swing(u, knees, sharp: sharp * 0.55)
        case .ripple: return SerpentDrawing.swing(u, knees, sharp: sharp * 0.8)
        case .rafter: return knees.reduce(1.0) { $0 * -max(-1, min(1, ($1 == u ? 0 : (u - $1)) * sharp * 0.46)) }
        }
    }

    // MARK: Small marks

    /// Charts of the small marks: `#` in the mark's wool, `o` in weld. All are
    /// upright things or the same both ways; none hooks, turns, or puts a
    /// cross in a ring.
    /// None is a bare stem with arms, nor an arrow on a stick: at this size
    /// those are runes. A test looks for them.
    static let charts: [Marks: [[[Character]]]] = [
        .lozenges: ["..#..|.#.#.|#.o.#|.#.#.|..#..", "..#..|.###.|##o##|.###.|..#..", "...#...|..#.#..|.#...#.|#..o..#|.#...#.|..#.#..|...#..."],
        .sprigs: [".###.|##o##|.###.|..#..|.##..|..#..", "...##|..###|.###.|###..|##...|#....", "..#..|.#.#.|..#..|.#.#.|..#.."],
        .dots: ["..o..|.....|#...#", "#...#|.....|..o..", "#..o..#"],
        .firs: ["..#..|.###.|#####|.###.|#####|.###.", "..#..|.###.|.###.|#####|#####|.###.", "...#...|..###..|.#####.|..###..|.#####.|#######|..###.."],
        .rings: [".###.|#...#|#.o.#|#...#|.###.", ".#.|#.#|.#.", ".#...#.|#.#.#.#|.#...#."],
        .herd: ["......##.|#...####.|.######..|.######..|.#....#..|.#....#..", ".##......|.####...#|..######.|..######.|..#....#.|..#....#.", "....##.|#..####|.#####.|.#...#.|.#...#."],
        .chevrons: ["...#...|..#.#..|.#...#.", "#...#...#|.#.#.#.#.|..#...#..", "..#..|.#.#.|#...#|..#..|.#.#.|#...#"],
    ].mapValues { $0.map { $0.split(separator: "|").map(Array.init) } }

    /// The mark at (x, y) of a scene's open ground, if one falls there.
    func mark(_ x: Int, _ y: Int, _ s: Stretch) -> ThreadColor? {
        // The small horses are only a pattern, as in the old weavings, but not
        // in the story that is about a horse.
        let marks = self.marks == .herd && s.story == "wall" ? .sprigs : self.marks
        guard let charts = Self.charts[marks] else { return SerpentDrawing.mark(x, y, s) }
        let (cw, ch) = [(30, 25), (38, 21), (25, 32)][spacing]
        let down = y + s.scene * 128, cy = floorDiv(down, ch), stagger = marks == .herd ? 0 : mod(cy, 2) * cw / 2
        let cx = floorDiv(x + stagger, cw), h = hash2(cx, cy, seed: s.seed ^ 0x10E)
        let share: [Mood: UInt64] = [.calm: 34, .wonder: 52, .storm: 62, .dark: 70]
        guard h % 100 < share[s.mood] ?? 34 else { return nil }
        let chart = charts[Int((h >> 28) % UInt64(charts.count))]
        let row = down - (cy * ch + 6 + Int((h >> 16) % 6)), col = x + stagger - (cx * cw + 7 + Int((h >> 8) % 6))
        guard chart.indices.contains(row), chart[row].indices.contains(col) else { return nil }
        let wool: ThreadColor = s.mood == .dark ? .glaze : (h >> 24) % 2 == 0 ? .glaze : .red
        switch chart[row][col] {
        case "#": return wool
        case "o": return s.mood == .dark ? .glaze : .slip
        default: return nil
        }
    }

    /// What grows or floats under people's feet already.
    private static let grounds: Set<String> = ["sea", "grass", "snow", "hay", "midgard-serpent", "fishing-boat"]

    /// The band under the feet: `y` counts down from just below the ground line.
    func band(_ x: Int, _ y: Int, _ s: Stretch) -> ThreadColor? {
        guard y >= 0, y < 6, ground != .bare, Self.grounds.isDisjoint(with: s.names) else { return nil }
        let dark = s.mood == .dark, warm: ThreadColor = dark ? .glaze : .red, bright: ThreadColor = dark ? .clay : .slip
        switch ground {
        case .bare: return nil
        case .teeth: if y == 5 { return .glaze }; return abs(mod(x, 10) - 5) <= y ? warm : nil
        case .stripes: return [.glaze, nil, warm, bright, warm, .glaze][y]
        case .lozenges:
            if y == 5 || y == 0 { return .glaze }
            return abs(mod(x, 8) - 4) + abs(2 * y - 5) / 2 <= 2 ? (mod(x, 16) < 8 ? warm : bright) : nil
        case .blocks: if y == 0 || y == 5 { return .glaze }; return mod(x, 12) < 6 ? warm : bright
        case .pellets: if y == 0 || y == 5 { return .glaze }; return (y == 2 || y == 3) && mod(x, 6) < 2 ? (mod(x, 12) < 6 ? warm : .glaze) : nil
        case .waves: let d = Double(y) - 2.5 - 1.8 * sin(Double(x) * .pi / 8); return abs(d) < 0.8 ? .glaze : d > 0 && d < 2.2 ? warm : nil
        }
    }

    // MARK: The quiet border

    /// After the story: a narrow cord in two wools, `across` from 0 to 3.
    func cordThread(_ along: Int, _ across: Int) -> ThreadColor {
        switch cord {
        case .twist: return SerpentDrawing.cord(along, across)
        case .blocks: return mod(along, 10) < 5 ? ((1...2).contains(across) ? .red : .clay) : (across == 0 || across == 3 ? .glaze : .clay)
        case .pales: return across == 0 || across == 3 ? .glaze : mod(along, 6) < 3 ? .red : .clay
        }
    }

    // MARK: The weaver's mark

    /// The night's own mark, for the loop the serpent makes at the cloth's
    /// beginning. A seed whose mark would look like a cross in a ring, a
    /// spoked wheel or one large cross gives way to the next.
    static func mark(seed: UInt64) -> Motif {
        var motif = WeaversMark.motif(seed: seed)
        // Hashed once first, so that neighbouring seeds do not try each
        // other's marks in turn.
        var others = SeededRandom(seed: hash2(0, 0x3A5C, seed: seed))
        for _ in 0..<200 where looksLikeASign(motif) { motif = WeaversMark.motif(seed: others.next()) }
        return motif
    }

    /// Strict on purpose: it also turns down some harmless charts, and there
    /// are always others.
    static func looksLikeASign(_ m: Motif) -> Bool {
        let c = m.width / 2
        // The mark is the same in all eight wedges, so one quarter tells all.
        // Which way round from the middle each distance has a thread, in 24 parts.
        var round = [Set<Int>](repeating: [], count: c * 2 + 1)
        var upright = (lit: 0, all: 0), slanting = (lit: 0, all: 0)
        for y in -c...c {
            for x in -c...c {
                let on = m.isSet(x: c + x, y: c + y) ? 1 : 0, r = Int(Double(x * x + y * y).squareRoot().rounded())
                guard r > 1 else { continue }
                if on == 1 { round[r].insert(Int((atan2(Double(y), Double(x)) + .pi) / (2 * .pi) * 24 + 0.5) % 24) }
                if 2 * min(abs(x), abs(y)) <= max(abs(x), abs(y)) { upright.lit += on; upright.all += 1 } else { slanting.lit += on; slanting.all += 1 }
            }
        }
        // A ring, or most of one, with arms inside it.
        func arm(_ dx: Int, _ dy: Int, within r: Int) -> Bool {
            var run = 0
            for k in 0..<r {
                run = m.isSet(x: c + k * dx, y: c + k * dy) ? run + 1 : 0
                if run >= 2 { return true }
            }
            return false
        }
        for r in 4...c {
            let circle = round[r].union(round[r - 1]).count >= 22
            let square = (0...r).filter { m.isSet(x: c + r, y: c + $0) }.count * 10 >= (r + 1) * 8
            if circle || square, arm(1, 0, within: r) || arm(1, 1, within: r) { return true }
        }
        // One large upright cross: the arms full and the corners empty.
        let arms = Double(upright.lit) / Double(upright.all), corners = Double(slanting.lit) / Double(slanting.all)
        return arms > corners * 1.35 || (arm(1, 0, within: c + 1) && arms > corners * 1.1)
    }
}
