import Foundation
import LoomKit

/// Buildings, vessels, plants, ground and sky. Each sits on y = 0 with its
/// centre on x = 0.
enum SetPieces {
    // MARK: Made things

    static func ship(_ look: Look = .plain) -> Drawing {
        var d = Drawing()
        // Oars and the steering oar go in first, behind the hull.
        for x in stride(from: -40.0, through: 40.0, by: 11.5) {
            d.path([(x, -12), (x - 9, 1)], 1.3)
        }
        d.path([(-56, -22), (-71, 1)], 2.2)
        d.poly([(-72, 1), (-66, -5), (-68, 3)])
        d.poly([(-58, -22), (56, -22), (60, -38), (64.5, -38), (64.5, -20), (79, -15), (61, -8), (30, -2.5),
                (-30, -2.5), (-54, -8), (-66, -24), (-73, -44), (-68, -54), (-61, -50), (-64, -44)])
        d.path([(-56, -18.6), (60, -18.6)], 2, .red)
        d.path([(-58, -12.5), (64, -12.5)], 1, .slip)
        d.ell(57, -14, 4.4, 2.8, .slip)
        d.ell(57.6, -14, 1.6, 1.6)
        // Mast, yard, sail and stays.
        d.path([(0, -22), (0, -106)], 2.6)
        d.path([(-41, -99), (41, -101)], 2)
        d.poly([(-39, -98), (39, -100), (35, -47), (-1, -41), (-37, -47)])
        d.poly([(-36.5, -95.5), (36.5, -97.5), (32.8, -49), (-1, -43.6), (-34.6, -49)], .slip)
        switch look.choice(0, of: 4) {
        case 1:  // seams, and a red border
            for x in [-24.0, -12, 0, 12, 24] { d.path([(x, -96.5), (x * 0.93, -46.5)], 1) }
            d.path([(-36.5, -93.6), (36, -95.4)], 2.4, .red); d.path([(-34.4, -51), (-1, -45.8), (32.8, -51)], 2.4, .red)
        case 2:  // a dolphin
            d.append(Creatures.dolphin().transformed(scale: 0.62, mirrored: false, dx: 0, dy: -60))
            d.path([(-36, -91), (35.5, -92.8)], 1); d.path([(-34.8, -53.4), (-1, -48.4), (33.4, -53.6)], 1)
        case 3:  // a sun
            d.ell(0, -72, 9, 9); d.ell(0, -72, 6.6, 6.6, .red); d.ell(0, -72, 2, 2, .slip)
            for a in stride(from: 0.0, to: 360, by: 30) { let r = a * .pi / 180; d.path([(sin(r) * 11, -72 - cos(r) * 11), (sin(r) * 16, -72 - cos(r) * 16)], 1.6) }
        default:
            for y in [-84.0, -71.0, -58.0] { d.path([(-36, y), (35.5, y - 1.6)], 1) }
            for x in [-18.0, 17.0] { d.path([(x, -96.5), (x * 0.93, -46.5)], 1) }
        }
        d.path([(0, -105), (-62, -47)], 1)
        d.path([(0, -105), (61, -37)], 1)
        d.ground()
        return d
    }

    /// One unbroken wall winding inward: the eye can follow it to the centre.
    static func labyrinth() -> Drawing {
        var d = Drawing()
        let s = 9.0
        var x0 = -46.0, x1 = 46.0, y0 = -94.0, y1 = -2.0
        var pts: [(Double, Double)] = [(x0, y1)]
        while x1 - x0 > s * 1.5 {
            pts.append((x1, y1))
            pts.append((x1, y0))
            pts.append((x0, y0))
            y1 -= s
            pts.append((x0, y1))
            x0 += s
            x1 -= s
            y0 += s
        }
        d.path(pts, 4.2)
        d.ell((x0 + x1) / 2, (y0 + y1) / 2 + 1, 2.4, 2.4, .red)
        d.ground()
        return d
    }

    /// A warp-weighted loom. `woven` is how far down the cloth has come, 0…1;
    /// `picture` gives the cloth a woven design.
    static func loom(woven: Double, picture: Bool) -> Drawing {
        var d = Drawing()
        let clothBottom = -97 + 70 * woven
        // Warp threads and their weights.
        var i = 0
        for x in stride(from: -27.0, through: 27.0, by: 4.5) {
            d.path([(x, clothBottom), (x, -15)], 1)
            if i % 2 == 0 { d.ell(x, -11, 2.5, 3.8) } else { d.ell(x, -15.5, 2.3, 3.4) }
            i += 1
        }
        d.path([(-37, -50), (37, -50)], 2.2)
        // The cloth.
        d.poly([(-30, -98), (30, -98), (30, clothBottom), (-30, clothBottom)])
        d.path([(-29, -93.5), (29, -93.5)], 1.6, .red)
        d.path([(-29, clothBottom - 2.5), (29, clothBottom - 2.5)], 1.6, .red)
        var zig: [(Double, Double)] = []
        for k in 0...12 { zig.append((-27 + Double(k) * 4.5, k % 2 == 0 ? -87.0 : -90.5)) }
        d.path(zig, 1, .slip)
        if picture {
            let mid = (-86 + clothBottom - 4) / 2
            d.path([(-26, -83.5), (26, -83.5)], 1, .slip)
            d.path([(-26, clothBottom - 6), (26, clothBottom - 6)], 1, .slip)
            // A small woven figure between two stars.
            d.ell(0, mid - 9, 2.8, 2.8, .slip)
            d.poly([(-4.5, mid - 5.5), (4.5, mid - 5.5), (6.5, mid + 10), (-6.5, mid + 10)], .slip)
            d.path([(-4, mid - 3), (-11, mid + 2)], 1.6, .slip)
            d.path([(4, mid - 3), (11, mid - 6)], 1.6, .slip)
            for sx in [-19.0, 19.0] {
                d.poly([(sx, mid - 6), (sx + 1.6, mid - 1.6), (sx + 6, mid), (sx + 1.6, mid + 1.6),
                        (sx, mid + 6), (sx - 1.6, mid + 1.6), (sx - 6, mid), (sx - 1.6, mid - 1.6)], .red)
            }
        }
        // The frame, in front.
        d.path([(-34, 0), (-34, -106)], 3.6)
        d.path([(34, 0), (34, -106)], 3.6)
        d.path([(-41, -101), (41, -101)], 4.4)
        d.ground()
        return d
    }

    static func column(scale s: Double = 1) -> Drawing {
        var d = Drawing()
        d.poly([(-12, 0), (12, 0), (12, -4), (-12, -4)])
        d.poly([(-8.6, -4), (8.6, -4), (7.2, -99), (-7.2, -99)])
        for x in [-4.0, 0.0, 4.0] { d.path([(x * 1.1, -7), (x * 0.9, -96)], 1, .slip) }
        d.poly([(-7.2, -99), (7.2, -99), (11.5, -104.5), (-11.5, -104.5)])
        d.poly([(-13, -104.5), (13, -104.5), (13, -109), (-13, -109)])
        d.path([(-7, -99.6), (7, -99.6)], 1.2, .red)
        d.ground()
        return s == 1 ? d : d.transformed(scale: s, mirrored: false, dx: 0, dy: 0)
    }

    static func temple(_ look: Look = .plain) -> Drawing {
        var d = Drawing()
        d.poly([(-78, 0), (78, 0), (78, -4), (-78, -4)])
        d.poly([(-72, -4), (72, -4), (72, -8), (-72, -8)])
        for x in [-57.0, -19.0, 19.0, 57.0] {
            d.append(column(scale: 0.8).transformed(scale: 1, mirrored: false, dx: x, dy: -8))
        }
        d.poly([(-70, -95), (70, -95), (70, -104), (-70, -104)])
        d.path([(-69, -99.5), (69, -99.5)], 2, .red)
        for x in stride(from: -60.0, through: 60.0, by: 15.0) {
            d.path([(x - 1.5, -96.5), (x - 1.5, -102.5)], 1, .slip)
            d.path([(x + 1.5, -96.5), (x + 1.5, -102.5)], 1, .slip)
        }
        d.poly([(-74, -104), (74, -104), (0, -125)])
        d.poly([(-52, -106.5), (52, -106.5), (0, -121)], .slip)
        switch look.choice(0, of: 3) {
        case 1:  // two snakes, tail to tail
            for s in [-1.0, 1.0] {
                d.path((0...14).map { (i: Int) -> (Double, Double) in let x: Double = s * (4 + Double(i) * 2), y: Double = -109.4 + 1.5 * sin(Double(i) * 0.9); return (x, y) }, 1.7)
                d.ell(s * 4, -112, 2, 2)
            }
            d.ell(0, -114, 2, 2, .red)
        case 2:  // a row of shields
            for (x, r) in [(-24.0, 2.2), (-12, 3.4), (0, 4.4), (12, 3.4), (24, 2.2)] { d.ell(x, -107.4 - r, r, r); d.ell(x, -107.4 - r, r * 0.45, r * 0.45, .red) }
        default:
            d.ell(0, -111.5, 4, 4)
            d.ell(0, -111.5, 1.6, 1.6, .slip)
        }
        if look.choice(1, of: 2) == 1 {
            // Palmettes on the corners of the roof.
            for x in [-71.0, 71] { for a in [-50.0, -25, 0, 25, 50] { let r = a * .pi / 180; d.cap(x, -104, x + sin(r) * 7, -104 - cos(r) * 8, 0.9, 1.5, abs(a) == 25 ? .red : .glaze) } }
        }
        d.ground()
        return d
    }

    static func throne() -> Drawing {
        var d = Drawing()
        d.path([(-13, 0), (-15, -66)], 3.4)
        d.poly([(-19, -66), (-11, -66), (-12, -73), (-20, -72)])
        d.path([(13, 0), (13, -29)], 3.2)
        d.poly([(-16, -31), (16, -31), (16, -26), (-16, -26)])
        d.path([(-15, -33.2), (15, -33.2)], 2.6, .red)
        d.path([(-14, -46), (12, -46), (14, -31)], 2)
        d.path([(-12, -14), (12, -14)], 1.6)
        d.path([(-14, -58), (-14, -38)], 1, .slip)
        // Footstool.
        d.poly([(20, -7), (38, -7), (38, -3.5), (20, -3.5)])
        d.path([(22, -3.5), (21, 0)], 1.8)
        d.path([(36, -3.5), (37, 0)], 1.8)
        d.ground()
        return d
    }

    static func gate() -> Drawing {
        var d = Drawing()
        // Doors standing open, seen edge on.
        d.poly([(-31, -2), (-19, -8), (-19, -86), (-31, -94)])
        d.poly([(31, -2), (19, -8), (19, -86), (31, -94)])
        for y in stride(from: -80.0, through: -16.0, by: 16.0) {
            d.ell(-25, y, 1.1, 1.1, .slip)
            d.ell(25, y, 1.1, 1.1, .slip)
        }
        d.poly([(-42, 0), (-31, 0), (-32, -98), (-41, -98)])
        d.poly([(42, 0), (31, 0), (32, -98), (41, -98)])
        d.poly([(-50, -98), (50, -98), (54, -112), (47, -107), (-47, -107), (-54, -112)])
        d.path([(-46, -102.5), (46, -102.5)], 1.6, .red)
        d.path([(-36.5, -6), (-36.5, -94)], 1, .slip)
        d.path([(36.5, -6), (36.5, -94)], 1, .slip)
        d.ground()
        return d
    }

    static func amphora(_ look: Look = .plain) -> Drawing {
        var d = Drawing()
        d.poly([(-5, 0), (5, 0), (3, -4), (-3, -4)])
        d.ell(0, -18, 11, 15)
        d.poly([(-4, -30), (4, -30), (3.4, -40), (-3.4, -40)])
        d.poly([(-6, -40), (6, -40), (5, -43), (-5, -43)])
        d.path([(-4, -39), (-11, -35), (-9, -25)], 1.8)
        d.path([(4, -39), (11, -35), (9, -25)], 1.8)
        d.path([(-9.6, -24), (9.6, -24)], 1.6, .red)
        switch look.choice(0, of: 3) {
        case 1:
            for x in [-6.0, 0, 6] { d.ell(x, -17, 1.6, 1.6, .slip) }
        case 2:
            for x in [-7.0, -3.5, 0, 3.5, 7] { d.path([(x, -14), (x, -21)], 1, .slip) }
        default:
            var zig: [(Double, Double)] = []
            for k in 0...8 { zig.append((-8 + Double(k) * 2, k % 2 == 0 ? -16.0 : -19.0)) }
            d.path(zig, 1, .slip)
        }
        d.path([(-9, -11), (9, -11)], 1, .slip)
        d.ground()
        return d
    }

    static func altar() -> Drawing {
        var d = Drawing()
        d.poly([(-17, 0), (17, 0), (17, -4), (-17, -4)])
        d.poly([(-13, -4), (13, -4), (13, -27), (-13, -27)])
        d.poly([(-18, -27), (18, -27), (18, -32), (-18, -32)])
        d.path([(-12, -22), (12, -22)], 1.6, .red)
        d.path([(-12, -9), (12, -9)], 1, .slip)
        d.poly([(-7, -32), (-9, -41), (-4, -38), (-1, -52), (3, -40), (7, -45), (7, -32)], .red)
        d.poly([(-3, -32), (0, -42), (3.4, -32)], .slip)
        d.ground()
        return d
    }

    static func tripod() -> Drawing {
        var d = Drawing()
        d.path([(-12, 0), (-8, -40)], 2.2)
        d.path([(12, 0), (8, -40)], 2.2)
        d.path([(0, 0), (0, -38)], 2)
        d.poly([(-15, -52), (15, -52), (10, -40), (-10, -40)])
        d.path(arc(-13, -57, 4, from: 0, to: 360, steps: 12), 1.4)
        d.path(arc(13, -57, 4, from: 0, to: 360, steps: 12), 1.4)
        d.path([(-14, -49.5), (14, -49.5)], 1.4, .red)
        d.path([(-10, -22), (10, -22)], 1.4)
        d.ground()
        return d
    }

    // MARK: Growing things and stone

    private static func leaf(_ d: inout Drawing, _ x: Double, _ y: Double, _ angle: Double, _ len: Double = 4.6) {
        d.ell(x, y, 1.5, len, rot: angle)
    }

    static func tree(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        d.poly([(-9, 0), (9, 0), (4.5, -14), (4, -56), (-4, -56), (-4.5, -14)])
        d.path([(0, -50), (-20, -72)], 3)
        d.path([(0, -52), (21, -70)], 3)
        d.path([(0, -54), (1, -84)], 3)
        for (x, y, r) in [(-24.0, -76.0, 15.0), (24.0, -75.0, 15.0), (0.0, -92.0, 17.0), (-12.0, -66.0, 12.0),
                          (13.0, -64.0, 12.0), (-14.0, -96.0, 11.0), (15.0, -95.0, 11.0)] {
            d.ell(x + rng.double(in: -1.5...1.5), y + rng.double(in: -1.5...1.5), r, r * 0.86)
        }
        for (x, y) in [(-26.0, -78.0), (-8.0, -90.0), (8.0, -98.0), (24.0, -80.0), (-2.0, -72.0), (14.0, -66.0), (-16.0, -64.0)] {
            d.path(arc(x, y, 4.5, from: -60, to: 60, steps: 5), 1, .slip)
        }
        d.path([(-1.5, -8), (-1, -44)], 1, .slip)
        d.ground()
        return d
    }

    /// Branches with paired leaves; `fruit` hangs slip olives or red pomegranates.
    private static func branching(_ d: inout Drawing, trunkTop: (Double, Double), fruit: ThreadColor, fruitSize: Double, rng: inout SeededRandom) {
        let ends: [(Double, Double)] = [(-40, -74), (-24, -98), (2, -106), (26, -96), (40, -72), (-14, -78), (16, -80)]
        var fruitAt: [(Double, Double)] = []
        for (ex0, ey0) in ends {
            let ex = ex0 + rng.double(in: -3...3), ey = ey0 + rng.double(in: -3...3)
            let mx = (trunkTop.0 + ex) / 2 + rng.double(in: -4...4), my = (trunkTop.1 + ey) / 2 - 4
            d.path([trunkTop, (mx, my), (ex, ey)], 2)
            for t in [0.35, 0.6, 0.85, 1.05] {
                let px = mx + (ex - mx) * t, py = my + (ey - my) * t
                let a = atan2(ex - mx, -(ey - my)) * 180 / .pi
                leaf(&d, px - 3.2, py - 1, a - 55 + rng.double(in: -8...8))
                leaf(&d, px + 3.2, py - 1, a + 55 + rng.double(in: -8...8))
            }
            fruitAt.append((mx + (ex - mx) * 0.5 + 2.5, my + (ey - my) * 0.5 + 4.5))
        }
        for (x, y) in fruitAt {
            if fruit == .red {
                d.ell(x, y, fruitSize + 1, fruitSize + 1)
                d.ell(x, y, fruitSize, fruitSize, .red)
                d.poly([(x - 1.6, y + fruitSize), (x, y + fruitSize + 2.6), (x + 1.6, y + fruitSize)])
            } else {
                d.ell(x, y, fruitSize, fruitSize * 1.25, fruit)
            }
        }
    }

    static func olive(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        // A twisted old trunk.
        d.limb([(-3, -7), (3, -19), (-3, -34), (1, -50)], [8, 6.5, 5.5, 4])
        d.poly([(-14, 0), (-6, -6), (8, -5), (15, 0)])
        d.path([(-2, -4), (3, -17), (-3, -33)], 1, .slip)
        d.ell(1, -22, 1.6, 2.4, .slip)
        branching(&d, trunkTop: (1, -50), fruit: .slip, fruitSize: 1.5, rng: &rng)
        d.ground()
        return d
    }

    static func pomegranateTree(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        d.limb([(0, 0), (-1, -26), (1, -50)], [5.5, 4, 3])
        d.poly([(-9, 0), (-3, -5), (4, -5), (10, 0)])
        branching(&d, trunkTop: (1, -50), fruit: .red, fruitSize: 3.4, rng: &rng)
        d.ground()
        return d
    }

    static func rock() -> Drawing {
        var d = Drawing()
        d.poly([(-33, 0), (-29, -15), (-19, -20), (-13, -33), (2, -38), (13, -30), (24, -28), (31, -13), (35, 0)])
        d.path([(-13, -32), (-7, -20), (-12, -8)], 1, .slip)
        d.path([(12, -29), (9, -17), (17, -7)], 1, .slip)
        d.path([(-7, -20), (2, -16)], 1, .slip)
        d.ground()
        return d
    }

    /// Drawn in outline so that figures in front of it stay readable.
    static func mountain() -> Drawing {
        var d = Drawing()
        d.path([(-104, 0), (-66, -56), (-50, -45), (-12, -110), (12, -72), (30, -86), (72, -28), (104, 0)], 2.8)
        d.path([(-12, -108), (-16, -78), (-6, -56), (-12, -30)], 1.6)
        d.path([(30, -85), (36, -58), (30, -36)], 1.6)
        d.path([(-66, -55), (-60, -30)], 1.6)
        d.poly([(-12, -108), (-22, -90), (-16, -93), (-11, -86), (-5, -93), (1, -88)], .slip)
        d.poly([(30, -85), (23, -77), (29, -78), (34, -73), (36, -78)], .slip)
        d.ground()
        return d
    }

    static func cave() -> Drawing {
        var d = Drawing()
        d.poly([(-60, 0), (-63, -26), (-52, -40), (-50, -62), (-34, -70), (-26, -88), (-4, -92), (10, -100),
                (30, -88), (44, -70), (56, -62), (58, -36), (66, -22), (64, 0)])
        d.path([(-32, 0), (-34, -29), (-25, -53), (-5, -65), (14, -62), (28, -45), (34, -23), (34, 0)], 1.4, .slip)
        d.path([(-48, -60), (-40, -50), (-44, -34)], 1, .slip)
        d.path([(42, -68), (46, -50), (40, -40)], 1, .slip)
        d.path([(-6, -90), (2, -80)], 1, .slip)
        d.ground()
        return d
    }

    // MARK: Ground

    static func waves() -> Drawing {
        var d = Drawing()
        for row in 0..<2 {
            var pts: [(Double, Double)] = []
            let base = -2.5 - Double(row) * 7.5, shift = Double(row) * 9
            for i in 0...110 {
                let x = -110 + Double(i) * 2
                pts.append((x, base - 4.2 * abs(sin((x + shift) * .pi / 19))))
            }
            d.path(pts, row == 0 ? 2.2 : 1.6)
            // A curl on each crest.
            var x = -104.5 + 9.5 - shift.truncatingRemainder(dividingBy: 19)
            while x < 108 {
                d.path(arc(x + 2.2, base - 4.6, 2.2, from: -90, to: 150, steps: 6), 1.2)
                x += 19
            }
        }
        d.ground()
        return d
    }

    private static func wheatStalk(_ d: inout Drawing, x: Double, height: Double, lean: Double) {
        let top = (x + lean, -height)
        d.path([(x, 0), (x + lean * 0.3, -height * 0.5), top], 1.3)
        for i in 0..<5 {
            let y = top.1 + Double(i) * 3 + 1, px = top.0 - lean * 0.06 * Double(i)
            d.ell(px - 2.1, y, 2.5, 1.2, rot: 55)
            d.ell(px + 2.1, y, 2.5, 1.2, rot: -55)
        }
        d.path([(top.0, top.1), (top.0 + lean * 0.2, top.1 - 6)], 1)
    }

    static func wheatField(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        for x in stride(from: -96.0, through: 96.0, by: 12.0) {
            wheatStalk(&d, x: x + rng.double(in: -2.5...2.5), height: rng.double(in: 32...46), lean: rng.double(in: -4...6))
        }
        d.ground()
        return d
    }

    static func flowers(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        for x0 in stride(from: -88.0, through: 88.0, by: 22.0) {
            let x = x0 + rng.double(in: -5...5), h = rng.double(in: 10...18), lean = rng.double(in: -3...3)
            d.path([(x, 0), (x + lean, -h)], 1.2)
            d.ell(x + lean * 0.5 + 2.6, -h * 0.45, 2.8, 1.2, rot: -35)
            for a in stride(from: 0.0, to: 360.0, by: 72.0) {
                let r = a * .pi / 180
                d.ell(x + lean + sin(r) * 2.8, -h - cos(r) * 2.8, 2, 2, .red)
            }
            d.ell(x + lean, -h, 1.4, 1.4, .slip)
            // Grass between the flowers.
            let g = x + 11
            d.path([(g, 0), (g - 2, -6)], 1)
            d.path([(g + 1, 0), (g + 3.5, -7.5)], 1)
        }
        d.ground()
        return d
    }

    static func reeds(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        var i = 0
        for x0 in stride(from: -60.0, through: 60.0, by: 8.0) {
            let x = x0 + rng.double(in: -2...2), h = rng.double(in: 34...58), lean = rng.double(in: -7...7)
            d.path([(x, 0), (x + lean * 0.25, -h * 0.5), (x + lean, -h)], 1.6)
            if i % 3 == 0 { d.ell(x + lean * 0.85, -h + 5, 2, 5.6, rot: lean) }
            if i % 2 == 1 { d.path([(x + lean * 0.2, -h * 0.4), (x + lean * 0.2 + 7, -h * 0.72)], 1.2) }
            i += 1
        }
        d.ground()
        return d
    }

    // MARK: Sky

    static func sun() -> Drawing {
        var d = Drawing()
        let cy = -22.0
        for a in stride(from: 0.0, to: 360.0, by: 30.0) {
            let r = a * .pi / 180, s = (a + 8) * .pi / 180, t = (a - 8) * .pi / 180
            d.poly([(sin(r) * 21, cy - cos(r) * 21), (sin(s) * 13.5, cy - cos(s) * 13.5), (sin(t) * 13.5, cy - cos(t) * 13.5)])
        }
        d.ell(0, cy, 11.5, 11.5)
        d.ell(0, cy, 9.6, 9.6, .red)
        d.ell(0, cy, 3, 3, .slip)
        d.ground()
        return d
    }

    static func moon() -> Drawing {
        var d = Drawing()
        d.poly(crescent(cx: 0, cy: -15, r: 14.4, bite: 5.2, biteR: 10.6))
        d.poly(crescent(cx: 0, cy: -15, r: 13, bite: 6, biteR: 11), .slip)
        d.ground()
        return d
    }

    /// A crescent: a disc with a second disc, `bite` to its right, cut out of it.
    private static func crescent(cx: Double, cy: Double, r: Double, bite: Double, biteR: Double) -> [(Double, Double)] {
        let x = (bite * bite + r * r - biteR * biteR) / (2 * bite)
        let y = (r * r - x * x).squareRoot()
        let a = atan2(x, y) * 180 / .pi
        let b = atan2(x - bite, y) * 180 / .pi
        return arc(cx, cy, r, from: 180 - a, to: 360 + a, steps: 22)
            + arc(cx + bite, cy, biteR, from: 360 + b, to: 180 - b, steps: 18)
    }

    private static func star(_ d: inout Drawing, _ x: Double, _ y: Double, _ r: Double, _ c: ThreadColor) {
        let k = r * 0.3
        d.poly([(x, y - r), (x + k, y - k), (x + r, y), (x + k, y + k), (x, y + r), (x - k, y + k), (x - r, y), (x - k, y - k)], c)
    }

    static func stars(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        let spots: [(Double, Double, Double)] = [(-84, -14, 4.5), (-58, -27, 3.2), (-30, -10, 5.2), (-4, -24, 3.4),
                                                 (24, -12, 4.6), (52, -26, 3.2), (80, -13, 5)]
        for (x, y, r) in spots {
            let px = x + rng.double(in: -6...6), py = y + rng.double(in: -4...4)
            star(&d, px, py, r + 1.3, .glaze)
            star(&d, px, py, r, .slip)
        }
        d.ground()
        return d
    }

    static func clouds() -> Drawing {
        var d = Drawing()
        for (cx, cy, s) in [(-34.0, -14.0, 1.0), (30.0, -22.0, 0.8)] {
            let puffs: [(Double, Double, Double)] = [(-14, 2, 8), (-3, -4, 11), (10, -1, 9), (20, 3, 6)]
            for (x, y, r) in puffs { d.ell(cx + x * s, cy + y * s, (r + 1.3) * s, (r * 0.8 + 1.3) * s) }
            d.poly([(cx - 22 * s, cy + 2 * s), (cx + 26 * s, cy + 3 * s), (cx + 26 * s, cy + 10 * s), (cx - 22 * s, cy + 10 * s)])
            for (x, y, r) in puffs { d.ell(cx + x * s, cy + y * s, r * s, r * 0.8 * s, .slip) }
            d.poly([(cx - 20.5 * s, cy + 2 * s), (cx + 24.5 * s, cy + 3 * s), (cx + 24.5 * s, cy + 8.6 * s), (cx - 20.5 * s, cy + 8.6 * s)], .slip)
            d.path(arc(cx - 3 * s, cy - 2 * s, 4.5 * s, from: -100, to: 160, steps: 8), 1)
        }
        d.ground()
        return d
    }

    // MARK: For the two-voice stories

    /// A poor cottage: mud walls in outline, a heavy thatch, an open door.
    static func hut() -> Drawing {
        var d = Drawing()
        d.path([(-30, 0), (-30, -36), (30, -36), (30, 0)], 2.6)
        d.poly([(-40, -34), (0, -70), (40, -34), (34, -30), (-34, -30)])
        for x in stride(from: -28.0, through: 28.0, by: 8.0) {
            d.path([(x * 0.25, -64 + abs(x) * 0.1), (x, -35)], 1, .slip)
        }
        d.poly([(-7, 0), (-7, -24), (7, -24), (7, 0)])
        d.path([(-5, -1), (-5, -22), (5, -22), (5, -1)], 1, .slip)
        d.poly([(14, -18), (24, -18), (24, -27), (14, -27)], .red)
        d.poly([(-3, -70), (3, -70), (2, -76), (-2, -76)])
        d.ground()
        return d
    }

    /// Still water, seen a little from above, with a rim of reeds.
    static func pool() -> Drawing {
        var d = Drawing()
        d.ell(0, -6, 44, 7.5)
        d.path(arc(0, -6, 30, from: 200, to: 340, steps: 10).map { ($0.0, -6 + ($0.1 + 6) * 0.16) }, 1, .slip)
        d.path([(-26, -7), (-8, -8)], 1, .slip)
        d.path([(4, -4.5), (26, -5.5)], 1, .slip)
        d.path([(-12, -3), (2, -2.6)], 1, .slip)
        for (x, h, lean) in [(-46.0, 22.0, -3.0), (-41.0, 30.0, 2.0), (44.0, 26.0, 3.0), (49.0, 18.0, -2.0)] {
            d.path([(x, 0), (x + lean, -h)], 1.5)
            d.ell(x + lean, -h + 3, 1.6, 4)
        }
        d.ground()
        return d
    }

    /// A three-legged table laid for a simple supper.
    static func table() -> Drawing {
        var d = Drawing()
        d.poly([(-24, -28), (24, -28), (24, -24), (-24, -24)])
        d.path([(-20, -24), (-23, 0)], 2.6)
        d.path([(20, -24), (23, 0)], 2.6)
        d.path([(0, -24), (0, -2)], 2.2)
        d.path([(-22, -29.6), (22, -29.6)], 1.4, .red)
        // A bowl, a loaf and a cup.
        d.poly([(-18, -30), (-6, -30), (-8, -36), (-16, -36)])
        d.ell(2, -32.5, 5.5, 3, .red)
        d.poly([(12, -30), (18, -30), (19.5, -39), (10.5, -39)])
        d.path([(-16, -34), (-8, -34)], 1, .slip)
        d.path([(11.5, -37), (18.5, -37)], 1, .slip)
        d.ground()
        return d
    }

    /// An oak and a linden grown from one place, their trunks crossed.
    static func twinTrees(rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        d.poly([(-26, 0), (-14, -5), (14, -5), (26, 0)])
        d.limb([(-15, -3), (-7, -22), (6, -40), (12, -58)], [7, 6, 5, 4])
        d.limb([(15, -3), (7, -22), (-6, -40), (-12, -58)], [6, 5, 4.2, 3.4])
        d.path([(-12, -6), (-5, -22), (5, -38)], 1, .slip)
        // The oak, in heavy rounded masses.
        d.path([(12, -58), (30, -74)], 3)
        d.path([(12, -58), (10, -86)], 3)
        for (x, y, r) in [(32.0, -78.0, 14.0), (12.0, -94.0, 15.0), (24.0, -98.0, 11.0), (20.0, -68.0, 11.0), (40.0, -92.0, 9.0)] {
            d.ell(x + rng.double(in: -1.5...1.5), y + rng.double(in: -1.5...1.5), r, r * 0.86)
        }
        for (x, y) in [(32.0, -80.0), (12.0, -96.0), (24.0, -70.0), (38.0, -92.0)] {
            d.path(arc(x, y, 4.5, from: -60, to: 60, steps: 5), 1, .slip)
        }
        // The linden, in open sprays of leaves, some turned to red.
        for (ex0, ey0) in [(-40.0, -70.0), (-32.0, -92.0), (-14.0, -104.0), (-22.0, -76.0), (-2.0, -84.0)] {
            let ex = ex0 + rng.double(in: -2.5...2.5), ey = ey0 + rng.double(in: -2.5...2.5)
            let mx = (-12 + ex) / 2 + rng.double(in: -3...3), my = (-58 + ey) / 2 - 3
            d.path([(-12, -58), (mx, my), (ex, ey)], 1.8)
            for (k, t) in [0.3, 0.6, 0.9, 1.08].enumerated() {
                let px = mx + (ex - mx) * t, py = my + (ey - my) * t
                d.ell(px - 3.4, py, 3, 3.6, k == 2 ? .red : .glaze)
                d.ell(px + 3.4, py - 1.5, 3, 3.6)
            }
        }
        d.ground()
        return d
    }

    /// One tall flower with its head bowed.
    static func narcissusFlower() -> Drawing {
        var d = Drawing()
        d.path([(0, 0), (-1, -22), (3, -36), (9, -40)], 1.8)
        d.limb([(-1, 0), (-7, -14), (-9, -27)], [1.8, 2.2, 0.8])
        d.limb([(1, 0), (8, -12), (13, -21)], [1.8, 2.2, 0.8])
        for a in stride(from: 0.0, to: 360.0, by: 60.0) {
            let r = a * .pi / 180
            d.ell(11 + sin(r) * 5.4, -39 - cos(r) * 5.4, 2.6, 3.8, .slip, rot: a)
        }
        d.ell(11, -39, 2.6, 2.6, .red)
        d.ell(11, -39, 1, 1)
        d.ground()
        return d
    }
}
