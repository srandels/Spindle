import Foundation
import LoomKit

/// The places and things of the later stories.
extension Things {
    // MARK: Asgard

    /// Laid stone, course by course.
    private static func courses(_ k: inout Wool, _ x0: Double, _ x1: Double, _ top: Double) {
        k.form([poly([(x0, 0), (x1, 0), (x1, top), (x0, top)])], .glaze)
        for (row, y) in stride(from: -8.0, through: top, by: -8).enumerated() {
            if y > top { k.line([(x0, y), (x1, y)], 1, .clay) }
            for x in stride(from: x0 + (row % 2 == 0 ? 8 : 16), to: x1, by: 16) { k.line([(x, y), (x, y + 8)], 1, .clay) }
        }
    }

    /// The wall with its gateway still open: stepped at one end, with a
    /// ladder against it.
    static func halfWall() -> Drawing {
        var k = Wool()
        courses(&k, -46, -10, -48)
        courses(&k, 14, 30, -40)
        courses(&k, 30, 46, -24)
        k.form([poly([(-49, -48), (-8, -48), (-8, -52), (-49, -52)])], .red)
        for x in [36.0, 44.0] { k.form([cap(x - 6, 0, x - 12, -52, 1.1, 1.1)], .slip, edge: .glaze) }
        for i in 0..<6 { let y = -6 - Double(i) * 8; k.line([(30 + y * 0.1, y), (38 + y * 0.1, y)], 1.6, .slip) }
        return k.done()
    }

    /// Great stones on a sledge.
    static func stoneSledge() -> Drawing {
        var k = Wool()
        k.form([poly([(-27, -8), (-25, -27), (-4, -29), (-2, -8)])], .glaze)
        k.form([poly([(0, -8), (1, -24), (23, -25), (25, -8)])], .glaze)
        k.form([poly([(-15, -29), (-12, -45), (12, -46), (15, -28)])], .red)
        k.line([(-20, -20), (-14, -14)], 1, .clay)
        k.line([(9, -18), (16, -14)], 1, .clay)
        k.form([.line([P(-32, -5), P(30, -5), P(38, -9), P(41, -16)], width: 3.4)], .slip, edge: .glaze)
        for x in [-22.0, 18.0] { k.form([cap(x, -4, x, -1, 1.8, 1.8)], .slip, edge: .glaze) }
        k.line([(-34, 0), (34, 0)], 1.6, .glaze)
        return k.done()
    }

    /// A woven curtain, and the bare feet of those who stand behind it.
    static func curtain(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let wool: ThreadColor = [.red, .glaze, .slip][look.choice(0, of: 3)], design = look.choice(1, of: 4), bright: ThreadColor = wool == .slip ? .red : .slip
        for i in 0..<4 {
            let x = -42 + Double(i) * 26
            for dx in [0.0, 9.0] {
                k.pale([cap(x + dx, -24, x + dx, -4, 3, 2.2), cap(x + dx, -2.8, x + dx + 7, -2, 2.3, 1.5)], i == 2 ? .slip : .clay)
            }
        }
        k.form([poly([(-54, -94), (54, -94), (54, -17), (-54, -17)])], wool, edge: rim(wool))
        k.form([cap(-60, -95, 60, -95, 1.8, 1.8)], .glaze)
        for x in [-60.0, 60.0] { k.form([ell(x, -95, 3.4, 3.4)], .slip, edge: .glaze) }
        for y in [-87.0, -24.0] { k.line([(-53, y), (53, y)], 2, bright) }
        let hanging = [P(-52, -84), P(52, -84), P(52, -27), P(-52, -27)]
        switch design {
        case 1:
            for y in [-74.0, -55, -36] { k.line((0...26).map { (i: Int) -> Point in let px: Double = -52 + Double(i) * 4, up: Double = i % 2 == 0 ? 4.4 : -4.4; return P(px, y + up) }, 2.4, y == -55 ? (wool == .glaze ? .clay : .glaze) : bright) }
        case 2: k.work(.bars, in: hanging, origin: P(0, -56), up: P(0, -1), bright)
        case 3:
            // A row of ships, and waves under them.
            for x in [-36.0, 0, 36] {
                k.line([P(x - 13, -58), P(x - 10, -51), P(x - 5, -48), P(x + 5, -48), P(x + 10, -51), P(x + 13, -58)], 2.4, bright)
                k.line([(x, -49), (x, -74)], 1.4, bright)
                k.flat(poly([(x - 8, -74), (x + 8, -74), (x + 9, -57), (x - 9, -57)]), bright)
            }
            k.line((0...52).map { P(-52 + Double($0) * 2, -36 + 2.4 * sin(Double($0) * 0.8)) }, 1.8, bright)
        default:
            for row in 0..<3 {
                for i in 0..<5 {
                    let x = -42 + Double(i) * 21, y = -74 + Double(row) * 18
                    let c: ThreadColor = row == 1 ? (wool == .glaze ? .red : .glaze) : bright
                    k.form([poly([(x, y - 6), (x + 6, y), (x, y + 6), (x - 6, y)])], c, edge: rim(c))
                }
            }
        }
        return k.done()
    }

    // MARK: Giants' country

    /// Utgard: higher than the cloth can show, with a barred gate.
    static func castle() -> Drawing {
        var k = Wool()
        courses(&k, -46, 46, -88)
        for x in [-46.0, 30.0] { courses(&k, x, x + 16, -112) }
        for x in stride(from: -26.0, through: 18, by: 14.5) { k.form([poly([(x, -88), (x + 8, -88), (x + 8, -96), (x, -96)])], .glaze) }
        for x in [-47.0, 29.0] { k.form([poly([(x - 1, -112), (x + 19, -112), (x + 9, -124)])], .red) }
        k.form([poly([(-18, 0), (18, 0), (18, -52), (0, -66), (-18, -52)])], .red)
        k.pale([poly([(-14, 0), (14, 0), (14, -50), (0, -61), (-14, -50)])], .clay)
        for x in stride(from: -10.0, through: 10, by: 5) { k.line([(x, 0), (x, -52)], 1.6, .glaze) }
        for y in [-16.0, -34.0] { k.line([(-14, y), (14, y)], 1.6, .glaze) }
        return k.done()
    }

    /// Skrymir's glove, lying on its side: four fingers one way, a thumb up.
    static func glove() -> Drawing {
        var k = Wool()
        // The thumb stands up from the top, then the palm, then the fingers.
        k.form([cap(8, -42, 26, -72, 13, 10)], .red)
        k.form([poly([(-52, -2), (-52, -58), (14, -56), (22, -2)])], .red)
        for i in 0..<4 {
            let y = -9 - Double(i) * 13.4
            k.form([cap(16, y, 62 - abs(Double(i) - 1.4) * 5, y, 7.2, 6.2)], .red)
        }
        k.line([(14, -50), (14, -4)], 4, .red)
        // The cuff, where they went in.
        k.pale([poly([(-62, 0), (-62, -64), (-50, -62), (-50, 0)])])
        k.form([poly([(-61, 0), (-61, -34), (-55, -42), (-50, -34), (-50, 0)])], .glaze)
        for i in 0..<3 { k.line([(-42 + Double(i) * 15, -48), (-38 + Double(i) * 15, -10)], 1.2, .slip) }
        return k.done()
    }

    /// Skrymir asleep on his back, with a hand on his belly.
    static func sleepingGiant() -> Drawing {
        // The same man as stands elsewhere, laid down: so he is drawn standing,
        // and turned a quarter round.
        let pose = Pose(lean: 0, frontThigh: 5, frontKnee: 2, backThigh: -4, backKnee: 2, frontArm: -24, frontElbow: 62, backArm: -20, backElbow: 50, headTilt: -8)
        var rng = SeededRandom(seed: 1)
        var upright = Folk.draw(.skrymir, pose: pose, holds: nil, rng: &rng)
        if let head = upright.anchors["head"] {
            // His eyes are shut.
            upright.add(.ellipse(center: head + P(3, -1.5), rx: 2.8, ry: 2.8, rotation: 0), .glaze)
            upright.add(.line([head + P(3.4, -3.4), head + P(3.4, 1.4)], width: 1), .clay)
        }
        let lying = onItsBack(upright)
        guard let b = lying.bounds else { return lying }
        var out = lying.transformed(scale: 1.3, mirrored: false, dx: -(b.minX + b.maxX) * 0.65, dy: -b.maxY * 1.3)
        out.anchors["feet"] = P(0, 0)
        return out
    }

    /// The same drawing a quarter turn anticlockwise: what faced right now looks up.
    private static func onItsBack(_ d: Drawing) -> Drawing {
        func turn(_ p: Point) -> Point { P(p.y, -p.x) }
        var out = Drawing()
        for mark in d.marks {
            switch mark.shape {
            case .polygon(let pts): out.add(.polygon(pts.map(turn)), mark.color)
            case .line(let pts, let width): out.add(.line(pts.map(turn), width: width), mark.color)
            case .capsule(let a, let b, let r0, let r1): out.add(.capsule(from: turn(a), to: turn(b), r0: r0, r1: r1), mark.color)
            case .ellipse(let c, let rx, let ry, let rot): out.add(.ellipse(center: turn(c), rx: rx, ry: ry, rotation: rot - 90), mark.color)
            }
        }
        return out
    }

    /// An oak, broad in the crown, with acorns.
    static func oak(_ look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        let leafy = look.choice(0, of: 3)
        k.form([poly([(-7, 0), (7, 0), (5, -58), (-5, -58)]), poly([(-16, 0), (16, 0), (5, -13), (-5, -13)])], .glaze)
        for (x, y) in [(-27.0, -66.0), (27, -67), (-14, -80), (15, -82)] { k.form([cap(0, -44, x, y, 3.4, 2)], .glaze) }
        for (x, y, r) in [(-30.0, -72.0, 13.0), (30, -73, 13), (-16, -90, 14), (16, -92, 14), (0, -104, 12), (0, -78, 14)] {
            k.form([ell(x + rng.double(in: -1.5...1.5), y, r, r * 0.86)], .glaze)
        }
        if leafy > 0 {
            // Its leaves picked out, in the wool of the season.
            for (x, y) in [(-38.0, -76.0), (-25, -78), (-10, -84), (-13, -98), (8, -86), (10, -101), (24, -86), (38, -76), (25, -66), (-6, -108), (-24, -66)] {
                k.line([P(x - 2.4, y + 1.6), P(x, y - 1.6), P(x + 2.4, y + 1.6)], 1.3, leafy == 1 ? .clay : .slip)
            }
        }
        for (x, y) in [(-32.0, -70.0), (-20, -90), (2, -76), (18, -94), (32, -72), (2, -105)] {
            k.form([ell(x, y + 2, 2.4, 3.2)], .slip, edge: .clay)
            k.flat(ell(x, y - 0.6, 2.6, 1.3), .red)
        }
        return k.done()
    }

    static func pine(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let kind = look.choice(0, of: 3)
        k.form([poly([(-3, 0), (3, 0), (2, -24), (-2, -24)])], .red)
        for (y, w) in [(-14.0, 25.0), (-36, 21), (-57, 16), (-76, 11)] {
            k.form([poly([(-w, y), (-w * 0.5, y - 4), (0, y), (w * 0.5, y - 4), (w, y), (0, y - 32)])], .glaze)
        }
        switch kind {
        case 1:
            // Cones hung along the boughs.
            for (x, y) in [(-17.0, -17.0), (16, -18), (-13, -39), (13, -39), (-8, -60), (9, -60), (0, -24), (1, -46)] { k.form([ell(x, y, 1.4, 2.8)], .red, edge: .clay) }
        case 2:
            // Snow lying on them.
            for (y, w) in [(-14.0, 25.0), (-36, 21), (-57, 16), (-76, 11)] { for s in [-1.0, 1] { k.line([(s * w * 0.8, y - 5), (s * w * 0.3, y - 19)], 2, .clay) } }
        default:
            k.line([(-14, -18), (-4, -32)], 1, .clay)
            k.line([(12, -40), (3, -53)], 1, .clay)
        }
        return k.done()
    }

    /// The long trough, heaped with meat.
    static func trough() -> Drawing {
        var k = Wool()
        for (i, x) in stride(from: -30.0, through: 30, by: 12).enumerated() {
            k.form([ell(x, -27 - Double(i % 2) * 3, 8, 6.5)], .red)
            k.pale([cap(x + 3, -31, x + 9, -40, 1.4, 1.4), ell(x + 10, -41, 2.2, 2.2)], .clay)
        }
        k.pale([poly([(-46, -25), (46, -25), (38, -8), (-38, -8)])])
        k.line([(-42, -17), (42, -17)], 1, .glaze)
        for x in [-28.0, 28.0] { k.form([poly([(x - 4, -8), (x + 4, -8), (x + 6, 0), (x - 6, 0)])], .glaze) }
        return k.done()
    }

    /// A table laid for giants: salmon, loaves and a tub of mead.
    static func feastTable(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let laid = look.choice(0, of: 3)
        for x in [-36.0, 36.0] { k.form([poly([(x - 3, 0), (x + 3, 0), (x + 2, -27), (x - 2, -27)])], .glaze) }
        k.form([poly([(-46, -27), (46, -27), (46, -32), (-46, -32)])], .glaze)
        if laid > 0 {
            // A cloth on it tonight.
            let cloth = [P(-40, -32), P(40, -32), P(39, -20), P(-39, -20)], c: ThreadColor = laid == 1 ? .clay : .slip
            k.cut([.polygon(cloth)], c, edge: .glaze)
            k.line((0...26).map { (i: Int) -> Point in let px: Double = -39 + Double(i) * 3, py: Double = i % 2 == 0 ? -23 : -27; return P(px, py) }, 1.2, .red)
        }
        // Two salmon on a board.
        for (x, y) in [(-27.0, -37.0), (-21, -44)] {
            k.form([ell(x, y, 13, 4), poly([(x - 11, y), (x - 19, y - 5), (x - 19, y + 5)])], .red)
            k.dot(x + 8, y - 1, 1, .slip)
            k.line([(x - 4, y - 3), (x - 2, y + 3)], 1, .clay)
        }
        k.pale([ell(4, -36, 8, 5)])
        k.line([(1, -39), (4, -34)], 1, .glaze)
        k.form([poly([(18, -32), (40, -32), (42, -52), (16, -52)])], .glaze)
        for y in [-37.0, -47.0] { k.line([(17, y), (41, y)], 1.6, .slip) }
        k.pale([ell(29, -53, 11, 3)])
        return k.done()
    }

    // MARK: The mead and the wells

    /// Mimir's well. `eye`, with what Odin left in it.
    static func well(eye: Bool) -> Drawing {
        var k = Wool()
        // The water, seen over the rim, and the ring of stones.
        k.pale([ell(0, -27, 29, 11)])
        k.flat(ell(0, -26, 26, 8.6), .glaze)
        for (x, y, w) in [(-12.0, -30.0, 8.0), (9, -23, 9), (14, -31, 5)] where !eye { k.line([(x - w / 2, y), (x + w / 2, y)], 1, .clay) }
        if eye {
            k.flat(ell(0, -26.5, 12, 5.6), .clay)
            k.flat(ell(0, -26.5, 4.6, 4.8), .slip)
            k.flat(ell(0, -26.5, 2, 2.4), .glaze)
            for x in [-19.0, 19.0] { k.line([(x - 3, -26), (x + 3, -26)], 1, .clay) }
        }
        k.form([.polygon(arcPts(0, -24, 31, 10, from: 270, to: 90, steps: 14) + [P(27, 0), P(-27, 0)])], .red)
        k.line([(-29, -8), (29, -8)], 1, .clay)
        for (x, y) in [(-18.0, -17.0), (0, -14), (18, -17)] { k.line([(x, y + 1), (x, -8)], 1, .clay) }
        for x in [-10.0, 10.0] { k.line([(x, -8), (x, 0)], 1, .clay) }
        return k.done()
    }

    /// The three that hold the mead: two vats, and a kettle between them.
    static func vats(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let pair: [ThreadColor] = [[.red, .glaze], [.glaze, .red], [.red, .red]][look.choice(0, of: 3)], crossed = look.choice(1, of: 2) == 1
        for x in [-31.0, 31.0] {
            k.pale([ell(x, -38, 15, 4.5)])
            k.form([poly([(x - 16, -37), (x + 16, -37), (x + 13, 0), (x - 13, 0)])], x < 0 ? pair[0] : pair[1])
            for y in [-30.0, -9.0] { k.line([(x - 14.5, y), (x + 14.5, y)], 2, .slip) }
            if crossed {
                k.line((0...8).map { (i: Int) -> Point in let px: Double = x - 12 + Double(i) * 3, py: Double = i % 2 == 0 ? -24 : -15; return P(px, py) }, 1.5, .slip)
            } else {
                for dx in [-6.0, 6.0] { k.line([(x + dx, -27), (x + dx * 0.9, -12)], 1, .clay) }
            }
        }
        k.form([.line(arcPts(0, -24, 13, 17, from: -80, to: 80, steps: 10), width: 2)], .glaze)
        k.pale([ell(0, -24, 13, 4)])
        k.form([poly([(-14, -23), (14, -23), (13, -10), (6, -4), (-6, -4), (-13, -10)])], .glaze)
        for x in [-8.0, 8.0] { k.form([cap(x, -5, x * 1.2, -1, 1.6, 1.4)], .glaze) }
        return k.done()
    }

    /// The mountain where the mead was hidden, with a small round hole in it.
    static func cliff() -> Drawing {
        var k = Wool()
        k.form([poly([(-34, 0), (-31, -38), (-24, -58), (-21, -98), (-4, -117), (12, -106), (21, -78), (33, -50), (36, 0)])], .glaze)
        for (a, z) in [((-16.0, -66.0), (-6.0, -48.0)), ((8, -100), (6, -86)), ((14, -60), (24, -42)), ((-26, -32), (-16, -20)), ((10, -24), (20, -8))] { k.line([a, z], 1, .clay) }
        k.form([ell(-3, -82, 5, 5)], .slip, edge: .clay)
        k.flat(ell(-3, -82, 3, 3), .clay)
        return k.done()
    }

    // MARK: At sea

    /// Hymir's boat: empty, or rowed by Hymir and the boy, or with Thor
    /// hauling on his line and Hymir well back in the bow.
    static func fishingBoat(_ variant: String?, _ look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        let hull: ThreadColor = [.red, .glaze, .slip][look.choice(0, of: 3)], strake: ThreadColor = hull == .slip ? .red : .slip
        var out = Drawing()
        var k = Wool()
        let row = Pose(lean: 12, frontThigh: 80, frontKnee: 70, backThigh: 76, backKnee: 78, frontArm: 62, frontElbow: 18, backArm: 46, backElbow: 24, hipDrop: 0.5)
        if variant == "rowed" {
            out.append(Folk.draw(.hymir, pose: row, holds: nil, rng: &rng).transformed(scale: 0.78, mirrored: false, dx: -42, dy: -2))
            out.append(Folk.draw(.thorLad, pose: row, holds: nil, rng: &rng).transformed(scale: 0.95, mirrored: false, dx: 18, dy: -5))
        }
        if variant == "hauling" {
            let back = Pose(lean: -6, frontThigh: 74, frontKnee: 84, backThigh: 70, backKnee: 88, frontArm: 66, frontElbow: 74, backArm: 40, backElbow: 92, hipDrop: 0.5)
            out.append(Folk.draw(.hymir, pose: back, holds: nil, rng: &rng).transformed(scale: 0.72, mirrored: false, dx: -44, dy: -4))
            let pull = Pose(lean: -16, frontThigh: 30, frontKnee: 6, backThigh: -8, backKnee: 22, frontArm: 70, frontElbow: 14, backArm: 58, backElbow: 34)
            let thor = Folk.draw(.thor, pose: pull, holds: nil, rng: &rng).transformed(scale: 0.88, mirrored: false, dx: 16, dy: -6)
            out.append(thor)
            if let hand = thor.anchors["hand"] { k.line([hand, P(62, hand.y + 12), P(84, -2)], 1.4, .glaze) }
        }
        // The hull, with a lap of planks, and the oars over it.
        k.form([poly([(-72, -33), (-64, -12), (-46, 0), (44, 0), (62, -12), (72, -33), (60, -23), (40, -19), (-40, -19), (-60, -23)])], hull, edge: rim(hull))
        k.line([(-62, -15), (-44, -10), (42, -10), (60, -15)], 1.2, strake)
        if look.choice(1, of: 2) == 1 { for i in 0..<9 { k.dot(-40 + Double(i) * 10, -15, 1.4, strake) } }
        for s in [-1.0, 1.0] { k.form([ell(s * 72, -35, 3.2, 3.2)], .slip, edge: .glaze) }
        if variant != "hauling" {
            for x in [-22.0, 34.0] { k.form([cap(x, -30, x - 22, 2, 1.2, 1.2), ell(x - 24, 3, 3, 5.4, 36)], .slip, edge: .glaze) }
        }
        out.append(k.d)
        var lifted = out.transformed(scale: 1, mirrored: false, dx: 0, dy: -3)
        lifted.anchors["feet"] = P(0, 0)
        return lifted
    }

    // MARK: Ground

    /// Snow on the ground, and snow falling.
    static func snow(rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        let drift = (0...22).map { i in P(-110 + Double(i) * 10, -1.5 - 2.5 * sin(Double(i) * 0.9)) }
        k.line(drift, 1.6, .glaze)
        for i in 0..<26 {
            let x = -106 + Double(i % 13) * 17.5 + rng.double(in: -6...6), y = -24 - Double(i / 13) * 46 - rng.double(in: 0...36)
            k.dot(x, y, 1.1, .glaze)
        }
        return k.done()
    }

    /// A meadow at haymaking: cut swathes, and a haycock here and there.
    static func hay(rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        for x in [-78.0, 4.0, 82.0] {
            let c = x + rng.double(in: -8...8)
            k.pale([poly([(c - 15, 0), (c - 11, -13), (c, -21), (c + 11, -13), (c + 15, 0)])])
            for dx in [-7.0, 0, 7] { k.line([(c + dx, -2), (c + dx * 0.5, -13)], 1, .red) }
        }
        for i in -9...9 { let x = Double(i) * 11.5; k.line([(x, 1), (x + 5, -4)], 1.3, .glaze) }
        k.line([(-110, 1), (110, 1)], 1, .glaze)
        return k.done()
    }
}
