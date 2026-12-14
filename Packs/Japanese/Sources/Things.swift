import Foundation
import LoomKit

/// Animals, places and things of the Japanese tales, drawn as tattoo flash.
enum Things {
    // MARK: Animals

    static func dog(_ variant: String?) -> Drawing {
        var k = Ink()
        if variant == "sit" {
            k.group([path([(-12, -3), (-21, -5), (-24, -12)], 3)], .clay)
            k.group([cap(6, -22, 7, -1.5, 3, 2.3), cap(-6, -10, 8, -28, 9, 7), ell(-5, -8.5, 9, 7.5),
                     cap(-4, -3, 5, -2, 2.6, 2.2), cap(9, -23, 11, -1.5, 3.1, 2.4),
                     ell(12, -38, 6.4, 5.6), cap(15, -37, 21.5, -35.2, 3.4, 2.6),
                     poly([(7.5, -42), (9.5, -49), (13, -43)])], .clay)
            k.flat(ell(-3, -15, 4, 3.2, -40), .glaze); k.flat(poly([(8.5, -43), (9.7, -47.5), (11.5, -43.3)]), .glaze)
            k.dot(P(14.5, -39.2), 0.9); k.dot(P(22.4, -35.6), 1.1)
            k.line([(6, -31.5), (13, -29.5)], 1.7, .red)
            return k.done()
        }
        let s = variant == "stride"
        k.group([path(arcPts(-17, -33, 5.2, 5.2, from: 180, to: -70), 3.2)], .clay)
        k.group([cap(8, -18, s ? 3 : 6.5, -1.5, 3.1, 2.3), cap(-12, -18, s ? -19 : -14, -1.5, 3.6, 2.4)], .clay)
        k.group([ell(0, -22, 17, 8), cap(12, -25, 19, -36, 6.2, 5.2), ell(22, -39.5, 6.4, 5.6), cap(25, -38.5, 31.5, -36.7, 3.4, 2.6),
                 poly([(17.5, -43.5), (19.5, -50.5), (23, -44.5)]),
                 cap(12, -18, s ? 19.5 : 13, -1.5, 3.2, 2.4), cap(-11, -19, s ? -5.5 : -10.5, -1.5, 3.8, 2.5)], .clay)
        k.flat(ell(-5, -24.5, 5, 3.4, 12), .glaze); k.flat(ell(7, -19, 3, 2.3), .glaze)
        k.flat(poly([(18.5, -44.5), (19.7, -49), (21.5, -44.8)]), .glaze)
        k.dot(P(24.5, -40.6), 0.9); k.dot(P(32.4, -37), 1.1)
        k.line([(13, -33), (20.5, -30)], 1.7, .red)
        return k.done()
    }

    static func monkey(_ variant: String?) -> Drawing {
        var k = Ink()
        func face(_ x: Double, _ y: Double) {
            k.flat(ell(x, y, 4.1, 4.5), .red); k.dot(P(x + 1.2, y - 1), 0.8); k.line([(x + 1, y + 2.2), (x + 3.4, y + 2)], 1)
        }
        switch variant {
        case "stride":
            k.group([cap(7, -18, 5, -1.5, 3, 2.2), cap(-9, -14, -14, -1.5, 3.6, 2.4), path([(-15, -19), (-21, -23)], 2.2)], .slip)
            k.group([cap(-8, -18, 8, -22, 8, 7.4), ell(15, -31, 6.6, 6.2), cap(9, -18, 14.5, -1.5, 3.1, 2.3), cap(-6, -14, -1.5, -1.5, 3.6, 2.4)], .slip)
            face(18, -30)
        case "reach":
            // Up on its hind legs and stretched to its full length, both hands high.
            k.group([path([(-5, -18), (-14, -20), (-19, -29), (-14, -36)], 2.2)], .slip)
            k.group([cap(-1, -17, -8, -1.5, 3.4, 2.4), cap(3, -40, 1, -61, 2.8, 2.2), ell(0.5, -63, 2.4, 2.4)], .slip)
            k.group([cap(0, -17, 6, -40, 7.4, 6.6), ell(10, -49, 6.4, 6), cap(2, -17, 10, -9, 3.4, 2.8), cap(10, -9, 9, -1.5, 2.8, 2.3),
                     cap(8, -40, 17, -61, 2.9, 2.3), ell(17.5, -63, 2.4, 2.4)], .slip)
            face(13, -48)
        default:
            k.group([ell(-10, -4, 3, 2.6)], .slip)
            k.group([ell(0, -14, 10, 13.2), ell(5, -32, 6.8, 6.4), cap(0, -6, 10, -9.5, 4.2, 3.2), cap(10, -9.5, 12.5, -1.5, 2.7, 2.2)], .slip)
            k.group([cap(3, -21, 11, -11, 3, 2.3)], .slip)
            face(8, -31)
        }
        return k.done()
    }

    /// In flight, the long tail streaming behind.
    static func pheasant() -> Drawing {
        var k = Ink()
        k.group([path([(-8, -9), (-28, -5), (-50, -9)], 2.0), path([(-8, -10), (-30, -11), (-46, -17)], 1.8)], .clay)
        for x in stride(from: -44.0, through: -16.0, by: 7.0) { k.line([(x, -9.5 + (x + 30) * 0.1), (x + 1, -5.5 + (x + 30) * 0.1)], 1) }
        k.group([poly([(1, -12), (8, -12), (13, -27), (5, -26)])], .clay)
        k.group([ell(0, -10, 10.5, 4.8, -6), cap(8, -11, 12, -14, 3, 2.6), ell(12.5, -14.5, 3.4, 3.2)], .slip)
        k.group([poly([(-4, -13), (6, -13), (1, -33), (-10, -28)])], .clay)
        k.line([(-2, -16), (-5, -27)], 1); k.line([(2, -16), (0, -29)], 1)
        k.flat(ell(13, -14.6, 1.9, 1.8), .red); k.dot(P(13.4, -15), 0.7)
        k.flat(poly([(15.5, -15.6), (20, -14.2), (15.5, -13)]), .glaze)
        k.line([(8.2, -9.2), (10.6, -12.4)], 1.2, .clay)
        return k.done()
    }

    // MARK: Things that stand

    static func peach() -> Drawing {
        var k = Ink()
        k.group([ell(-11, -4.5, 9, 3.6, -20), ell(11, -4.5, 9, 3.6, 20)], .slip)
        k.line([(-17, -2.5), (-5, -6.5)], 1); k.line([(17, -2.5), (5, -6.5)], 1)
        var pts = arcPts(0, -17, 16.5, 15, from: 35, to: 325, steps: 20)
        pts.append((0, -39))
        k.group([poly(pts)], .clay)
        k.flat(poly(arcPts(0, -17, 14.5, 13, from: -62, to: 62, steps: 10) + [(9, -20), (0, -16), (-9, -20)]), .red)
        k.flat(poly([(-4.5, -29), (0, -37), (4.5, -29)]), .red)
        k.line(arcPts(-9, -19, 10, 19, from: 28, to: 150, steps: 8), 1)
        // As big as a rice pot: drawn larger than life, so it reads beside the people.
        return k.done().transformed(scale: 1.55, mirrored: false, dx: 0, dy: 0)
    }

    static func pine(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        let sway = rng.double(in: -2...2)
        k.group([path([(4, -47), (26, -55)], 3.2), path([(-2, -70), (-24, -75)], 3), path([(-1, -36), (-15, -45)], 2.6)], .slip)
        k.group([path([(0, 0), (-3, -24), (4, -48)], 7.5), path([(4, -48), (-2 + sway, -70), (6, -90)], 5.5)], .slip)
        for (x, y) in [(-1.5, -10.0), (0.5, -22.0), (1.5, -34.0), (2.0, -58.0)] { k.line([(x - 2, y), (x + 1.5, y - 3.5)], 1) }
        func pad(_ cx: Double, _ cy: Double, _ r: Double) {
            let top = arcPts(cx, cy, r, r * 0.62, from: -90, to: 90, steps: 12)
            k.group([poly(top)], .slip)
            for a in stride(from: -60.0, through: 60.0, by: 30.0) {
                let t = a * .pi / 180
                k.line([(cx + sin(t) * r * 0.25, cy - 1.5), (cx + sin(t) * r * 0.82, cy - cos(t) * r * 0.5)], 1)
            }
            k.line([(cx - r + 2, cy - 1), (cx + r - 2, cy - 1)], 1, .clay)
        }
        pad(-16, -47, 10); pad(27, -57, 14); pad(-25, -77, 13); pad(7 + sway, -92, 16)
        return k.done()
    }

    static func farmhouse() -> Drawing {
        var k = Ink()
        k.group([poly([(-36, 0), (-36, -34), (36, -34), (36, 0)])], .clay)
        for x in [-36.0, -14, 14, 36] { k.line([(x, 0), (x, -34)], 1.6) }
        k.line([(-36, -12), (-14, -12)], 1); k.line([(14, -12), (36, -12)], 1)
        // A paper screen, and a cloth over the door.
        for x in [18.0, 22.5, 27, 31.5] { k.line([(x, -14), (x, -31)], 1) }
        for y in [-19.0, -25] { k.line([(15, y), (35, y)], 1) }
        k.flat(poly([(-12, -34), (12, -34), (12, -22), (-12, -22)]), .red)
        k.line([(-4, -33), (-4, -23)], 1, .clay); k.line([(4, -33), (4, -23)], 1, .clay)
        // Thatch, heavy and low.
        var roof = [(-50.0, -32.0)]
        roof += [(-40, -50), (-26, -66), (-16, -72), (16, -72), (26, -66), (40, -50), (50, -32), (44, -29), (-44, -29)]
        k.group([poly(roof)], .slip)
        for x in stride(from: -40.0, through: 40.0, by: 8.0) { k.line([(x * 0.42, -70), (x, -32)], 1) }
        k.group([poly([(-18, -72), (18, -72), (15, -78), (-15, -78)])], .clay)
        for x in [-10.0, 0, 10] { k.line([(x, -72), (x, -78)], 1) }
        return k.done()
    }

    static func washingRock() -> Drawing {
        var k = Ink()
        k.group([poly([(-24, 0), (-20, -9), (-6, -12), (16, -11), (24, -5), (25, 0)])], .slip)
        k.line([(-14, -5), (-2, -7), (10, -5)], 1)
        k.group([poly([(-2, -11.5), (14, -11), (16, -3), (11, -1), (9, -6), (2, -6)])], .red)
        return k.done()
    }

    static func boat() -> Drawing {
        var k = Ink()
        k.line([(4, -8), (4, -84)], 2)
        k.group([poly([(-20, -78), (30, -78), (33, -30), (-23, -30)])], .clay)
        for x in [-6.0, 10, 24] { k.line([(x - 1, -78), (x - 2.5, -30)], 1, .slip) }
        k.flat(ell(5, -55, 8, 7.5), .red); k.flat(poly([(0, -59), (5, -68), (10, -59)]), .red); k.line([(5, -66), (5, -49)], 1, .clay)
        k.line([(-23, -30), (-34, -11)], 1); k.line([(33, -30), (40, -13)], 1)
        k.group([poly([(-46, -16), (-36, -1), (34, -1), (52, -20), (40, -13), (-34, -11)])], .slip)
        k.line([(-36, -6), (38, -7)], 1)
        k.line([(46, -17), (55, -24)], 2.2, .red)
        return k.done()
    }

    /// The gate of the oni: iron, studded, shut.
    static func gate() -> Drawing {
        var k = Ink()
        k.group([poly([(-30, 0), (-30, -78), (30, -78), (30, 0)])], .glaze)
        k.line([(0, 0), (0, -78)], 1, .clay)
        for y in stride(from: -68.0, through: -10.0, by: 14.5) { for x in [-22.0, -9, 9, 22] { k.dot(P(x, y), 1.5, .clay) } }
        k.flat(ell(-4, -38, 2.6, 4), .red); k.flat(ell(4, -38, 2.6, 4), .red)
        k.group([poly([(-38, 0), (-36, -90), (-27, -90), (-27, 0)]), poly([(38, 0), (36, -90), (27, -90), (27, 0)])], .slip)
        k.group([poly([(-48, -92), (48, -92), (53, -101), (-53, -101)])], .red)
        k.group([poly([(-40, -80), (40, -80), (40, -86), (-40, -86)])], .slip)
        return k.done()
    }

    static func farMountain() -> Drawing {
        var k = Ink()
        k.group([poly([(-84, 0), (-52, -36), (-24, -74), (-14, -84), (-6, -82), (4, -85), (12, -82), (24, -70), (56, -32), (84, 0)])], .slip)
        k.group([poly([(-24, -74), (-14, -84), (-6, -82), (4, -85), (12, -82), (24, -70), (17, -64), (10, -71), (3, -62), (-5, -70), (-12, -61), (-18, -69)])], .clay)
        k.line([(-40, -40), (-58, -14)], 1); k.line([(36, -44), (50, -18)], 1); k.line([(-2, -52), (-6, -24)], 1)
        // Tall enough that its snow stands clear of a farmhouse roof.
        return k.done().transformed(scale: 1.3, mirrored: false, dx: 0, dy: 0)
    }

    // MARK: Sky and ground

    static func moon() -> Drawing {
        var k = Ink()
        k.group([ell(0, -15, 14, 14)], .clay)
        k.group([cap(-22, -9, 4, -9, 2.2, 2.2), cap(-8, -13, 20, -13, 2, 2)], .slip)
        return k.done()
    }

    static func road(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        k.line([(-108, -1.5), (108, -1.5)], 1.6)
        var x = -100.0
        while x < 100 {
            let h = rng.double(in: 4...8)
            if rng.int(in: 0...2) == 0 {
                k.group([ell(x, -3.4, rng.double(in: 2.5...4.5), 2)], .slip)
            } else {
                k.line([(x, -2), (x - 2.5, -2 - h)], 1); k.line([(x, -2), (x + 0.5, -3 - h)], 1); k.line([(x, -2), (x + 3, -2 - h * 0.8)], 1)
            }
            x += rng.double(in: 13...26)
        }
        return k.done()
    }

    static func river() -> Drawing {
        var k = Ink()
        for (row, c) in [(0, ThreadColor.glaze), (1, .slip), (2, .glaze), (3, .slip)] {
            var pts: [(Double, Double)] = []
            let y = -2 - Double(row) * 4.5, shift = Double(row) * 13
            for i in 0...72 { let x = -108 + Double(i) * 3; pts.append((x, y - 1.8 * sin((x + shift) / 11))) }
            k.line(pts, row == 0 ? 1.8 : 1.2, c)
        }
        for x in [-70.0, -8, 58] { k.line(arcPts(x, -12, 4.5, 4, from: -150, to: 120, steps: 9), 1.2) }
        return k.done()
    }

    static func sea() -> Drawing {
        var k = Ink()
        for row in [1, 0] {
            let base = -3 - Double(row) * 9, shift = Double(row) * 14, span = 28.0
            var pts: [(Double, Double)] = []
            for i in 0...108 { let x = -108 + Double(i) * 2; pts.append((x, base - 6.5 * abs(sin((x + shift) * .pi / span)))) }
            var fill = pts; fill.append((108, 2)); fill.append((-108, 2))
            k.group([poly(fill)], row == 0 ? .slip : .clay)
            var x = -112 + span / 2 - shift.truncatingRemainder(dividingBy: span)
            while x < 108 {
                k.line(arcPts(x + 3, base - 6.8, 3, 3, from: -90, to: 160, steps: 7), 1.3, row == 0 ? .clay : .glaze)
                x += span
            }
        }
        return k.done()
    }

    static func island() -> Drawing {
        var k = Ink()
        k.group([poly([(-108, 0), (-100, -7), (-84, -4), (-70, -11), (-52, -5), (-30, -8), (-8, -3), (14, -9), (36, -4), (58, -10), (80, -5), (100, -9), (108, 0)])], .slip)
        for x in [-70.0, 14, 58] { k.line([(x - 4, -4), (x + 2, -7)], 1) }
        return k.done()
    }

    // MARK: Tanabata

    /// The ox of the sky: heavy, black, head low, with bare horns.
    static func ox(_ variant: String?) -> Drawing {
        var k = Ink()
        let s = variant == "stride"
        k.group([cap(-22, -20, s ? -28 : -24, -1.5, 4.2, 3), cap(14, -20, s ? 8 : 12, -1.5, 4.4, 3.2)], .glaze)
        k.group([path([(-33, -30), (-38, -18), (-37, -9)], 2.2)], .glaze)
        k.flat(ell(-37, -7, 2.4, 3.4), .glaze)
        k.group([ell(-6, -30, 29, 14), ell(16, -33, 12, 14), cap(24, -30, 36, -22, 9, 7.5),
                 cap(-17, -20, s ? -10 : -18, -1.5, 4.6, 3.2), cap(19, -20, s ? 27 : 20, -1.5, 4.8, 3.4)], .glaze)
        // Horns, bare and curving up.
        k.group([path([(33, -29), (39, -34), (40, -41)], 2.4)], .clay)
        k.group([path([(30, -30), (33, -37), (31, -43)], 2.0)], .clay)
        // Bare highlights along the back and the eye; a red rope halter.
        k.line(arcPts(-6, -28, 24, 11, from: -70, to: 40, steps: 10), 1.4, .clay)
        k.line([(-26, -32), (-18, -21)], 1, .clay); k.line([(2, -38), (6, -24)], 1, .clay)
        k.dot(P(37, -25), 1.2, .clay)
        k.line([(31, -31), (34, -17)], 1.6, .red); k.line([(34, -17), (41, -20)], 1.6, .red)
        for x in [-24.0, -16, 12, 20] {
            let fx = x + (s ? (x < 0 ? -4 : 6) * (x == -24 || x == 12 ? 1 : 0) : 0)
            k.line([(fx - 2.5, -1.5), (fx + 2.5, -1.5)], 1, .clay)
        }
        return k.done()
    }

    /// A magpie, black with a bare belly and a bare bar on the wing, its long tail behind.
    static func magpie() -> Drawing {
        var k = Ink()
        k.group([poly([(-8, -11), (-34, -15), (-36, -11), (-8, -7)])], .glaze)
        k.group([ell(0, -10, 10, 5.2, -8), ell(10, -15, 4.6, 4.2)], .glaze)
        k.group([ell(1, -8, 6, 2.6, -8)], .clay)
        // Wings spread wide, one up and one down.
        k.group([poly([(-8, -12), (7, -13), (4, -22), (-6, -36), (-20, -40), (-16, -28)])], .glaze)
        k.line([(-14, -33), (1, -16)], 2.0, .clay)
        k.line([(-17, -38), (-11, -25)], 1, .clay)
        k.flat(poly([(14, -16.5), (20, -15), (14, -13.5)]), .glaze)
        k.dot(P(11.5, -16.2), 0.8, .clay)
        return k.done()
    }

    /// The loom of the sky: a frame with its warp strung, and cloth on the beam.
    static func loom() -> Drawing {
        var k = Ink()
        k.group([cap(-26, 0, -24, -70, 2.6, 2.2), cap(26, 0, 24, -70, 2.6, 2.2)], .slip)
        k.group([cap(-31, -68, 31, -68, 2.6, 2.6), cap(-29, -24, 29, -24, 2.4, 2.4), cap(-29, -6, 29, -6, 2.2, 2.2)], .slip)
        for x in stride(from: -20.0, through: 20.0, by: 3.0) { k.line([(x, -66), (x, -36)], 0.8) }
        // The heddle bar, and the cloth already woven, red, rolled toward the weaver.
        k.group([cap(-22, -48, 22, -48, 1.6, 1.6)], .clay)
        k.group([poly([(-21, -36), (21, -36), (21, -26), (-21, -26)])], .red)
        k.line([(-21, -31), (21, -31)], 1, .clay)
        return k.done()
    }

    /// The bridge of magpies: their wings laid tip to tip in an arch.
    static func bridge() -> Drawing {
        var k = Ink()
        k.group([poly(arcPts(0, 2, 104, 72, from: -90, to: 90, steps: 28) + arcPts(0, 2, 88, 56, from: 90, to: -90, steps: 28))], .clay)
        for i in 0..<11 {
            let a = (-75.0 + Double(i) * 15) * .pi / 180
            let cx = sin(a) * 96, cy = 2 - cos(a) * 64
            // Along the arch: each bird faces across, wings spread over the next.
            let tx = cos(a) * 96, ty = sin(a) * 64, n = (tx * tx + ty * ty).squareRoot()
            let ux = tx / n, uy = ty / n
            let tilt = atan2(uy, ux) * 180 / .pi
            k.group([ell(cx, cy, 11, 5, tilt)], .glaze)
            k.group([ell(cx + ux * 9 - uy * -3, cy + uy * 9 + ux * -3, 3, 3)], .glaze)
            k.line([(cx - ux * 7, cy - uy * 7), (cx + ux * 5, cy + uy * 5)], 1.4, .clay)
        }
        return k.done()
    }

    /// Bamboo with wishes tied to it: strips of paper, red and bare, never written on.
    static func bamboo(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        let lean = rng.double(in: -3...3)
        for (x, top, w) in [(-6.0, -98.0, 3.6), (6.0, -84.0, 3.0)] {
            k.group([path([(x, 0), (x + lean * 0.5, top * 0.5), (x + lean, top)], w * 2)], .slip)
            var y = -12.0
            while y > top + 6 { k.line([(x + lean * (y / top) - w, y), (x + lean * (y / top) + w, y)], 1.2, .glaze); y -= 15 }
        }
        func leaf(_ x: Double, _ y: Double, _ dir: Double) {
            k.group([poly([(x, y), (x + 9 * dir, y - 5), (x + 20 * dir, y - 2), (x + 9 * dir, y + 1)])], .slip)
        }
        leaf(-5 + lean, -70, -1); leaf(-5 + lean, -88, 1); leaf(7 + lean, -60, 1); leaf(7 + lean * 0.8, -78, -1); leaf(-5 + lean * 0.5, -46, -1)
        for (x, y, c) in [(-18.0, -64.0, ThreadColor.red), (14.0, -56.0, .clay), (-14.0, -40.0, .clay), (18.0, -74.0, .red), (11.0, -36.0, .red)] {
            k.line([(x - (x < 0 ? -6 : 6), y - 4), (x, y - 1)], 0.8)
            k.group([poly([(x - 2, y), (x + 2, y), (x + 2, y + 13), (x - 2, y + 13)])], c)
        }
        return k.done()
    }

    /// The river of stars: a pale band with stars caught in it.
    static func starRiver(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        var top: [(Double, Double)] = [], low: [(Double, Double)] = []
        for i in 0...72 {
            let x = -108 + Double(i) * 3
            top.append((x, -13 - 2.2 * sin(x / 17)))
            low.append((x, -2 - 1.4 * sin((x + 9) / 13)))
        }
        k.group([poly(top + low.reversed())], .slip)
        var x = -100.0
        while x < 100 {
            let y = rng.double(in: -11 ... -5)
            k.dot(P(x, y), rng.int(in: 0...3) == 0 ? 1.6 : 1.0, .clay)
            x += rng.double(in: 7...15)
        }
        k.line(top.map { ($0.0, $0.1 + 3.5) }.enumerated().filter { $0.offset % 2 == 0 }.map(\.element), 0.8, .clay)
        return k.done()
    }

    static func grass(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        k.line([(-108, -1.2), (108, -1.2)], 1.4)
        var x = -104.0
        while x < 104 {
            let h = rng.double(in: 6...13)
            k.line([(x, -1), (x - 3, -1 - h)], 1); k.line([(x + 2, -1), (x + 3, -2 - h * 1.1)], 1); k.line([(x + 4, -1), (x + 8, -1 - h * 0.7)], 1)
            x += rng.double(in: 9...17)
        }
        return k.done()
    }

    /// Stars in the summer night, the two lovers brighter than the rest.
    static func stars() -> Drawing {
        var k = Ink()
        func star(_ x: Double, _ y: Double, _ r: Double, _ c: ThreadColor) {
            k.group([poly([(x, y - r), (x + r * 0.3, y - r * 0.3), (x + r, y), (x + r * 0.3, y + r * 0.3),
                           (x, y + r), (x - r * 0.3, y + r * 0.3), (x - r, y), (x - r * 0.3, y - r * 0.3)])], c)
        }
        star(-40, -16, 7, .clay); star(42, -14, 7, .clay)
        for (x, y) in [(-70.0, -8.0), (-14, -22), (10, -6), (70, -20), (-92, -24), (90, -6)] { star(x, y, 3.4, .clay) }
        star(-56, -26, 3.4, .red); star(26, -26, 3.4, .red)
        return k.done()
    }
}
