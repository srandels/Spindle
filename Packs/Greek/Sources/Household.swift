import Foundation
import LoomKit

/// The things people live among, and the plants around them.
enum Household {
    static func krater(_ look: Look) -> Drawing {
        var d = Drawing()
        d.poly([(-9, 0), (9, 0), (5, -5), (-5, -5)])
        d.poly([(-6, -5), (6, -5), (16, -16), (19, -34), (-19, -34), (-16, -16)])
        d.poly([(-22, -34), (22, -34), (20, -38), (-20, -38)])
        for s in [-1.0, 1.0] { d.path([(s * 17, -16), (s * 24, -22), (s * 21, -30)], 2) }
        d.path([(-17, -29), (17, -29)], 2, .red)
        switch look.choice(0, of: 3) {
        case 1: for x in stride(from: -12.0, through: 12.0, by: 6) { d.path([(x - 2.4, -16), (x, -24), (x + 2.4, -16)], 1, .slip) }
        case 2: for x in [-10.0, 0, 10] { d.path(arc(x, -20, 3.6, from: 0, to: 360, steps: 12), 1, .slip) }
        default: d.path((0...12).map { (i: Int) -> (Double, Double) in let x: Double = -14 + Double(i) * 2.34, y: Double = i % 2 == 0 ? -17 : -22; return (x, y) }, 1, .slip)
        }
        d.ground()
        return d
    }

    static func waterJar(_ look: Look) -> Drawing {
        var d = Drawing()
        d.poly([(-6, 0), (6, 0), (4, -4), (-4, -4)])
        d.ell(0, -20, 13, 14)
        d.poly([(-9, -29), (9, -29), (4, -36), (4, -42), (-4, -42), (-4, -36)])
        d.poly([(-7, -42), (7, -42), (6, -45), (-6, -45)], .red)
        for s in [-1.0, 1.0] { d.path([(s * 12, -22), (s * 18, -25), (s * 12, -28)], 1.8) }
        d.path([(-11, -26), (11, -26)], 1.6, .red)
        if look.choice(0, of: 2) == 1 {
            for x in [-7.0, 0, 7] { d.ell(x, -18, 2, 2, .slip) }
        } else {
            d.path([(-11, -20), (11, -20)], 1, .slip); d.path([(-10, -15), (10, -15)], 1, .slip)
        }
        d.ground()
        return d
    }

    static func storageJars() -> Drawing {
        var d = Drawing()
        for (x, k) in [(-20.0, 1.0), (14, 1.25)] {
            d.poly([(x - 6 * k, 0), (x + 6 * k, 0), (x + 15 * k, -24 * k), (x + 10 * k, -38 * k), (x - 10 * k, -38 * k), (x - 15 * k, -24 * k)])
            d.poly([(x - 12 * k, -38 * k), (x + 12 * k, -38 * k), (x + 11 * k, -42 * k), (x - 11 * k, -42 * k)], .red)
            for y in [-30.0, -23, -16] { d.path([(x - 12 * k, y * k), (x + 12 * k, y * k)], 1, .slip) }
        }
        d.ground()
        return d
    }

    static func woolBasket() -> Drawing {
        var d = Drawing()
        for (x, y, c) in [(-7.0, -24.0, ThreadColor.slip), (0, -27, .red), (7, -24, .slip)] {
            d.ell(x, y, 5.6, 5.4); d.ell(x, y, 4.6, 4.4, c)
            d.path([(x - 3, y + 1), (x + 3, y - 2)], 1)
        }
        d.poly([(-8, 0), (8, 0), (14, -21), (-14, -21)])
        for (y, w) in [(-5.0, 8.6), (-10.5, 10.2), (-16, 11.8)] { d.path((0...8).map { (i: Int) -> (Double, Double) in let x: Double = -w + Double(i) * w / 4, up: Double = i % 2 == 0 ? 1.2 : -1.2; return (x, y + up) }, 1, .slip) }
        d.path([(-14, -21), (14, -21)], 2, .red)
        d.ground()
        return d
    }

    static func brazier() -> Drawing {
        var d = Drawing()
        for x in [-10.0, 0, 10] { d.path([(x * 0.7, -18), (x, 0)], 2) }
        d.poly([(-15, -26), (15, -26), (11, -17), (-11, -17)])
        for (x, h) in [(-9.0, 10.0), (-3, 18), (4, 13), (10, 8)] { d.poly([(x - 4, -26), (x + 4, -26), (x + 1, -26 - h)], .red) }
        d.poly([(-5, -26), (1, -26), (-2.4, -35)], .slip)
        d.poly([(3, -26), (7, -26), (5, -32)], .slip)
        d.path([(-14, -25), (14, -25)], 1.4, .slip)
        d.ground()
        return d
    }

    static func lampstand() -> Drawing {
        var d = Drawing()
        for x in [-9.0, 0, 9] { d.path([(0, -8), (x, 0)], 2) }
        d.path([(0, -6), (0, -62)], 2.2)
        d.ell(0, -34, 3, 2.4, .red)
        d.poly([(-9, -62), (9, -62), (6, -59), (-6, -59)])
        d.ell(0, -65, 7.4, 3)
        d.poly([(5, -66), (11, -65), (6, -63)])
        d.poly([(8, -66), (13, -66), (11, -76)], .red)
        d.poly([(9.4, -66), (12, -66), (11, -71)], .slip)
        d.ground()
        return d
    }

    static func couch(_ look: Look) -> Drawing {
        var d = Drawing()
        for x in [-36.0, 34] { d.poly([(x - 3, 0), (x + 3, 0), (x + 2, -12), (x + 4, -22), (x - 4, -22), (x - 2, -12)]) }
        d.poly([(-42, -21), (40, -21), (40, -26), (-42, -26)])
        d.poly([(-40, -26), (38, -26), (37, -32), (-38, -32)], .red)
        d.ell(-31, -36, 9, 5.4); d.ell(-31, -36, 7.6, 4.2, .slip)
        d.path([(-34, -39), (-34, -33)], 1); d.path([(-29, -39), (-29, -33)], 1)
        // A cloth hanging over the side.
        let drop = -10.0
        d.poly([(-16, -32), (22, -32), (22, drop), (-16, drop)])
        switch look.choice(0, of: 3) {
        case 1: for x in stride(from: -12.0, through: 18, by: 6) { d.path([(x, -30), (x, drop + 2)], 1, .slip) }
        case 2: for y in [-27.0, -21, -15] { d.path((0...9).map { (i: Int) -> (Double, Double) in let x: Double = -14 + Double(i) * 3.8, up: Double = i % 2 == 0 ? 1.4 : -1.4; return (x, y + up) }, 1, .slip) }
        default: for y in [-28.0, -21, -14] { for x in stride(from: -11.0, through: 18, by: 7) { d.ell(x, y, 1.1, 1.1, .slip) } }
        }
        d.path([(-16, drop), (22, drop)], 1.8, .red)
        d.ground()
        return d
    }

    static func chest(_ look: Look) -> Drawing {
        var d = Drawing()
        for x in [-18.0, 18] { d.poly([(x - 2.6, 0), (x + 2.6, 0), (x + 2.6, -6), (x - 2.6, -6)]) }
        d.poly([(-22, -5), (22, -5), (22, -23), (-22, -23)])
        d.poly([(-24, -23), (24, -23), (22, -28), (-22, -28)], .red)
        if look.choice(0, of: 2) == 1 {
            for x in [-13.0, 0, 13] { d.path([(x - 4, -14), (x, -19), (x + 4, -14), (x, -9), (x - 4, -14)], 1, .slip) }
        } else {
            for x in [-11.0, 0, 11] { d.path([(x, -7), (x, -21)], 1, .slip) }
            for x in [-16.5, -5.5, 5.5, 16.5] { d.ell(x, -14, 1.5, 1.5, .slip) }
        }
        d.ground()
        return d
    }

    static func fountain() -> Drawing {
        var d = Drawing()
        d.poly([(-38, 0), (38, 0), (38, -5), (-38, -5)])
        for x in [-30.0, 30] {
            d.poly([(x - 4, -5), (x + 4, -5), (x + 3.2, -66), (x - 3.2, -66)]); d.path([(x, -9), (x, -62)], 1, .slip)
            d.poly([(x - 7, -66), (x + 7, -66), (x + 6, -70), (x - 6, -70)])
        }
        d.poly([(-40, -70), (40, -70), (40, -76), (-40, -76)])
        d.path([(-38, -73), (38, -73)], 1.6, .red)
        d.poly([(-42, -76), (42, -76), (0, -91)]); d.poly([(-30, -78), (30, -78), (0, -88.6)], .slip)
        d.ell(0, -82, 2.2, 2.2, .red)
        // A lion's mouth, and the water falling to its basin.
        d.ell(0, -45, 8.6, 8.6, .red); d.ell(0, -44, 6, 6)
        for x in [-2.2, 2.2] { d.ell(x, -46, 0.9, 0.9, .slip) }
        d.path([(0, -41), (0.8, -30), (0, -14)], 2.2, .slip)
        d.poly([(-20, -5), (20, -5), (23, -15), (-23, -15)])
        d.path([(-20, -13), (-12, -11.4), (-4, -13), (4, -11.4), (12, -13), (20, -11.4)], 1, .slip)
        d.ground()
        return d
    }

    static func wellHead() -> Drawing {
        var d = Drawing()
        for s in [-1.0, 1.0] { d.path([(s * 17, 0), (s * 14, -56)], 2.6) }
        d.path([(-19, -54), (19, -54)], 2.6)
        d.ell(0, -52, 4.4, 4.4); d.ell(0, -52, 1.6, 1.6, .slip)
        d.path([(3, -50), (3, -32)], 1)
        d.poly([(-2, -32), (8, -32), (6.6, -24), (-0.6, -24)], .red)
        d.poly([(-16, 0), (16, 0), (18, -20), (-18, -20)])
        for (y, o) in [(-6.5, 0.0), (-13, 6)] { d.path([(-16, y), (16, y)], 1, .slip); for x in [-10.0, 2, 14] where abs(x - o) < 15 { d.path([(x - o, y), (x - o, y - 6)], 1, .slip) } }
        d.ground()
        return d
    }

    static func beehives() -> Drawing {
        var d = Drawing()
        d.poly([(-30, -8), (30, -8), (30, -11), (-30, -11)])
        for x in [-24.0, 24] { d.path([(x, -8), (x, 0)], 2.6) }
        for x in [-15.0, 14] {
            d.poly([(x - 11, -11), (x + 11, -11), (x + 10, -22), (x + 6, -31), (x, -35), (x - 6, -31), (x - 10, -22)])
            for (y, w) in [(-16.0, 9.4), (-21, 8.8), (-26, 7)] { d.path([(x - w, y), (x + w, y)], 1, .slip) }
            d.ell(x, -14, 2, 1.8, .red)
        }
        d.ell(-1, -41, 2.6, 1.6); d.ell(-1.6, -43.6, 1.1, 2, .slip)
        d.ell(27, -36, 2.6, 1.6); d.ell(26.4, -38.6, 1.1, 2, .slip)
        d.ground()
        return d
    }

    static func plough() -> Drawing {
        var d = Drawing()
        d.path([(-30, -38), (-22, -12), (-14, -4)], 2.8)
        d.path([(-34, -37), (-27, -40)], 2.4)
        d.path([(-19, -8), (8, -24), (40, -22)], 2.8)
        d.poly([(-20, -8), (-2, -2), (8, 1), (-14, 1)])
        d.poly([(-2, -3), (10, 1.5), (-4, 1.5)], .red)
        d.ground()
        return d
    }

    static func fishingNet() -> Drawing {
        var d = Drawing()
        for x in [-32.0, 32] { d.path([(x, 0), (x * 0.96, -50)], 2.6) }
        func sag(_ x: Double) -> Double { 8 * (1 - (x / 31) * (x / 31)) }
        d.path(stride(from: -31.0, through: 31, by: 4).map { ($0, -47 + sag($0)) }, 1.6)
        for x in stride(from: -27.0, through: 27, by: 9) {
            for k in 0..<4 {
                let y = -46 + sag(x) + Double(k) * 8
                d.path([(x, y), (x + 4.5, y + 4), (x, y + 8), (x - 4.5, y + 4), (x, y)], 1)
            }
        }
        for x in stride(from: -27.0, through: 27, by: 9) { d.ell(x, -12 + sag(x), 1.7, 1.7, .red) }
        d.ground()
        return d
    }

    static func rowingBoat() -> Drawing {
        var d = Drawing()
        d.path([(-6, -15), (-30, 0)], 1.6); d.path([(16, -15), (34, 0)], 1.6)
        d.poly([(-40, -20), (-36, -9), (-22, -2), (22, -2), (36, -9), (43, -23), (35, -15), (-32, -14)])
        d.path([(-32, -11.5), (34, -12)], 1.6, .red)
        d.ell(32, -14.6, 2, 1.4, .slip)
        d.ground()
        return d
    }

    static func stele() -> Drawing {
        var d = Drawing()
        d.poly([(-15, 0), (15, 0), (13, -6), (-13, -6)])
        d.poly([(-10, -6), (10, -6), (8.6, -52), (-8.6, -52)])
        d.path([(-9, -44), (9, -44)], 1.4, .red)
        for a in stride(from: -75.0, through: 75, by: 25) { let r = a * .pi / 180; d.ell(sin(r) * 7, -53 - cos(r) * 8, 1.7, 4.6, rot: a) }
        d.ell(0, -54, 2.8, 2.8, .red)
        // A palm branch cut into the stone.
        d.path([(0, -27), (0, -40)], 1, .slip)
        for y in [-30.0, -33.5, -37] { d.path([(-3.6, y - 2.6), (0, y), (3.6, y - 2.6)], 1, .slip) }
        // A ribbon someone has tied.
        d.path([(-9.6, -22), (9.6, -20)], 2, .slip)
        d.path([(4, -20), (7, -12)], 1.4, .slip)
        d.ground()
        return d
    }

    static func lyreOnPeg() -> Drawing {
        var d = Drawing()
        d.poly([(-13, 0), (13, 0), (13, -3), (-13, -3)]); d.path([(-9, -2), (-9, -16)], 2); d.path([(9, -2), (9, -16)], 2)
        d.poly([(-13, -16), (13, -16), (13, -19), (-13, -19)])
        d.ell(0, -26, 9, 7.4); d.ell(0, -26, 6, 4.8, .red)
        d.path([(-7, -30), (-11, -43), (-8, -56)], 2.2); d.path([(7, -30), (11, -43), (8, -56)], 2.2)
        d.path([(-11, -53), (11, -53)], 2.2)
        for x in [-4.0, 0, 4] { d.path([(x, -52), (x * 0.6, -26)], 1, .slip) }
        d.ground()
        return d
    }

    // MARK: Plants

    static func cypress(_ look: Look) -> Drawing {
        var d = Drawing()
        let pair = look.choice(0, of: 3) == 1
        func one(_ x: Double, _ k: Double) {
            d.poly([(x - 2.4, 0), (x + 2.4, 0), (x + 2, -12), (x - 2, -12)])
            d.poly([(x, -104 * k), (x + 6, -78 * k), (x + 10, -42 * k), (x + 9, -18), (x + 4, -9), (x - 4, -9), (x - 9, -18), (x - 10, -42 * k), (x - 6, -78 * k)])
            for (y, w) in [(-86.0, 2.0), (-72, 4), (-58, 5), (-44, 6), (-30, 6)] { d.path([(x - w, y * k), (x, (y - 7) * k), (x + w, y * k)], 1, .slip) }
        }
        if pair { one(-12, 0.8); one(10, 1) } else { one(0, 1) }
        d.ground()
        return d
    }

    static func palm() -> Drawing {
        var d = Drawing()
        d.poly([(-8, 0), (7, 0), (4, -7), (-5, -7)])
        d.limb([(-1, -5), (2, -30), (-1, -70)], [4.6, 3.6, 3])
        for y in stride(from: -8.0, through: -64, by: -8) { d.path([(-4, y), (0, y + 2.4), (4.4, y)], 1, .slip) }
        for (x, y, b) in [(-40.0, -62.0, -88.0), (-32, -88, -98), (-12, -104, -96), (12, -104, -96), (32, -88, -98), (40, -62, -88)] {
            let mid = (x * 0.55, b), end = (x, y)
            d.path([(-1, -70), mid, end], 2)
            for t in stride(from: 0.2, through: 1.0, by: 0.16) {
                let px = mid.0 + (end.0 - mid.0) * t, py = mid.1 + (end.1 - mid.1) * t
                d.path([(px, py), (px - 3, py + 8)], 1.5); d.path([(px, py), (px + 3, py + 8)], 1.5)
            }
        }
        for x in [-6.0, 0, 6] { d.ell(x, -64, 2.6, 4, .red) }
        d.ground()
        return d
    }

    static func vine(_ look: Look) -> Drawing {
        var d = Drawing()
        for x in [-34.0, 34] { d.path([(x, 0), (x, -70)], 2.6) }
        d.path([(-38, -68), (38, -68)], 2.4)
        d.path([(-34, -4), (-29, -24), (-37, -44), (-30, -62), (-14, -72), (4, -64), (20, -73), (36, -66)], 2)
        func leaf(_ x: Double, _ y: Double) { d.poly([(x, y + 6), (x - 7, y + 1), (x - 5, y - 5), (x - 1.6, y - 3), (x, y - 7), (x + 1.6, y - 3), (x + 5, y - 5), (x + 7, y + 1)]) }
        for (x, y) in [(-26.0, -30.0), (-40, -38), (-25, -54), (-18, -78), (0, -74), (14, -80), (30, -76), (40, -58)] { leaf(x, y) }
        let grapes: ThreadColor = look.choice(0, of: 2) == 0 ? .red : .glaze
        for x in [-16.0, 4, 23] {
            for (r, n) in [(0, 4), (1, 3), (2, 2), (3, 1)] { for i in 0..<n {
                let gx = x + (Double(i) - Double(n - 1) / 2) * 4.2, gy = -61 + Double(r) * 4.2
                if grapes == .red { d.ell(gx, gy, 2.7, 2.7) }
                d.ell(gx, gy, 2, 2, grapes)
            } }
        }
        d.ground()
        return d
    }

    static func fig(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        d.poly([(-10, 0), (9, 0), (5, -8), (-6, -8)])
        d.limb([(-1, -7), (2, -16), (-1, -30)], [6, 5, 4])
        for (x, y) in [(-28.0, -56.0), (-12, -72), (12, -74), (28, -56), (0, -50)] {
            let ex = x + rng.double(in: -2...2), ey = y + rng.double(in: -2...2)
            d.path([(-1, -28), (x * 0.5, y * 0.7), (ex, ey)], 2.4)
            for (dx, dy) in [(-9.0, 2.0), (9, 2), (0, -8)] {
                let lx = ex + dx, ly = ey + dy
                for a in [-50.0, 0, 50] { let r = a * .pi / 180; d.cap(lx, ly + 3, lx + sin(r) * 6.4, ly - cos(r) * 6.4, 2, 2.4) }
                d.path([(lx, ly + 3), (lx, ly - 5)], 1, .slip)
            }
            d.ell(ex + 4, ey + 8, 3.4, 4.2); d.ell(ex + 4, ey + 8, 2.4, 3.2, .red)
        }
        d.ground()
        return d
    }

    static func oak(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        d.poly([(-15, 0), (15, 0), (8, -10), (7, -44), (-7, -44), (-8, -10)])
        d.path([(-3, -6), (-2, -38)], 1, .slip); d.path([(3, -8), (3, -30)], 1, .slip)
        for (x, y, r) in [(-32.0, -58.0, 14.0), (32, -58, 14), (-20, -80, 15), (20, -80, 15), (0, -92, 15), (0, -66, 19), (-40, -46, 8), (41, -46, 8)] {
            let cx = x + rng.double(in: -1.5...1.5), cy = y + rng.double(in: -1.5...1.5)
            for a in stride(from: 0.0, to: 360, by: 45) { let t = a * .pi / 180; d.ell(cx + sin(t) * r * 0.72, cy - cos(t) * r * 0.66, r * 0.42, r * 0.42) }
            d.ell(cx, cy, r * 0.8, r * 0.74)
        }
        for (x, y) in [(-30.0, -60.0), (-16, -82), (6, -90), (24, -74), (33, -54), (-4, -64)] { d.ell(x, y, 1.8, 2.6, .slip); d.path([(x - 2.4, y - 2), (x + 2.4, y - 2)], 1.2, .red) }
        d.ground()
        return d
    }

    static func lily() -> Drawing {
        var d = Drawing()
        for (x, h, t) in [(-11.0, 30.0, -16.0), (0, 44, 1), (10, 34, 16)] {
            d.path([(x * 0.3, 0), (x * 0.8, -h * 0.6), (t, -h)], 1.5)
            d.poly([(t - 2, -h + 2), (t - 7, -h - 8), (t - 2.6, -h - 5), (t, -h - 12), (t + 2.6, -h - 5), (t + 7, -h - 8), (t + 2, -h + 2)], .glaze)
            d.poly([(t - 1.4, -h + 0.6), (t - 5, -h - 6), (t - 2, -h - 3.4), (t, -h - 9.6), (t + 2, -h - 3.4), (t + 5, -h - 6), (t + 1.4, -h + 0.6)], .slip)
            d.path([(t, -h - 2), (t, -h - 6)], 1, .red)
        }
        for s in [-1.0, 1.0] { d.poly([(0, 0), (s * 9, -13), (s * 15, -16), (s * 6, -3)]) }
        d.ground()
        return d
    }

    static func asphodel(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        for (i, x) in stride(from: -84.0, through: 84, by: 21).enumerated() {
            let h = 21 + Double(i % 3) * 5 + rng.double(in: -2...2), x = x + rng.double(in: -4...4)
            d.path([(x, 0), (x + 1, -h)], 1.2)
            d.path([(x, 0), (x - 6, -8)], 1.2); d.path([(x, 0), (x + 6, -7)], 1.2)
            for k in 0..<4 { let y = -h + Double(k) * 4; d.ell(x + (k % 2 == 0 ? -2.2 : 3.2), y, 1.9, 1.5, .slip) }
            d.ell(x + 1, -h - 2.4, 1.3, 1.7, .slip)
        }
        d.ground()
        return d
    }

    static func shells(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        for (i, x) in stride(from: -80.0, through: 80, by: 20).enumerated() {
            let x = x + rng.double(in: -6...6)
            switch (i + rng.int(in: 0...2)) % 3 {
            case 0:
                d.poly([(x, 0), (x - 6, -5), (x - 4, -9), (x, -10.5), (x + 4, -9), (x + 6, -5)]); d.poly([(x, -1.6), (x - 4.4, -5.2), (x - 3, -8), (x, -9), (x + 3, -8), (x + 4.4, -5.2)], .slip)
                d.path([(x, -2), (x, -8.4)], 1); d.path([(x - 0.6, -2), (x - 3, -7)], 1); d.path([(x + 0.6, -2), (x + 3, -7)], 1)
            case 1:
                for a in stride(from: 0.0, to: 360, by: 72) { let r = a * .pi / 180; d.cap(x, -5, x + sin(r) * 5, -5 - cos(r) * 5, 1.8, 0.9, .red) }
            default:
                d.ell(x, -2, 3.4, 2); d.ell(x + 6, -1.4, 2, 1.4)
            }
        }
        d.ground()
        return d
    }

    static func grass(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        for x in stride(from: -92.0, through: 92, by: 16) {
            let x = x + rng.double(in: -5...5), k = rng.double(in: 0.7...1.1)
            for (t, h) in [(-5.0, 7.0), (-1.6, 11), (2, 9), (5.4, 6)] { d.path([(x + t * 0.3, 0), (x + t * k, -h * k)], 1.2) }
        }
        d.ground()
        return d
    }
}
