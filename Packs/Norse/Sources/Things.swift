import Foundation
import LoomKit

/// Animals, places and things. Animals are block bodies in one wool on hooked
/// legs, as the weavings have them; the ship and the horse follow the Gotland
/// picture stones; the hall is a long house with a bowed roof.
enum Things {
    // MARK: Animals

    /// A raven on the wing.
    static func raven() -> Drawing {
        var k = Wool()
        k.form([ell(0, -7, 9, 4, -8), ell(9, -10, 4.2, 3.6), poly([(12, -11.5), (19, -9.5), (12, -8)]),
                poly([(-7, -7), (-18, -3), (-17, -9)]), poly([(-4, -9), (3, -10), (-2, -22), (-9, -19)])], .glaze)
        k.dot(10, -10.5, 0.9, .clay)
        k.line([(-5, -12), (-3, -19)], 1, .clay)
        return k.done()
    }

    /// The giant Thjazi in his eagle shape: a living bird in flight, never a badge.
    static func eagle() -> Drawing {
        var k = Wool()
        // The far wing, then the body, then the near wing over it.
        k.form([poly([(4, -16), (15, -18), (15, -41), (9, -35), (3, -38)])], .glaze)
        k.form([ell(0, -12, 20, 7.5, -6), ell(21, -17, 7, 6), poly([(-16, -11), (-36, -4), (-38, -12), (-30, -16)])], .glaze)
        k.pale([poly([(26, -19.5), (35, -17), (31.5, -11.5), (27, -14)])])
        k.dot(22.5, -18.5, 1.2, .slip)
        // The near wing, swept back, its long feathers notched at the end.
        k.form([poly([(8, -14), (-4, -48), (-11, -41), (-15, -46), (-21, -37), (-26, -40), (-29, -29), (-12, -12)])], .glaze)
        k.line([(-1, -22), (-9, -38)], 1, .clay)
        k.line([(-7, -20), (-19, -34)], 1, .clay)
        k.line([(-11, -17), (-26, -27)], 1, .clay)
        k.line([(-30, -9), (-20, -11)], 1, .clay)
        k.line([(-32, -12.5), (-21, -13.5)], 1, .clay)
        k.pale([cap(4, -6, 8, 0, 1.6, 1.2), cap(-4, -5.5, -2, 0.5, 1.6, 1.2)])
        return k.done()
    }

    /// Loki in the falcon cloak, with a nut in his claws.
    static func falcon() -> Drawing {
        var k = Wool()
        k.form([poly([(-2, -9), (6, -10), (-6, -27), (-14, -24)])], .red)
        k.form([ell(0, -8, 10.5, 4.2, -10), ell(10, -11.5, 4.4, 3.8), poly([(-8, -7.5), (-21, -2), (-20, -8.5)])], .red)
        k.pale([poly([(13, -13), (18.5, -11), (13.5, -9)])])
        k.dot(10.6, -12, 0.9, .clay)
        k.form([poly([(-4, -9.5), (5, -10.5), (2, -25), (-9, -30), (-13, -22)])], .red)
        k.line([(-8, -24), (-1, -12)], 1, .clay)
        k.form([ell(3, -1.5, 2.4, 2.2)], .glaze)
        return k.done()
    }

    /// The boar with a mane and bristles of gold.
    static func boar() -> Drawing {
        var k = Wool()
        for (x, lean) in [(-13.0, -2.0), (-7.0, 2.0), (9.0, -2.0), (15.0, 3.0)] { k.form([cap(x, -10, x + lean, -1.5, 2.4, 1.6)], .glaze) }
        k.pale([ell(0, -16, 20, 10), ell(20, -14.5, 9, 7.5), poly([(25, -17), (36, -12.5), (26, -8.5)])])
        k.form([poly([(15, -22), (18.5, -29), (21.5, -21.5)])], .glaze)
        k.dot(22, -16.5, 1.1, .glaze)
        k.line([(30, -10), (32.5, -14.5)], 1.3, .clay)
        k.line([(-20, -18), (-25, -22), (-23, -25)], 1.5, .glaze)
        // The bristles, standing along the back.
        for i in 0..<8 {
            let x = -15 + Double(i) * 4.4
            k.line([(x, -24.5 - 1.5 * sin(Double(i) * 0.5)), (x - 1.5, -31)], 1.4, .red)
        }
        return k.done()
    }

    /// A horse as the picture stones cut it: neck arched, one foreleg lifted, the tail knotted.
    static func horse(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        // The same horse all night: red, blue or dun, and something on his back or not.
        let coat: ThreadColor = [.red, .glaze, .red][look.choice(0, of: 3)], mane: ThreadColor = coat == .red ? .glaze : .red
        func leg(_ pts: [(Double, Double)]) {
            k.form([.line(pts.map { P($0.0, $0.1) }, width: 5)], coat)
            let foot = pts[pts.count - 1]
            k.form([poly([(foot.0 - 2.6, foot.1 - 1), (foot.0 + 3.4, foot.1 - 1), (foot.0 + 3.8, foot.1 + 2), (foot.0 - 2.6, foot.1 + 2)])], mane)
        }
        leg([(-18, -34), (-22, -18), (-20, -2)])
        leg([(16, -34), (25, -24), (23, -12)])
        k.form([.line([P(-24, -40), P(-33, -32), P(-31, -18), P(-34, -8)], width: 3.2), ell(-32, -25, 3.4, 3.4)], mane)
        k.form([ell(0, -38, 24, 12.5), cap(16, -42, 28, -64, 9.5, 5.5), cap(28, -64, 40, -56, 4.6, 3.0)], coat)
        k.form([poly([(25, -68), (27.5, -75), (30.5, -67)])], coat)
        k.dot(31.5, -62.5, 1, .clay)
        for i in 0..<5 { k.line([(15 + Double(i) * 2.6, -50 - Double(i) * 3.4), (10.5 + Double(i) * 2.6, -53 - Double(i) * 3.4)], 1.5, mane) }
        switch look.choice(1, of: 4) {
        case 1:
            // A folded blanket.
            let cloth = [P(-10, -51), P(7, -51), P(8, -33), P(-11, -33)]
            k.form([.polygon(cloth)], .slip, edge: .glaze)
            k.work(.bars, in: cloth, origin: P(0, -42), up: P(0, -1), mane == .glaze ? .red : .glaze)
        case 2: for (x, y) in [(-14.0, -42.0), (-7, -37), (-1, -44), (6, -38), (12, -44), (-18, -36)] { k.dot(x, y, 1.6, .clay) }
        case 3:
            k.line([(-12, -38), (10, -38)], 1.4, .slip)
            k.line([(-13, -42), (11, -42)], 1.4, .slip)
        default: k.line([(-12, -38), (10, -38)], 1.4, .slip)
        }
        leg([(-12, -32), (-12, -16), (-14, -2)])
        leg([(12, -32), (13, -16), (11, -2)])
        return k.done()
    }

    // MARK: Places

    /// A hall: a long house with a bowed roof and beasts' heads on the gables.
    static func hall(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let gable = look.choice(0, of: 3), thatch = look.choice(1, of: 4), boards: ThreadColor = [.red, .slip, .clay, .red][look.choice(2, of: 4)], door = look.choice(3, of: 3)
        let w = 0.79
        // The crossed gable boards.
        for s in [-1.0, 1.0] {
            switch gable {
            case 1:
                // Beasts' heads, looking out.
                k.form([.line([P(s * 48 * w, -28), P(s * 60 * w, -52), P(s * 66 * w, -60)], width: 3)], .glaze)
                k.form([ell(s * (66 * w + 2), -61, 4.6, 3.2, s * -14), poly([(s * 64 * w, -62), (s * 62 * w, -70), (s * (66 * w + 1), -64)])], .red)
                k.dot(s * (66 * w + 3), -61.6, 0.9, .slip)
            case 2:
                // Boards crossed and left straight, with a knob on each.
                k.form([.line([P(s * 46 * w, -34), P(s * 70 * w, -62)], width: 2.2)], .glaze)
                k.form([ell(s * 70 * w, -63, 2.6, 2.6)], .slip, edge: .glaze)
            default:
                k.form([.line([P(s * 52 * w, -28), P(s * (66 * w + 1), -50), P(s * (66 * w - 2), -56)], width: 2.4)], .glaze)
                k.form([.line([P(s * 60 * w, -28), P(s * 47 * w, -52)], width: 2.0)], .glaze)
            }
        }
        let roof = arcPts(0, -26, 66 * w, 36, from: -90, to: 90, steps: 22)
        k.form([.polygon(roof)], .glaze)
        switch thatch {
        case 1:
            // Shingles, like the scales of a fish.
            for (n, y) in [-31.0, -38, -45, -52].enumerated() {
                let half = 66 * w * (1 - ((y + 26) / 36) * ((y + 26) / 36)).squareRoot() - 5
                for x in stride(from: -half + (n % 2 == 0 ? 0 : 4), through: half - 4, by: 8) { k.line(arcPts(x + 2, y - 2, 3.6, 4, from: 100, to: 260, steps: 6), 1, .clay) }
            }
        case 2:
            // Boards from the ridge down.
            for t in [-0.82, -0.62, -0.41, -0.2, 0, 0.2, 0.41, 0.62, 0.82] { let x = 66 * w * t; k.line([P(x * 0.86, -27 - 33 * (1 - t * t).squareRoot()), P(x, -28)], 1, .clay) }
            k.line(arcPts(0, -26, 66 * w, 36, from: -62, to: 62, steps: 18), 2.2, .slip)
        case 3:
            // Bands of another wool, as if the roof were woven too.
            for t in [0.5, 0.8] { k.line(arcPts(0, -26, 66 * w * t, 36 * t, from: -86, to: 86, steps: 22), 2.4, t == 0.5 ? .slip : .red) }
        default:
            for t in [0.42, 0.64, 0.84] {
                let row = arcPts(0, -26, 66 * w * t, 36 * t, from: -84, to: 84, steps: 22)
                for i in stride(from: 0, to: row.count - 1, by: 2) { k.line([row[i], row[i + 1]], 1, .clay) }
            }
        }
        k.form([poly([(-58 * w, 0), (58 * w, 0), (58 * w, -26), (-58 * w, -26)])], boards, edge: rim(boards))
        if boards != .red { k.line([(-58 * w, -1), (58 * w, -1), (58 * w, -26)], 1, .glaze); k.line([(-58 * w, -1), (-58 * w, -26)], 1, .glaze) }
        for x in stride(from: -36.0, through: 36, by: 9) where abs(x - 9) > 7 { k.line([(x, -1), (x, -25)], 1, rim(boards)) }
        k.line([(-58 * w, -26), (58 * w, -26)], 1.6, boards == .red ? .slip : .red)
        // The door, with the fire's light in it.
        let leaf: ThreadColor = boards == .slip ? .red : .slip
        k.form([poly([(3, 0), (16, 0), (16, -17), (9.5, -22), (3, -17)])], leaf, edge: .glaze)
        switch door {
        case 1: for y in [-5.0, -11, -16] { k.line([(4, y), (15, y)], 1, .glaze) }
        case 2: k.line([(9.5, -1), (9.5, -20)], 1, .glaze); for y in [-5.0, -14] { k.line([(4, y), (15, y)], 1.4, leaf == .red ? .slip : .red) }
        default: k.line([(9.5, -1), (9.5, -20)], 1, .glaze)
        }
        // Not every hall is as long as Thor's: beside a shorter one there is
        // room for somebody's hen.
        return gable == 0 ? k.done() : k.done().transformed(scale: gable == 1 ? 0.88 : 0.78, mirrored: false, dx: 0, dy: 0)
    }

    /// A forge: the hearth with its fire, the bellows, and an anvil on a stump.
    static func forge(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let build = look.choice(0, of: 4)
        if build > 0 { return smithy(build, look) }
        // The bellows, a pair, with their nozzle to the fire.
        k.form([poly([(-44, -2), (-22, -9), (-22, -14), (-44, -22)])], .red)
        k.line([(-42, -12), (-23, -11.5)], 1, .clay)
        k.line([(-38, -7), (-38, -18)], 1, .clay)
        k.line([(-32, -9), (-32, -16)], 1, .clay)
        k.form([cap(-22, -11.5, -15, -11.5, 1.6, 1.2)], .glaze)
        k.form([cap(-44, -22, -49, -30, 1.4, 1.4)], .glaze)
        // The fire.
        k.form([poly([(-13, -16), (-10, -30), (-6, -22), (-2, -38), (3, -24), (6, -31), (9, -16)])], .red)
        k.pale([poly([(-7, -16), (-5, -23), (-2, -28), (1, -21), (3, -16)])])
        // The hearth of laid stone.
        k.form([poly([(-16, 0), (12, 0), (12, -16), (-16, -16)])], .glaze)
        k.line([(-16, -8), (12, -8)], 1, .clay)
        for x in [-8.0, 4.0] { k.line([(x, -16), (x, -8)], 1, .clay) }
        for x in [-2.0] { k.line([(x, -8), (x, 0)], 1, .clay) }
        // The anvil.
        k.form([poly([(20, 0), (32, 0), (31, -11), (21, -11)])], .red)
        k.form([poly([(16, -11), (40, -11), (44, -14.5), (40, -18), (16, -18)])], .glaze)
        return k.done().transformed(scale: 1.4, mirrored: false, dx: 0, dy: 0)
    }

    /// Other smiths build closer: the bellows small, the anvil by the fire.
    private static func smithy(_ build: Int, _ look: Look) -> Drawing {
        var k = Wool()
        let leather: ThreadColor = [.red, .slip][look.choice(1, of: 2)], block: ThreadColor = [.red, .slip][look.choice(2, of: 2)]
        k.cut([poly([(-33, -3), (-17, -9), (-17, -13), (-33, -20)])], leather, edge: rim(leather))
        for x in [-28.0, -23] { k.line([(x, -7), (x, -15)], 1, rim(leather)) }
        k.form([cap(-33, -20, -36, -27, 1.4, 1.4)], .glaze)
        k.form([cap(-17, -11, -12, -11, 1.6, 1.2)], .glaze)
        switch build {
        case 1:
            // An oven with a round mouth.
            k.form([.polygon([P(-13, 0)] + arcPts(0, -16, 13, 18, from: -90, to: 90, steps: 12) + [P(13, 0)])], .glaze)
            k.cut([.polygon([P(-7.6, -3)] + arcPts(0, -13, 7.6, 10, from: -90, to: 90, steps: 10) + [P(7.6, -3)])], .clay)
            k.flat(poly([(-6, -4), (-4, -15), (-1.6, -10), (0.6, -20), (3, -10), (5, -14), (6, -4)]), .red)
            k.flat(poly([(-3, -4), (0.4, -13), (3.4, -4)]), .slip)
        case 2:
            // Field stones in a ring, and a high fire.
            k.form([poly([(-11, -8), (-9, -26), (-5, -17), (-1, -40), (4, -20), (7, -29), (11, -8)])], .red)
            k.pale([poly([(-5, -9), (-3, -20), (-0.6, -28), (2.6, -18), (5, -9)])])
            for (x, r) in [(-10.0, 5.4), (0, 6), (10.4, 5.2)] { k.form([ell(x, -r + 0.6, r, r)], .glaze) }
        default:
            // A tall hearth of brick, with a chimney hood's two arms.
            k.form([poly([(-9, -20), (-7, -34), (-3, -26), (0, -42), (4, -27), (7, -33), (9, -20)])], .red)
            k.pale([poly([(-4, -20), (-1, -32), (4, -20)])])
            k.form([poly([(-12, 0), (12, 0), (12, -20), (-12, -20)])], .glaze)
            for y in [-6.6, -13.2] { k.line([(-12, y), (12, y)], 1, .clay) }
            for (x, y) in [(-4.0, -20.0), (5, -20), (0, -13), (-5, -6.6), (5, -6.6)] { k.line([(x, y), (x, y + 6.6)], 1, .clay) }
        }
        k.cut([poly([(18, 0), (28, 0), (27, -11), (19, -11)])], block, edge: rim(block))
        k.form([poly([(15, -11), (31, -11), (35, -14.5), (31, -18), (15, -18)])], .glaze)
        return k.done().transformed(scale: 0.96, mirrored: false, dx: 0, dy: 0)
    }

    /// A tree with its limbs in pairs, as the great tree of the Överhogdal
    /// weaving stands. With fruit it is Idun's; without, and taller, the ash.
    static func tree(apples: Bool, _ look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        let height = apples ? 84.0 : 108.0, tiers = apples ? 4 : 6
        k.form([poly([(-3.2, 0), (3.2, 0), (1.8, -height), (-1.8, -height)]), poly([(-9, 0), (9, 0), (3, -7), (-3, -7)])], .glaze)
        var fruit: [Point] = []
        let fruitWool: ThreadColor = [.red, .slip][look.choice(0, of: 2)]
        for i in 0..<tiers {
            let t = Double(i) / Double(tiers - 1)
            let y = -(apples ? 26.0 : 22.0) - t * (height - (apples ? 40 : 34))
            let reach = (apples ? 30.0 : 38.0) * (1 - t * 0.55) + rng.double(in: -1.5...1.5)
            for s in [-1.0, 1.0] {
                let tip = P(s * reach, y - reach * 0.55)
                k.form([.line([P(0, y), P(s * reach * 0.55, y - 2), tip], width: 2.4)], .glaze)
                // A curl at the end of each limb, and leaves along it.
                k.form([.line([tip, tip + P(s * 4, -4), tip + P(s * 1, -7.5)], width: 1.8)], .glaze)
                k.form([ell(s * reach * 0.45, y - 6.5, 3.6, 2.0, s * -35)], i % 2 == 0 ? .glaze : .slip, edge: i % 2 == 0 ? .clay : .glaze)
                fruit.append(P(s * reach * 0.78, y - reach * 0.22 + 5.5))
            }
        }
        k.form([ell(0, -height - 3, 4.5, 5.5)], apples ? .glaze : .slip, edge: apples ? .clay : .glaze)
        if apples { for p in fruit { k.form([.ellipse(center: p, rx: 3.3, ry: 3.3, rotation: 0)], fruitWool, edge: rim(fruitWool)) } }
        return k.done()
    }

    /// A ship as the Gotland stones cut it: a curled stem and stern, shields
    /// along the rail, and a sail woven in lozenges.
    static func longship(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let sail = look.choice(0, of: 5), warm: ThreadColor = [.red, .slip][look.choice(1, of: 2)], shields = look.choice(2, of: 4), stem = look.choice(3, of: 2)
        // The sail and its yard.
        let l = -34.0, r = 34.0, top = -80.0, foot = -28.0
        k.pale([poly([(l, top), (r, top), (r + 2, foot), (l - 2, foot)])], .clay)
        let cloth = [P(l, top), P(r, top), P(r + 2, foot), P(l - 2, foot)]
        switch sail {
        case 1:
            // Broad stripes, from the yard down.
            for i in 0..<4 { let a = l + 4 + Double(i) * 18; k.flat(poly([(a, top + 1), (a + 9, top + 1), (a + 9.4, foot - 1), (a - 0.4, foot - 1)]), warm); k.line([(a + 9.6, top + 1), (a + 10, foot - 1)], 1, .glaze) }
        case 2:
            // Squares, turn about.
            for row in 0..<5 { for col in 0..<7 where (row + col) % 2 == 0 { let a = l + 0.6 + Double(col) * 9.6, b = top + 1 + Double(row) * 10.2; k.flat(poly([(a, b), (a + 9.6, b), (a + 9.6, b + 10.2), (a, b + 10.2)]), row % 2 == 0 ? warm : .glaze) } }
        case 3:
            // Stripes across.
            for i in 0..<5 { let b = top + 3 + Double(i) * 10.4; k.flat(poly([(l, b), (r, b), (r + 0.4, b + 5), (l - 0.4, b + 5)]), i % 2 == 0 ? warm : .glaze) }
        case 4:
            // One great lozenge inside another.
            for (n, s) in [1.0, 0.7, 0.4].enumerated() { k.flat(poly([(0, -54 - 25 * s), (33 * s, -54), (0, -54 + 25 * s), (-33 * s, -54)]), [warm, .clay, .glaze][n]) }
            k.line([P(l, top), P(r, top), P(r + 2, foot), P(l - 2, foot), P(l, top)], 2, .glaze)
        default: break
        }
        if sail > 0 { k.line(cloth + [cloth[0]], 1, .glaze) }
        var x = sail == 0 ? l - 52 : r
        while x < r {
            for (dx, c) in [(52.0, ThreadColor.red), (-52.0, .glaze)] {
                // A line across the sail on the slant, kept inside its edges.
                let x0 = dx > 0 ? x : x + 52, a = P(x0, top), z = P(x0 + dx, foot)
                let lo = max(0, min(1, ((dx > 0 ? l : r) - a.x) / (z.x - a.x))), hi = max(0, min(1, ((dx > 0 ? r : l) - a.x) / (z.x - a.x)))
                if hi > lo { k.line([a.lerp(z, lo), a.lerp(z, hi)], 1.3, c) }
            }
            x += 13
        }
        k.form([cap(l - 5, top, r + 5, top, 1.4, 1.4), cap(0, -9, 0, top - 6, 1.5, 1.2)], .glaze)
        k.line([(l - 2, foot), (-46, -13)], 1, .glaze)
        k.line([(r + 2, foot), (46, -13)], 1, .glaze)
        // Stem and stern, each ending in a curl.
        for s in [-1.0, 1.0] {
            if stem == 1, s > 0 {
                // A beast's head at the stem.
                k.form([.line([P(50, -9), P(60, -20), P(61, -34), P(58, -42)], width: 3.6)], .glaze)
                k.form([ell(61, -46, 5.4, 4, 10), poly([(63, -49), (72, -46), (71, -42), (62, -42)]), poly([(56, -48), (51, -54), (60, -50)])], .red)
                k.dot(62, -47, 1, .slip)
            } else {
                k.form([.line([P(s * 50, -9), P(s * 60, -20), P(s * 63, -33), P(s * 59, -41), P(s * 54, -38), P(s * 56, -33)], width: 3)], .glaze)
            }
        }
        k.form([poly([(-58, -15), (-46, -4), (-28, 0), (28, 0), (46, -4), (58, -15), (44, -11), (-44, -11)])], .glaze)
        k.line([(-44, -5.5), (44, -5.5)], 1, .clay)
        for i in 0..<8 {
            let sx = -35 + Double(i) * 10
            let wool: ThreadColor = [i % 2 == 0 ? .red : .slip, .red, i / 2 % 2 == 0 ? .slip : .clay, [.red, .clay, .slip][i % 3]][shields]
            k.form([ell(sx, -12, 3.4, 3.4)], wool, edge: .glaze)
            if shields > 0 { k.dot(sx, -12, 1, wool == .red ? .slip : .glaze) }
        }
        return squeezed(k.done(), 0.93)
    }

    /// Far fells, in line only, so that whoever stands before them still reads.
    static func mountain(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        switch look.choice(0, of: 4) {
        case 1:
            // Three round-shouldered fells, one behind another.
            for (x, w, h) in [(-58.0, 42.0, 58.0), (56, 44, 66), (0, 52, 92)] {
                let side = (0...16).map { i -> Point in let t = Double(i) / 8 - 1; return P(x + t * w, -h * (1 - abs(t) * abs(t) * abs(t).squareRoot())) }
                k.flat(.polygon(side), .clay)
                k.line(side, 2.2, .glaze)
                k.line(side.filter { $0.y < -h * 0.72 }.map { $0 + P(0, 8) }, 1.4, .glaze)
                for dx in [-0.34, 0.3] { k.line([(x + w * dx, -h * 0.6), (x + w * dx * 1.4, -h * 0.3)], 1.2, .red) }
            }
            return k.done()
        case 2:
            // A long ridge with one sharp horn.
            k.line([(-102, 0), (-84, -30), (-62, -38), (-40, -34), (-14, -62), (4, -104), (16, -78), (24, -82), (44, -44), (70, -36), (88, -24), (102, 0)], 2.2, .glaze)
            k.line([(-4, -84), (1, -76), (5, -88), (9, -78), (14, -84)], 1.4, .glaze)
            for x in stride(from: -78.0, through: 78, by: 13) where abs(x - 4) > 18 { k.line([(x, -24), (x + 4, -14)], 1.2, .red) }
            k.line([(-4, -58), (-12, -34)], 1.2, .red)
            k.line([(14, -60), (24, -36)], 1.2, .red)
            return k.done()
        case 3:
            // Two peaks, with a fall of water between them.
            k.line([(-102, 0), (-44, -92), (-26, -66), (-16, -70), (-2, -38), (6, -38), (34, -84), (44, -72), (52, -76), (100, 0)], 2.2, .glaze)
            k.line([(-54, -76), (-49, -68), (-44, -78), (-39, -69), (-34, -77)], 1.4, .glaze)
            k.line([(27, -72), (32, -65), (37, -73), (43, -66)], 1.4, .glaze)
            for dx in [-2.4, 1, 4.4] { k.line([P(2 + dx, -36), P(1 + dx, -24), P(4 + dx, -12), P(2 + dx, 0)], 1.1, dx == 1 ? .red : .glaze) }
            for (x, y) in [(-58.0, -36.0), (-34, -40), (30, -44), (56, -38), (72, -20), (-76, -18)] { k.line([(x, y), (x + 5, y + 14)], 1.2, .red) }
            return k.done()
        default: break
        }
        let ridge = [(-102.0, 0.0), (-66, -62), (-52, -48), (-18, -98), (6, -60), (20, -70), (46, -40), (62, -58), (100, 0)]
        k.line(ridge, 2.2, .glaze)
        // Snow on the heads of them, and the fall of the slopes.
        k.line([(-30, -80), (-24, -72), (-18, -82), (-12, -72), (-7, -80)], 1.4, .glaze)
        k.line([(-72, -51), (-66, -45), (-60, -52)], 1.4, .glaze)
        k.line([(56, -49), (62, -44), (67, -51)], 1.4, .glaze)
        for (a, z) in [((-60.0, -30.0), (-52.0, -12.0)), ((-10.0, -50.0), (-2.0, -22.0)), ((28.0, -44.0), (34.0, -20.0)), ((70.0, -30.0), (76.0, -14.0))] {
            k.line([a, z], 1.2, .red)
        }
        return k.done()
    }

    static func rock(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        if look.choice(0, of: 3) == 1 {
            // Two stones leaning together.
            k.form([poly([(-24, 0), (-20, -15), (-11, -19), (-1, -10), (1, 0)])], .red)
            k.form([poly([(-5, 0), (-3, -16), (7, -27), (17, -20), (22, 0)])], .glaze)
            k.line([(4, -22), (6, -10), (2, -2)], 1, .clay)
            return k.done()
        }
        if look.choice(0, of: 3) == 2 {
            // Banded, with moss on it.
            k.form([poly([(-22, 0), (-19, -10), (-8, -18), (6, -20), (18, -13), (23, 0)])], .glaze)
            k.line([(-18, -6), (-4, -9), (8, -7), (20, -5)], 1.2, .clay)
            for x in [-9.0, -2, 5, 11] { k.line([(x, -18.6), (x - 1, -23)], 1.2, .glaze); k.dot(x - 1, -24, 1, .slip) }
            return k.done()
        }
        k.form([poly([(-20, 0), (-16, -13), (-5, -21), (9, -18), (19, -8), (21, 0)])], .glaze)
        k.line([(-8, -18), (-4, -8), (-10, -1)], 1, .clay)
        k.line([(7, -16), (10, -6)], 1, .clay)
        return k.done()
    }

    /// Bifrost. Snorri gives it three colours, and the red in it is fire.
    static func rainbowBridge() -> Drawing {
        var k = Wool()
        k.form([.line(arcPts(0, 0, 94, 82, from: -90, to: 90, steps: 30), width: 5)], .red)
        k.line(arcPts(0, 0, 88.5, 76.5, from: -90, to: 90, steps: 30), 4.2, .glaze)
        k.line(arcPts(0, 0, 88.5, 76.5, from: -90, to: 90, steps: 30), 2.4, .slip)
        k.form([.line(arcPts(0, 0, 83, 71, from: -90, to: 90, steps: 30), width: 4)], .glaze)
        return k.done()
    }

    /// The wall of the gods' home, of laid stone, with its gate.
    static func wall() -> Drawing {
        var k = Wool()
        k.form([poly([(-44, 0), (44, 0), (44, -44), (-44, -44)])], .glaze)
        for (row, y) in stride(from: -8.0, through: -40, by: -8).enumerated() {
            k.line([(-44, y), (44, y)], 1, .clay)
            for x in stride(from: -44.0 + (row % 2 == 0 ? 8 : 16), to: 44, by: 16) { k.line([(x, y), (x, y + 8)], 1, .clay) }
        }
        k.form([poly([(-47, -44), (47, -44), (47, -48), (-47, -48)])], .red)
        k.form([poly([(-12, 0), (12, 0), (12, -24), (0, -31), (-12, -24)])], .red)
        k.pale([poly([(-9, 0), (9, 0), (9, -20), (0, -27), (-9, -20)])], .clay)
        k.line([(0, -1), (0, -25)], 1, .glaze)
        return k.done()
    }

    /// A heap of wood shavings, alight.
    static func fire(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        if look.choice(0, of: 2) == 1 {
            // Built up between stones, in three tongues.
            k.form([poly([(-14, -4), (-16, -18), (-9, -28), (-8, -16), (-1, -42), (4, -24), (6, -16), (11, -30), (15, -16), (13, -4)])], .red)
            k.pale([poly([(-8, -4), (-7, -13), (-1, -27), (2, -14), (7, -18), (8, -4)])])
            k.flat(poly([(-3, -4), (-1, -14), (2, -4)]), .red)
            for x in [-16.0, -5, 6, 16] { k.form([ell(x, -2.4, 5, 3)], .glaze) }
            return k.done()
        }
        k.form([poly([(-15, -5), (-12, -22), (-7, -13), (-3, -36), (3, -18), (7, -29), (11, -12), (15, -19), (16, -5)])], .red)
        k.pale([poly([(-8, -5), (-6, -14), (-2, -24), (2, -13), (5, -18), (8, -5)])])
        for (x, c) in [(-13.0, ThreadColor.glaze), (-5, .glaze), (4, .glaze), (12, .glaze)] {
            k.form([.line([P(x - 3, 0), P(x, -4), P(x + 3.5, -1.5)], width: 1.8)], c)
        }
        return k.done()
    }

    // MARK: Ground

    /// The sea, in curling waves.
    static func sea(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        switch look.choice(0, of: 4) {
        case 1:
            // Long swells, one line under another.
            for (n, y) in [-4.0, 0.4, 4.6].enumerated() {
                let wave: [Point] = (0...53).map { i in
                    let turn: Double = Double(i) * 0.58 + Double(n) * 2
                    return P(-106 + Double(i) * 4, y + 2 * sin(turn))
                }
                k.line(wave, 1.6, n == 1 ? .red : .glaze)
            }
            return k.done()
        case 2:
            // Scales, as a fish has them.
            for row in 0..<2 { for i in -7...(7 - row) {
                k.line(arcPts(Double(i) * 14.6 + (row == 0 ? 0 : 7.3), 1 + Double(row) * 5, 7.4, 6.6, from: -90, to: 90, steps: 8), 1.5, row == 0 ? .glaze : .red)
            } }
            return k.done()
        case 3:
            // Short seas with white on them.
            for i in -9...8 {
                let x = Double(i) * 12 + 6
                k.line([(x - 6, 1), (x, -6), (x + 6, 1)], 1.8, .glaze)
                k.line([(x - 2, -1), (x, -3.4), (x + 2, -1)], 1.2, .slip)
                k.line([(x - 6, 5), (x - 1, 5)], 1.3, .red)
            }
            return k.done()
        default: break
        }
        for i in -7...6 {
            let x = Double(i) * 15.4 + 7.7
            k.line(arcPts(x, -1, 7.5, 6, from: -100, to: 80, steps: 8) + [P(x + 4.5, -3), P(x + 2.5, -4.5)], 1.7, .glaze)
            k.line([(x - 5, 4), (x + 3, 4)], 1.3, i % 2 == 0 ? .red : .glaze)
        }
        return k.done()
    }

    static func grass(_ look: Look = .plain, rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        let flower = look.choice(0, of: 4)
        for i in -6...6 {
            let x = Double(i) * 17 + rng.double(in: -4...4)
            k.line([(x - 2.5, -4.5), (x, 0), (x + 2.5, -5.5)], 1.2, .glaze)
            switch flower {
            case 1:
                // Harebells.
                k.line([(x, 0), (x, -9), (x + 2.4, -10.6)], 1.1, .glaze)
                if i % 2 == 0 { k.flat(poly([(x + 1, -9.6), (x + 4.6, -9.6), (x + 5.4, -6), (x + 0.4, -6)]), .glaze) }
            case 2:
                // Barley.
                k.line([(x, 0), (x + 1, -12)], 1.1, .slip)
                for dy in [-7.0, -9.6, -12.2] { k.dot(x + 1 + (dy == -9.6 ? 1.2 : -0.8), dy, 1.1, .slip) }
            case 3:
                // Clover, red and yellow.
                k.line([(x, 0), (x, -6)], 1.1, .glaze)
                for (dx, dy) in [(-1.6, -7.0), (1.6, -7.0), (0, -9.4)] { k.dot(x + dx, dy, 1.3, i % 2 == 0 ? .red : .slip) }
            default:
                k.line([(x, 0), (x, -6.5)], 1.2, i % 3 == 0 ? .slip : .glaze)
                if i % 3 == 0 { k.dot(x, -7.5, 1, .red) }
            }
        }
        k.line([(-110, 0.5), (110, 0.5)], 1, .glaze)
        return k.done()
    }

    // MARK: Sky

    /// A plain disc with pellets about it: no wheel and no cross.
    static func sun(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        if look.choice(0, of: 3) == 1 {
            // Flames about it, in an uneven number so that they never pair into spokes.
            for i in 0..<11 {
                let a = Double(i) * 360 / 11 * .pi / 180, b = 0.2
                k.flat(poly([(sin(a - b) * 9, -14 - cos(a - b) * 9), (sin(a) * 15, -14 - cos(a) * 15), (sin(a + b) * 9, -14 - cos(a + b) * 9)]), .red)
            }
            k.pale([ell(0, -14, 8, 8)])
            return k.done()
        }
        if look.choice(0, of: 3) == 2 {
            // Plain, one ring inside another.
            k.form([ell(0, -14, 12, 12)], .red, edge: .glaze)
            k.flat(ell(0, -14, 8.6, 8.6), .slip)
            return k.done()
        }
        k.pale([ell(0, -14, 9, 9)])
        k.flat(ell(0, -14, 5, 5), .red)
        k.flat(ell(0, -14, 2.6, 2.6), .slip)
        for i in 0..<10 {
            let a = Double(i) * 36 * .pi / 180
            k.dot(sin(a) * 14, -14 - cos(a) * 14, 1.1, i % 2 == 0 ? .red : .glaze)
        }
        return k.done()
    }

    static func moon() -> Drawing {
        var k = Wool()
        // A waxing crescent, thick in the middle and fine at the horns.
        let arc = arcPts(0, -12, 8.5, 8.5, from: 15, to: 215, steps: 12)
        func r(_ i: Int) -> Double { 0.5 + 2.9 * sin(Double.pi * Double(i) / 12) }
        for i in 0..<12 { k.flat(cap(arc[i], arc[i + 1], r(i) + 1, r(i + 1) + 1), .glaze) }
        for i in 0..<12 { k.flat(cap(arc[i], arc[i + 1], r(i), r(i + 1)), .slip) }
        return k.done()
    }

    static func stars(_ look: Look = .plain) -> Drawing {
        var k = Wool()
        let night = look.choice(0, of: 3)
        if night > 0 {
            let spots: [(Double, Double, Double)] = night == 1
                ? [(-44, -20, 2.2), (-31, -13, 2.2), (-19, -17, 2.2), (-8, -9, 3.4), (14, -6, 2.2), (27, -13, 2.2), (40, -8, 3.4)]
                : [(-38, -6, 3.4), (-26, -24, 2.2), (-4, -14, 4.4), (16, -25, 2.2), (30, -9, 3.4), (46, -21, 2.2)]
            for (x, y, r) in spots {
                // Four short rays and a bright middle: a lozenge drawn in at the waist.
                k.cut([poly([(x, y - r - 1), (x + r * 0.4, y - r * 0.4), (x + r + 1, y), (x + r * 0.4, y + r * 0.4), (x, y + r + 1), (x - r * 0.4, y + r * 0.4), (x - r - 1, y), (x - r * 0.4, y - r * 0.4)])], .slip, edge: .glaze)
            }
            for (x, y) in [(-34.0, -27.0), (4, -27), (22, -3), (-16, -3)] { k.dot(x, y, 1, .glaze) }
            return k.done()
        }
        for (x, y, big) in [(-40.0, -8.0, true), (-18, -20, false), (4, -6, false), (24, -18, true), (44, -7, false)] {
            let r = big ? 3.4 : 2.2
            k.pale([poly([(x, y - r), (x + r, y), (x, y + r), (x - r, y)])])
        }
        for (x, y) in [(-30.0, -22.0), (-6, -13), (14, -26), (36, -2)] { k.dot(x, y, 1, .glaze) }
        return k.done()
    }

    /// The same drawing, narrower.
    private static func squeezed(_ d: Drawing, _ k: Double) -> Drawing {
        var out = Drawing()
        func m(_ p: Point) -> Point { Point(p.x * k, p.y) }
        for mark in d.marks {
            let shape = mark.shape, color = mark.color
            switch shape {
            case .polygon(let pts): out.add(.polygon(pts.map(m)), color)
            case .line(let pts, let width): out.add(.line(pts.map(m), width: width), color)
            case .capsule(let a, let b, let r0, let r1): out.add(.capsule(from: m(a), to: m(b), r0: r0, r1: r1), color)
            case .ellipse(let c, let rx, let ry, let rot): out.add(.ellipse(center: m(c), rx: rx * k, ry: ry, rotation: rot), color)
            }
        }
        out.anchors = d.anchors
        return out
    }
}
