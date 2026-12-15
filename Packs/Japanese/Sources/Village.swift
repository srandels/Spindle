import Foundation
import LoomKit

/// What people leave about: at the hearth, in the yard, on the shore.
extension Things {
    // MARK: Indoors

    static func hearth(_ look: Look = .plain) -> Drawing {
        let pot = look.choice(0, of: 3)
        var k = Ink()
        k.group([poly([(-30, 0), (-30, -8), (30, -8), (30, 0)])], .slip); k.group([poly([(-24, -8), (-20, -12), (20, -12), (24, -8)])], .clay)
        for (x, h) in [(-9.0, 10.0), (0, 14), (9, 10)] { k.group([poly([(x - 5, -11), (x - 3, -15), (x, -11 - h), (x + 4, -15), (x + 5, -11)])], .red) }
        // The hook hangs from the rafters, with a wooden fish to hold it.
        k.group([path([(0, -96), (0, -50)], 2.6)], .clay)
        k.group([poly([(-13, -66), (-19, -71), (-19, -61)]), ell(0, -66, 14, 4.8)], .slip); k.dot(P(9, -67), 1, .clay); k.line([(-6, -69), (-6, -63)], 1, .clay); k.line([(0, -70), (0, -62)], 1, .clay)
        k.line(arcPts(0, -37, 13, 13, from: -80, to: 80, steps: 10), 2)
        switch pot {
        case 1:
            k.group([poly([(-17, -40), (17, -40), (14, -28), (8, -24), (-8, -24), (-14, -28)])], .slip); k.group([cap(-15, -41, 15, -41, 2.4, 2.4)], .clay); k.group([ell(0, -45, 2.6, 2)], .clay)
        case 2:
            k.group([poly([(11, -34), (23, -42), (24, -39), (14, -28)]), ell(0, -32, 14, 8.4)], .red); k.group([ell(0, -41, 3, 2)], .red); k.line(arcPts(0, -31, 9, 5, from: -60, to: 60, steps: 8), 1.2, .clay)
        default:
            k.group([poly([(11, -34), (23, -42), (24, -39), (14, -28)]), ell(0, -32, 14, 8.4)], .glaze); k.group([ell(0, -41, 3, 2)], .glaze); k.line(arcPts(0, -31, 9, 5, from: -60, to: 60, steps: 8), 1.2, .slip)
        }
        return k.done()
    }

    static func lamp(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.group([poly([(-12, 0), (-12, -4), (12, -4), (12, 0)])], .glaze)
        if way == 1 { k.group([ell(0, -27, 12, 21)], .clay); for y in [-40.0, -33, -26, -19, -12] { let w = 12 * (1 - pow((y + 27) / 21, 2)).squareRoot(); k.line([(-w, y), (w, y)], 1) } }
        else {
            k.group([poly([(-10, -8), (-10, -44), (10, -44), (10, -8)])], .clay)
            k.line([(0, -44), (0, -8)], 1); k.line([(-10, -32), (10, -32)], 1); k.line([(-10, -20), (10, -20)], 1)
            for f in [-1.0, 1] { k.line([(f * 10.6, 0), (f * 10.6, -49)], 2) }
        }
        k.group([poly([(0, -34), (4, -25), (0, -20), (-4, -25)])], .red)
        if way == 2 { k.line(arcPts(0, -48, 9, 9, from: -90, to: 90, steps: 8), 1.6) }
        return k.done()
    }

    static func flowerVase(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.group([poly([(-17, 0), (-15, -5), (15, -5), (17, 0)])], .slip)
        if way == 1 {
            k.line([(0, -24), (-3, -44), (-18, -62)], 2.2); k.line([(-2, -40), (12, -56)], 1.8); k.line([(0, -30), (19, -38)], 1.6)
            for (x, y) in [(-19.0, -64.0), (-10, -54), (12, -58)] { bloomOf(&k, x, y) }
        } else if way == 2 {
            for (x, y, t) in [(-16.0, -44.0, 60.0), (-7, -56, 80), (4, -60, -80), (14, -50, -60), (20, -40, -40)] { k.line([(0, -24), (x * 0.5, y * 0.8), (x, y)], 1.4); k.group([ell(x, y, 8, 2.4, t)], .slip) }
            k.group([ell(0, -42, 5, 5)], .red)
        } else {
            k.line([(0, -24), (2, -46), (14, -64)], 2.2); k.line([(1, -40), (-14, -52)], 1.8)
            for (x, y, r) in [(14.0, -64.0, 11.0), (-16, -53, 9), (4, -46, 8)] { k.group([poly(arcPts(x, y, r, r * 0.6, from: -90, to: 90, steps: 8))], .slip); k.line([(x, y - 1), (x, y - r * 0.5)], 1) }
        }
        k.group([poly([(-5, -27), (5, -27), (4, -22), (11, -14), (8, -5), (-8, -5), (-11, -14), (-4, -22)])], .clay)
        k.line([(-10, -13), (-5, -10), (0, -13), (5, -10), (10, -13)], 1.2, .red)
        return k.done()
    }

    private static func bloomOf(_ k: inout Ink, _ x: Double, _ y: Double) {
        k.group((0..<5).map { i in let t = Double(i) * 72 * .pi / 180; return ell(x + sin(t) * 3.6, y - cos(t) * 3.6, 2.9, 2.9) }, .red); k.dot(P(x, y), 1.6, .clay)
    }

    static func koto(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        for x in [-34.0, 32] { k.group([poly([(x - 4, 0), (x - 2, -9), (x + 4, -9), (x + 6, 0)])], .slip) }
        k.group([poly([(-50, -9), (-48, -16), (-20, -20), (24, -20), (48, -16), (50, -9)])], .clay)
        k.group([poly([(-50, -9), (-48, -16), (-40, -17.4), (-40, -9)]), poly([(50, -9), (48, -16), (40, -17.4), (40, -9)])], way == 1 ? .slip : .red)
        for (i, x) in stride(from: -28.0, through: 28, by: 8).enumerated() { let y = -19 - Double(i % 2) * 0.6; k.group([poly([(x - 2.4, y), (x, y - 6), (x + 2.4, y)])], .clay) }
        k.line([(-42, -19), (-28, -26), (28, -26), (42, -19)], 1)
        if way == 2 { k.lay(.waves, in: [P(-39, -18), P(39, -18), P(39, -9), P(-39, -9)], from: P(0, -9), .slip, size: 0.8) } else { k.line([(-38, -13), (38, -13)], 1, .slip) }
        return k.done()
    }

    static func waterJar(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.group([poly([(-13, 0), (-20, -14), (-18, -27), (-11, -33), (11, -33), (18, -27), (20, -14), (13, 0)])], way == 1 ? .clay : .slip)
        if way == 1 { k.line([(-19, -17), (-11, -13), (-3, -17), (5, -13), (13, -17), (19, -14)], 1.6, .slip) }
        else if way == 2 { for x in [-11.0, 0, 11] { k.dot(P(x, -16), 3, .clay); k.dot(P(x, -16), 1.2, .red) } }
        else { k.flat(poly([(-17, -28), (-11, -32), (11, -32), (17, -28), (12, -20), (7, -25), (1, -17), (-5, -24), (-11, -19)]), .clay) }
        k.group([cap(-13, -34, 13, -34, 2.6, 2.6)], .clay); k.group([path([(4, -36), (18, -50)], 2.2)], .clay); k.group([poly([(-3, -41), (6, -41), (5, -35), (-2, -35)])], .red)
        return k.done()
    }

    static func spinningWheel(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 2)
        var k = Ink()
        k.group([poly([(-34, 0), (-34, -5), (34, -5), (34, 0)])], .slip)
        k.group([path([(14, -4), (14, -28)], 4), path([(-27, -4), (-27, -20)], 3.4)], .slip)
        k.line([(-27, -20), (6, -50)], 1, .red); k.line([(-27, -18), (12, -8)], 1, .red)
        k.line(arcPts(14, -29, 20.6, 20.6, from: 0, to: 360, steps: 36), 4); k.line(arcPts(14, -29, 20.6, 20.6, from: 0, to: 360, steps: 36), 1.8, .clay)
        let n = way == 1 ? 12 : 8
        for i in 0..<n { let t = Double(i) * 360 / Double(n) * .pi / 180; k.line([(14, -29), (14 + sin(t) * 19, -29 - cos(t) * 19)], 1.3) }
        k.group([ell(14, -29, 3.6, 3.6)], .red)
        k.group([ell(-29, -20, 8, 4)], .clay); k.line([(-38, -20), (-18, -20)], 1.4); k.line([(-32, -23), (-30, -17)], 1, .red); k.line([(-28, -23.4), (-26, -17)], 1, .red)
        return k.done()
    }

    static func mats() -> Drawing {
        var k = Ink()
        k.group([poly([(-107, 0), (-107, -7), (107, -7), (107, 0)])], .clay)
        for x in [-107.0, -54, 0, 54] { k.flat(poly([(x, -7), (x + 5, -7), (x + 5, 0), (x, 0)]), .slip); k.flat(poly([(x + 48, -7), (x + 53, -7), (x + 53, 0), (x + 48, 0)]), .slip); k.line([(x, -7), (x, 0)], 1) ; k.line([(x + 9, -3.6), (x + 44, -3.6)], 0.8, .slip) }
        return k.done()
    }

    // MARK: The yard

    static func well(_ look: Look = .plain) -> Drawing {
        let roofed = look.choice(0, of: 2) == 1
        var k = Ink()
        if roofed {
            k.group([path([(-19, -18), (-19, -66)], 3), path([(19, -18), (19, -66)], 3)], .slip)
            k.group([poly([(-31, -62), (-18, -78), (18, -78), (31, -62)])], .slip); for x in [-18.0, -9, 0, 9, 18] { k.line([(x * 0.7, -77), (x, -63)], 1) }
        } else {
            k.group([path([(-19, -18), (-19, -70)], 3), path([(19, -18), (19, -70)], 3), path([(-27, -70), (27, -70)], 3.4)], .slip)
        }
        k.group([ell(0, -57, 6, 6)], .clay); k.dot(P(0, -57), 1.6, .red); k.line([(0, -70), (0, -63)], 1.2); k.line([(-5.6, -56), (-7, -36)], 1.2); k.line([(5.6, -56), (7, -24)], 1.2)
        k.group([poly([(-13, -37), (-1, -37), (-2, -27), (-12, -27)])], .clay); k.line([(-12.6, -33), (-1.4, -33)], 1.4, .red)
        k.group([poly([(-25, 0), (-25, -24), (25, -24), (25, 0)])], .clay)
        for y in [-8.0, -16] { k.line([(-25, y), (25, y)], 1.2) }
        for x in [-25.0, 25] { k.group([poly([(x - 3, 0), (x - 3, -27), (x + 3, -27), (x + 3, 0)])], .slip) }
        return k.done()
    }

    /// Persimmons: on the tree, or hung up to dry.
    static func persimmons(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        func fruit(_ x: Double, _ y: Double, _ r: Double) { k.group([ell(x, y, r, r * 0.86)], .red); k.flat(poly([(x - r * 0.6, y - r * 0.8), (x, y - r * 0.4), (x + r * 0.6, y - r * 0.8), (x, y - r * 1.2)]), .glaze) }
        if way == 1 {
            let limbs: [[(Double, Double)]] = [[(0, 0), (-3, -28), (4, -54), (0, -86)], [(-1, -32), (-22, -50), (-36, -48)], [(3, -50), (24, -66), (38, -62)], [(2, -66), (-16, -82)]]
            k.group(limbs.enumerated().map { path($1, $0 == 0 ? 5 : 2.8) }, .slip)
            for (x, y) in [(-35.0, -40.0), (-22, -41), (38, -54), (25, -57), (-17, -74), (13, -52), (0, -92)] { fruit(x, y, 5.4) }
            return k.done()
        }
        for f in [-1.0, 1] { k.group([path([(f * 32, 0), (f * 32, -80)], 3)], .slip) }
        k.group([path([(-40, -80), (40, -80)], 3.2)], .clay)
        for (i, x) in stride(from: -22.0, through: 22, by: 11).enumerated() {
            let n = way == 2 ? 3 + i % 2 : 4
            k.line([(x, -78), (x, -74 + Double(n - 1) * 13)], 1.2)
            for j in 0..<n { fruit(x, -68 + Double(j) * 13, 4.6) }
        }
        return k.done()
    }

    static func sheaves(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 2)
        var k = Ink()
        if way == 1 {
            // Hung over a rail to dry.
            k.group([path([(-32, 0), (-32, -46)], 3), path([(32, 0), (32, -46)], 3), path([(-40, -44), (40, -44)], 3)], .slip)
            for x in [-22.0, -7.4, 7.4, 22] { k.group([poly([(x - 3, -48), (x + 3, -48), (x + 7, -14), (x, -10), (x - 7, -14)])], .clay); k.line([(x - 4, -40), (x + 4, -40)], 2, .red); for d in [-3.0, 0, 3] { k.line([(x + d * 0.6, -36), (x + d * 1.4, -15)], 1) } }
            return k.done()
        }
        for (x, s) in [(-20.0, 0.84), (20, 0.84), (0, 1.0)] {
            k.group([poly([(x - 14 * s, 0), (x - 5 * s, -30 * s), (x - 13 * s, -50 * s), (x - 4 * s, -55 * s), (x + 4 * s, -55 * s), (x + 13 * s, -50 * s), (x + 5 * s, -30 * s), (x + 14 * s, 0)])], .clay)
            for d in [-8.0, -3, 3, 8] { k.line([(x + d * s, -2), (x + d * 0.4 * s, -28 * s)], 1); k.line([(x + d * 0.4 * s, -33 * s), (x + d * 1.1 * s, -50 * s)], 1) }
            k.line([(x - 5.4 * s, -30 * s), (x + 5.4 * s, -30 * s)], 3, .red)
        }
        return k.done()
    }

    static func waterwheel(_ look: Look = .plain) -> Drawing {
        let turn = Double(look.choice(0, of: 3)) * 10
        var k = Ink()
        k.group([path([(-18, 0), (0, -38), (18, 0)], 4)], .slip)
        for r in [33.0, 25] { k.line(arcPts(0, -38, r, r, from: 0, to: 360, steps: 40), r > 30 ? 5 : 3.4); k.line(arcPts(0, -38, r, r, from: 0, to: 360, steps: 40), r > 30 ? 2.6 : 1.2, .clay) }
        for i in 0..<12 {
            let t = (Double(i) * 30 + turn) * .pi / 180
            if i % 2 == 0 { k.line([(0, -38), (sin(t) * 31, -38 - cos(t) * 31)], 1.8) }
            k.group([path([(sin(t) * 29, -38 - cos(t) * 29), (sin(t) * 37, -38 - cos(t) * 37)], 3)], .slip)
        }
        k.group([ell(0, -38, 4.6, 4.6)], .red)
        for (a, b, y) in [(-44.0, -10.0, -2.0), (4, 44, -2), (-30, 30, -5.4)] { k.line([(a, y), (b, y)], 1.6, .slip) }
        return k.done()
    }

    static func clothRack(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 4)
        var k = Ink()
        k.group([path([(-34, 0), (-34, -78)], 3), path([(34, 0), (34, -78)], 3), path([(-42, -76), (42, -76)], 3)], .slip)
        let c: ThreadColor = [.clay, .red, .slip, .clay][way], ink: ThreadColor = [.slip, .clay, .clay, .red][way]
        k.group([poly([(-26, -80), (26, -80), (27, -18), (-25, -18)])], c)
        k.lay([Weave.waves, .leaves, .hemp, .checks][way], in: [P(-25, -72), P(25, -72), P(25, -26), P(-24, -26)], from: P(0, -48), ink, size: 1.5)
        k.line([(-25, -22), (26, -22)], 2, way == 1 ? .glaze : .red); k.line([(-26, -75), (26, -75)], 1)
        return k.done()
    }

    static func umbrella(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3), c: ThreadColor = [.red, .slip, .clay][way]
        var k = Ink()
        // Set down open to dry, its handle out to one side.
        k.group([path([(6, -22), (36, -2)], 2.2)], .clay)
        k.group([ell(-4, -27, 22, 26, 34)], c)
        let a = 34 * Double.pi / 180
        func rim(_ t: Double, _ s: Double) -> (Double, Double) { let u = 22 * s * sin(t), v = -26 * s * cos(t); return (-4 + u * cos(a) - v * sin(a), -27 + u * sin(a) + v * cos(a)) }
        for i in 0..<12 { let t = Double(i) * 30 * .pi / 180; k.line([(-4, -27), rim(t, 1)], 1, c == .clay ? .glaze : .clay) }
        k.line((0...32).map { rim(Double($0) * .pi / 16, 0.66) }, 2.4, c == .clay ? .red : .clay)
        k.group([ell(-4, -27, 3, 3)], .glaze)
        return k.done()
    }

    static func snowman(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        // Two balls of snow, shaped like the round red doll that always gets up again.
        k.group([ell(0, -15, 18, 15.6)], .clay); k.group([ell(0, -39, 13, 12)], .clay)
        k.line([(-8, -44), (-3, -45)], 1.8); k.line([(3, -45), (8, -44)], 1.8); k.dot(P(-5, -40), 1.8); k.dot(P(5, -40), 1.8)
        k.line([(-3, -34), (3, -34)], 1.6, .red)
        k.line(arcPts(0, -39, 9, 9.4, from: 200, to: 340, steps: 8), 1, .slip); k.line(arcPts(0, -15, 13, 11, from: 110, to: 170, steps: 6), 1, .slip)
        if way == 1 { k.group([poly([(-11, -49), (-9, -60), (9, -60), (11, -49)])], .slip); k.line([(-10, -53), (10, -53)], 1.4, .red) }
        else if way == 2 { k.group([poly([(-19, -45), (0, -60), (19, -45)])], .clay); for x in [-10.0, 0, 10] { k.line([(0, -59), (x, -46)], 1) } }
        if way == 0 { k.group([ell(-11, -52, 6, 2.6, -40), ell(-5, -56, 6, 2.6, 60)], .slip); k.dot(P(-10, -55), 2, .red) }
        return k.done()
    }

    // MARK: The shore

    /// A man on a stool with a net across his knees.
    static func netMender(_ look: Look = .plain) -> Drawing {
        var rng = SeededRandom(seed: 11)
        var d = Person.draw(.farmer, pose: Pose.named("sit")!, holds: nil, look: look, rng: &rng)
        var k = Ink()
        let net = [(14.0, -44.0), (30, -42), (42, -24), (56, -8), (58, 0), (8, 0), (12, -20)]
        k.group([poly(net)], .clay)
        let inside = net.map { P($0.0, $0.1) }
        func holds(_ p: Point) -> Bool {
            var r = false, j = inside.count - 1
            for i in inside.indices { if (inside[i].y > p.y) != (inside[j].y > p.y), p.x < (inside[j].x - inside[i].x) * (p.y - inside[i].y) / (inside[j].y - inside[i].y) + inside[i].x { r.toggle() }; j = i }
            return r
        }
        for slope in [-1.0, 1] {
            for c in stride(from: -60.0, through: 120, by: 7) {
                var run: [Point] = []
                for y in stride(from: -44.0, through: 0, by: 0.5) { let p = P(c + slope * y, y); if holds(p) { run.append(p) } else if run.count > 3 { k.line([run[0], run[run.count - 1]], 1, .slip); run = [] } else { run = [] } }
                if run.count > 3 { k.line([run[0], run[run.count - 1]], 1, .slip) }
            }
        }
        for x in [14.0, 26, 38, 50] { k.group([ell(x, -2, 3.4, 2.4)], .red) }
        k.group([ell(24, -44, 4, 3.4)], .clay); k.line([(26, -47), (34, -55)], 2)
        d.append(k.d); d.anchors = ["feet": P(0, 0)]
        return d
    }

    static func fishRack(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 2)
        var k = Ink()
        for x in [-30.0, 30] { k.group([path([(x - 8, 0), (x, -58)], 2.8), path([(x + 8, 0), (x, -58)], 2.8)], .slip) }
        k.group([path([(-40, -56), (40, -56)], 3)], .clay)
        let across: [Double] = way == 1 ? [-20, 0, 20] : [-22, -11, 0, 11, 22]
        for (i, x) in across.enumerated() {
            k.line([(x, -55), (x, -50)], 1)
            if way == 1 { k.group([poly([(x - 6, -46), (x, -51), (x + 6, -46), (x + 5, -32), (x - 5, -32)])], .clay); for d in [-4.0, -1.4, 1.4, 4] { k.group([path([(x + d, -32), (x + d * 1.3, -20)], 1)], .clay) } }
            else { k.group([poly([(x - 4, -23), (x, -29), (x + 4, -23)]), ell(x, -39, 4, 11)], i % 2 == 0 ? .slip : .clay); k.dot(P(x + 1, -46), 1, i % 2 == 0 ? .clay : .glaze) }
        }
        return k.done()
    }

    static func farSails(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let set: [[(Double, Double)]] = [[(-28, 0.9), (4, 1.2), (32, 0.7)], [(-18, 1.2), (20, 0.9)], [(-34, 0.7), (-12, 0.9), (12, 0.7), (33, 1.1)]]
        for (x, s) in set[look.choice(0, of: 3)] {
            k.line([(x, -6), (x, -14 - 25 * s)], 1.6)
            k.group([poly([(x - 8 * s, -13), (x - 6.4 * s, -12 - 24 * s), (x + 7 * s, -12 - 24 * s), (x + 10 * s, -13)])], .clay)
            k.line([(x, -11 - 23 * s), (x + 0.6 * s, -14)], 1.2, .red)
            k.group([poly([(x - 12 * s, -8), (x - 4 * s, -6), (x + 8 * s, -6), (x + 16 * s, -10), (x + 9 * s, -2), (x - 9 * s, -2)])], .slip)
        }
        // Far out, so they ride above the near waves.
        k.line([(-46, -1), (46, -1)], 1.6); k.line([(-40, -4), (-30, -4)], 1, .slip); k.line([(20, -4), (28, -4)], 1, .slip)
        var d = k.d.transformed(scale: 1, mirrored: false, dx: 0, dy: -13); d.anchors = ["feet": P(0, 0)]
        return d
    }

    static func shells(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 2)
        var k = Ink()
        func scallop(_ x: Double, _ r: Double, _ c: ThreadColor) {
            k.group([poly([(x, 0)] + arcPts(x, -r * 0.7, r, r, from: -100, to: 100, steps: 12))], c)
            for a in [-60.0, -30, 0, 30, 60] { let t = a * .pi / 180; k.line([(x, -1), (x + sin(t) * r * 0.84, -r * 0.7 - cos(t) * r * 0.84)], 1, c == .red ? .clay : .glaze) }
        }
        scallop(-15, 11, way == 1 ? .clay : .red); scallop(way == 1 ? 8 : 20, 8, way == 1 ? .red : .clay)
        if way == 0 { k.group([poly([(-4, 0), (2, -20), (9, 0)])], .slip); for y in [-5.0, -10, -14] { k.line([(2 + (y + 20) * -0.3, y), (2 + (y + 20) * 0.34, y - 1)], 1.2, .clay) } }
        else { for i in 0..<5 { let t = Double(i) * 72 * .pi / 180; k.group([cap(26, -10, 26 + sin(t) * 8, -10 - cos(t) * 8, 3.4, 1.8)], .slip) }; k.dot(P(26, -10), 1.6, .red) }
        return k.done()
    }

    static func kelp(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let s = rng.double(in: 0...1), way = look.choice(0, of: 2)
        var k = Ink()
        let stems: [(Double, Double)] = way == 1 ? [(-14, 78), (0, 52), (13, 92)] : [(-12, 60), (2, 96), (15, 70)]
        for (i, (x, h)) in stems.enumerated() {
            let pts: [(Double, Double)] = (0...10).map { j in let u = Double(j) / 10; return (x + sin(u * 5 + s + Double(i)) * 5 * u, -h * u) }
            for j in stride(from: 2, through: 10, by: 1) { let p = pts[j], f = j % 2 == 0 ? 1.0 : -1; k.group([ell(p.0 + f * 5, p.1 - 2, 6, 2.2, -34 * f)], i == 1 ? .red : .slip) }
            k.line(pts, 2)
        }
        k.group([poly(arcPts(0, 0, 22, 6, from: -90, to: 90, steps: 10))], .clay)
        return k.done()
    }

    // MARK: The sky

    static func kite(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.line([(0, -10), (-14, 4), (-34, 10)], 1)
        for f in [-1.0, 1] { k.line([(f * 9, -8), (f * 12, 2), (f * 8, 10)], 2, .red) }
        if way == 1 {
            k.group([poly([(0, -44), (20, -30), (12, -8), (-12, -8), (-20, -30)])], .slip); k.group([ell(0, -26, 8, 8)], .red)
        } else if way == 2 {
            // A kite in the shape of a bird.
            k.group([poly([(-34, -34), (-10, -32), (0, -44), (10, -32), (34, -34), (24, -22), (8, -20), (10, -6), (-10, -6), (-8, -20), (-24, -22)])], .red); k.dot(P(-3, -34), 1.6, .clay); k.dot(P(3, -34), 1.6, .clay); k.line([(-26, -30), (-12, -26)], 1.4, .clay); k.line([(26, -30), (12, -26)], 1.4, .clay)
        } else {
            k.group([poly([(-15, -44), (15, -44), (15, -8), (-15, -8)])], .clay)
            k.lay(.waves, in: [P(-14, -24), P(14, -24), P(14, -9), P(-14, -9)], from: P(0, -9), .slip); k.dot(P(0, -33), 6, .red)
        }
        return k.done()
    }
}
