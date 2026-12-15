import Foundation
import LoomKit

/// Creatures no story asks for by name: they live here, and some nights one
/// of them happens to be about.
extension Things {
    // MARK: Birds

    /// The white crane with the red crown: standing, stooping, on one leg, or dancing.
    static func crane(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 4)
        var k = Ink()
        if way == 2 { k.line([(0, -32), (-1, -15), (-2, 0)], 1.8); k.line([(3, -30), (9, -20), (1, -17)], 1.6) }
        else { k.line([(-3, -32), (-5, -16), (-7, 0)], 1.8); k.line([(3, -31), (4, -15), (5, 0)], 1.8); k.line([(5, -0.8), (10, -0.8)], 1.4) }
        k.line([(-7, -0.8), (-1, -0.8)], 1.4)
        let neck: [(Double, Double)], head: (Double, Double), beak: (Double, Double)
        switch way {
        case 1: neck = [(10, -41), (21, -43), (27, -32), (27, -20)]; head = (28, -16); beak = (34, -5)
        case 3: neck = [(10, -42), (17, -52), (12, -65), (16, -78)]; head = (17, -81); beak = (26, -92)
        default: neck = [(10, -42), (18, -51), (14, -63), (18, -74)]; head = (19.6, -77); beak = (34, -75)
        }
        if way == 3 {
            k.group([poly([(4, -42), (-4, -62), (-20, -78), (-30, -74), (-28, -62), (-18, -46)])], .clay)
            k.group([poly([(-20, -78), (-30, -74), (-31, -66), (-24, -66)])], .glaze)
            k.line([(-2, -48), (-18, -68)], 1); k.line([(-8, -46), (-24, -60)], 1)
        }
        k.group([path(neck, 4.6), ell(head.0, head.1, 4.4, 3.6), ell(-1, -38, 14, 8, -8)], .clay)
        k.line([neck[1], neck[2], neck[3]], 2.6)
        k.line([(head.0 + 2, head.1), beak], 2)
        k.flat(ell(head.0 - 0.6, head.1 - 2.8, 3, 1.5), .red)
        k.dot(P(head.0 + 1, head.1), 0.9)
        // The black plumes that fall over the tail.
        k.group([poly([(-6, -42), (-18, -38), (-27, -27), (-24, -25), (-27, -18), (-21, -21), (-19, -15), (-13, -26), (-6, -33)])], .glaze)
        k.line([(-11, -36), (-21, -25)], 1, .clay); k.line([(-8, -33), (-17, -20)], 1, .clay)
        k.line(arcPts(0, -39, 8, 4.6, from: 100, to: 220, steps: 7), 1)
        return k.done()
    }

    static func cranes(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let flock: [[(Double, Double, Double)]] = [[(-24, 0, 1), (20, -16, 1)], [(-28, -14, 0.9), (4, 0, 1), (34, -18, 0.8)], [(0, -4, 1.25)]]
        for (x, y, s) in flock[look.choice(0, of: 3)] {
            func p(_ a: Double, _ b: Double) -> (Double, Double) { (x + a * s, y + b * s) }
            k.line([p(-9, -9), p(-25, -8)], 1.4); k.line([p(-9, -8), p(-24, -5)], 1.4)
            k.group([poly([p(3, -11), p(-1, -24), p(-13, -32), p(-15, -22), p(-7, -10)])], .clay)
            k.line([p(-13, -31), p(-15, -22)], 3)
            k.group([poly([p(-10, -11), p(0, -13), p(10, -11), p(2, -6), p(-7, -6)]), path([p(8, -11), p(21, -14)], 2.2 * s)], .clay)
            k.line([p(14, -12.6), p(20, -14)], 1.8); k.line([p(21, -14), p(28, -14)], 1.2); k.dot(P(p(21, -15.6).0, p(21, -15.6).1), 1.4, .red)
            k.group([poly([p(4, -9), p(0, 2), p(-12, 9), p(-14, 2), p(-6, -8)])], .clay)
            k.line([p(-12, 8), p(-13.6, 2)], 3)
        }
        return k.done()
    }

    /// Grey, hunched and patient.
    static func heron(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.line([(-2, -26), (-3, -13), (-2, 0)], 1.7)
        if way == 1 { k.line([(3, -26), (8, -16), (1, -13)], 1.5) } else { k.line([(3, -26), (4, -13), (6, 0)], 1.7); k.line([(6, -0.8), (11, -0.8)], 1.4) }
        k.line([(-2, -0.8), (3, -0.8)], 1.4)
        k.group([poly([(-8, -34), (-23, -20), (-19, -18), (-4, -26)])], .glaze)
        k.group([ell(0, -32, 13, 7.4, -26)], .slip)
        let neck: [(Double, Double)] = way == 2 ? [(9, -38), (17, -44), (13, -54), (16, -65)] : [(8, -38), (15, -43), (9, -50), (13, -56)]
        let h = neck[3]
        k.group([path(neck, 4), ell(h.0 + 2, h.1 - 2, 4.4, 3.4)], .clay)
        k.group([poly([(h.0 + 5, h.1 - 4), (h.0 + 20, h.1 - 1), (h.0 + 5, h.1)])], .red)
        k.line([(h.0 + 2, h.1 - 5), (h.0 - 5, h.1 - 4), (h.0 - 11, h.1 + 1)], 2)
        k.dot(P(h.0 + 2.6, h.1 - 2.4), 1)
        k.line([(-8, -31), (5, -34)], 1); k.line([(-9, -28), (2, -29)], 1)
        k.line([(9, -36), (8, -27)], 1, .clay); k.line([(6, -35), (5, -27)], 1, .clay)
        return k.done()
    }

    static func crow(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.line([(-1, -9), (-2, 0)], 1.6); k.line([(4, -9), (4, 0)], 1.6); k.line([(-4, -0.8), (8, -0.8)], 1.4)
        if way == 1 {
            k.group([ell(0, -14, 12, 6.6, -10), cap(9, -13, 15, -7, 4.2, 3.8)], .glaze)
            k.flat(poly([(17, -9), (25, -2), (15, -4)]), .glaze); k.dot(P(16, -8), 1, .clay)
        } else {
            k.group([ell(0, -15, 12, 6.8, -24), ell(11, -24, 5.4, 5)], .glaze)
            k.flat(poly([(15, -27), (26, -23), (15, -21)]), .glaze); k.dot(P(12.4, -25), 1.1, .clay)
            if way == 2 { k.dot(P(27, -23), 2.8, .red); k.dot(P(27.6, -23.6), 0.8, .clay) }
        }
        k.group([poly([(-6, -14), (-24, -8), (-22, -4), (-6, -9)])], .glaze)
        k.line([(5, -18), (-8, -12), (-18, -8)], 1, .slip); k.line([(3, -14), (-6, -10)], 1, .slip)
        return k.done()
    }

    /// A pair of mandarin ducks, or a mother with two behind her.
    static func ducks(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let family = look.choice(0, of: 2) == 1
        func duck(_ x: Double, _ s: Double, _ fine: Bool) {
            func p(_ a: Double, _ b: Double) -> (Double, Double) { (x + a * s, b * s) }
            func e(_ a: Double, _ b: Double, _ r: Double, _ q: Double, _ t: Double = 0) -> Shape { ell(x + a * s, b * s, r * s, q * s, t) }
            k.group([poly([p(-10, -9), p(-19, -15), p(-16, -5)]), e(0, -6, 13, 6.6), e(9, -17, 5.6, 5.2), cap(x + 6 * s, -9 * s, x + 8 * s, -15 * s, 4 * s, 3.6 * s)], fine ? .clay : .slip)
            k.flat(e(7, -20, 6, 2.6, 20), fine ? .red : .glaze)
            if fine { k.group([poly([p(-9, -9), p(-7, -20), p(0, -14), p(4, -8)])], .red); k.flat(e(6, -7, 4, 4.4), .slip) }
            else { k.line(arcPts(x - 2 * s, -7 * s, 7 * s, 4 * s, from: 90, to: 230, steps: 6), 1.2, .clay) }
            k.flat(poly([p(13, -18), p(20, -15), p(13, -14)]), fine ? .red : .glaze)
            k.dot(P(p(10.6, -17).0, p(10.6, -17).1), 1)
            k.line([p(-16, 0), p(16, 0)], 1.2, .slip)
        }
        if family { duck(17, 1, false); duck(-11, 0.62, false); duck(-34, 0.62, false) } else { duck(-20, 1, false); duck(18, 1, true) }
        return k.done()
    }

    static func geese(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let lines: [[(Double, Double)]] = [[(-36, 2), (-18, -8), (0, -18), (18, -8), (36, 2)], [(-36, 4), (-18, -3), (0, -10), (18, -17), (36, -24)], [(-28, -8), (-6, -20), (2, 0), (26, -10)]]
        for (x, y) in lines[look.choice(0, of: 3)] {
            k.line([(x - 8, y - 5), (x - 3, y - 4.4), (x, y), (x + 4, y - 5), (x + 9, y - 5)], 2.2)
            k.line([(x - 3, y + 1), (x + 7, y + 1.4)], 2)
        }
        return k.done()
    }

    /// Plovers over the waves.
    static func plovers(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let flock: [[(Double, Double)]] = [[(-30, -2), (-4, -16), (24, -4)], [(-34, -14), (-14, 0), (10, -14), (32, -2)]]
        for (i, (x, y)) in flock[look.choice(0, of: 2)].enumerated() {
            k.group([poly([(x - 2, y - 4), (x + 4, y - 4), (x - 3, y - 14), (x - 9, y - 12)])], i % 2 == 0 ? .slip : .red)
            k.group([poly([(x - 6, y - 4), (x - 13, y - 5), (x - 7, y)]), ell(x, y - 2, 8, 4.8), ell(x + 6, y - 5, 4.4, 4)], .clay)
            k.flat(poly([(x + 9.6, y - 6), (x + 14.6, y - 4), (x + 9.6, y - 3)]), .glaze); k.dot(P(x + 7, y - 5.6), 0.9)
        }
        return k.done()
    }

    /// Folded from a square of paper: one night in a great many.
    static func paperCrane(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let paper = [ThreadColor.red, .clay, .slip][look.choice(0, of: 3)]
        k.group([poly([(-4, -8), (-26, -30), (-9, -3)])], paper)
        k.group([poly([(4, -8), (17, -34), (12, -4)]), poly([(17, -34), (27, -27), (16, -29)])], paper)
        k.group([poly([(-12, -2), (0, -14), (14, -2), (1, 0)])], paper)
        k.group([poly([(-9, -6), (-4, -42), (9, -8)])], paper)
        k.line([(-3, -38), (1, -8)], 1, paper == .clay ? .red : .clay)
        k.line([(-5, -2), (1, -12), (7, -2)], 1, paper == .clay ? .slip : .clay)
        return k.done()
    }

    // MARK: Four feet

    static func cat(_ variant: String?, _ look: Look = .plain) -> Drawing {
        let coat = look.choice(0, of: 4)
        let fur: ThreadColor = coat == 1 ? .glaze : coat == 2 ? .slip : .clay
        let mark: ThreadColor = coat == 1 ? .slip : .glaze
        var k = Ink()
        func face(_ x: Double, _ y: Double) {
            k.group([poly([(x - 6.4, y - 3), (x - 6, y - 11), (x - 0.6, y - 6)]), poly([(x + 6.4, y - 3), (x + 6, y - 11), (x + 0.6, y - 6)]), ell(x, y, 7.4, 6.2)], fur)
            if coat == 0 { k.flat(poly([(x - 6.2, y - 3), (x - 5.6, y - 9), (x - 1.6, y - 5.4)]), .red); k.flat(poly([(x + 6.2, y - 3), (x + 5.6, y - 9), (x + 1.6, y - 5.4)]), .glaze) }
            let ink: ThreadColor = coat == 1 ? .clay : .glaze
            k.line([(x - 4.4, y - 0.6), (x - 1.6, y - 0.6)], 1.2, ink); k.line([(x + 2, y - 0.6), (x + 4.8, y - 0.6)], 1.2, ink)
            k.dot(P(x + 0.4, y + 2), 0.9, .red)
            k.line([(x + 6, y + 1.4), (x + 12, y + 0.4)], 0.8); k.line([(x - 6, y + 1.4), (x - 12, y + 0.4)], 0.8)
        }
        switch variant {
        case "sleep":
            k.group([ell(0, -7.4, 17, 7.8)], fur)
            k.group([path(arcPts(0, -5, 16, 5, from: 100, to: 250, steps: 10), 3.6)], coat == 0 ? .red : fur)
            if coat != 1 { k.flat(ell(-4, -11, 5, 2.6, 8), mark); if coat == 0 { k.flat(ell(-11, -8, 3.4, 2.6), .red) } } else { k.line(arcPts(-1, -7, 11, 4.6, from: -70, to: 30, steps: 8), 1.2, .slip) }
            face(11, -9)
        case "walk":
            k.group([path([(-13, -17), (-21, -24), (-20, -34), (-24, -38)], 3.2)], fur)
            k.group([cap(-9, -14, -13, -2, 2.8, 2), cap(8, -14, 11, -2, 2.6, 2)], fur)
            k.group([ell(-1, -16.5, 13.5, 6), cap(-11, -14, -7, -2, 3, 2.1), cap(6, -14, 5, -2, 2.8, 2.1)], fur)
            if coat != 1 { for x in [-8.0, -2, 4] { k.line([(x, -21.4), (x + 1, -16)], coat == 3 ? 1.6 : 2.4, coat == 0 && x < -5 ? .red : mark) } }
            face(14, -24)
        default:
            k.group([path([(-8, -3), (-17, -2.6), (-21, -8), (-17, -13)], 3.2)], fur)
            k.group([poly([(-12, 0), (-12, -11), (-3, -24), (7, -24), (9, 0)])], fur)
            if coat != 1 { k.flat(ell(-6, -12, 3.6, 5, 24), coat == 0 ? .red : mark); if coat != 3 { k.flat(ell(-1.6, -20, 3, 2), mark) } }
            k.line([(3, -12), (3, -1)], 1, coat == 1 ? .clay : .glaze)
            k.line([(0, -22.6), (8, -22.6)], 2, .red)
            face(4, -28)
        }
        return k.done()
    }

    /// The fox; or, once in a long while, the white one that runs errands for the rice.
    static func fox(_ variant: String?, white: Bool = false, _ look: Look = .plain) -> Drawing {
        let fur: ThreadColor = white ? .clay : .red
        let up = look.choice(0, of: 2) == 1
        var k = Ink()
        if variant == "sit" {
            k.group([path([(-8, -4), (-20, -6), (-26, -16), (-22, -28)], 8)], fur)
            k.group([ell(-22, -30, 4, 5)], white ? .red : .clay)
            k.group([poly([(-13, 0), (-12, -14), (-1, -31), (9, -30), (9, 0)])], fur)
            k.flat(poly([(4, -28), (9, -28), (9, -12)]), .clay)
            k.line([(3, -13), (4, -1)], 1)
            k.group([poly([(-2, -40), (-2, -51), (4, -43)]), poly([(5, -43), (9, -52), (12, -41)]), poly([(-3, -38), (5, -44), (13, -40), (24, -33), (11, -30), (1, -30)])], fur)
            k.dot(P(23.4, -33.2), 1.5); k.line([(8, -38), (12, -37)], 1.3); k.flat(poly([(10, -32), (21, -32.6), (11, -30.6)]), .clay)
        } else {
            let lift = up ? -8.0 : 0
            k.group([path([(-16, -25), (-31, -24 + lift), (-43, -15 + lift * 1.6)], 8.4)], fur)
            k.group([ell(-44, -14 + lift * 1.7, 5, 4)], white ? .red : .clay)
            k.group([cap(-12, -20, -18, -2, 3.4, 1.9), cap(11, -20, 17, -2, 3, 1.8)], fur)
            k.group([ell(-1, -24, 18, 7.2), cap(-14, -21, -10, -2, 3.8, 1.9), cap(11, -21, 9, -2, 3.2, 1.8), cap(14, -27, 20, -33, 6, 5.4)], fur)
            k.group([poly([(15, -38), (15, -49), (21, -41)]), poly([(22, -41), (26, -50), (29, -39)]), poly([(14, -35), (22, -42), (30, -38), (42, -30), (28, -27), (18, -28)])], fur)
            k.dot(P(41, -30.4), 1.5); k.line([(25, -35.6), (29, -34.6)], 1.3); k.flat(poly([(26, -29.4), (39, -29.8), (28, -27.4)]), .clay)
            k.line([(-6, -18), (8, -18)], 1, white ? .slip : .clay)
        }
        return k.done()
    }

    /// The tanuki: masked, round and pleased with himself.
    static func tanuki(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.group([ell(-16, -8, 10, 5.6, 24)], .slip); k.flat(ell(-22, -10.4, 4, 4.4, 24), .glaze)
        k.group([ell(-7, -2.6, 5, 3), ell(8, -2.6, 5, 3)], .glaze)
        k.group([ell(0, -15, 14, 13.6)], .slip)
        k.group([ell(2, -13, 9, 9.6)], .clay)
        k.group([ell(-6.6, -40, 3.6, 3.8), ell(7.6, -40, 3.6, 3.8), ell(0.6, -32, 11.4, 8.6)], .slip)
        k.flat(ell(2, -29, 7.6, 4.6), .clay)
        k.flat(ell(-3.6, -32.4, 4.2, 2.6, -24), .glaze); k.flat(ell(6.4, -32.4, 4.2, 2.6, 24), .glaze)
        k.dot(P(-2.8, -32.4), 1, .clay); k.dot(P(5.8, -32.4), 1, .clay); k.flat(ell(2.2, -28.6, 2, 1.4), .glaze)
        if way == 1 {
            // A sedge hat against the weather.
            k.group([poly([(-15, -38), (1, -49), (17, -38)])], .clay); for x in [-8.0, 0, 8] { k.line([(1, -48), (x, -38.6)], 1) }
        }
        if way == 2 {
            k.group([poly([(-10, -41), (0, -45), (10, -41), (4, -39), (-4, -39)])], .red)
        }
        k.group([cap(-11, -19, -3, -11, 3, 2.8)], .slip); k.group([cap(13, -19, 8, -11, 3, 2.8)], .slip)
        return k.done()
    }

    /// The hare in the moon, pounding rice for cakes.
    static func moonHare() -> Drawing {
        var k = Ink()
        k.group([ell(8, -34, 37, 37)], .clay)
        k.line(arcPts(8, -34, 33, 33, from: 200, to: 330, steps: 16), 1, .slip)
        var h = hare()
        h = h.transformed(scale: 0.86, mirrored: false, dx: -8, dy: -7)
        k.group([poly([(14, -7), (17, -14), (14, -21), (32, -21), (29, -14), (32, -7)])], .slip)
        k.flat(ell(23, -21, 7, 2), .clay)
        var d = k.done(); d.append(h)
        var m = Ink()
        m.group([path([(4, -22), (19, -44)], 2.6)], .slip)
        m.group([cap(13, -48, 26, -39, 4, 4)], .red)
        d.append(m.d); d.anchors = ["feet": P(0, 0)]
        return d
    }

    // MARK: Small things

    static func frog(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        k.group([ell(-9, -6, 7.4, 5.6, -24), cap(-13, -1.8, -2, -1.8, 1.8, 1.8)], .slip)
        k.group([poly([(-12, -5), (-4, -14), (6, -20), (15, -17), (16, -11), (6, -4), (-6, -2)]), ell(8, -21, 3.6, 3.6)], .slip)
        k.group([cap(7, -8, 10, -1.6, 2, 1.8)], .slip)
        k.flat(ell(8, -8, 4.4, 2.8, -30), .clay)
        k.dot(P(9, -21.4), 2.2, .clay); k.dot(P(9.6, -21.4), 1.2)
        k.line([(16, -13), (8, -13.4)], 1)
        for (x, y) in [(-6.0, -9.6), (-1, -13)] { k.dot(P(x, y), 1.3, way == 1 ? .red : .clay) }
        if way == 2 {
            // A lotus leaf for an umbrella.
            k.line([(13, -8), (16, -38)], 1.6)
            k.group([poly([(-6, -36)] + arcPts(13, -36, 20, 10, from: -86, to: 86, steps: 10) + [(24, -34), (12, -37), (2, -33)])], .slip)
            k.line([(13, -45), (2, -36)], 1, .clay); k.line([(13, -45), (24, -37)], 1, .clay)
        }
        return k.done()
    }

    static func crab(_ look: Look = .plain) -> Drawing {
        let way = look.choice(0, of: 3)
        var k = Ink()
        for f in [-1.0, 1] {
            for (a, b) in [(16.0, -1.0), (20, -4), (21, -9)] { k.line([(f * 8, -7), (f * (a - 3), b - 6), (f * a, b)], 1.8) }
            let y = way == 1 && f > 0 ? -27.0 : -21.0
            k.group([path([(f * 9, -11), (f * 16, -15), (f * 15, y + 3)], 2.6)], .red)
            k.group([ell(f * 14, y, 5, 4.4, f * 20)], .red)
            k.flat(poly([(f * 14, y), (f * 11, y - 6), (f * 16, y - 6)]), .clay)
            k.line([(f * 3.4, -13), (f * 4, -19)], 1.4); k.dot(P(f * 4, -19.4), 1.7)
        }
        k.group([poly([(-12, -8), (-8, -14), (8, -14), (12, -8), (7, -2), (-7, -2)])], .red)
        if way == 2 { k.line([(-7, -9), (-2, -5), (2, -5), (7, -9)], 1.2, .clay) } else { k.dot(P(-4, -9), 1.2, .clay); k.dot(P(4, -9), 1.2, .clay); k.line([(-3, -5), (3, -5)], 1, .clay) }
        return k.done()
    }

    static func shrimp() -> Drawing {
        var k = Ink()
        let s = 1.15
        k.group([poly([(-14 * s, -8), (-25 * s, -13), (-24 * s, -2)])], .red)
        for x in [-9.0, -4, 1, 6] { k.line([(x * s, -12), ((x - 3) * s, -2)], 1.4) }
        k.group([path([(-15 * s, -8), (-8 * s, -17), (3 * s, -20), (12 * s, -16)], 9), ell(15 * s, -14, 7, 5.4, 12)], .red)
        for (a, b) in [((-12.0, -17.0), (-7.0, -10.0)), ((-5, -22), (-2, -14)), ((4, -24), (4, -15))] { k.line([(a.0 * s, a.1), (b.0 * s, b.1)], 1.2, .clay) }
        k.line([(19 * s, -17), (28 * s, -28), (20 * s, -42)], 1.2); k.line([(20 * s, -15), (33 * s, -20), (36 * s, -34)], 1.2)
        k.dot(P(17 * s, -17), 1.4)
        return k.done()
    }

    /// Little fish, all turning the same way.
    static func smallFry(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let school: [[(Double, Double)]] = [[(-18, -3), (2, -14), (17, -1)], [(-20, -14), (-4, -2), (12, -16), (24, -5)], [(-12, -13), (10, -4)]]
        let c = look.choice(1, of: 3)
        for (i, (x, y)) in school[look.choice(0, of: 3)].enumerated() {
            let fill: ThreadColor = [i % 2 == 0 ? .slip : .clay, i % 2 == 0 ? .red : .clay, .slip][c]
            k.group([poly([(x - 6, y), (x - 13, y - 4.6), (x - 13, y + 4.6)]), ell(x, y, 8.4, 4)], fill)
            k.line(arcPts(x + 3, y, 2.4, 3.4, from: 200, to: 340, steps: 5), 1, fill == .clay ? .slip : .clay)
            k.dot(P(x + 5, y - 0.8), 1)
        }
        return k.done()
    }

    static func seahorse(_ look: Look = .plain) -> Drawing {
        let fill: ThreadColor = look.choice(0, of: 2) == 1 ? .slip : .clay
        var k = Ink()
        k.group([poly([(-7, -30), (-15, -34), (-14, -22), (-6, -22)])], .red)
        k.group([path([(3.4, -7), (6, -5), (5, -1.6), (0, -1), (-4, -5), (-4.4, -11), (-3, -18)], 2.8), cap(-3, -16, 1, -30, 3.4, 7), cap(1, -32, 1, -43, 5.6, 4.2), ell(4, -48, 6, 5.2), cap(8, -46, 17, -42, 2.4, 2)], fill)
        k.group([poly([(0, -52), (-2, -59), (3, -56), (6, -60), (7, -53)])], .red)
        let ink: ThreadColor = fill == .clay ? .slip : .clay
        for y in [-37.0, -31, -25, -19] { k.line([(-3, y), (6, y + 1.4)], 1.2, ink) }
        k.dot(P(6, -48.6), 1.3)
        return k.done()
    }

    static func butterflies(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let set: [[(Double, Double, Double, ThreadColor)]] = [[(-12, -4, 1, .red), (14, -18, 0.8, .clay)], [(-20, -16, 0.8, .clay), (2, -2, 1, .slip), (24, -20, 0.8, .red)], [(0, -6, 1.2, .clay)]]
        for (x, y, s, c) in set[look.choice(0, of: 3)] {
            func e(_ a: Double, _ b: Double, _ r: Double, _ q: Double, _ t: Double) -> Shape { ell(x + a * s, y + b * s, r * s, q * s, t) }
            k.group([e(-7, -12, 7.4, 5, 40), e(7, -12, 7.4, 5, -40), e(-5.4, -3, 4.8, 3.6, -30), e(5.4, -3, 4.8, 3.6, 30)], c)
            for f in [-1.0, 1] { k.dot(P(x + f * 8 * s, y - 13 * s), 1.6 * s, c == .clay ? .red : .clay); k.line([(x, y - 11 * s), (x + f * 4 * s, y - 20 * s)], 1) }
            k.line([(x, y - 13 * s), (x, y + 1 * s)], 2)
        }
        return k.done()
    }

    static func dragonflies(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let set: [[(Double, Double, Double)]] = [[(-16, 0, 24), (16, -16, -18)], [(0, -6, 12)], [(-26, -16, -14), (2, 0, 20), (28, -18, -24)]]
        for (x, y, t) in set[look.choice(0, of: 3)] {
            let a = t * .pi / 180
            func p(_ u: Double, _ v: Double) -> (Double, Double) { (x + u * cos(a) - v * sin(a), y - 8 + u * sin(a) + v * cos(a)) }
            func wing(_ u0: Double, _ u1: Double, _ v: Double) { let m = p(u1, v); k.group([ell(m.0, m.1, 9, 2.4, t + (v < 0 ? 78 : -78) + (u1 - u0) * 2)], .clay) }
            for v in [-9.0, 9] { wing(3, 5, v); wing(0, -2, v) }
            k.line([p(4, 0), p(-18, 0)], 2.6, .red); k.group([ell(p(5, 0).0, p(5, 0).1, 3.4, 2.4, t)], .red)
            k.dot(P(p(9, 0).0, p(9, 0).1), 2.2)
        }
        return k.done()
    }

    static func fireflies(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let set: [[(Double, Double)]] = [[(-28, -6), (-10, -22), (8, -2), (24, -18)], [(-34, -18), (-16, -2), (2, -20), (18, -6), (34, -24)]]
        for (x, y) in set[look.choice(0, of: 2)] {
            k.group([ell(x, y, 4, 4)], .clay); k.dot(P(x, y), 2, .red)
            for t in stride(from: 45.0, to: 360, by: 90) { let a = t * .pi / 180; k.line([(x + sin(a) * 7, y - cos(a) * 7), (x + sin(a) * 10, y - cos(a) * 10)], 1) }
        }
        return k.done()
    }
}
