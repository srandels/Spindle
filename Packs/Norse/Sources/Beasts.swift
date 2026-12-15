import Foundation
import LoomKit

/// The animals of the later stories, drawn as those in `Things.swift` are:
/// block bodies in one wool, parted by a line, with no shading.
extension Things {
    // MARK: Horses

    /// A horse with its legs where they are asked for.
    private static func steed(_ wool: ThreadColor, mane: ThreadColor, legs: [[(Double, Double)]], near: [[(Double, Double)]]) -> Drawing {
        var k = Wool()
        let edge: ThreadColor = wool == .slip || wool == .clay ? .glaze : .clay
        func leg(_ pts: [(Double, Double)]) {
            k.form([.line(pts.map { P($0.0, $0.1) }, width: 4.4)], wool, edge: edge)
            let foot = pts[pts.count - 1]
            k.form([hoof(foot)], mane, edge: mane == .glaze ? .clay : .glaze)
        }
        legs.forEach(leg)
        k.form([.line([P(-24, -40), P(-33, -32), P(-31, -18), P(-34, -8)], width: 3.2), ell(-32, -25, 3.4, 3.4)], mane)
        k.form([ell(0, -38, 24, 12.5), cap(16, -42, 28, -64, 9.5, 5.5), cap(28, -64, 40, -56, 4.6, 3.0)], wool, edge: edge)
        k.form([poly([(25, -68), (27.5, -75), (30.5, -67)])], wool, edge: edge)
        k.dot(31.5, -62.5, 1, edge)
        for i in 0..<5 { k.line([(15 + Double(i) * 2.6, -50 - Double(i) * 3.4), (10.5 + Double(i) * 2.6, -53 - Double(i) * 3.4)], 1.5, mane) }
        near.forEach(leg)
        return k.done()
    }

    private static func hoof(_ foot: (Double, Double)) -> Shape {
        poly([(foot.0 - 2.6, foot.1 - 1), (foot.0 + 3.4, foot.1 - 1), (foot.0 + 3.8, foot.1 + 2), (foot.0 - 2.6, foot.1 + 2)])
    }

    /// How many hooves a drawing from `steed` has.
    static func hooves(of d: Drawing) -> Int {
        // Each hoof is a four-cornered shape under the body, laid on its own edge.
        d.marks.filter { if case .polygon(let p) = $0.shape { return p.count == 4 } else { return false } }.count / 2
    }

    /// The mare who came out of the wood: undyed, and at a gallop.
    static func mare() -> Drawing {
        steed(.slip, mane: .red, legs: [[(-18, -34), (-31, -22), (-39, -8)], [(16, -34), (32, -28), (42, -16)]],
              near: [[(-13, -32), (-24, -17), (-34, -2)], [(12, -32), (27, -22), (34, -8)]])
    }

    /// Odin's horse. The eight legs go in pairs, as on the stone from Tjängvide.
    static func sleipnir() -> Drawing {
        let far = [(-21.0, -27.0), (-12, -13), (10, 15), (18, 27)], near = [(-16.0, -21.0), (-7, -7), (6, 8), (14, 21)]
        return steed(.glaze, mane: .slip, legs: far.map { [($0.0, -34), (($0.0 + $0.1) / 2 - 2, -18), ($0.1, -4)] },
                     near: near.map { [($0.0, -32), (($0.0 + $0.1) / 2 + 2, -16), ($0.1, -2)] })
    }

    static func foal() -> Drawing { sleipnir().transformed(scale: 0.66, mirrored: false, dx: 0, dy: 0) }

    // MARK: Farm and hearth

    static func goat(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let marks = look.choice(0, of: 4)
        for x in [-15.0, 11.0] { k.form([cap(x, -18, x - 2, -2, 2.2, 1.5)], .slip, edge: .glaze) }
        k.pale([ell(-1, -24, 18, 8.5), cap(13, -28, 21, -42, 6, 4.2), cap(21, -43, 32, -38, 4.2, 2.4), poly([(-17, -28), (-25, -35), (-20, -24)])])
        // Horns swept back, an ear, and the beard.
        k.form([.line([P(20, -46), P(16, -55), P(8, -59), P(3, -57)], width: 2.6)], .glaze)
        k.form([poly([(26, -35), (31, -35), (28, -25)])], .red)
        k.line([(17, -44), (11, -42)], 2, .glaze)
        k.dot(25, -42.5, 1, .glaze)
        for x in [-10.0, 16.0] {
            k.form([cap(x, -18, x + 2, -2, 2.4, 1.6)], .slip, edge: .glaze)
        }
        for x in [-17.0, 9.0, -8.0, 18.0] { k.form([poly([(x - 2.4, -2.5), (x + 2.4, -2.5), (x + 2.8, 0), (x - 2.4, 0)])], .glaze) }
        switch marks {
        case 1: for s in [ell(-8, -26, 5, 3.6, 12), ell(4, -22, 4, 2.6, -10)] { k.flat(s, .clay) }
        case 2: for x in [-11.0, -5, 1, 7] { k.line([(x, -30.4), (x - 1, -18.4)], 1.8, .red) }
        case 3: for (x, y) in [(-12.0, -26.0), (-7, -22), (-3, -28), (2, -23), (7, -27)] { k.dot(x, y, 1.3, .glaze) }
        default: for (x, y) in [(-9.0, -27.0), (-3, -23), (4, -27)] { k.line([(x, y), (x - 1.5, y + 4)], 1, .red) }
        }
        return k.done()
    }

    /// Thor's two goats and his cart: empty, with Thor in it, or with Thor as
    /// a bride and Loki beside him as his maid.
    static func goatCart(_ variant: String?, _ look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let body: ThreadColor = [.red, .glaze][look.choice(1, of: 2)], carving = look.choice(2, of: 3)
        var k = Wool()
        var out = Drawing()
        out.append(goat(look).transformed(scale: 1.02, mirrored: false, dx: 60, dy: 0))
        out.append(goat(look).transformed(scale: 1.02, mirrored: false, dx: 43, dy: 0))
        k.form([cap(-22, -17, 34, -26, 1.4, 1.2)], .red)
        out.append(k.d)
        k = Wool()
        var riders: [(Who, Double)] = []
        if variant == "driven" { riders = [(.thor, -44)] }
        if variant == "bridal" { riders = [(.lokiMaid, -62), (.thorBride, -38)] }
        let drive = Pose(lean: 4, frontThigh: 6, frontKnee: 4, backThigh: -4, backKnee: 2, frontArm: 58, frontElbow: 22, backArm: 26, backElbow: 40)
        for (who, x) in riders {
            let d = Folk.draw(who, pose: drive, holds: nil, rng: &rng).transformed(scale: 0.86, mirrored: false, dx: x, dy: -20)
            out.append(d)
            if who != .lokiMaid, let hand = d.anchors["hand"] { k.line([hand, P(52, -44), P(66, -38)], 1, .glaze) }
        }
        // The body of the cart hides the riders' feet, as on the Oseberg wagon.
        k.form([poly([(-76, -42), (-18, -42), (-23, -18), (-71, -18)])], body)
        k.line([(-74, -37), (-20, -37)], 1.6, .slip)
        switch carving {
        case 1: k.line((0...10).map { (i: Int) -> Point in let px: Double = -71 + Double(i) * 4.8, py: Double = i % 2 == 0 ? -24 : -32; return P(px, py) }, 1.8, .slip)
        case 2: for x in [-65.0, -54, -43, -32] { k.line(arcPts(x, -23, 5, 9, from: -90, to: 90, steps: 8), 1.7, .slip) }
        default:
            for i in 0..<5 {
                let x = -66 + Double(i) * 9.4
                k.form([poly([(x, -32), (x + 3.4, -28), (x, -24), (x - 3.4, -28)])], .slip, edge: .glaze)
            }
        }
        // A solid wheel, studded: never spokes, which would make a cross in a ring.
        k.form([ell(-47, -13.5, 13.5, 13.5)], .glaze)
        k.flat(ell(-47, -13.5, 4, 4), .slip)
        for i in 0..<9 {
            let a = Double(i) * 40 * .pi / 180
            k.dot(-47 + sin(a) * 9.3, -13.5 - cos(a) * 9.3, 1, .slip)
        }
        out.append(k.d)
        out.anchors["feet"] = P(0, 0)
        return out
    }

    static func ox() -> Drawing {
        var k = Wool()
        for x in [-21.0, 15.0] { k.form([cap(x, -20, x - 1, -2, 4, 2.6)], .glaze) }
        k.form([ell(0, -33, 29, 15), ell(19, -38, 13, 13), poly([(26, -48), (41, -46), (49, -31), (44, -26), (30, -29)])], .glaze)
        // The horns are gold.
        k.pale([.line([P(34, -47), P(39, -54), P(47, -57)], width: 2.6)])
        k.pale([.line([P(30, -48), P(30, -57), P(36, -63)], width: 2.6)])
        k.dot(38, -41, 1.2, .slip)
        k.line([(45, -30), (48, -31)], 1.2, .clay)
        k.line([(-28, -38), (-34, -28), (-33, -14)], 2, .glaze)
        k.form([ell(-33, -11, 2.2, 3.6)], .red)
        for x in [-13.0, 23.0] { k.form([cap(x, -22, x + 1, -2, 4.2, 2.8)], .glaze) }
        k.line([(8, -45), (4, -32), (9, -21)], 1, .clay)
        return k.done()
    }

    /// The grey cat at Utgard: very large, its back in an arch. `lifted`, it
    /// is at full stretch, with one paw off the floor.
    static func cat(lifted: Bool) -> Drawing {
        var k = Wool()
        let rise = lifted ? 18.0 : 0.0
        let back = arcPts(0, -26 - rise * 0.4, 25, 18 + rise, from: -100, to: 100, steps: 16)
        // The tail, then the far legs, then the arch of the body.
        k.form([.line([P(-24, -30), P(-35, -36), P(-38, -50), P(-34, -60), P(-29, -62)], width: 4)], .glaze)
        for (x, up) in [(-17.0, 0.0), (16.0, lifted ? 11.0 : 0)] { k.form([cap(x, -27, x + 1, -2 - up, 3.6, 2.6)], .glaze) }
        k.form([.line(back, width: 15)], .glaze)
        for (x, up) in [(-26.0, 0.0), (25.0, 0.0)] { k.form([cap(x, -27, x, -2 - up, 4, 2.8), ell(x + 2.5, -2 - up, 4.2, 2)], .glaze) }
        // The head, low in front, with ears and whiskers.
        let h = P(36, -38 - rise * 0.2)
        k.form([ell(h.x, h.y, 10, 8.6), poly([(h.x - 8, h.y - 5), (h.x - 7, h.y - 15), (h.x - 1, h.y - 7)]), poly([(h.x + 1, h.y - 7), (h.x + 6, h.y - 15), (h.x + 8, h.y - 4)])], .glaze)
        for dx in [-1.0, 5.0] { k.flat(ell(h.x + dx, h.y - 1, 1.9, 1.3), .slip); k.dot(h.x + dx, h.y - 1, 0.6, .glaze) }
        k.form([poly([(h.x + 1, h.y + 2), (h.x + 4, h.y + 2), (h.x + 2.5, h.y + 4)])], .red)
        for dy in [1.5, 4.5] { k.line([(h.x + 8, h.y + dy), (h.x + 16, h.y + dy - 1 + (dy - 3) * 0.8)], 1, .glaze) }
        for i in stride(from: 3, through: 13, by: 2) { k.line([back[i], back[i] + P(0, 6)], 1.4, .slip) }
        return k.done()
    }

    // MARK: The wolf

    /// Fenrir as he came: a cub, all ears and feet.
    static func wolfCub() -> Drawing {
        var k = Wool()
        k.form([.line([P(-14, -18), P(-23, -22), P(-27, -29)], width: 4)], .glaze)
        for x in [-9.0, 9.0] { k.form([cap(x, -12, x - 1, -2, 2.8, 2.2)], .glaze) }
        k.form([ell(0, -16, 15, 7.6), ell(14, -26, 9, 8), poly([(19, -30), (31, -24), (30, -20.5), (18, -19)])], .glaze)
        k.form([poly([(6, -30), (6, -42), (13, -33)])], .glaze)
        k.form([poly([(13, -32), (17, -43), (21, -31)])], .glaze)
        k.flat(ell(18, -27.5, 1.9, 1.7), .slip)
        k.dot(30, -23.5, 1.2, .red)
        for x in [-13.0, 5.0] { k.form([cap(x, -12, x, -2, 3, 2.4), ell(x + 2, -1.8, 4, 1.8)], .glaze) }
        return k.done()
    }

    /// Fenrir grown, higher than a man's shoulder, with his jaws open.
    static func wolf() -> Drawing {
        var k = Wool()
        func leg(_ x: Double, _ knee: Double, _ foot: Double) {
            k.form([.line([P(x, -44), P(knee, -24), P(foot, -4)], width: 7.4), ell(foot + 4, -3, 7, 3)], .glaze)
        }
        k.form([.line([P(-42, -56), P(-60, -50), P(-70, -34), P(-72, -20)], width: 8), poly([(-76, -24), (-68, -24), (-73, -8)])], .glaze)
        leg(-30, -38, -32)
        leg(26, 31, 27)
        // Body and shoulder, the throat, the head.
        k.form([ell(-8, -55, 38, 17, -6), ell(20, -60, 21, 20), cap(26, -66, 42, -80, 15, 12)], .glaze)
        // The jaws, wide, with the tongue between.
        k.form([poly([(44, -70), (58, -64), (75, -60), (74, -55), (54, -57), (40, -62)])], .glaze)
        k.form([poly([(48, -74), (62, -69), (70, -65), (60, -64.5), (48, -67)])], .red)
        k.form([poly([(40, -91), (54, -91), (70, -84), (79, -80), (78, -75), (62, -76), (46, -74)])], .glaze)
        for x in [57.0, 64.0, 71.0] {
            k.pale([poly([(x, -75.5), (x + 4, -75.5), (x + 2, -70.5)])])
            k.pale([poly([(x - 1, -59.5), (x + 3, -59), (x + 1, -63.5)])])
        }
        k.form([poly([(30, -87), (28, -106), (40, -92)])], .glaze)
        k.form([poly([(39, -91), (42, -108), (50, -91)])], .glaze)
        k.pale([ell(53, -85, 3.4, 2, 12)])
        k.dot(54, -85, 1, .glaze)
        // Hackles.
        for i in 0..<7 {
            let x = -34 + Double(i) * 9
            k.form([poly([(x, -69 - Double(i) * 1.3), (x - 6, -78 - Double(i) * 1.6), (x + 6, -71 - Double(i) * 1.3)])], .glaze)
        }
        leg(-20, -26, -18)
        leg(14, 18, 12)
        for (x, y) in [(-18.0, -56.0), (-8, -62), (0, -52), (12, -58)] { k.line([(x, y), (x - 4, y + 5)], 1.2, .clay) }
        var out = k.done()
        out.anchors["mouth"] = P(66, -69)
        // Big enough that his jaws are where a man's hand comes.
        return out.transformed(scale: 1.08, mirrored: false, dx: 0, dy: 0)
    }

    /// Fenrir lying down, the ribbon about his feet and made fast to a stone.
    static func wolfBound() -> Drawing {
        var k = Wool()
        // The stone he is tied to, driven into the ground.
        k.form([poly([(-82, 0), (-80, -22), (-70, -31), (-58, -26), (-54, 0)])], .red)
        k.line([(-72, -26), (-70, -12), (-74, -2)], 1, .clay)
        k.form([.line([P(-40, -14), P(-50, -6), P(-60, -4)], width: 7)], .glaze)
        k.form([ell(-8, -21, 38, 17), ell(22, -26, 20, 17), cap(30, -30, 46, -34, 13, 10)], .glaze)
        // His legs, drawn together in front of him.
        k.form([cap(12, -9, 52, -5, 5, 3.6), ell(56, -4, 6, 3.2)], .glaze)
        k.form([cap(-26, -10, 4, -5, 6, 3.6), ell(8, -4, 6, 3.2)], .glaze)
        // His head up, his mouth shut.
        k.form([ell(47, -41, 12, 10), poly([(50, -49), (66, -42), (78, -38), (77, -32), (60, -32), (48, -33)])], .glaze)
        k.form([poly([(36, -46), (33, -62), (45, -50)])], .glaze)
        k.form([poly([(44, -49), (47, -64), (54, -48)])], .glaze)
        k.pale([ell(57, -42, 3, 1.6, 14)])
        k.line([(62, -35), (75, -35.5)], 1, .clay)
        for i in 0..<6 { let x = -38 + Double(i) * 9; k.form([poly([(x, -33), (x - 6, -41), (x + 5, -36)])], .glaze) }
        // Gleipnir, round and round, and away to the stone.
        for (x, y, r) in [(30.0, -7.0, 6.5), (36, -6.6, 6.2), (-8, -8, 7.0), (-2, -7.2, 6.4)] { k.pale([.line([P(x - 1, y - r), P(x + 1, y + r)], width: 2.2)]) }
        k.pale([.line([P(30, -13), P(8, -17), P(-8, -15), P(-34, -10), P(-56, -17), P(-68, -17)], width: 1.8)])
        return k.done()
    }

    // MARK: Serpents and birds of the water

    /// The Midgard Serpent, his head up out of the sea: the same beast as the
    /// cloth's own border, band and pellets and all.
    static func midgardSerpent(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let skin = look.choice(0, of: 3)
        func band(_ pts: [Point], _ w: Double) {
            k.form([.line(pts, width: w)], .clay)
            k.flat(.line(pts, width: w), .glaze)
            k.flat(.line(pts, width: w - 3.4), .red)
            for i in stride(from: 2, to: pts.count - 1, by: skin == 0 ? 3 : 2) {
                guard skin > 0 else { k.dot(pts[i], 1.5, .slip); continue }
                // Rungs across him, or scales.
                let d = pts[i + 1] - pts[i - 1], n = (d.x * d.x + d.y * d.y).squareRoot(), side = P(-d.y / n, d.x / n) * (w / 2 - 2.4), ahead = P(d.x / n, d.y / n) * 2.6
                k.line(skin == 1 ? [pts[i] + side, pts[i] - side] : [pts[i] + side, pts[i] + ahead, pts[i] - side], 1.5, .slip)
            }
        }
        // Two loops of him, far off, and then the neck.
        band(arcPts(-76, 2, 15, 21, from: -90, to: 90, steps: 12), 10)
        band(arcPts(-37, 2, 19, 34, from: -90, to: 90, steps: 14), 12)
        let neck = (0...18).map { i -> Point in
            let t = Double(i) / 18
            return P(6 + 18 * sin(t * 2.9), 2 - 76 * t)
        }
        band(neck, 15)
        // The head, turned up at the nose, with an almond eye and a lappet.
        let o = P(12, -78)
        func q(_ x: Double, _ y: Double) -> (Double, Double) { (o.x + x, o.y + y) }
        k.form([.line([P(o.x + 2, o.y - 10), P(o.x - 9, o.y - 18), P(o.x - 20, o.y - 18), P(o.x - 24, o.y - 12)], width: 3.4)], .glaze)
        let skull = [ell(o.x + 8, o.y - 3, 16, 12), poly([q(14, -14), q(36, -12), q(47, -17), q(46, -7), q(36, -2), q(16, 0)])]
        let jaw = [poly([q(8, 4), q(32, 10), q(40, 17), q(30, 18), q(6, 12)])]
        k.form(jaw + skull, .glaze)
        for s in jaw + skull { k.flat(SerpentDrawing.grown(s, by: -2), .red) }
        k.form([poly([q(18, 3), q(34, 4), q(44, 8), q(34, 8)])], .slip, edge: .glaze)
        k.pale([ell(o.x + 12, o.y - 6, 5.4, 3.4, -10)])
        k.dot(o.x + 13.5, o.y - 6, 1.6, .glaze)
        return k.done().transformed(scale: 1, mirrored: false, dx: 0, dy: -3)
    }

    /// The Serpent at the bottom of the sea with his eyes shut, lying around
    /// in a ring with the tip of his tail in his mouth.
    static func serpentAsleep(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let skin = look.choice(0, of: 3)
        // The sea over him.
        for i in -5...5 {
            let x = Double(i) * 15.4
            k.line(arcPts(x, -86, 7.5, 6, from: -100, to: 80, steps: 8) + [P(x + 4.5, -88), P(x + 2.5, -89.5)], 1.7, .glaze)
        }
        let ring = arcPts(0, -36, 70, 29, from: 128, to: 452, steps: 60)
        func r(_ i: Int) -> Double { i > 44 ? max(1.8, 7 - Double(i - 44) * 0.36) : 7 }
        for i in 0..<60 { k.flat(cap(ring[i], ring[i + 1], r(i), r(i + 1)), .glaze) }
        for i in 0..<60 where r(i) > 2.4 { k.flat(cap(ring[i], ring[i + 1], r(i) - 1.7, max(0.6, r(i + 1) - 1.7)), .red) }
        for i in stride(from: 3, to: 52, by: skin == 0 ? 3 : 2) {
            // The same skin as when he is awake.
            guard skin > 0 else { k.dot(ring[i], 1.4, .slip); continue }
            let d = ring[i + 1] - ring[i - 1], n = (d.x * d.x + d.y * d.y).squareRoot(), side = P(-d.y / n, d.x / n) * max(1, r(i) - 2.4), ahead = P(d.x / n, d.y / n) * 2.4
            k.line(skin == 1 ? [ring[i] + side, ring[i] - side] : [ring[i] + side, ring[i] + ahead, ring[i] - side], 1.4, .slip)
        }
        // The head, laid along the ring, its lips closed on the tail.
        let o = ring[0]
        func q(_ x: Double, _ y: Double) -> (Double, Double) { (o.x + (x * 0.62 + y * 0.78), o.y + (-x * 0.78 + y * 0.62)) }
        k.form([.line([q(2, -9), q(-6, -15), q(-14, -14)].map { P($0.0, $0.1) }, width: 3)], .glaze)
        let c = q(6, 0)
        let skull = [ell(c.0, c.1, 13, 9.5, -52), poly([q(10, -9), q(25, -6), q(31, -9), q(30, -1), q(22, 1), q(10, 2)]), poly([q(8, 3), q(22, 4), q(27, 8), q(20, 10), q(6, 9)])]
        k.form(skull, .glaze)
        for s in skull { k.flat(SerpentDrawing.grown(s, by: -1.9), .red) }
        k.line([q(4, -4), q(8, -2.4), q(12, -4)], 1.6, .slip)
        // Weed and a small fish, to show where he is.
        for (x, h) in [(-22.0, 20.0), (-14, 27), (18, 23)] { k.line([P(x, 0), P(x + 3, -h * 0.35), P(x - 1, -h * 0.7), P(x + 2, -h)], 1.8, .glaze) }
        k.form([ell(2, -44, 7, 3), poly([(-4, -44), (-9, -47.5), (-9, -40.5)])], .slip, edge: .glaze)
        k.line([(-90, 0.5), (90, 0.5)], 1, .glaze)
        return k.done()
    }

    /// A small snake, going quickly.
    static func snake() -> Drawing {
        var k = Wool()
        let pts = (0...30).map { i -> Point in P(-34 + Double(i) * 2.2, -6 + 4.5 * sin(Double(i) * 0.62)) }
        for i in 0..<30 { let r = min(2.6, 0.8 + Double(i) * 0.2); k.flat(cap(pts[i], pts[i + 1], r + 1, r + 1), .clay) }
        for i in 0..<30 { let r = min(2.6, 0.8 + Double(i) * 0.2); k.flat(cap(pts[i], pts[i + 1], r, r), .glaze) }
        for i in stride(from: 6, to: 30, by: 4) { k.dot(pts[i], 1, .slip) }
        let h = pts[30]
        k.form([ell(h.x + 3, h.y - 1, 6, 3.8, -8)], .glaze)
        k.dot(h.x + 4.5, h.y - 2, 1, .slip)
        k.line([(h.x + 9, h.y - 1), (h.x + 14, h.y - 2.5)], 1, .red)
        return k.done()
    }

    static func swan() -> Drawing {
        var k = Wool()
        k.pale([.line([P(14, -12), P(21, -22), P(17, -34), P(22, -42), P(28, -41)], width: 5), ell(0, -10, 20, 9), poly([(-14, -14), (-28, -20), (-19, -6)])], .clay)
        k.pale([ell(-4, -12, 13, 5.5, -8)], .clay)
        k.line([(-12, -10), (4, -12)], 1, .glaze)
        k.form([poly([(29, -43.5), (37, -39), (29, -38.5)])], .red)
        k.dot(26.5, -42, 1, .glaze)
        return k.done()
    }

    static func gull() -> Drawing {
        var k = Wool()
        k.pale([poly([(2, -9), (9, -10), (20, -25), (10, -20)])], .clay)
        k.pale([ell(0, -8, 11, 4, -8), ell(10, -10.5, 4, 3.4), poly([(-9, -7.5), (-19, -5), (-18, -10)])], .clay)
        k.form([poly([(13, -12), (19, -9.5), (13, -8.5)])], .red)
        k.dot(11, -11.2, 0.9, .glaze)
        k.pale([poly([(-5, -9.5), (5, -10.5), (-4, -21), (-18, -27), (-12, -17)])], .clay)
        k.form([poly([(-9, -21), (-18, -27), (-13, -19)])], .glaze)
        return k.done()
    }
}
