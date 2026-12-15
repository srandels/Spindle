import Foundation
import LoomKit

/// Animals, places and things of the Japanese tales, drawn as tattoo flash.
enum Things {
    // MARK: Animals

    /// `spots` is false for Shiro, whose name means white.
    static func dog(_ variant: String?, spots: Bool = true, look: Look = .plain) -> Drawing {
        let coat = look.choice(0, of: 4)
        var k = Ink()
        if variant == "sit" {
            k.group([path([(-12, -3), (-21, -5), (-24, -12)], 3)], .clay)
            k.group([cap(6, -22, 7, -1.5, 3, 2.3), cap(-6, -10, 8, -28, 9, 7), ell(-5, -8.5, 9, 7.5),
                     cap(-4, -3, 5, -2, 2.6, 2.2), cap(9, -23, 11, -1.5, 3.1, 2.4),
                     ell(12, -38, 6.4, 5.6), cap(15, -37, 21.5, -35.2, 3.4, 2.6),
                     poly([(7.5, -42), (9.5, -49), (13, -43)])], .clay)
            if spots {
                switch coat {
                case 1: k.flat(ell(-6, -10, 4.6, 5, 0), .glaze); k.flat(ell(6, -24, 2.6, 3.4, -30), .glaze)
                case 2: k.flat(ell(-2, -18, 3, 2.6, -40), .glaze); k.flat(ell(-8, -8, 2.6, 2.6), .glaze); k.flat(ell(4, -12, 2, 2.4), .glaze)
                case 3: k.flat(ell(1, -21, 5.2, 4, -48), .slip); k.flat(ell(-7, -8, 4, 3.6), .slip)
                default: k.flat(ell(-3, -15, 4, 3.2, -40), .glaze)
                }
            }
            k.flat(poly([(8.5, -43), (9.7, -47.5), (11.5, -43.3)]), .glaze)
            k.dot(P(14.5, -39.2), 0.9); k.dot(P(22.4, -35.6), 1.1)
            k.line([(6, -31.5), (13, -29.5)], 1.7, .red)
            if coat % 2 == 1 { k.group([poly([(9, -30), (14, -28.6), (10, -21)])], .red) }
            return k.done()
        }
        let s = variant == "stride"
        k.group([path(arcPts(-17, -33, 5.2, 5.2, from: 180, to: -70), 3.2)], .clay)
        k.group([cap(8, -18, s ? 3 : 6.5, -1.5, 3.1, 2.3), cap(-12, -18, s ? -19 : -14, -1.5, 3.6, 2.4)], .clay)
        k.group([ell(0, -22, 17, 8), cap(12, -25, 19, -36, 6.2, 5.2), ell(22, -39.5, 6.4, 5.6), cap(25, -38.5, 31.5, -36.7, 3.4, 2.6),
                 poly([(17.5, -43.5), (19.5, -50.5), (23, -44.5)]),
                 cap(12, -18, s ? 19.5 : 13, -1.5, 3.2, 2.4), cap(-11, -19, s ? -5.5 : -10.5, -1.5, 3.8, 2.5)], .clay)
        if spots {
            switch coat {
            case 1: k.flat(ell(-9, -22, 5, 5, 12), .glaze); k.flat(ell(13, -28, 2.8, 3.6, 30), .glaze)
            case 2: for (x, y) in [(-9.0, -24.0), (-2, -20), (5, -25)] { k.flat(ell(x, y, 2.8, 2.4), .glaze) }
            case 3: k.flat(ell(2, -25, 7, 3.6, 4), .slip); k.flat(ell(-11, -21, 3.6, 4), .slip)
            default: k.flat(ell(-5, -24.5, 5, 3.4, 12), .glaze); k.flat(ell(7, -19, 3, 2.3), .glaze)
            }
        }
        k.flat(poly([(18.5, -44.5), (19.7, -49), (21.5, -44.8)]), .glaze)
        k.dot(P(24.5, -40.6), 0.9); k.dot(P(32.4, -37), 1.1)
        k.line([(13, -33), (20.5, -30)], 1.7, .red)
        if coat % 2 == 1 { k.group([poly([(16, -31), (21, -29), (17, -22)])], .red) }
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
    static func pheasant(_ look: Look = .plain) -> Drawing {
        let plumage = look.choice(0, of: 4)
        var k = Ink()
        k.group([path([(-8, -9), (-28, -5), (-50, -9)], 2.0), path([(-8, -10), (-30, -11), (-46, -17)], 1.8)], .clay)
        for x in stride(from: -44.0, through: -16.0, by: 7.0) { k.line([(x, -9.5 + (x + 30) * 0.1), (x + 1, -5.5 + (x + 30) * 0.1)], 1) }
        k.group([poly([(1, -12), (8, -12), (13, -27), (5, -26)])], .clay)
        k.group([ell(0, -10, 10.5, 4.8, -6), cap(8, -11, 12, -14, 3, 2.6), ell(12.5, -14.5, 3.4, 3.2)], plumage == 3 ? .glaze : .slip)
        k.group([poly([(-4, -13), (6, -13), (1, -33), (-10, -28)])], [ThreadColor.clay, .red, .slip, .clay][plumage])
        k.line([(-2, -16), (-5, -27)], 1); k.line([(2, -16), (0, -29)], 1)
        k.flat(ell(13, -14.6, 1.9, 1.8), .red); k.dot(P(13.4, -15), 0.7)
        k.flat(poly([(15.5, -15.6), (20, -14.2), (15.5, -13)]), .glaze)
        k.line([(8.2, -9.2), (10.6, -12.4)], 1.2, .clay)
        return k.done()
    }

    // MARK: Things that stand

    static func peach(_ look: Look = .plain) -> Drawing {
        let blush = look.choice(0, of: 3)
        var k = Ink()
        k.group([ell(-11, -4.5, 9, 3.6, -20), ell(11, -4.5, 9, 3.6, 20)], .slip)
        k.line([(-17, -2.5), (-5, -6.5)], 1); k.line([(17, -2.5), (5, -6.5)], 1)
        var pts = arcPts(0, -17, 16.5, 15, from: 35, to: 325, steps: 20)
        pts.append((0, -39))
        k.group([poly(pts)], .clay)
        k.flat(poly(arcPts(0, -17, 14.5, 13, from: -62, to: 62, steps: 10) + [(9, -20), (0, -16), (-9, -20)]), .red)
        k.flat(poly([(-4.5, -29), (0, -37), (4.5, -29)]), .red)
        if blush == 1 { for (x, y) in [(-9.0, -13.0), (-4, -9), (9, -14), (4, -9), (-12, -19), (12, -19)] { k.dot(P(x, y), 1, .red) } }
        if blush == 2 { k.group([ell(7, -40, 8, 2.8, -24)], .slip); k.line([(1, -38), (12, -42)], 1) }
        k.line(arcPts(-9, -19, 10, 19, from: 28, to: 150, steps: 8), 1)
        // As big as a rice pot: drawn larger than life, so it reads beside the people.
        return k.done().transformed(scale: 1.55, mirrored: false, dx: 0, dy: 0)
    }

    static func pine(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Ink()
        let sway = rng.double(in: -2...2)
        let shape = look.choice(0, of: 5)
        if shape > 0 {
            // Trunk and boughs, and where each pad of needles sits on them.
            let trunk: [[(Double, Double)]], boughs: [[(Double, Double)]], pads: [(Double, Double, Double)]
            switch shape {
            case 1:
                // Bent over by the wind off the sea.
                trunk = [[(-14, 0), (-12, -20), (0, -38)], [(0, -38), (14, -52), (34, -60)]]
                boughs = [[(-6, -30), (-20, -42)], [(10, -49), (8, -66)], [(24, -56), (44, -50)]]
                pads = [(-22, -44, 12), (48, -50, 13), (8, -68, 15), (32, -68, 17)]
            case 2:
                // Tall and straight, in tiers.
                trunk = [[(0, 0), (1, -40)], [(1, -40), (0, -98)]]
                boughs = [[(0, -34), (-18, -38)], [(0, -50), (19, -55)], [(0, -68), (-15, -72)]]
                pads = [(-20, -40, 14), (21, -56, 14), (-16, -74, 12), (9, -82, 11), (0, -99, 12)]
            case 3:
                // Low and broad, grown over a rock.
                trunk = [[(8, 0), (0, -16), (-12, -30)], [(-12, -30), (-4, -46), (8, -56)]]
                boughs = [[(-12, -30), (-34, -36)], [(-6, -42), (26, -44)], [(0, -50), (-18, -60)]]
                pads = [(-38, -36, 15), (30, -44, 17), (-18, -62, 14), (10, -64, 17)]
            default:
                // Two from one root.
                trunk = [[(0, 0), (-6, -18), (-16, -44), (-14, -70)], [(0, -4), (10, -26), (18, -50)]]
                boughs = [[(-15, -48), (-30, -54)], [(17, -46), (32, -54)]]
                pads = [(-32, -55, 12), (-13, -76, 16), (36, -54, 12), (17, -60, 14)]
            }
            k.group(boughs.map { path($0, 3) }, .slip)
            k.group(trunk.enumerated().map { path($1, $0 == 0 ? 6.4 : 5) }, .slip)
            for t in trunk { for i in 1..<t.count { let a = P(t[i - 1].0, t[i - 1].1).lerp(P(t[i].0, t[i].1), 0.5); k.line([a + P(-2, 1), a + P(1.6, -2.4)], 1) } }
            for (x, y, r) in pads { needles(&k, x + sway * 0.5, y + 1, r * 1.3) }
            return k.done()
        }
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

    /// One pad of a pine: needles in a fan, flat underneath.
    private static func needles(_ k: inout Ink, _ cx: Double, _ cy: Double, _ r: Double) {
        k.group([poly(arcPts(cx, cy, r, r * 0.62, from: -90, to: 90, steps: 12))], .slip)
        for a in stride(from: -60.0, through: 60.0, by: 30.0) {
            let t = a * .pi / 180
            k.line([(cx + sin(t) * r * 0.25, cy - 1.5), (cx + sin(t) * r * 0.82, cy - cos(t) * r * 0.5)], 1)
        }
        k.line([(cx - r + 2, cy - 1), (cx + r - 2, cy - 1)], 1, .clay)
    }

    /// The cloth over a doorway: plain, or with something dyed into it.
    static func doorCloth(_ k: inout Ink, _ x: Double, _ top: Double, _ half: Double, _ deep: Double, _ kind: Int) {
        let fill: ThreadColor = kind == 2 ? .slip : kind == 3 ? .glaze : .red
        k.flat(poly([(x - half, top), (x + half, top), (x + half, top + deep), (x - half, top + deep)]), fill)
        for i in 1..<3 { let at = x - half + Double(i) * half * 2 / 3; k.line([(at, top + 2), (at, top + deep - 1)], 1, .clay) }
        if kind > 0 { for i in 0..<3 { k.dot(P(x - half + (Double(i) + 0.5) * half * 2 / 3, top + deep * 0.5), 1.8, .clay) } }
    }

    static func farmhouse(_ look: Look = .plain) -> Drawing {
        let roofs = look.choice(0, of: 4), door = look.choice(1, of: 4)
        var k = Ink()
        k.group([poly([(-36, 0), (-36, -34), (36, -34), (36, 0)])], .clay)
        for x in [-36.0, -14, 14, 36] { k.line([(x, 0), (x, -34)], 1.6) }
        k.line([(-36, -12), (-14, -12)], 1); k.line([(14, -12), (36, -12)], 1)
        // A paper screen, and a cloth over the door.
        for x in [18.0, 22.5, 27, 31.5] { k.line([(x, -14), (x, -31)], 1) }
        for y in [-19.0, -25] { k.line([(15, y), (35, y)], 1) }
        if door == 0 {
            k.flat(poly([(-12, -34), (12, -34), (12, -22), (-12, -22)]), .red)
            k.line([(-4, -33), (-4, -23)], 1, .clay); k.line([(4, -33), (4, -23)], 1, .clay)
        } else {
            doorCloth(&k, 0, -34, 12, 12, door)
        }
        if roofs == 1 {
            // Steep as two hands at prayer, for the snow to slide off.
            k.group([poly([(-48, -30), (-4, -92), (4, -92), (48, -30), (42, -27), (-42, -27)])], .slip)
            for x in stride(from: -36.0, through: 36.0, by: 9.0) { k.line([(x * 0.12, -88), (x, -31)], 1) }
            k.group([poly([(-15, -40), (-15, -56), (0, -68), (15, -56), (15, -40)])], .clay)
            k.line([(-15, -49), (15, -49)], 1); k.line([(0, -66), (0, -41)], 1); k.line([(-7, -60), (-7, -41)], 1); k.line([(7, -60), (7, -41)], 1)
            k.group([cap(-9, -92, 9, -92, 2.4, 2.4)], .clay)
            return k.done()
        }
        if roofs == 2 {
            // Boards held down with stones.
            k.group([poly([(-52, -33), (-30, -54), (30, -54), (52, -33), (48, -29), (-48, -29)])], .slip)
            for (x, y) in [(-40.0, -40.0), (-35.0, -46.0)] { k.line([(x, y), (-x, y)], 1) }
            for (x, y) in [(-34.0, -38.0), (-12, -38), (12, -38), (34, -38), (-22, -47), (0, -47), (22, -47)] { k.group([ell(x, y, 3.4, 2.4)], .clay) }
            k.group([cap(-32, -55, 32, -55, 2.2, 2.2)], .clay)
            return k.done()
        }
        if roofs == 3 {
            // Thatch with a smoke vent, a little roof upon the roof.
            k.group([poly([(-50, -32), (-38, -52), (-22, -64), (22, -64), (38, -52), (50, -32), (44, -29), (-44, -29)])], .slip)
            for x in stride(from: -40.0, through: 40.0, by: 8.0) { k.line([(x * 0.5, -63), (x, -32)], 1) }
            k.group([poly([(-13, -62), (-13, -70), (13, -70), (13, -62)])], .clay)
            for x in [-7.0, 0, 7] { k.line([(x, -63), (x, -69)], 1) }
            k.group([poly([(-22, -69), (-10, -80), (10, -80), (22, -69), (18, -67), (-18, -67)])], .slip)
            for x in [-12.0, -4, 4, 12] { k.line([(x * 0.6, -79), (x, -69)], 1) }
            return k.done()
        }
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

    /// The peach on the sail is Momotaro's; any other ship goes without.
    static func boat(crest: Bool = true, look: Look = .plain) -> Drawing {
        let sail = look.choice(0, of: 4)
        var k = Ink()
        k.line([(4, -8), (4, -84)], 2)
        k.group([poly([(-20, -78), (30, -78), (33, -30), (-23, -30)])], .clay)
        let canvas = [P(-19, -77), P(29, -77), P(32, -31), P(-22, -31)]
        if crest, sail == 1 { k.flat(poly([(-20, -78), (30, -78), (30.6, -71), (-20.5, -71)]), .red); k.flat(poly([(-22.5, -37), (32.5, -37), (33, -30), (-23, -30)]), .red) }
        else if crest, sail == 2 { for x in [-15.0, 24] { k.line([(x, -76), (x - 1, -32)], 5, .slip) } }
        else if crest, sail == 3 { for y in [-73.0, -35] { k.lay(.scales, in: [P(-20, y - 4), P(30, y - 4), P(31, y + 4), P(-21, y + 4)], from: P(0, y), .slip) } }
        else if !crest, sail > 0 {
            // Another master's ship, another sail.
            k.lay([Weave.plain, .waves, .checks, .arrows][sail], in: canvas, from: P(5, -54), sail == 2 ? .red : .slip, size: sail == 2 ? 2 : 1.5)
        } else { for x in [-6.0, 10, 24] { k.line([(x - 1, -78), (x - 2.5, -30)], 1, .slip) } }
        if crest {
            k.flat(ell(5, -55, 8, 7.5), .red); k.flat(poly([(0, -59), (5, -68), (10, -59)]), .red); k.line([(5, -66), (5, -49)], 1, .clay)
        } else if sail == 0 {
            for y in [-66.0, -44] { k.line([(-20, y), (30, y)], 2.4, .red) }
        }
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

    static func farMountain(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        switch look.choice(0, of: 4) {
        case 1:
            // A range of three.
            k.group([poly([(-84, 0), (-58, -40), (-46, -50), (-34, -38), (-22, -20)])], .slip)
            k.group([poly([(84, 0), (62, -30), (50, -42), (36, -30), (22, -14)])], .slip)
            k.group([poly([(-52, 0), (-20, -56), (-4, -84), (10, -80), (28, -50), (56, 0)])], .slip)
            k.group([poly([(-20, -56), (-4, -84), (10, -80), (28, -50), (18, -54), (9, -46), (1, -57), (-8, -48)])], .clay)
            k.group([poly([(-58, -40), (-46, -50), (-34, -38), (-42, -40), (-48, -36)])], .clay)
            k.line([(-26, -34), (-36, -12)], 1); k.line([(24, -36), (36, -10)], 1); k.line([(2, -38), (-2, -12)], 1)
            return k.done().transformed(scale: 1.3, mirrored: false, dx: 0, dy: 0)
        case 2:
            // The same mountain with a belt of cloud.
            var d = farMountain()
            var c = Ink()
            c.group([cap(-58, -38, 8, -38, 5, 5), cap(-30, -48, 34, -48, 4.4, 4.4), cap(6, -30, 66, -30, 4.6, 4.6)], .clay)
            for (x, y) in [(-44.0, -38.0), (20, -48), (50, -30)] { c.line([(x, y), (x + 14, y)], 1, .slip) }
            d.append(c.d.transformed(scale: 1.1, mirrored: false, dx: 0, dy: -6))
            return d
        case 3:
            // More snow on it, and woods about the foot.
            k.group([poly([(-84, 0), (-52, -36), (-24, -74), (-12, -86), (0, -82), (12, -86), (24, -70), (56, -32), (84, 0)])], .slip)
            k.group([poly([(-40, -52), (-24, -74), (-12, -86), (0, -82), (12, -86), (24, -70), (42, -48), (30, -50), (22, -36), (12, -50), (2, -32), (-9, -50), (-18, -38), (-28, -50)])], .clay)
            for x in stride(from: -72.0, through: 72.0, by: 9.0) { k.group([poly([(x - 5, 0), (x, -13 + abs(x) * 0.06), (x + 5, 0)])], .glaze); k.line([(x, -8 + abs(x) * 0.05), (x, -2)], 1, .clay) }
            return k.done().transformed(scale: 1.3, mirrored: false, dx: 0, dy: 0)
        default: break
        }
        k.group([poly([(-84, 0), (-52, -36), (-24, -74), (-14, -84), (-6, -82), (4, -85), (12, -82), (24, -70), (56, -32), (84, 0)])], .slip)
        k.group([poly([(-24, -74), (-14, -84), (-6, -82), (4, -85), (12, -82), (24, -70), (17, -64), (10, -71), (3, -62), (-5, -70), (-12, -61), (-18, -69)])], .clay)
        k.line([(-40, -40), (-58, -14)], 1); k.line([(36, -44), (50, -18)], 1); k.line([(-2, -52), (-6, -24)], 1)
        // Tall enough that its snow stands clear of a farmhouse roof.
        return k.done().transformed(scale: 1.3, mirrored: false, dx: 0, dy: 0)
    }

    // MARK: Sky and ground

    static func moon(_ look: Look = .plain) -> Drawing {
        let drifts = look.choice(0, of: 4)
        var k = Ink()
        k.group([ell(0, -15, 14, 14)], .clay)
        switch drifts {
        case 1: k.group([cap(-24, -20, -2, -20, 2, 2), cap(2, -7, 25, -7, 2.4, 2.4)], .slip)
        case 2: k.group([cap(-21, -5, 21, -5, 2.4, 2.4)], .slip); k.line([(-14, -9.4), (6, -9.4)], 1, .slip)
        case 3: k.group([ell(-15, -7, 6, 3.6), ell(-7, -9, 7, 4.4), ell(2, -6.6, 6, 3.4)], .slip)
        default: k.group([cap(-22, -9, 4, -9, 2.2, 2.2), cap(-8, -13, 20, -13, 2, 2)], .slip)
        }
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

    static func river(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let flow = look.choice(0, of: 3)
        if flow == 1 {
            // Long bends, as on a painted screen.
            for (row, c) in [(0, ThreadColor.glaze), (1, .glaze), (2, .slip)] {
                let y = -2.4 - Double(row) * 6
                var pts: [(Double, Double)] = []
                for i in 0...72 { let x = -108 + Double(i) * 3; pts.append((x, y - 2.6 * sin(x / 22 + Double(row) * 0.9))) }
                k.line(pts, row == 1 ? 1.2 : 2.2, c)
                k.line(pts.map { ($0.0, $0.1 - 2.6) }, 1, .slip)
            }
            return k.done()
        }
        if flow == 2 {
            // Short ripples, one over another.
            k.line([(-108, -1.2), (108, -1.2)], 1.6)
            for row in 0..<4 {
                let y = -4 - Double(row) * 4.2
                for x in stride(from: -100.0 + Double(row % 2) * 13, through: 96.0, by: 26.0) { k.line(arcPts(x, y + 5, 11, 6, from: -62, to: 62, steps: 8), 1.3, row % 2 == 0 ? .glaze : .slip) }
            }
            return k.done()
        }
        for (row, c) in [(0, ThreadColor.glaze), (1, .slip), (2, .glaze), (3, .slip)] {
            var pts: [(Double, Double)] = []
            let y = -2 - Double(row) * 4.5, shift = Double(row) * 13
            for i in 0...72 { let x = -108 + Double(i) * 3; pts.append((x, y - 1.8 * sin((x + shift) / 11))) }
            k.line(pts, row == 0 ? 1.8 : 1.2, c)
        }
        for x in [-70.0, -8, 58] { k.line(arcPts(x, -12, 4.5, 4, from: -150, to: 120, steps: 9), 1.2) }
        return k.done()
    }

    static func sea(_ look: Look = .plain) -> Drawing {
        var k = Ink()
        let swell = look.choice(0, of: 4)
        if swell == 1 || swell == 2 {
            // Scales of water, or a long swell with its foam.
            let span = swell == 1 ? 24.0 : 54.0, rise = swell == 1 ? 10.0 : 9.0
            for row in [1, 0] {
                let base = -2 - Double(row) * 7, shift = Double(row) * span / 2
                if swell == 1 {
                    for x in stride(from: -108 - shift, through: 108.0, by: span) where x > -98 && x < 98 {
                        k.group([poly(arcPts(x, base + 1, span / 2 - 0.6, rise, from: -90, to: 90, steps: 12))], row == 0 ? .slip : .clay)
                        k.line(arcPts(x, base + 1, span * 0.32, rise * 0.62, from: -88, to: 88, steps: 10), 1.2, row == 0 ? .clay : .slip)
                        k.dot(P(x, base - 1), 1.5, row == 0 ? .clay : .slip)
                    }
                } else {
                    var pts: [(Double, Double)] = []
                    for i in 0...108 { let x = -108 + Double(i) * 2; pts.append((x, base - rise * 0.5 - rise * 0.5 * sin((x + shift) * 2 * .pi / span))) }
                    k.group([poly(pts + [(108, 2), (-108, 2)])], row == 0 ? .slip : .clay)
                    k.line(pts.map { ($0.0, $0.1 + 3) }, 1.2, row == 0 ? .clay : .slip)
                    for x in stride(from: -108 + span * 0.25 - shift, through: 104.0, by: span) where x > -100 { for (dx, dy) in [(-4.0, -1.0), (0, -3.6), (4.6, -1.4)] { k.dot(P(x + dx, base - rise + dy), 1.2) } }
                }
            }
            if swell == 1 { k.line([(-108, -0.4), (108, -0.4)], 1.4) }
            return k.done()
        }
        for row in [1, 0] {
            let base = -3 - Double(row) * 9, shift = Double(row) * 14, span = 28.0
            var pts: [(Double, Double)] = []
            for i in 0...108 { let x = -108 + Double(i) * 2; pts.append((x, base - 6.5 * abs(sin((x + shift) * .pi / span)))) }
            var fill = pts; fill.append((108, 2)); fill.append((-108, 2))
            k.group([poly(fill)], row == 0 ? .slip : .clay)
            var x = -112 + span / 2 - shift.truncatingRemainder(dividingBy: span)
            while x < 108 {
                if swell == 3 {
                    // Crests that break into drops.
                    for (dx, dy) in [(-3.0, -8.4), (1, -10.6), (5, -8)] where abs(x + dx) < 105 { k.dot(P(x + dx, base + dy), 1.3, dy < -10 ? .red : .glaze) }
                }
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
    static func ox(_ variant: String?, look: Look = .plain) -> Drawing {
        let mark = look.choice(0, of: 4)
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
        switch mark {
        case 1: k.group([poly([(-16, -43), (4, -43), (6, -27), (-15, -27)])], .red); for x in [-10.0, -4, 2] { k.line([(x, -42), (x, -28)], 1, .clay) }
        case 2: k.line([(32, -24), (35, -18)], 2.4, .clay); k.flat(ell(-20, -26, 5, 4), .clay)
        case 3: for (x, y) in [(22.0, -20.0), (26, -19), (30, -17.4)] { k.dot(P(x, y), 1.6, .red) }; k.line(arcPts(21, -27, 9, 8, from: 110, to: 220, steps: 6), 1.2, .red)
        default: break
        }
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
    static func loom(_ look: Look = .plain) -> Drawing {
        let cloth = look.choice(0, of: 5)
        var k = Ink()
        k.group([cap(-26, 0, -24, -70, 2.6, 2.2), cap(26, 0, 24, -70, 2.6, 2.2)], .slip)
        k.group([cap(-31, -68, 31, -68, 2.6, 2.6), cap(-29, -24, 29, -24, 2.4, 2.4), cap(-29, -6, 29, -6, 2.2, 2.2)], .slip)
        for x in stride(from: -20.0, through: 20.0, by: 3.0) { k.line([(x, -66), (x, -36)], 0.8) }
        // The heddle bar, and the cloth already woven, red, rolled toward the weaver.
        k.group([cap(-22, -48, 22, -48, 1.6, 1.6)], .clay)
        k.group([poly([(-21, -36), (21, -36), (21, -26), (-21, -26)])], .red)
        if cloth == 0 { k.line([(-21, -31), (21, -31)], 1, .clay); return k.done() }
        // What she is weaving tonight, and more of it let down in front.
        k.group([poly([(-21, -35), (21, -35), (21, -9), (-21, -9)])], cloth % 2 == 0 ? .red : .clay)
        k.lay([Weave.plain, .waves, .arrows, .checks, .stripes][cloth], in: [P(-20.6, -34.6), P(20.6, -34.6), P(20.6, -9.4), P(-20.6, -9.4)], from: P(0, -22), cloth % 2 == 0 ? .clay : .red, size: 1.1)
        return k.done()
    }

    /// The bridge of magpies: a line of whole birds in flight, rising and
    /// falling from bank to bank, each wing laid over the next bird's tail.
    static func bridge() -> Drawing {
        var d = Drawing()
        let bird = magpie()
        for i in 0..<6 {
            let x = -80.0 + Double(i) * 32
            let rise = 58 * (1 - (x / 96) * (x / 96))
            d.append(bird.transformed(scale: 0.95, mirrored: false, dx: x, dy: 4 - rise))
        }
        d.anchors["feet"] = Point(0, 0)
        return d
    }

    /// Bamboo with wishes tied to it: strips of paper, red and bare, never written on.
    static func bamboo(look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let wishes = look.choice(0, of: 3)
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
            k.group([poly([(x - 2, y), (x + 2, y), (x + 2, y + 13), (x - 2, y + 13)])], wishes == 0 ? c : wishes == 1 ? (c == .red ? .slip : .red) : (c == .red ? .clay : .glaze))
            if wishes == 2 { k.dot(P(x, y + 16), 1.8, .red) }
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
        var ripple: [(Double, Double)] = []
        for i in stride(from: 0, to: top.count, by: 2) { ripple.append((top[i].0, top[i].1 + 3.5)) }
        k.line(ripple, 0.8, .clay)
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
