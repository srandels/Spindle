import Foundation
import LoomKit

/// What grows and stands in gardens and along paths.
extension Things {
    /// Five petals round a red eye.
    private static func bloom(_ k: inout Ink, _ x: Double, _ y: Double, _ r: Double, _ c: ThreadColor = .clay) {
        let petals: [Shape] = (0..<5).map { i in let t = Double(i) * 72 * .pi / 180; return ell(x + sin(t) * r * 0.62, y - cos(t) * r * 0.62, r * 0.5, r * 0.5) }
        k.group(petals, c); k.dot(P(x, y), r * 0.3, c == .red ? .clay : .red)
    }

    static func plum(_ look: Look = .plain) -> Drawing {
        let shape = look.choice(0, of: 3), c: ThreadColor = look.choice(1, of: 2) == 1 ? .red : .clay
        var k = Ink()
        let limbs: [[(Double, Double)]], blooms: [(Double, Double)]
        switch shape {
        case 1:
            limbs = [[(10, 0), (4, -20), (12, -38), (-2, -58), (-20, -66)], [(10, -36), (28, -50), (34, -70)], [(0, -56), (8, -78)], [(6, -22), (-14, -34)]]
            blooms = [(-24, -70), (-10, -60), (30, -56), (36, -74), (9, -82), (2, -66), (-16, -37), (20, -42), (-4, -28)]
        case 2:
            limbs = [[(-6, 0), (-12, -22), (2, -36), (-4, -58), (10, -84)], [(0, -38), (24, -44), (38, -38)], [(-12, -24), (-30, -36), (-34, -54)], [(-2, -60), (-18, -74)]]
            blooms = [(11, -88), (4, -70), (26, -48), (40, -40), (-36, -58), (-26, -36), (-20, -78), (-4, -50), (14, -44)]
        default:
            limbs = [[(-10, 0), (-4, -20), (-14, -38), (4, -54), (22, -60), (36, -54)], [(-13, -38), (-28, -52), (-26, -74)], [(4, -54), (4, -78)], [(-5, -22), (14, -32)]]
            blooms = [(38, -57), (24, -66), (12, -56), (-27, -78), (-30, -60), (4, -83), (8, -68), (16, -35), (-14, -48)]
        }
        k.group(limbs.enumerated().map { path($1, $0 == 0 ? 5 : 2.6) }, .slip)
        for (i, (x, y)) in blooms.enumerated() { bloom(&k, x, y, i % 3 == 0 ? 7 : 5.8, c) }
        return k.done()
    }

    /// Wisteria on a trellis, in long red tassels.
    static func wisteria(_ look: Look = .plain) -> Drawing {
        let c: ThreadColor = look.choice(0, of: 2) == 1 ? .clay : .red, long = [0.0, 8, -6][look.choice(1, of: 3)]
        var k = Ink()
        k.group([path([(-38, 0), (-38, -92)], 3.4), path([(38, 0), (38, -92)], 3.4)], .clay)
        k.group([path([(-30, 0), (-34, -30), (-27, -58), (-34, -88)], 4.4)], .slip)
        for (i, x) in stride(from: -27.0, through: 28, by: 11).enumerated() {
            let n = i % 2 == 0 ? 6 : 4
            let drop = 34 + long + (i % 2 == 0 ? 8 : -6)
            for j in 0..<n {
                let u = Double(j) / Double(n)
                k.group([ell(x, -86 + u * drop, 4.8 * (1 - u * 0.72), 4)], c)
            }
        }
        k.group([path([(-48, -92), (48, -92)], 3.4)], .clay)
        for (x, r) in [(-40.0, -20.0), (-24, 16), (-8, -14), (10, 18), (27, -16), (42, 14)] { k.group([ell(x, -95, 8, 3.4, r)], .slip) }
        return k.done()
    }

    static func willow(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let sway = rng.double(in: -2...4), wind = [2.0, 12, -5][look.choice(0, of: 3)]
        var k = Ink()
        k.group([path([(-6, 0), (-9, -26), (-2, -52), (-8, -80)], 6), path([(-3, -50), (14, -78)], 4)], .slip)
        let crown = [(-40.0, -66.0, 40.0), (-30, -80, 60), (-18, -90, 50), (-5, -95, 36), (8, -95, 60), (20, -90, 70), (31, -80, 52), (40, -67, 40)]
        for (x, y, l) in crown {
            let pts: [(Double, Double)] = (0...6).map { i in let u = Double(i) / 6; return (x + (wind + sway) * u * u, y + l * u) }
            k.group([path([(x * 0.2, -84), (x * 0.7, y - 4), (x, y)], 1)], .slip)
            k.line(pts, 1.4)
            for i in 1...5 { let p = pts[i]; k.group([ell(p.0 - 2.6, p.1, 3.2, 1, -60), ell(p.0 + 2.6, p.1 + 2, 3.2, 1, 60)], .slip) }
        }
        return k.done()
    }

    static func camellia(_ look: Look = .plain) -> Drawing {
        let c: ThreadColor = look.choice(0, of: 2) == 1 ? .clay : .red
        var k = Ink()
        k.group([path([(0, 0), (1, -16), (-8, -30)], 4), path([(1, -14), (11, -30)], 3.4)], .slip)
        for (x, y, r) in [(-18.0, -24.0, -30.0), (-22, -38, 20), (-12, -50, -24), (2, -54, 30), (15, -47, -16), (22, -34, 26), (16, -20, -26), (0, -36, 10), (-6, -22, 24), (8, -28, -40)] {
            k.group([ell(x, y, 9, 5, r)], .slip); let a = r * .pi / 180; k.line([(x - cos(a) * 6, y - sin(a) * 6), (x + cos(a) * 6, y + sin(a) * 6)], 1, .glaze)
        }
        for (x, y, r) in [(-14.0, -37.0, 7.0), (9, -44, 7.4), (14, -27, 6)] {
            k.group([ell(x - r * 0.45, y, r * 0.7, r * 0.8), ell(x + r * 0.45, y, r * 0.7, r * 0.8), ell(x, y - r * 0.4, r * 0.8, r * 0.7)], c)
            k.group([ell(x, y + 1, r * 0.3, r * 0.34)], c == .red ? .clay : .red)
        }
        return k.done()
    }

    static func chrysanthemums(_ look: Look = .plain) -> Drawing {
        let shape = look.choice(0, of: 3), mix = look.choice(1, of: 2)
        var k = Ink()
        let heads: [(Double, Double, Double)] = [[(-18, -34, 10), (3, -50, 12), (21, -30, 9)], [(-12, -42, 13), (15, -32, 11)], [(-24, -26, 8), (-8, -44, 10), (10, -32, 9), (25, -46, 9)]][shape]
        for (x, y, _) in heads {
            k.line([(x * 0.4, 0), (x * 0.9, y * 0.5), (x, y)], 1.8)
            for f in [-1.0, 1] { k.group([poly([(x * 0.7, y * 0.36), (x * 0.7 + f * 8, y * 0.36 - 6), (x * 0.7 + f * 12, y * 0.36 - 1), (x * 0.7 + f * 6, y * 0.36 + 3)])], .slip) }
        }
        for (i, (x, y, r)) in heads.enumerated() {
            let c: ThreadColor = (i + mix) % 2 == 0 ? .red : .clay, ink: ThreadColor = c == .red ? .clay : .glaze
            k.group((0..<12).map { i in let t = Double(i) * 30 * .pi / 180; return ell(x + sin(t) * r * 0.66, y - cos(t) * r * 0.66, r * 0.4, r * 0.22, Double(i) * 30 - 90) } + [ell(x, y, r * 0.7, r * 0.7)], c)
            for i in 0..<12 { let t = (Double(i) * 30 + 15) * .pi / 180; k.line([(x + sin(t) * r * 0.4, y - cos(t) * r * 0.4), (x + sin(t) * r * 0.92, y - cos(t) * r * 0.92)], 1, ink) }
            k.dot(P(x, y), r * 0.24, ink)
        }
        return k.done()
    }

    static func pampas(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let lean = [1.0, 1.7, -1][look.choice(0, of: 3)], s = rng.double(in: -2...2)
        var k = Ink()
        for (x, h, l) in [(-16.0, 50.0, 8.0), (-8, 66, 12), (0, 78, 16), (8, 60, 18), (16, 46, 16)] {
            let tip = (x + (l + s) * lean, -h)
            k.line([(x * 0.4, 0), (x * 0.8 + l * 0.3 * lean, -h * 0.6), tip], 1.4)
            k.group([poly([(tip.0 - 3 * lean, tip.1 + 6), (tip.0 - 2 * lean, tip.1 - 6), (tip.0 + 5 * lean, tip.1 - 13), (tip.0 + 14 * lean, tip.1 - 11), (tip.0 + 21 * lean, tip.1 - 2), (tip.0 + 12 * lean, tip.1 - 3), (tip.0 + 5 * lean, tip.1)])], .clay)
            for j in 0..<3 { let u = Double(j) * 5; k.line([(tip.0 + (u - 1) * lean, tip.1 - 1 - u * 0.2), (tip.0 + (u + 5) * lean, tip.1 - 9 + u * 0.2)], 1, .slip) }
        }
        for (x, h) in [(-22.0, 24.0), (-12, 34), (12, 32), (23, 22)] { k.line([(x * 0.3, 0), (x * 0.7, -h), (x * 1.3, -h * 0.7)], 1.6, .slip) }
        return k.done()
    }

    static func irises(_ look: Look = .plain) -> Drawing {
        let c: ThreadColor = [.red, .clay, .slip][look.choice(0, of: 3)], few = look.choice(1, of: 2) == 1
        var k = Ink()
        let heads = few ? [(-10.0, -44.0), (12, -54)] : [(-24.0, -38.0), (-5, -54), (13, -42), (28, -50)]
        for (x, y) in heads {
            for (dx, h) in [(-7.0, 0.72), (6, 0.84), (-3, 0.6)] { k.group([poly([(x + dx * 0.4 - 1.6, 0), (x + dx * 0.4 + 1.6, 0), (x + dx * 1.2, y * h)])], .slip) }
            k.line([(x, 0), (x, y)], 1.6)
            k.group([ell(x, y - 8, 3.4, 6.4), ell(x - 6, y - 1, 6, 3.2, -34), ell(x + 6, y - 1, 6, 3.2, 34)], c)
            k.line([(x - 2, y - 2), (x - 7, y)], 1.2, c == .clay ? .red : .clay); k.line([(x + 2, y - 2), (x + 7, y)], 1.2, c == .clay ? .red : .clay)
        }
        k.line([(-36, -0.8), (36, -0.8)], 1.6)
        return k.done()
    }

    static func lotus(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.line([(-42, -1), (42, -1)], 1.6); k.line([(-34, -4), (-18, -4)], 1, .slip); k.line([(16, -4), (36, -4)], 1, .slip)
        let leaf: [(Double, Double, Double)] = [[(-27, -22, 15), (25, -15, 13)], [(-20, -13, 13), (27, -27, 14)], [(-29, -17, 12), (4, -9, 12), (31, -25, 12)]][way]
        for (x, y, r) in leaf {
            k.line([(x, 0), (x, y)], 1.6); k.group([ell(x, y, r, r * 0.4)], .slip)
            for a in [-60.0, -20, 20, 60] { let t = a * .pi / 180; k.line([(x, y), (x + sin(t) * r * 0.9, y - cos(t) * r * 0.34)], 1, .clay) }
        }
        let head: [(Double, Double, Double)] = [[(0, -42, 1), (12, -27, 0.6)], [(2, -38, 1.1)], [(-12, -40, 0.9), (14, -44, 0.8)]][way]
        for (x, y, s) in head {
            k.line([(x, 0), (x, y)], 1.6)
            for (dx, t) in [(-9.0, -54.0), (9, 54), (-5, -28), (5, 28), (0, 0)] { k.group([ell(x + dx * s, y - 4 * s - (20 - abs(dx)) * 0.2 * s, 4 * s, 8.4 * s, t)], abs(dx) == 5 ? .red : .clay) }
        }
        return k.done()
    }

    /// A pond with its stones, and koi turning in it.
    static func koiPond(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.group([ell(0, -13, 46, 12)], .slip)
        k.line(arcPts(0, -13, 37, 8, from: 110, to: 160, steps: 6), 1, .clay); k.line(arcPts(0, -13, 37, 8, from: -70, to: -20, steps: 6), 1, .clay)
        func koi(_ x: Double, _ y: Double, _ f: Double, _ c: ThreadColor) {
            k.group([poly([(x - 9 * f, y), (x - 17 * f, y - 4.4), (x - 15 * f, y + 3.6)]), ell(x, y, 10.6, 3.8, 4 * f)], c)
            k.flat(ell(x - 2 * f, y - 1, 3.4, 2), c == .red ? .clay : .red); k.flat(ell(x + 5 * f, y - 0.6, 2, 1.8), c == .red ? .clay : .red); k.dot(P(x + 8 * f, y - 0.8), 0.9)
        }
        koi(way == 1 ? 13 : -13, -16, way == 1 ? -1 : 1, .clay); koi(way == 2 ? 10 : 15, -8.6, way == 2 ? 1 : -1, way == 2 ? .clay : .red)
        for (x, w, h) in [(-43.0, 8.0, 6.0), (-31, 7, 5), (33, 9, 6.6), (45, 6, 5)] { k.group([poly(arcPts(x, 0, w, h * 1.3, from: -90, to: 90, steps: 8))], .clay) }
        return k.done()
    }

    static func stoneLantern(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        if way == 1 {
            // The low kind with three legs, for the water's edge.
            for x in [-15.0, 15] { k.group([path([(x * 0.5, -20), (x, -10), (x * 1.1, 0)], 5)], .clay) }
            k.group([poly([(-9, -20), (9, -20), (9, -34), (-9, -34)])], .clay); k.flat(poly([(-4, -23), (4, -23), (4, -31), (-4, -31)]), .red)
            k.group([poly([(-25, -33), (-12, -42), (12, -42), (25, -33)])], .slip); k.group([ell(0, -45, 4, 3.4)], .slip)
            return k.done()
        }
        k.group([poly([(-13, 0), (-10, -7), (10, -7), (13, 0)])], .clay)
        k.group([poly([(-4.4, -7), (-4.4, -32), (4.4, -32), (4.4, -7)])], .clay); k.line([(-4, -19), (4, -19)], 1.2)
        k.group([poly([(-7, -32), (-13, -39), (13, -39), (7, -32)])], .slip)
        k.group([poly([(-9, -39), (-9, -54), (9, -54), (9, -39)])], .clay)
        if way == 2 { k.dot(P(0, -46.5), 4.6, .red) } else { k.flat(poly([(-4.4, -42), (4.4, -42), (4.4, -51), (-4.4, -51)]), .red) }
        k.group([poly([(-20, -53), (-17, -58), (-6, -66), (6, -66), (17, -58), (20, -53)])], .slip)
        k.group([ell(0, -70, 3.6, 4.4)], .slip)
        return k.done()
    }

    static func torii(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3), c: ThreadColor = way == 2 ? .slip : .red
        var k = Ink()
        for f in [-1.0, 1] { k.group([poly([(f * 27, 0), (f * 21, 0), (f * 19, -80), (f * 24, -80)])], c); k.group([poly([(f * 29, 0), (f * 19, 0), (f * 19, -6), (f * 28, -6)])], .glaze) }
        k.group([poly([(-34, -58), (34, -58), (34, -64), (-34, -64)])], c)
        k.group([poly([(-4, -64), (4, -64), (4, -76), (-4, -76)])], .clay)
        k.group([poly([(-38, -76), (38, -76), (42, -84), (0, -81), (-42, -84)])], c)
        k.group([poly([(-42, -84), (0, -81), (42, -84), (46, -91), (0, -87), (-46, -91)])], .glaze)
        if way == 1 {
            // The straw rope, with its folded papers.
            k.group([path([(-20, -54), (-8, -48), (8, -48), (20, -54)], 3)], .clay)
            for x in [-10.0, 0, 10] { k.line([(x, -46), (x + 3, -42), (x, -39), (x + 3, -35)], 2.4, .slip) }
        }
        return k.done()
    }

    static func shrine(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 2)
        var k = Ink()
        k.group([poly([(-20, 0), (-20, -12), (20, -12), (20, 0)])], .clay); k.line([(-20, -6), (20, -6)], 1); k.line([(-7, -12), (-7, -6)], 1); k.line([(7, -6), (7, 0)], 1)
        k.group([poly([(-14, -12), (-14, -38), (14, -38), (14, -12)])], way == 1 ? .red : .clay)
        k.group([poly([(-7, -13), (-7, -33), (7, -33), (7, -13)])], .slip); k.line([(0, -32), (0, -14)], 1.2)
        k.dot(P(-2.6, -23), 1, .clay); k.dot(P(2.6, -23), 1, .clay)
        k.group([poly([(-27, -36), (-14, -48), (0, -58), (14, -48), (27, -36), (16, -39), (-16, -39)])], .slip)
        for x in [-12.0, -4, 4, 12] { k.line([(x * 0.4, -55), (x, -41)], 1) }
        for f in [-1.0, 1] { k.group([path([(f * -3, -55), (f * 6, -66)], 2.4)], .clay) }
        k.group([path([(-12, -37), (0, -34), (12, -37)], 2)], .clay)
        return k.done()
    }

    // MARK: Underfoot

    static func steppingStones(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        var x = -96.0, up = false
        while x < 92 {
            let w = rng.double(in: 10...14)
            k.group([ell(x, up ? -9 : -3.4, w, 3)], .clay); k.line([(x - w * 0.4, up ? -10 : -4.4), (x + w * 0.2, up ? -10 : -4.4)], 1, .slip)
            x += w * 2 + rng.double(in: 2...5); up.toggle()
        }
        return k.done()
    }

    static func fallen(leaves: Bool, rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        k.line([(-108, -1), (108, -1)], 1.4)
        var x = -102.0
        while x < 102 {
            let y = -4 - rng.double(in: 0...7), t = rng.double(in: -50...50)
            if leaves {
                let c: ThreadColor = rng.int(in: 0...2) == 0 ? .slip : .red
                k.group([ell(x, y, 5, 2.2, t)], c); let a = t * .pi / 180
                k.line([(x - cos(a) * 3, y - sin(a) * 3), (x + cos(a) * 7, y + sin(a) * 7)], 1)
            } else { k.group([ell(x, y, 2.8, 1.7, t)], rng.int(in: 0...3) == 0 ? .red : .clay) }
            x += rng.double(in: leaves ? 13...20 : 8...14)
        }
        return k.done()
    }

    /// Young rice standing in water.
    static func paddy(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        k.line([(-108, -1), (108, -1)], 1.8); k.line([(-108, -12), (108, -12)], 1, .slip)
        for (row, y) in [(0, -11.0), (1, -2.0)] {
            for x in stride(from: -100.0 + Double(row) * 9, through: 100, by: 18) {
                let h = rng.double(in: 7...9)
                k.line([(x, y), (x - 4, y - h)], 1.3, .slip); k.line([(x, y), (x + 0.4, y - h - 2)], 1.3); k.line([(x, y), (x + 5, y - h)], 1.3, .slip)
            }
        }
        for x in [-82.0, -28, 26, 80] { k.line([(x, -6), (x + 11, -6)], 1, .slip) }
        return k.done()
    }
}
