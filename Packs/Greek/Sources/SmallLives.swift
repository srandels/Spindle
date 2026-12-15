import Foundation
import LoomKit

/// The animals that live around the stories. Facing right, feet on y = 0;
/// the smallest are drawn a little larger than life, or the threads would lose them.
enum SmallLives {
    static func hare() -> Drawing {
        var d = Drawing()
        d.ell(-13, -11, 3, 2.6, .slip)
        d.ell(-5, -9, 10, 8)
        d.cap(-4, -8, 8, -13, 7, 5)
        d.limb([(-8, -4), (-2, -1.4), (3, -1.2)], [3.4, 1.8, 1.4])
        d.limb([(7, -10), (9, -5), (10, -1)], [2.6, 1.6, 1.3])
        d.ell(12, -18, 5, 4.2, rot: 15)
        d.ell(7.5, -27, 1.9, 7, rot: -22)
        d.ell(11, -28, 1.8, 7, rot: -8)
        d.ell(13.5, -19, 0.9, 0.9, .slip)
        d.path(arc(-5, -7, 6, from: -60, to: 70, steps: 6), 1, .slip)
        d.ground()
        return d
    }

    static func fox() -> Drawing {
        var d = Drawing()
        d.limb([(-18, -19), (-30, -13), (-42, -14)], [3, 5, 1.2], .red)
        d.ell(-41, -14, 3, 1.6, .slip)
        d.limb([(-10, -17), (-8, -8), (-11, -1)], [3.2, 1.6, 1.3])
        d.limb([(10, -17), (8, -8), (11, -1)], [2.8, 1.5, 1.2])
        d.ell(0, -20, 19, 7, .red)
        d.limb([(-14, -18), (-18, -9), (-15, -1)], [4, 1.8, 1.4])
        d.limb([(13, -18), (16, -9), (15, -1)], [3.4, 1.7, 1.3])
        d.cap(14, -22, 22, -30, 5.4, 4, .red)
        d.ell(24, -31, 5.6, 4.4, .red)
        d.poly([(26, -34), (36, -28), (26, -27)], .red)
        d.poly([(19, -33), (19, -42), (24.5, -35)])
        d.poly([(24, -34), (26, -42), (28.5, -34)])
        d.ell(35, -28.4, 1.2, 1.1)
        d.ell(26.5, -31.6, 1, 0.9, .slip)
        d.path([(16, -18), (20, -24)], 1.4, .slip)
        d.ground()
        return d
    }

    static func hound(_ look: Look) -> Drawing {
        var d = Drawing()
        let coat: ThreadColor = look.choice(0, of: 3) == 1 ? .red : .glaze
        d.path([(-21, -30), (-30, -36), (-33, -45), (-29, -49)], 2, coat)
        d.limb([(-13, -26), (-9, -13), (-13, -1)], [4, 1.9, 1.5], coat)
        d.limb([(13, -26), (11, -12), (14, -1)], [3.4, 1.7, 1.4], coat)
        d.ell(13, -30, 11, 9.4, coat)
        d.ell(-1, -31, 19, 6, coat)
        d.ell(-14, -30, 8.6, 8, coat)
        d.limb([(-17, -27), (-23, -13), (-18, -1)], [5, 2, 1.6], coat)
        d.limb([(17, -27), (20, -13), (18, -1)], [4, 1.9, 1.5], coat)
        d.cap(18, -35, 25, -45, 5.4, 4, coat)
        d.ell(27, -46, 5.4, 4.4, coat)
        d.cap(29, -45, 40, -42, 3, 1.8, coat)
        d.poly([(24, -49), (17, -46), (19, -39), (25, -44)], coat == .red ? .glaze : .red)
        d.ell(29.5, -47, 1, 0.9, .slip)
        d.path([(19, -39), (25, -35)], 1.6, coat == .red ? .glaze : .red)
        d.path(arc(-14, -29, 7, from: 20, to: 140, steps: 6), 1, .slip)
        if look.choice(1, of: 2) == 1 { for (x, y) in [(-6.0, -32.0), (1, -34), (6, -30), (-12, -34)] { d.ell(x, y, 1.6, 1.3, .slip) } }
        d.ground()
        return d
    }

    static func goat(_ look: Look) -> Drawing {
        var d = Drawing()
        d.poly([(-19, -35), (-25, -42), (-16, -38)])
        d.limb([(-11, -26), (-8, -13), (-11, -1)], [3.6, 1.8, 1.6])
        d.limb([(11, -26), (9, -13), (12, -1)], [3.2, 1.7, 1.5])
        d.ell(0, -32, 19, 9)
        // The long belly hair, ending in points.
        for x in stride(from: -12.0, through: 10.0, by: 5.5) { d.poly([(x - 3, -26), (x + 3, -26), (x - 0.5, -18)]) }
        d.limb([(-15, -27), (-19, -13), (-15, -1)], [4.2, 1.9, 1.6])
        d.limb([(15, -27), (18, -13), (16, -1)], [3.6, 1.8, 1.5])
        d.cap(16, -36, 22, -47, 6, 4)
        d.ell(25, -48, 6.4, 4, rot: 18)
        d.poly([(26, -45), (30, -44), (26, -35)], .slip)
        // Horns swept back.
        let sweep = [0.0, 5, -4][look.choice(0, of: 3)]
        d.path([(23, -51), (19, -61), (9, -66 - sweep), (1, -63 - sweep)], 2.4)
        d.path([(25, -52), (23, -60), (14, -69 - sweep)], 1.8)
        d.poly([(20, -49), (13, -50), (19, -45)])
        d.ell(26, -49.5, 1, 0.9, .slip)
        d.path(arc(-13, -31, 7, from: 20, to: 140, steps: 6), 1, .slip)
        if look.choice(1, of: 2) == 1 { d.ell(0, -33, 10, 5, .red) }
        d.ground()
        return d
    }

    static func sheep(_ look: Look) -> Drawing {
        var d = Drawing()
        let wool: ThreadColor = look.choice(0, of: 3) == 2 ? .glaze : .slip, line: ThreadColor = wool == .slip ? .glaze : .slip
        for (x, w) in [(-12.0, 2.0), (-6.0, 1.8), (9.0, 1.8), (14.0, 2.0)] { d.limb([(x, -14), (x, -1)], [w + 0.6, w]) }
        let lumps: [(Double, Double, Double)] = [(-15, -23, 8), (-8, -29, 8), (1, -31, 8.5), (10, -29, 8), (15, -22, 7.5), (8, -17, 7.5), (-2, -16, 8), (-11, -17, 7.5), (0, -23, 10)]
        for (x, y, r) in lumps { d.ell(x, y, r + 1.1, r * 0.86 + 1.1) }
        for (x, y, r) in lumps { d.ell(x, y, r, r * 0.86, wool) }
        for (x, y) in [(-13.0, -24.0), (-4, -29), (6, -27), (13, -22), (3, -18), (-7, -18)] { d.path(arc(x, y, 3, from: -80, to: 80, steps: 5), 1, line) }
        d.cap(20, -31, 28, -25, 5, 3)
        d.poly([(18, -34), (11, -33), (17, -29)])
        d.ell(23.5, -31, 1, 0.9, .slip)
        if look.choice(1, of: 2) == 1 { d.path(arc(19, -32, 5, from: -120, to: 130, steps: 9), 2, .red) }
        d.ground()
        return d
    }

    static func rooster() -> Drawing {
        var d = Drawing()
        d.path([(-2, -10), (-3, 0), (3, 0)], 1.6, .red)
        d.path([(4, -10), (4, 0), (10, 0)], 1.6, .red)
        // Sickle feathers: each rises, arches over and hangs, the longest behind.
        for (reach, top, c) in [(27.0, -40.0, ThreadColor.glaze), (21.0, -38.0, .red), (16.0, -33.0, .glaze)] {
            d.limb([(-7, -19), (-reach * 0.48, top + 4), (-reach * 0.78, top + 2), (-reach, top + 11), (-reach - 1, top + 19)], [4, 3.2, 2.8, 2, 0.7], c)
        }
        d.ell(0, -18, 13, 9, rot: -14)
        d.limb([(8, -22), (13, -32), (13, -38)], [7, 4.4, 3.2])
        d.ell(14, -39, 4, 3.6)
        d.poly([(10, -41), (9.5, -48), (12.5, -44), (14, -49), (15.6, -44), (19, -47), (18, -41)], .red)
        d.poly([(17.5, -41), (23, -38.6), (17.5, -37.6)], .slip)
        d.ell(17, -34.5, 1.8, 2.8, .red)
        d.ell(15, -39.6, 0.9, 0.9, .slip)
        d.path([(-8, -19), (0, -13), (8, -16)], 1, .slip)
        d.path([(-6, -15), (1, -11)], 1, .slip)
        d.ground()
        return d
    }

    static func crane() -> Drawing {
        var d = Drawing()
        d.path([(-2, -32), (-4, -16), (-2, 0), (3, 0)], 1.4)
        d.path([(3, -32), (12, -22), (4, -13)], 1.4)
        d.poly([(-10, -40), (-27, -32), (-24, -38), (-29, -41), (-12, -45)])
        d.ell(0, -39, 14, 7.6, rot: -12)
        d.limb([(10, -43), (19, -51), (14, -62), (17, -71), (22, -73)], [4.4, 2.4, 1.9, 1.9, 2.6])
        d.poly([(23, -74.6), (38, -70), (23, -71.4)], .red)
        d.path([(20, -75), (13, -79)], 1.4)
        d.ell(22.4, -73.6, 0.8, 0.8, .slip)
        d.path([(-11, -41), (-2, -35), (8, -37)], 1, .slip)
        d.path([(-8, -37), (0, -33)], 1, .slip)
        d.ground()
        return d
    }

    static func tortoise() -> Drawing {
        var d = Drawing()
        for x in [-10.0, 9.0] { d.cap(x, -5, x + 1, -1.2, 2.8, 2) }
        d.cap(12, -7, 20, -12, 2.8, 2.8)
        d.ell(21.5, -12.6, 3.6, 2.8)
        d.poly([(-15, -4), (-21, -2), (-14, -6)])
        var dome = arc(0, -5, 15, from: -90, to: 90, steps: 12)
        dome = dome.map { ($0.0, -5 + ($0.1 + 5) * 0.86) }
        d.poly(dome)
        d.path([(-15, -4.6), (15, -4.6)], 2, .red)
        for x in [-8.0, 0.0, 8.0] { d.path([(x - 3, -8), (x - 1.6, -12), (x + 1.6, -12), (x + 3, -8)], 1, .slip) }
        d.ell(22.4, -13.2, 0.8, 0.8, .slip)
        d.ground()
        return d
    }

    static func frog() -> Drawing {
        var d = Drawing()
        d.ell(-1, -7, 9, 6, rot: -20)
        d.limb([(-7, -4), (-13, -8), (-8, -1), (-13, -0.8)], [2.8, 2, 1.4, 1])
        d.limb([(4, -5), (7, -1), (11, -0.8)], [1.9, 1.3, 1])
        d.ell(7, -11, 5, 3.8)
        d.ell(6.4, -14.8, 2, 2)
        d.ell(6.8, -15, 0.9, 0.9, .slip)
        for (x, y) in [(-4.0, -8.0), (0.5, -10), (-1, -5)] { d.ell(x, y, 0.8, 0.8, .slip) }
        d.ground()
        return d
    }

    static func lizard() -> Drawing {
        var d = Drawing()
        d.limb([(-30, -2), (-22, -5), (-14, -2.6), (-6, -5)], [0.6, 1.2, 1.8, 2.4])
        d.cap(-6, -5, 8, -6, 3.4, 3)
        d.cap(10, -6.4, 17, -8, 2.8, 1.8)
        for (x, t) in [(-4.0, -8.0), (6.0, 10.0)] { d.path([(x, -5), (t, -1)], 1.5); d.path([(x, -6), (x + (t - x) * 0.4, -11), (t, -11.5)], 1.3) }
        d.ell(13.6, -8, 0.8, 0.8, .slip)
        d.path([(-12, -3.4), (-5, -5.6), (8, -6.4)], 1, .red)
        d.ground()
        return d
    }

    static func lion() -> Drawing {
        var d = Drawing()
        d.path([(-35, -44), (-46, -50), (-48, -62), (-41, -68)], 2.4)
        d.ell(-39, -69, 4.4, 3, .red, rot: -20)
        d.limb([(16, -32), (13, -15), (17, -2)], [6, 3.8, 3])
        d.limb([(-20, -32), (-15, -15), (-19, -2)], [6.4, 3.6, 3])
        d.ell(-5, -40, 30, 11)
        d.ell(-25, -40, 12.6, 13.6)
        d.limb([(25, -33), (29, -16), (28, -2)], [6.6, 4, 3.2])
        d.limb([(-29, -33), (-35, -16), (-30, -2)], [7, 3.8, 3.2])
        for x in [17.0, -19, 28, -30] { d.cap(x, -2, x + 5, -1.8, 2.8, 2.4) }
        // Mane: a ruff of locks, then the face.
        d.ell(22, -50, 15, 17)
        for a in stride(from: -150.0, through: 170.0, by: 26.0) {
            let r = a * .pi / 180
            d.poly([(22 + sin(r - 0.22) * 13, -50 - cos(r - 0.22) * 14), (22 + sin(r + 0.22) * 13, -50 - cos(r + 0.22) * 14), (22 + sin(r) * 19, -50 - cos(r) * 20.5)], .red)
        }
        d.ell(27, -52, 10, 10)
        d.cap(32, -50, 40, -46, 6, 4.6)
        d.ell(42.5, -48, 1.6, 1.4, .slip)
        d.ell(31, -55, 1.5, 1.2, .slip)
        d.path([(35, -44), (42, -43)], 1, .slip)
        d.path(arc(-24, -39, 10.5, from: 20, to: 150, steps: 8), 1, .slip)
        d.ground()
        return d
    }

    static func boar() -> Drawing {
        var d = Drawing()
        d.path([(-29, -32), (-35, -36), (-32, -40), (-37, -42)], 1.4)
        for x in [-12.0, 12.0] { d.limb([(x, -18), (x + 1, -1)], [4.4, 2]) }
        d.ell(-2, -28, 27, 12.5)
        d.limb([(-20, -20), (-23, -10), (-20, -1)], [5.6, 2.6, 2])
        d.limb([(17, -20), (19, -10), (18, -1)], [5, 2.4, 2])
        d.cap(18, -28, 36, -19, 10.5, 4.6)
        d.ell(39, -18, 2.4, 3.2)
        // Bristles along the back.
        for (i, x) in stride(from: -22.0, through: 18.0, by: 4.0).enumerated() { d.poly([(x - 2, -37), (x + 2, -37), (x - 1.4, i % 2 == 0 ? -47 : -45)], .red) }
        d.poly([(17, -38), (15, -46), (23, -39)])
        d.path([(33, -17), (37, -22), (36, -27)], 1.6, .slip)
        d.ell(27, -28, 1.2, 1, .slip)
        d.path(arc(-18, -27, 9, from: 20, to: 150, steps: 8), 1, .slip)
        d.ground()
        return d
    }

    static func octopus() -> Drawing {
        // Clear of the waves it swims over.
        var d = octopusBody().transformed(scale: 1.15, mirrored: false, dx: 0, dy: -13)
        d.ground()
        return d
    }

    /// Two fish leaping, for water that has waves drawn on it.
    static func leapingFish() -> Drawing {
        var d = Drawing()
        for (x, y, turn) in [(-15.0, -19.0, -24.0), (17, -25, 20)] {
            let r = turn * .pi / 180
            func at(_ a: Double, _ b: Double) -> (Double, Double) { (x + a * cos(r) - b * sin(r), y + a * sin(r) + b * cos(r)) }
            d.poly([at(-11, 0), at(-19, -6), at(-17, 0), at(-19, 6)])
            d.ell(x, y, 13, 5.2, rot: turn)
            d.poly([at(-3, -4.4), at(3, -10), at(6, -4)], .red)
            let eye = at(8.4, -1); d.ell(eye.0, eye.1, 1.1, 1.1, .slip)
            for k in [-5.0, -0.5, 4] { let s = at(k, 0.6); d.ell(s.0, s.1, 0.8, 0.8, .slip) }
        }
        d.ground()
        return d
    }

    private static func octopusBody() -> Drawing {
        var d = Drawing()
        for (i, side) in [(0, -1.0), (1, -1.0), (2, -1.0), (0, 1.0), (1, 1.0), (2, 1.0)] {
            let reach = 10.0 + Double(i) * 8, low = -3.0 - Double(i) * 5
            d.path([(side * 3, -18), (side * reach * 0.7, low - 4), (side * reach, low), (side * (reach + 4), low - 5), (side * (reach + 1), low - 8)], 2.4 - Double(i) * 0.2)
            d.ell(side * reach * 0.84, low - 1, 0.8, 0.8, .slip)
        }
        d.ell(0, -27, 9, 11)
        d.ell(0, -19, 7, 5)
        for x in [-3.4, 3.4] { d.ell(x, -23, 2.3, 2.3, .slip); d.ell(x, -23, 1, 1) }
        d.path(arc(0, -27, 6.4, from: -50, to: 50, steps: 6), 1, .red)
        d.ground()
        return d
    }

    static func crab() -> Drawing {
        var d = Drawing()
        for s in [-1.0, 1.0] {
            for (a, b) in [(16.0, -1.0), (13.0, 0.0), (9.0, 0.0)] { d.path([(s * 6, -7), (s * (a - 1), -8), (s * a, b)], 1.4, .red) }
            d.path([(s * 8, -9), (s * 14, -14), (s * 11, -19)], 2, .red)
            d.poly([(s * 8, -18), (s * 14, -18), (s * 13, -25), (s * 11, -20), (s * 8, -24)], .red)
        }
        d.ell(0, -8, 10, 6)
        d.ell(0, -8, 8, 4.4, .red)
        for x in [-3.0, 3.0] { d.path([(x, -12), (x, -15)], 1); d.ell(x, -15.6, 1, 1) }
        d.ground()
        return d
    }

    // MARK: In the air

    static func swallow() -> Drawing {
        var d = Drawing()
        d.poly([(-6, -10), (-21, -3), (-13, -9), (-22, -14)])
        d.poly([(-2, -11), (6, -12), (-9, -29)])
        d.poly([(-1, -9), (6, -8), (-4, 5)])
        d.cap(-5, -10, 8, -11, 2.4, 3.2)
        d.ell(9.6, -12, 3.2, 2.8)
        d.ell(11, -10.4, 1.4, 1.2, .red)
        d.poly([(12, -13), (16, -11.6), (12, -11)])
        d.ell(10, -12.8, 0.7, 0.7, .slip)
        d.ground()
        return d
    }

    static func dove() -> Drawing {
        var d = Drawing()
        func body(_ g: Double, _ c: ThreadColor) {
            d.poly([(-8, -10 - g), (-21 - g, -13 - g), (-22 - g, -6 + g), (-8, -6 + g)], c)
            d.ell(0, -9, 10 + g, 5.6 + g, c, rot: -8)
            d.ell(10, -13.5, 4 + g, 3.8 + g, c)
            d.poly([(-4 - g, -12), (6 + g, -12), (-1, -31 - g * 1.6), (-11 - g, -28 - g)], c)
        }
        body(1.1, .glaze)
        body(0, .slip)
        d.poly([(13.4, -15), (18.6, -12.8), (13.4, -11.8)], .red)
        d.ell(11, -14.2, 0.9, 0.9)
        d.path([(-7, -26), (-1, -14)], 1)
        d.path([(-3, -27), (2, -14)], 1)
        d.ground()
        return d
    }

    static func bats() -> Drawing {
        var d = Drawing()
        for (x, y, k) in [(-24.0, -20.0, 1.0), (2, -30, 0.8), (24, -16, 0.9)] {
            func p(_ a: Double, _ b: Double) -> (Double, Double) { (x + a * k, y + b * k) }
            for s in [-1.0, 1.0] { d.poly([p(0, -3), p(s * 7, -8), p(s * 15, -4), p(s * 12, 0), p(s * 9, -1.6), p(s * 7, 3), p(s * 4, 0), p(0, 4)]) }
            d.ell(x, y, 2.4 * k, 4 * k)
            d.poly([p(-2.4, -3), p(-2.2, -7), p(0, -4), p(2.2, -7), p(2.4, -3)])
        }
        d.ground()
        return d
    }

    static func butterfly(_ look: Look) -> Drawing {
        var d = Drawing()
        let wing: ThreadColor = look.choice(0, of: 2) == 0 ? .red : .slip
        for s in [-1.0, 1.0] {
            d.ell(s * 6, -15, 6.4, 5.2, rot: s * 30); d.ell(s * 4.6, -7, 4.6, 4, rot: s * -25)
            d.ell(s * 6, -15, 4.6, 3.4, wing, rot: s * 30); d.ell(s * 4.6, -7, 2.8, 2.2, wing, rot: s * -25)
            d.ell(s * 7.4, -15.6, 1, 1)
            d.path([(0, -17), (s * 3, -23)], 1)
        }
        d.cap(0, -17, 0, -5, 1.5, 1.1)
        d.ground()
        return d
    }

    static func bees() -> Drawing {
        var d = Drawing()
        for (x, y, s) in [(-18.0, -8.0, 1.0), (-2, -20, 1), (16, -10, -1)] {
            d.ell(x - s, y - 5, 2.2, 4.4, .slip, rot: s * -25); d.ell(x + s * 2.4, y - 5, 2, 4, .slip, rot: s * 15)
            d.ell(x, y, 5, 3)
            d.path([(x - 1.4, y - 2.4), (x - 1.4, y + 2.4)], 1.2, .red)
            d.path([(x + 1.8, y - 2.4), (x + 1.8, y + 2.4)], 1.2, .red)
        }
        d.ground()
        return d
    }

    // MARK: Seen once in a great while

    static func pegasus() -> Drawing {
        var d = Creatures.horse(lift: true)
        for (i, c) in [(0.0, ThreadColor.red), (1.0, ThreadColor.glaze)] {
            let o = i * -6
            d.poly([(10 + o, -58), (2 + o, -84), (-18 + o, -101 + i * 4), (-38 + o, -104 + i * 6), (-30 + o, -95), (-36 + o, -92), (-26 + o, -86), (-30 + o, -82), (-18 + o, -76), (-20 + o, -71), (-8 + o, -62)], c)
        }
        for k in 0..<3 { d.path([(0 - Double(k) * 4, -64 - Double(k) * 5), (-26 - Double(k) * 3, -82 - Double(k) * 6)], 1, .slip) }
        return d
    }

    static func hippocamp() -> Drawing {
        var d = Drawing()
        let tail: [(Double, Double)] = [(0, -38), (-14, -24), (-28, -14), (-42, -14), (-50, -24), (-44, -33)]
        d.limb(tail, [12, 10, 7.4, 5, 3.2, 1.6])
        d.poly([(-44, -31), (-56, -40), (-46, -41), (-40, -50), (-38, -36)])
        d.ell(8, -42, 13, 12)
        d.limb([(14, -36), (28, -32), (28, -18)], [4.8, 3, 2])
        d.limb([(10, -32), (22, -22), (18, -9)], [4.6, 2.8, 1.9])
        d.cap(12, -48, 26, -71, 10, 5.8)
        d.cap(26, -72, 40, -62, 5.4, 3.2)
        d.poly([(23, -76), (25, -84), (28, -76)])
        d.path([(5, -54), (13, -68), (21, -77)], 3.2, .red)
        d.ell(30, -71, 1.4, 1.2, .slip)
        for (x, y) in [(-6.0, -32.0), (-14, -25), (-22, -18), (-31, -14.5), (-40, -15)] { d.path(arc(x, y, 4.2, from: -20, to: 130, steps: 6), 1, .slip) }
        d.poly([(-6, -42), (-14, -52), (-15, -40), (-24, -42), (-20, -28)], .red)
        d.ground()
        return d
    }

    static func sphinx() -> Drawing {
        var d = Drawing()
        // Sitting on a low pillar, as they sat over old graves and gates.
        d.poly([(-20, 0), (20, 0), (17, -5), (-17, -5)])
        d.poly([(-13, -5), (13, -5), (13, -20), (-13, -20)])
        d.path([(-12, -12), (12, -12)], 1, .slip)
        d.poly([(-18, -20), (18, -20), (20, -25), (-20, -25)], .red)
        d.path([(-13, -30), (-22, -36), (-24, -48), (-18, -53)], 2)
        d.ell(-8, -34, 10, 9.6)
        d.cap(-6, -38, 7, -54, 8, 6.4)
        d.limb([(7, -50), (9, -38), (9, -26.5)], [4.4, 2.8, 2.2])
        d.cap(9, -26.8, 13.6, -26.6, 2, 1.8)
        d.cap(-10, -27.4, 0, -27, 2.8, 2.2)
        d.poly([(2, -50), (-6, -62), (-22, -74), (-30, -72), (-23, -66), (-28, -63), (-18, -58), (-21, -54), (-8, -46)], .red)
        d.path([(-2, -53), (-20, -68)], 1, .slip)
        d.path([(-4, -49), (-17, -58)], 1, .slip)
        d.ell(7.6, -66, 7.4, 7.6)
        d.cap(2, -64, -1, -50, 3.6, 2)
        d.ell(10.4, -64.6, 5, 6, .slip)
        d.poly([(14, -67), (17.4, -63.6), (14, -62)], .slip)
        d.ell(12, -66, 1.3, 1)
        d.path([(1.4, -70), (8, -73), (14, -70)], 1.5, .red)
        d.ground()
        return d
    }
}
