import Foundation
import LoomKit

/// Houses, trees, boats and treasures of the second eight stories.
extension Things {
    // MARK: Kaguya

    private static func culm(_ k: inout Ink, x: Double, top: Double, w: Double, lean: Double, fill: ThreadColor = .slip) {
        k.group([path([(x, 0), (x + lean * 0.4, top * 0.5), (x + lean, top)], w * 2)], fill)
        var y = -10.0
        while y > top + 6 {
            let cx = x + lean * (y / top)
            k.line([(cx - w - 0.6, y), (cx + w + 0.6, y)], 1.4)
            y -= 15
        }
    }

    private static func spray(_ k: inout Ink, _ x: Double, _ y: Double, _ dir: Double) {
        for (dx, dy) in [(19.0, 3.0), (17, -6), (10, -13)] {
            k.group([poly([(x, y), (x + dx * 0.5 * dir - dy * 0.14, y + dy * 0.5 - 2), (x + dx * dir, y + dy), (x + dx * 0.5 * dir, y + dy * 0.5 + 2)])], .slip)
        }
    }

    /// Bamboo as it grows, with nothing tied to it.
    static func bambooGrove(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        let sway = rng.double(in: -3...3)
        let grove = look.choice(0, of: 4)
        if grove > 0 {
            let stems: [(Double, Double, Double)], sprays: [(Double, Double, Double)]
            switch grove {
            case 1:
                stems = [(-26, -70, 2.4), (-13, -102, 3.8), (4, -84, 2.8), (24, -106, 3.6)]
                sprays = [(-28, -64, -1), (-15, -98, -1), (-14, -78, 1), (6, -80, -1), (26, -102, 1), (27, -80, 1), (24, -60, -1), (-27, -44, -1)]
            case 2:
                // Young canes about one old one.
                stems = [(-22, -58, 2), (-12, -74, 2.2), (2, -108, 4.6), (16, -68, 2.2), (27, -52, 2)]
                sprays = [(3, -104, 1), (2, -103, -1), (3, -84, 1), (-14, -70, -1), (17, -64, 1), (-24, -54, -1), (29, -48, 1), (2, -62, -1)]
            default:
                // Bent under their own leaves.
                stems = [(-18, -92, 3), (0, -104, 3.4), (18, -88, 3)]
                sprays = [(-22, -88, -1), (-20, -70, -1), (-1, -100, 1), (0, -98, -1), (20, -84, 1), (21, -66, 1), (19, -46, 1), (-19, -48, -1), (1, -74, 1)]
            }
            let bend = grove == 3 ? 3.2 : 1.0
            for (x, top, w) in stems { culm(&k, x: x, top: top, w: w, lean: sway * bend + x * 0.12) }
            for (x, y, dir) in sprays { spray(&k, x + sway * bend * min(1, -y / 100), y, dir) }
            return k.done()
        }
        for (x, top, w) in [(-20.0, -86.0, 2.6), (22, -80, 2.6), (-4, -108, 3.6), (11, -97, 3.2)] { culm(&k, x: x, top: top, w: w, lean: sway + x * 0.14) }
        for (x, y, d) in [(-24.0, -80.0, -1.0), (-20, -58, -1), (26, -74, 1), (22, -50, 1), (-5, -103, -1), (-4, -104, 1), (14, -90, 1), (-3, -70, -1), (12, -64, 1)] {
            spray(&k, x + sway * min(1, -y / 100), y, d)
        }
        return k.done()
    }

    /// A girl no longer than a hand: black hair, red robe.
    private static func tinyGirl(_ k: inout Ink, x: Double, y: Double, s: Double) {
        k.group([poly([(x - 2.6 * s, y - 10 * s), (x + 2.6 * s, y - 10 * s), (x + 6 * s, y), (x - 6 * s, y)])], .red)
        k.line([(x - 5 * s, y - 2), (x + 5 * s, y - 2)], 1.2, .clay)
        k.flat(ell(x, y - 14 * s, 4.8 * s, 5 * s), .glaze)
        k.flat(poly([(x - 4.6 * s, y - 14 * s), (x - 5.4 * s, y - 5 * s), (x - 2.8 * s, y - 6 * s)]), .glaze)
        k.flat(poly([(x + 4.6 * s, y - 14 * s), (x + 5.4 * s, y - 5 * s), (x + 2.8 * s, y - 6 * s)]), .glaze)
        k.flat(ell(x, y - 13 * s, 3.5 * s, 3.5 * s), .clay)
        // Eyes lowered, and a red mouth: two round dots look like a skull by firelight.
        k.line([(x - 2.2 * s, y - 13 * s), (x - 0.8 * s, y - 13 * s)], 1); k.line([(x + 0.8 * s, y - 13 * s), (x + 2.2 * s, y - 13 * s)], 1)
        k.dot(P(x, y - 11.2 * s), 0.9, .red)
    }

    private static func rays(_ k: inout Ink, x: Double, y: Double, from: Double, to: Double, inner: Double, outer: Double, step: Double = 24) {
        for a in stride(from: from, through: to, by: step) {
            let t = a * .pi / 180
            k.line([(x + sin(t) * inner, y - cos(t) * inner), (x + sin(t) * outer, y - cos(t) * outer)], 1.6)
        }
    }

    /// One great stem, cut open, with a light in it and someone in the light.
    static func shiningBamboo() -> Drawing {
        var k = Ink()
        culm(&k, x: -27, top: -100, w: 3, lean: -5); culm(&k, x: 28, top: -90, w: 3, lean: 5)
        spray(&k, -31, -92, -1); spray(&k, -30, -66, -1); spray(&k, 32, -82, 1); spray(&k, 31, -56, 1)
        rays(&k, x: 0, y: -38, from: 45, to: 135, inner: 19, outer: 27, step: 22.5)
        rays(&k, x: 0, y: -38, from: 225, to: 315, inner: 19, outer: 27, step: 22.5)
        rays(&k, x: 0, y: -56, from: -50, to: 50, inner: 21, outer: 30, step: 25)
        k.group([poly([(-13, 0), (-13, -62), (13, -71), (13, 0)])], .slip)
        k.group([ell(0, -66.5, 13, 4.6, -19)], .clay)
        for y in [-14.0] { k.line([(-14, y), (14, y)], 2) }
        // The hollow, full of light.
        k.group([ell(0, -38, 10, 20)], .clay)
        tinyGirl(&k, x: 0, y: -22, s: 1.45)
        return k.done()
    }

    /// The same small person, at home in a basket.
    static func tinyGirlInBasket() -> Drawing {
        var k = Ink()
        rays(&k, x: 0, y: -26, from: -72, to: 72, inner: 28, outer: 37, step: 24)
        tinyGirl(&k, x: 0, y: -12, s: 1.7)
        k.group([poly([(-25, -17), (25, -17), (20, -1), (-20, -1)])], .slip)
        for y in [-12.0, -7] { k.line([(-23, y), (23, y)], 1) }
        for x in stride(from: -18.0, through: 18.0, by: 6.0) { k.line([(x * 1.12, -16), (x, -2)], 1) }
        k.group([cap(-25, -17, 25, -17, 2, 2)], .clay)
        return k.done()
    }

    /// A great house: a tiled roof with lifted corners, and a veranda on posts.
    static func hall(_ look: Look = .plain) -> Drawing {
        let door = look.choice(0, of: 4), ridge = look.choice(1, of: 4)
        var k = Ink()
        k.group([poly([(-46, -9), (-46, -48), (46, -48), (46, -9)])], .clay)
        // Paper screens each side of a dark doorway.
        for x0 in [-43.0, 16] {
            for i in 0...3 { let x = x0 + Double(i) * 9; k.line([(x, -14), (x, -45)], 1) }
            for y in [-21.0, -29, -37] { k.line([(x0, y), (x0 + 27, y)], 1) }
        }
        k.flat(poly([(-13, -9), (-13, -44), (13, -44), (13, -9)]), .glaze)
        if door == 0 || door == 3 {
            k.flat(poly([(-13, -44), (13, -44), (13, -33), (-13, -33)]), .red)
            for x in [-6.5, 0, 6.5] { k.line([(x, -43), (x, -34)], 1, .clay) }
        } else {
            doorCloth(&k, 0, -44, 13, 13, door)
        }
        if door > 1 {
            // A blind let down on one side.
            k.group([poly([(17, -45), (42, -45), (42, -25), (17, -25)])], .slip)
            for y in [-41.0, -37, -33, -29] { k.line([(18, y), (41, y)], 1, .clay) }
            k.line([(29.5, -45), (29.5, -22)], 1.4, .red)
        }
        k.group([poly([(-54, -9), (54, -9), (54, -4.5), (-54, -4.5)])], .slip)
        for x in [-50.0, -25, 25, 50] { k.line([(x, -4), (x, -0.6)], 2.6) }
        k.group([poly([(-13, 0), (-13, -4), (13, -4), (13, 0)])], .clay)
        for x in [-46.0, 46] { k.group([cap(x, -11, x, -46, 1.8, 1.8)], .slip) }
        let roof: [(Double, Double)] = [(-64, -49), (-50, -54), (-34, -68), (-26, -86), (26, -86), (34, -68), (50, -54), (64, -49), (58, -44), (-58, -44)]
        k.group([poly(roof)], .slip)
        for t in stride(from: -1.0, through: 1.0, by: 0.2) { k.line([(t * 25, -85), (t * 37, -66), (t * 54, -46)], 1.2) }
        k.group([cap(-30, -88, 30, -88, 2.8, 2.8)], .clay)
        switch ridge {
        case 1:
            // Fish on the ridge, tails in the air, against fire.
            for f in [-1.0, 1] { k.group([poly([(f * 22, -90), (f * 33, -89), (f * 37, -98), (f * 42, -106), (f * 33, -104), (f * 29, -98)])], .red) }
        case 2: for x in [-24.0, -12, 0, 12, 24] { k.group([cap(x, -87, x, -94, 2.6, 2.6)], .slip) }
        case 3:
            k.group([poly([(-14, -87), (0, -98), (14, -87)])], .clay); k.dot(P(0, -91), 2, .red)
            k.group([poly([(-35, -86), (-35, -96), (-28, -89)]), poly([(35, -86), (35, -96), (28, -89)])], .glaze)
        default: k.group([poly([(-35, -86), (-35, -96), (-28, -89)]), poly([(35, -86), (35, -96), (28, -89)])], .red)
        }
        return k.done()
    }

    /// A folding screen of four panels: a pine, and the sun behind it.
    static func screen(_ look: Look = .plain) -> Drawing {
        let painting = look.choice(0, of: 6)
        var k = Ink()
        let w = 19.0
        for i in 0..<4 {
            let x = -38 + Double(i) * w, a = i % 2 == 0 ? 0.0 : -4.0, b = i % 2 == 0 ? -4.0 : 0.0
            k.group([poly([(x, a), (x + w, b), (x + w, b - 68), (x, a - 68)])], .clay)
        }
        switch painting {
        case 1:
            // Waves, and birds over them.
            for (x, y, r) in [(-27.0, -14.0, 9.0), (-9, -14, 10), (10, -14, 9), (28, -14, 9), (-18, -25, 9), (1, -27, 10), (20, -25, 9)] { k.line(arcPts(x, y, r, r, from: -80, to: 80, steps: 8), 1.6, .slip); k.line(arcPts(x, y, r * 0.55, r * 0.55, from: -80, to: 80, steps: 6), 1.2, .slip) }
            for (x, y) in [(-20.0, -54.0), (-4, -60), (15, -52)] { k.line([(x - 6, y - 3), (x, y), (x + 6, y - 4)], 1.8) }
        case 2:
            // Mountains in mist, and a moon left bare.
            k.flat(poly([(-37, -20), (-22, -44), (-10, -30), (4, -54), (20, -32), (28, -40), (37, -26), (37, -14), (-37, -14)]), .slip)
            for (a, b, y) in [(-36.0, -4.0, -24.0), (6, 36, -22)] { k.line([(a, y), (b, y)], 4, .clay) }
            k.line(arcPts(-24, -56, 6, 6, from: 0, to: 360, steps: 14), 1.4, .red)
        case 3:
            // Irises along a stream.
            k.line([(-37, -13), (-18, -16), (0, -12), (18, -16), (37, -12)], 2.4, .slip)
            for (x, h) in [(-29.0, 38.0), (-22, 30), (-11, 42), (8, 34), (14, 44), (28, 36)] {
                k.line([(x, -15), (x + 1, -10 - h)], 1.5)
                k.line([(x, -16), (x - 4, -h + 4)], 1.3, .slip)
                k.flat(ell(x + 1, -12 - h, 2.2, 4), .red); k.flat(ell(x - 2, -9 - h, 3, 1.8, 30), .red); k.flat(ell(x + 4, -9 - h, 3, 1.8, -30), .red)
            }
        case 4:
            // Two cranes.
            for (x, y, f) in [(-18.0, -30.0, 1.0), (17, -26, -1)] {
                k.line([(x - 2, y + 4), (x - 2, y + 16)], 1); k.line([(x + 2, y + 4), (x + 2, y + 16)], 1)
                k.line([(x + 6 * f, y - 2), (x + 11 * f, y - 12), (x + 9 * f, y - 20)], 2)
                k.line([(x + 9 * f, y - 20), (x + 15 * f, y - 19)], 1); k.dot(P(x + 9 * f, y - 22), 1.6, .red)
                k.flat(ell(x, y, 8, 5, 10 * f), .slip); k.flat(ell(x - 7 * f, y + 2, 5, 3, 30 * f), .glaze)
            }
            k.line([(-36, -10), (36, -10)], 1, .slip)
        case 5:
            // Flowering boughs.
            k.line([(-37, -50), (-24, -44), (-8, -48), (10, -38), (30, -42)], 2.4); k.line([(-8, -48), (0, -60), (12, -62)], 1.8); k.line([(-20, -45), (-14, -30), (-2, -24)], 1.8)
            for (x, y) in [(-30.0, -50.0), (-14, -50), (3, -62), (12, -60), (16, -38), (28, -44), (-12, -29), (-1, -23), (-22, -38)] {
                for i in 0..<5 { let t = Double(i) * 72 * .pi / 180; k.dot(P(x + sin(t) * 2.6, y - cos(t) * 2.6), 1.5, .red) }
            }
        default:
            k.flat(ell(13, -50, 8, 8), .red)
            k.line([(-34, -12), (-22, -26), (-8, -32), (8, -40), (24, -38)], 2.6)
            for (x, y, r) in [(-24.0, -30.0, 9.0), (-6, -40, 10), (12, -44, 8), (26, -42, 7.5)] {
                k.group([poly(arcPts(x, y, r, r * 0.6, from: -90, to: 90, steps: 8))], .slip)
            }
        }
        for i in 1..<4 { let x = -38 + Double(i) * w, y = i % 2 == 0 ? 0.0 : -4.0; k.line([(x, y), (x, y - 68)], 1.6) }
        return k.done()
    }

    static func fire() -> Drawing {
        var k = Ink()
        k.group([poly([(-16, -5), (-20, -18), (-12, -27), (-12, -38), (-4, -32), (1, -52), (9, -36), (13, -41), (19, -22), (15, -5)])], .red)
        k.flat(poly([(-8, -5), (-9, -15), (-3, -22), (1, -33), (6, -20), (10, -14), (8, -5)]), .clay)
        k.group([cap(-22, -3.4, 16, -7, 2.8, 2.8)], .slip); k.group([cap(22, -3.4, -14, -7, 2.8, 2.8)], .slip)
        k.group([path([(5, -55), (1, -62), (7, -69), (3, -77)], 2)], .slip)
        return k.done()
    }

    /// Lifts a boat so that its hull shows above the waves in front of it.
    private static func afloat(_ d: Drawing) -> Drawing {
        laid(d.transformed(scale: 1, mirrored: false, dx: 0, dy: -14), on: Drawing())
    }

    static func ship(_ look: Look = .plain) -> Drawing { afloat(boat(crest: false, look: look)) }

    /// The carriage of the moon, on its cloud, with those who came to fetch her.
    static func moonCarriage() -> Drawing {
        var k = Ink()
        k.group([ell(0, -46, 40, 40)], .clay)
        k.line(arcPts(0, -46, 35, 35, from: -70, to: 70, steps: 16), 1.2, .slip)
        // Wheels and the box, curtained in red, under a curved roof.
        k.group([poly([(-19, -22), (19, -22), (19, -50), (-19, -50)])], .clay)
        k.flat(poly([(-15, -22), (15, -22), (15, -50), (-15, -50)]), .red)
        for x in [-9.0, -3, 3, 9] { k.line([(x, -49), (x, -23)], 1, .clay) }
        k.group([poly([(-30, -48), (-22, -57), (-10, -64), (10, -64), (22, -57), (30, -48), (24, -51), (-24, -51)])], .glaze)
        k.line([(-21, -55), (0, -60), (21, -55)], 1, .clay)
        k.dot(P(0, -67), 3, .red)
        k.group([ell(-14, -17, 10, 10), ell(14, -17, 10, 10)], .slip)
        for x in [-14.0, 14] {
            for a in [0.0, 60, 120] { let t = a * .pi / 180; k.line([(x + sin(t) * 9, -17 - cos(t) * 9), (x - sin(t) * 9, -17 + cos(t) * 9)], 1) }
            k.dot(P(x, -17), 2, .red)
        }
        // Two moon people, one to each side.
        for (x, f) in [(-46.0, 1.0), (46, -1)] {
            k.group([poly([(x - 5, -38), (x + 5, -38), (x + 9, -8), (x - 9, -8)])], .slip)
            k.line([(x, -36), (x - 2 * f, -10)], 1)
            k.group([cap(x + 2 * f, -34, x + 13 * f, -29, 3, 2.6)], .slip)
            k.group([ell(x, -45, 5.4, 6)], .clay)
            k.flat(poly([(x + 4.4 * f, -49), (x, -52), (x - 5.6 * f, -48.5), (x - 6.4 * f, -36), (x - 2.6 * f, -40), (x - 1.4 * f, -47)]), .glaze)
            k.line([(x - 3, -53), (x, -58), (x + 3, -53)], 1.4, .red)
            k.dot(P(x + 2.6 * f, -45), 0.8)
        }
        // Cloud under all of it.
        k.group([ell(-50, -5, 16, 7), ell(-28, -7, 17, 8), ell(0, -5, 20, 8), ell(28, -7, 17, 8), ell(50, -5, 16, 7)], .clay)
        for x in [-42.0, -14, 16, 42] { k.line(arcPts(x, -5, 5, 4, from: -90, to: 130, steps: 8), 1.2) }
        // It never touches the ground.
        return laid(k.done().transformed(scale: 0.8, mirrored: false, dx: 0, dy: -24), on: Drawing())
    }

    /// The great mountain, with a thread of smoke going straight up.
    static func smokingMountain(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let top = -78.0
        k.group([path((0...20).map { i in let t = Double(i) / 20; return (2 + 5 * sin(t * 7) * t, top - 42 * t) }, 4)], .clay)
        var d = farMountain().transformed(scale: 0.72, mirrored: false, dx: 0, dy: 0)
        d.append(k.d)
        d.anchors["feet"] = P(0, 0)
        return d
    }

    // MARK: Under the sea

    /// Urashima alone in his boat, with his line down and a visitor at the side.
    static func fishingBoat() -> Drawing {
        var k = Ink()
        let man = riding(.fisherman, holds: .rod, at: P(-10, -17), legs: false)
        k.d.append(man)
        k.group([poly([(-48, -22), (-38, -2), (34, -2), (54, -26), (38, -17), (-36, -17)])], .slip)
        k.line([(-40, -10), (42, -11)], 1.2)
        k.group([path([(-44, -20), (-60, -4)], 2)], .clay)
        return afloat(k.d)
    }

    /// A basket woven so close that it floats, and the hunter in it.
    static func basketBoat() -> Drawing {
        var k = Ink()
        k.d.append(riding(.hunter, holds: nil, at: P(0, -28), legs: false))
        let rim = -32.0
        k.group([poly([(-34, rim)] + arcPts(0, rim, 34, 31, from: -90, to: -270, steps: 16) + [(34, rim)])], .slip)
        for y in [-24.0, -16, -8] { let h = 34 * (1 - pow((y - rim) / 31, 2)).squareRoot(); k.line([(-h + 1, y), (h - 1, y)], 1.2) }
        for t in stride(from: -0.8, through: 0.8, by: 0.2) { k.line([(t * 34, rim), (t * 32, -20), (t * 20, -3)], 1) }
        k.group([cap(-35, rim, 35, rim, 2.8, 2.8)], .red)
        for x in stride(from: -30.0, through: 30.0, by: 7.5) { k.line([(x - 2, rim + 2), (x + 2, rim - 2)], 1, .clay) }
        return afloat(k.d)
    }

    /// The Dragon King's palace: roof over roof above a red gate.
    static func seaPalace(_ look: Look = .plain) -> Drawing {
        let gate = look.choice(0, of: 3), crown = look.choice(1, of: 3)
        var k = Ink()
        func roof(_ y: Double, _ half: Double, _ rise: Double) {
            k.group([poly([(-half - 8, y - 8), (-half + 4, y - 4), (-half * 0.66, y - rise), (half * 0.66, y - rise), (half - 4, y - 4), (half + 8, y - 8), (half, y + 2), (-half, y + 2)])], .slip)
            for t in stride(from: -0.9, through: 0.9, by: 0.3) { k.line([(t * half * 0.66, y - rise + 1), (t * half * 0.92, y)], 1.2) }
        }
        // A wall, with an arched gate in it.
        k.group([poly([(-46, 0), (-46, -36), (46, -36), (46, 0)])], .red)
        k.group([poly([(-13, 0)] + arcPts(0, -18, 13, 13, from: -90, to: 90, steps: 12) + [(13, 0)])], .glaze)
        k.line([(0, 0), (0, -30)], 1, .clay)
        for (x, y) in [(-6.0, -20.0), (6, -20), (-6, -10), (6, -10)] { k.dot(P(x, y), 1.4, .clay) }
        switch gate {
        case 1: for f in [-1.0, 1] { k.lay(.waves, in: [P(f * 16, -33), P(f * 45, -33), P(f * 45, -1), P(f * 16, -1)], from: P(f * 30, -2), .clay) }
        case 2: for x in [-30.0, 30] { k.group([ell(x, -18, 8, 10)], .clay); for d in [-3.6, 0, 3.6] { k.line([(x + d, -25), (x + d, -11)], 1.2) } }
        default: for x in [-36.0, -24, 24, 36] { k.line([(x, -1), (x, -34)], 1.4, .clay) }
        }
        roof(-37, 54, 15)
        k.group([poly([(-29, -53), (-29, -70), (29, -70), (29, -53)])], .clay)
        if gate == 1 { for x in [-20.0, -7, 7, 20] { k.flat(ell(x, -61, 4, 5), .red) } } else { for x in [-20.0, -10, 0, 10, 20] { k.line([(x, -54), (x, -69)], 1.8, .red) } }
        roof(-71, 37, 13)
        k.group([poly([(-13, -85), (-13, -94), (13, -94), (13, -85)])], .red)
        roof(-95, 21, 12)
        if crown == 1 { k.group([poly([(-5, -106), (0, -117), (5, -106)])], .red) } else { k.group([ell(0, -110, 3.4, 3.4)], .red) }
        if crown == 2 { for x in [-58.0, 58, -41, 41] { let y = abs(x) > 50 ? -43.0 : -77.0; k.line([(x, y), (x, y + 4)], 1.2); k.group([ell(x, y + 8, 3, 4)], .red) } }
        return k.done()
    }

    static func coral(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        let s = rng.double(in: -2...2)
        let reef = look.choice(0, of: 3)
        if reef == 1 {
            // Fans.
            for (x, h, r, c) in [(-12.0, 58.0, 22.0, ThreadColor.red), (16, 40, 17, .slip)] {
                k.group([path([(x * 0.4, 0), (x, -h + r)], 4)], c)
                k.group([poly([(x, -h + r * 1.1)] + arcPts(x, -h + r * 0.5, r, r, from: -115, to: 115, steps: 16))], c)
                for a in [-80.0, -40, 0, 40, 80] { let t = a * .pi / 180; k.line([(x, -h + r), (x + sin(t) * r * 0.86, -h + r * 0.5 - cos(t) * r * 0.86)], 1.2, .clay) }
                k.line(arcPts(x, -h + r * 0.6, r * 0.55, r * 0.55, from: -100, to: 100, steps: 10), 1, .clay)
            }
            k.group([ell(2, -1.5, 14, 4)], .slip)
            return k.done()
        }
        if reef == 2 {
            // Pipes, with weed grown up between them.
            for (x, h, w, c) in [(-15.0, 44.0, 4.6, ThreadColor.red), (-4, 64, 5.4, .red), (8, 38, 4.4, .clay), (18, 54, 4.8, .red)] {
                k.group([cap(x * 0.7, -2, x + s, -h, w - 0.6, w)], c); k.flat(ell(x + s, -h - 1, w * 0.56, w * 0.4), .glaze)
                for y in stride(from: 10.0, to: h - 6, by: 9) { k.line([(x * 0.85 - 2, -y), (x * 0.85 + 2, -y)], 1, c == .red ? .clay : .slip) }
            }
            k.group([ell(0, -1.5, 18, 4)], .slip)
            return k.done()
        }
        k.group([path([(0, 0), (-1, -22), (2 + s, -44), (0 + s, -66)], 6), path([(-1, -18), (-16, -30), (-18, -50)], 5), path([(1, -30), (16, -40), (19, -60)], 5),
                 path([(-16, -32), (-27, -40)], 4), path([(16, -42), (28, -46)], 4), path([(2, -46), (10 + s, -58), (10 + s, -70)], 4), path([(0, -50), (-8, -62)], 4)], .red)
        for (x, y) in [(0.0, -10.0), (0, -26), (-11, -28), (12, -39), (2, -40), (-18, -44), (18.5, -54)] { k.dot(P(x, y), 1, .clay) }
        k.group([ell(0, -1.5, 12, 4)], .slip)
        return k.done()
    }

    static func seabed(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        var top: [(Double, Double)] = []
        for i in 0...54 { let x = -108 + Double(i) * 4; top.append((x, -5 - 2 * sin(x / 15))) }
        k.group([poly(top + [(108, 1), (-108, 1)])], .clay)
        var x = -100.0
        while x < 100 {
            switch rng.int(in: 0...4) {
            case 0, 1, 2:
                let stems: [(Double, Double)] = [(0, 17), (4, 12)]
                for (dx, h) in stems {
                    var stem: [(Double, Double)] = []
                    for j in 0...6 {
                        let step = Double(j)
                        let sway: Double = 2 * sin(step * 1.3 + x)
                        let rise: Double = step / 6 * h
                        stem.append((x + dx + sway, -4 - rise))
                    }
                    k.line(stem, 1.8, .slip)
                }
            case 3:
                k.group([poly([(x, -2)] + arcPts(x, -3, 5, 6, from: -80, to: 80, steps: 8))], .red)
                for a in [-40.0, 0, 40] { k.line([(x, -3), (x + sin(a * .pi / 180) * 4.4, -3 - cos(a * .pi / 180) * 5)], 1, .clay) }
            default: k.group([ell(x, -3, 5, 3)], .slip)
            }
            x += rng.double(in: 14...26)
        }
        return k.done()
    }

    /// The tree that leans over the Dragon King's well; climbed, with someone in it.
    static func wellTree(_ variant: String?) -> Drawing {
        var k = Ink()
        k.group([path([(-30, 0), (-32, -26), (-22, -50), (-4, -64), (18, -70)], 8)], .slip)
        k.group([path([(-30, -34), (-44, -52), (-46, -66)], 4.5)], .slip)
        for y in [-10.0, -24, -38] { k.line([(-33, y), (-29, y - 4)], 1) }
        for (x, y, r) in [(-44.0, -72.0, 15.0), (-20, -88, 18), (30, -82, 15)] { leaves(&k, x, y, r) }
        if variant == "climbed" { k.d.append(riding(.hunter, holds: nil, at: P(2, -69), scale: 0.62)) }
        // The well: a frame of timber with the water showing.
        k.group([poly([(2, 0), (4, -20), (40, -20), (42, 0)])], .clay)
        k.line([(3, -7), (41, -7)], 1.4); k.line([(3.4, -14), (40.6, -14)], 1.4)
        k.group([cap(0, -21, 44, -21, 2.4, 2.4)], .slip)
        k.line([(14, 0), (14, -19)], 1); k.line([(29, 0), (29, -19)], 1)
        return k.done()
    }

    /// The box the princess gave, opened: what was in it going up.
    static func smokeBox() -> Drawing {
        var k = Ink()
        var puffs: [Shape] = []
        for i in 0...22 {
            let t = Double(i) / 22
            puffs.append(ell(9 * sin(t * 6.6) * (0.4 + t), -18 - 60 * t, 3.4 + 5.5 * t, 3 + 4 * t))
        }
        puffs += [ell(2, -86, 13, 9), ell(-13, -89, 9, 7), ell(17, -90, 10, 7.5), ell(3, -96, 11, 8)]
        k.group(puffs, .clay)
        for (x, y) in [(5.0, -42.0), (-5, -62), (-12, -89), (3, -92), (17, -90)] { k.line(arcPts(x, y, 4, 3.6, from: -100, to: 140, steps: 8), 1.2, .slip) }
        k.group([poly([(-15, 0), (-15, -17), (15, -17), (15, 0)])], .glaze)
        k.line([(-13, -13), (13, -13)], 1, .clay); k.line([(-13, -4), (13, -4)], 1, .clay)
        k.flat(poly([(-2, 0), (2, 0), (2, -17), (-2, -17)]), .red)
        k.group([poly([(19, 0), (25, -17), (30, -15), (24, 1)])], .glaze)
        k.group([path([(16, -2), (30, -3), (38, -1.6)], 1.2)], .red)
        return k.done()
    }

    // MARK: Trees

    private static func leaves(_ k: inout Ink, _ cx: Double, _ cy: Double, _ r: Double, _ fill: ThreadColor = .red) {
        // A clump with a lobed edge.
        var pts: [(Double, Double)] = []
        for i in 0..<48 {
            let a = Double(i) / 48 * 2 * .pi
            let q = r * (0.9 + 0.12 * abs(sin(a * 4)))
            pts.append((cx + cos(a) * q, cy + sin(a) * q * 0.72))
        }
        k.group([poly(pts)], fill)
        for (dx, dy) in [(-0.45, 0.05), (0.1, -0.3), (0.5, 0.1), (0.05, 0.32)] {
            let x = cx + dx * r, y = cy + dy * r
            k.line([(x - 2.4, y), (x, y - 2.4), (x + 2.4, y)], 1, .clay); k.line([(x, y - 2.4), (x, y + 2)], 1, .clay)
        }
    }

    /// A maple in autumn.
    static func maple(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        let s = rng.double(in: -2...2)
        let shape = look.choice(0, of: 4)
        if shape > 0 {
            let limbs: [[(Double, Double)]], crown: [(Double, Double, Double)]
            switch shape {
            case 1:
                // Leaning out over something.
                limbs = [[(-14, 0), (-8, -24), (6, -44), (24, -56)], [(-2, -34), (-16, -54)], [(10, -48), (12, -76)]]
                crown = [(-18, -60, 16), (32, -60, 17), (11, -78, 19), (36, -38, 10)]
            case 2:
                // Wide and low.
                limbs = [[(0, 0), (0, -26)], [(0, -22), (-20, -40), (-34, -46)], [(0, -24), (20, -40), (34, -44)], [(0, -24), (2, -56)]]
                crown = [(-36, -50, 15), (36, -48, 15), (-14, -64, 17), (14, -62, 17), (1, -78, 13)]
            default:
                // Tall, in three clouds.
                limbs = [[(2, 0), (-2, -30), (4, -60), (0, -90)], [(0, -42), (-16, -50)], [(3, -58), (18, -68)]]
                crown = [(-20, -53, 16), (21, -70, 17), (-1, -93, 19)]
            }
            k.group(limbs.map { path($0, 5) }, .slip)
            for (x, y, r) in crown { leaves(&k, x + s, y, r) }
            return k.done()
        }
        k.group([path([(0, 0), (2, -24), (-3, -46), (0 + s, -72)], 6.5), path([(1, -34), (18, -52), (24, -64)], 4), path([(-2, -44), (-18, -58), (-22, -66)], 4)], .slip)
        k.line([(-1.5, -8), (1.5, -18)], 1); k.line([(0.5, -26), (-1.5, -38)], 1)
        for (x, y, r) in [(26.0, -68.0, 16.0), (-24, -70, 16), (2 + s, -92, 20)] { leaves(&k, x, y, r) }
        return k.done()
    }

    /// The same old cherry, dead or in flower; climbed, with the old man up in it and his basket.
    static func cherryTree(_ variant: String?, look: Look = .plain) -> Drawing {
        var k = Ink()
        let boughs: [([(Double, Double)], Double)] = [
            ([(0, 0), (-4, -18), (3, -36), (0, -46)], 10), ([(0, -42), (-16, -56), (-22, -72), (-36, -82)], 6),
            ([(1, -44), (16, -56), (24, -74), (38, -82)], 6), ([(0, -44), (4, -64), (-2, -84), (2, -98)], 4.6),
        ]
        k.group(boughs.map { path($0.0, $0.1) }, .slip)
        k.line([(-4, -6), (-1, -16)], 1); k.line([(2, -22), (4, -32)], 1); k.line([(-2, -30), (-1, -40)], 1)
        let twigs: [[(Double, Double)]] = [
            [(-18, -60), (-34, -62)], [(-24, -74), (-26, -90)], [(-34, -81), (-48, -78)], [(-34, -81), (-42, -94)], [(18, -60), (36, -60)],
            [(25, -75), (24, -92)], [(36, -81), (50, -78)], [(36, -81), (44, -95)], [(2, -70), (14, -82)], [(0, -84), (-12, -96)], [(1, -92), (12, -104)],
        ]
        for t in twigs { k.group([path(t, 1.6)], .slip) }
        guard variant == "bloom" || variant == "climbed" else { return k.done() }
        for (x, y, r) in [(-40.0, -68.0, 13.0), (-34, -90, 14), (40, -68, 13), (36, -90, 14), (-12, -100, 14), (14, -101, 13), (-20, -60, 8), (22, -59, 8)] { blossom(&k, x, y, r + [0, 2, -1.5][look.choice(0, of: 3)]) }
        // How far the blossom has got: hanging low, or coming down already.
        switch look.choice(1, of: 4) {
        case 1: for (x, y, r) in [(-47.0, -54.0, 8.0), (47, -53, 8), (0, -78, 9)] { blossom(&k, x, y, r) }
        case 2: for (x, y) in [(-30.0, -40.0), (-18, -30), (24, -38), (34, -26), (14, -18), (-34, -16), (-14, -8)] { k.group([ell(x, y, 1.8, 1.2, x * 3)], .red) }
        case 3: for (x, y) in [(-46.0, -58.0), (-33, -54), (34, -56), (46, -58)] { k.line([(x, y), (x, y + 16)], 1.2); for d in [5.0, 10, 15] { k.group([ell(x, y + d, 2, 2)], .red) } }
        default: break
        }
        if variant == "climbed" { k.d.append(riding(.oldMan, holds: .basket, at: P(0, -54), scale: 0.72)) }
        return k.done()
    }

    private static func blossom(_ k: inout Ink, _ cx: Double, _ cy: Double, _ r: Double) {
        var pts: [(Double, Double)] = []
        for i in 0..<48 {
            let a = Double(i) / 48 * 2 * .pi
            let q = r * (0.88 + 0.16 * abs(sin(a * 3.5)))
            pts.append((cx + cos(a) * q, cy + sin(a) * q * 0.8))
        }
        k.group([poly(pts)], .clay)
        for (dx, dy) in [(-0.45, 0.0), (0.4, -0.18), (0.02, 0.42), (-0.05, -0.48)] where r > 9 || dx > 0 {
            let x = cx + dx * r, y = cy + dy * r
            for i in 0..<5 { let t = Double(i) * 72 * .pi / 180; k.dot(P(x + sin(t) * 2.2, y - cos(t) * 2.2), 1.25, .red) }
            k.dot(P(x, y), 0.7, .clay)
        }
    }

    /// The pine Kintaro pushed over, lying across the river from bank to bank, its roots in
    /// the air; crossed, with the five of them going home over it.
    static func fallenPine(_ variant: String?) -> Drawing {
        var k = Ink()
        for (x, y) in [(-84.0, -34.0), (-88, -22), (-86, -8), (-76, -38), (-76, -2)] { k.group([path([(-66, -18), ((-66 + x) / 2 - 2, (-18 + y) / 2 - 2), (x, y)], 3.4)], .slip) }
        k.group([cap(-66, -18, 52, -14, 10, 6)], .slip)
        for (x, y) in [(-48.0, -20.0), (-26, -14), (-6, -19), (14, -13), (34, -16)] { k.line([(x - 6, y), (x + 5, y + 0.6)], 1.2) }
        k.line(arcPts(-66, -18, 5, 6, from: 0, to: 360, steps: 14), 1.2)
        for (x, y, r) in [(58.0, -26.0, 13.0), (80, -16, 13), (64, -7, 12), (88, -32, 10)] {
            let top = arcPts(x, y + 4, r, r * 0.66, from: -90, to: 90, steps: 10)
            k.group([poly(top)], .slip)
            for a in [-45.0, 0, 45] { let t = a * .pi / 180; k.line([(x + sin(t) * 3, y + 2.6), (x + sin(t) * r * 0.8, y + 4 - cos(t) * r * 0.52)], 1) }
        }
        guard variant == "crossed" else { return k.done() }
        var rng = SeededRandom(seed: 7)
        let striding = Pose(lean: 5, frontThigh: 24, frontKnee: 8, backThigh: -22, backKnee: 10,
                            frontArm: 42, frontElbow: 30, backArm: -24, backElbow: 20)
        var d = Drawing()
        d.append(bear("stand").transformed(scale: 0.78, mirrored: false, dx: -46, dy: -23))
        d.append(hare().transformed(scale: 0.8, mirrored: false, dx: -3, dy: -21))
        d.append(monkey("stride").transformed(scale: 0.8, mirrored: false, dx: 24, dy: -20))
        d.append(Person.draw(.kintaro, pose: striding, holds: nil, stool: false, rng: &rng).transformed(scale: 0.86, mirrored: false, dx: 58, dy: -19))
        return laid(d, on: k.done())
    }

    // MARK: Things made and given

    /// A bronze mirror on its stand, and the face that looks out of it.
    static func mirrorStand(_ look: Look = .plain) -> Drawing {
        let frame = look.choice(0, of: 4)
        var k = Ink()
        k.group([poly([(-24, 0), (-20, -8), (20, -8), (24, 0)])], .glaze)
        k.line([(-18, -4), (18, -4)], 1, .clay)
        k.group([cap(-14, -8, 10, -40, 2, 2), cap(14, -8, -10, -40, 2, 2)], .glaze)
        k.group([ell(0, -52, 30, 30)], .red)
        if frame == 1 { for i in 0..<16 { let t = Double(i) * 22.5 * .pi / 180; k.dot(P(sin(t) * 28, -52 - cos(t) * 28), 1.3, .clay) } }
        if frame == 2 { for i in 0..<12 { let t = Double(i) * 30 * .pi / 180; k.line([(sin(t) * 26, -52 - cos(t) * 26), (sin(t) * 30, -52 - cos(t) * 30)], 1.6, .clay) } }
        if frame == 3 { k.line(arcPts(0, -52, 28, 28, from: 0, to: 360, steps: 40), 1.3, .clay) }
        k.group([ell(0, -52, 25.5, 25.5)], .clay)
        // Straight out at you: hair parted in the middle and put up, and the collar of a robe.
        k.flat(ell(0, -55, 15.5, 16), .glaze)
        k.flat(ell(0, -71, 7.6, 4.4), .glaze)
        k.flat(poly([(-13, -50), (-15, -38), (-8, -40)]), .glaze); k.flat(poly([(13, -50), (15, -38), (8, -40)]), .glaze)
        k.group([poly([(-19, -35), (-8, -40), (0, -33), (8, -40), (19, -35), (12, -29.5), (0, -27.4), (-12, -29.5)])], .slip)
        k.flat(poly([(-5, -42), (5, -42), (5, -38), (0, -33), (-5, -38)]), .clay)
        k.flat(ell(0, -51, 10.4, 11.4), .clay)
        k.flat(poly([(-11, -57), (0, -64), (11, -57), (9, -62), (0, -67), (-9, -62)]), .glaze)
        k.line([(-7, -55.6), (-3, -56.4)], 1.2); k.line([(7, -55.6), (3, -56.4)], 1.2)
        k.flat(ell(-4.6, -51.6, 2, 1.3), .glaze); k.flat(ell(4.6, -51.6, 2, 1.3), .glaze)
        k.line([(0.4, -51), (1.2, -47.4), (-0.6, -47)], 1)
        k.flat(ell(0, -43.6, 2.6, 1.4), .red)
        return k.done()
    }

    private static func coin(_ k: inout Ink, _ x: Double, _ y: Double, _ rot: Double) {
        k.group([ell(x, y, 7, 4.2, rot)], .clay)
        k.line([(x - 3, y), (x + 3, y)], 1, .red)
    }

    static func gold() -> Drawing {
        var k = Ink()
        for (x, y, r) in [(-24.0, -5.0, 8.0), (-9, -5, -6), (7, -5, 10), (23, -5, -8), (-16, -12, -14), (0, -12, 6), (15, -12, 14), (-8, -19, 10), (8, -19, -10), (0, -26, 0)] { coin(&k, x, y, r) }
        for (x, y) in [(-26.0, -24.0), (25, -26), (0, -40)] { k.line([(x - 4, y), (x + 4, y)], 1.2); k.line([(x, y - 4), (x, y + 4)], 1.2) }
        return k.done()
    }

    /// The mortar cut from the pine, with the rice rising over its rim.
    static func mortar() -> Drawing {
        var k = Ink()
        k.group([ell(0, -41, 19, 10), ell(-11, -39, 11, 7), ell(12, -39, 11, 7)], .clay)
        k.line(arcPts(0, -41, 12, 5, from: -60, to: 60, steps: 8), 1, .slip)
        k.group([poly([(-24, -37), (24, -37), (19, -20), (15, -14), (21, 0), (-21, 0), (-15, -14), (-19, -20)])], .slip)
        k.line([(-17, -32), (-13, -20)], 1); k.line([(-5, -32), (-4, -3)], 1); k.line([(7, -32), (5, -18)], 1); k.line([(16, -31), (13, -21)], 1)
        k.line([(-22, -33), (22, -33)], 1.6, .red)
        k.group([ell(-22, -30, 6, 6), ell(17, -31, 5, 5)], .clay)
        return k.done()
    }

    private static func wicker(_ k: inout Ink, _ w: Double, _ h: Double, lid: Bool, look: Look = .plain) {
        let plait = look.choice(0, of: 4)
        k.group([poly([(-w, 0), (-w, -h), (w, -h), (w, 0)])], .slip)
        if plait == 1 { k.lay(.arrows, in: [P(-w, 0), P(-w, -h), P(w, -h), P(w, 0)], from: P(0, -h / 2), .clay) }
        if plait == 2 { k.lay(.checks, in: [P(-w, 0), P(-w, -h), P(w, -h), P(w, 0)], from: P(0, -h / 2), .clay) }
        if plait == 3 { k.lay(.lattice, in: [P(-w, 0), P(-w, -h), P(w, -h), P(w, 0)], from: P(0, -h / 2), .clay) }
        var y = plait == 0 ? -5.0 : -h
        while y > -h + 2 { k.line([(-w + 1, y), (w - 1, y)], 1); y -= 5.5 }
        var x = plait == 0 ? -w + 6 : w
        while x < w - 2 { k.line([(x, -1), (x, -h + 1)], 0.8); x += 7 }
        if lid { k.group([poly([(-w - 2, -h), (w + 2, -h), (w + 1, -h - h * 0.24 - 2), (-w - 1, -h - h * 0.24 - 2)])], .slip) }
        for x in [-w * 0.5, w * 0.5] { k.line([(x, 0), (x, -h - (lid ? h * 0.24 + 2 : 0))], 2.2, .red) }
    }

    static func smallBox(_ variant: String?, look: Look = .plain) -> Drawing {
        var k = Ink()
        if variant == "open" {
            for (x, y, r) in [(-12.0, -23.0, -20.0), (0, -27, 8), (12, -23, 24), (-4, -33, -8), (7, -34, 14)] { coin(&k, x, y, r) }
            wicker(&k, 21, 19, lid: false, look: look)
            coin(&k, 29, -4.6, 6); coin(&k, 38, -4.4, -12); coin(&k, -30, -4.6, 10)
            return k.done()
        }
        wicker(&k, 18, 18, lid: true, look: look)
        return k.done()
    }

    /// The great basket, and, open, what the old woman found in it.
    static func bigBox(_ variant: String?, look: Look = .plain) -> Drawing {
        var k = Ink()
        guard variant == "open" else { wicker(&k, 34, 42, lid: true, look: look); return k.done() }
        // The lid thrown back.
        k.group([poly([(-38, -34), (-46, -66), (-38, -68), (-31, -36)])], .slip)
        // A neck that went on coming out, with a polite face on the end of it.
        k.group([path([(16, -30), (34, -50), (20, -68), (32, -86), (46, -90)], 6)], .clay)
        k.group([ell(50, -94, 8, 8.6)], .clay)
        k.flat(poly([(56, -99), (50, -104), (42, -100), (40, -88), (45, -87), (46, -96)]), .glaze)
        k.dot(P(53, -95), 1.1); k.line([(52, -89.6), (56, -90)], 1.2, .red)
        // One enormous eye.
        k.group([ell(-12, -46, 17, 19), poly([(-25, -58), (-24, -72), (-15, -63)]), poly([(-9, -64), (0, -72), (1, -58)])], .red)
        k.group([ell(-10, -50, 9, 8.6)], .clay); k.dot(P(-7.5, -49), 3.6)
        k.group([poly([(-20, -37), (2, -37), (-2, -32), (-16, -32)])], .clay)
        for x in [-14.0, -9, -4] { k.line([(x, -37), (x, -32)], 1) }
        // An umbrella, on its one leg.
        k.line([(-2, -80), (-2, -75)], 2)
        k.group([poly([(8, -86), (-4, -110), (-18, -84), (-9, -87), (-1, -85)])], .slip)
        k.line([(-4, -108), (-9, -88)], 1); k.line([(-4, -108), (0, -87)], 1)
        k.group([ell(-5, -95, 3.2, 3)], .clay); k.dot(P(-4.4, -95), 1.2)
        k.group([path([(-5, -84), (-4, -74)], 2.4)], .clay)
        wicker(&k, 34, 34, lid: false, look: look)
        return k.done()
    }

    /// The sparrows' inn: small, with lamps at the eaves and snow on the roof.
    static func inn(_ look: Look = .plain) -> Drawing {
        let door = look.choice(0, of: 4), lamps = look.choice(1, of: 3)
        var k = Ink()
        k.group([poly([(-32, 0), (-32, -42), (32, -42), (32, 0)])], .clay)
        for x0 in [-29.0, 10] {
            for i in 0...2 { let x = x0 + Double(i) * 9.5; k.line([(x, -8), (x, -38)], 1) }
            for y in [-8.0, -18, -28, -38] { k.line([(x0, y), (x0 + 19, y)], 1) }
        }
        k.flat(poly([(-8, 0), (-8, -38), (8, -38), (8, 0)]), .glaze)
        if door == 0 { k.flat(poly([(-8, -38), (8, -38), (8, -27), (-8, -27)]), .red); k.line([(0, -37), (0, -28)], 1, .clay) } else { doorCloth(&k, 0, -38, 8, 12, door == 3 ? 1 : door) }
        k.group([poly([(-46, -40), (-26, -62), (-18, -72), (18, -72), (26, -62), (46, -40), (40, -37), (-40, -37)])], .slip)
        for t in stride(from: -0.9, through: 0.9, by: 0.3) { k.line([(t * 18, -64), (t * 42, -39)], 1) }
        k.group([poly([(-24, -62), (-19, -73), (-8, -78), (8, -78), (19, -73), (24, -62), (14, -65), (6, -61), (-4, -66), (-13, -61)])], .clay)
        for x in [-39.0, 39] {
            k.line([(x, -38), (x, -33)], 1.2)
            if lamps == 1 { k.group([poly([(x - 5, -33), (x + 5, -33), (x + 5, -17), (x - 5, -17)])], .clay); for y in [-30.0, -20] { k.line([(x - 4, y), (x + 4, y)], 1.4, .red) }; continue }
            k.group([ell(x, -26, lamps == 2 ? 4 : 5.6, lamps == 2 ? 9 : 7)], .red)
            k.line([(x - 5, -28), (x + 5, -28)], 1, .clay); k.line([(x - 5, -23.6), (x + 5, -23.6)], 1, .clay)
        }
        return k.done()
    }

    static func snowfield(rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        var top: [(Double, Double)] = []
        let shift = rng.double(in: 0...40)
        for i in 0...54 { let x = -108 + Double(i) * 4; top.append((x, -6 - 2.6 * sin((x + shift) / 19) - 1.4 * sin(x / 7))) }
        k.group([poly(top + [(108, 2), (-108, 2)])], .clay)
        var x = -96.0
        while x < 96 {
            k.line([(x, -2.6), (x + rng.double(in: 8...16), -3)], 1.2, .slip)
            x += rng.double(in: 22...36)
        }
        return k.done()
    }
}
