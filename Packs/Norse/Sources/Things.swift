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
    static func horse() -> Drawing {
        var k = Wool()
        func leg(_ pts: [(Double, Double)]) {
            k.form([.line(pts.map { P($0.0, $0.1) }, width: 5)], .red)
            let foot = pts[pts.count - 1]
            k.form([poly([(foot.0 - 2.6, foot.1 - 1), (foot.0 + 3.4, foot.1 - 1), (foot.0 + 3.8, foot.1 + 2), (foot.0 - 2.6, foot.1 + 2)])], .glaze)
        }
        leg([(-18, -34), (-22, -18), (-20, -2)])
        leg([(16, -34), (25, -24), (23, -12)])
        k.form([.line([P(-24, -40), P(-33, -32), P(-31, -18), P(-34, -8)], width: 3.2), ell(-32, -25, 3.4, 3.4)], .glaze)
        k.form([ell(0, -38, 24, 12.5), cap(16, -42, 28, -64, 9.5, 5.5), cap(28, -64, 40, -56, 4.6, 3.0)], .red)
        k.form([poly([(25, -68), (27.5, -75), (30.5, -67)])], .red)
        k.dot(31.5, -62.5, 1, .clay)
        for i in 0..<5 { k.line([(15 + Double(i) * 2.6, -50 - Double(i) * 3.4), (10.5 + Double(i) * 2.6, -53 - Double(i) * 3.4)], 1.5, .glaze) }
        k.line([(-12, -38), (10, -38)], 1.4, .slip)
        leg([(-12, -32), (-12, -16), (-14, -2)])
        leg([(12, -32), (13, -16), (11, -2)])
        return k.done()
    }

    // MARK: Places

    /// A hall: a long house with a bowed roof and beasts' heads on the gables.
    static func hall() -> Drawing {
        var k = Wool()
        let w = 0.79
        // The crossed gable boards.
        for s in [-1.0, 1.0] {
            k.form([.line([P(s * 52 * w, -28), P(s * (66 * w + 1), -50), P(s * (66 * w - 2), -56)], width: 2.4)], .glaze)
            k.form([.line([P(s * 60 * w, -28), P(s * 47 * w, -52)], width: 2.0)], .glaze)
        }
        let roof = arcPts(0, -26, 66 * w, 36, from: -90, to: 90, steps: 22)
        k.form([.polygon(roof)], .glaze)
        for t in [0.42, 0.64, 0.84] {
            let row = arcPts(0, -26, 66 * w * t, 36 * t, from: -84, to: 84, steps: 22)
            for i in stride(from: 0, to: row.count - 1, by: 2) { k.line([row[i], row[i + 1]], 1, .clay) }
        }
        k.form([poly([(-58 * w, 0), (58 * w, 0), (58 * w, -26), (-58 * w, -26)])], .red)
        for x in stride(from: -36.0, through: 36, by: 9) where abs(x - 9) > 7 { k.line([(x, -1), (x, -25)], 1, .clay) }
        k.line([(-58 * w, -26), (58 * w, -26)], 1.6, .slip)
        // The door, with the fire's light in it.
        k.pale([poly([(3, 0), (16, 0), (16, -17), (9.5, -22), (3, -17)])])
        k.line([(9.5, -1), (9.5, -20)], 1, .glaze)
        return k.done()
    }

    /// A forge: the hearth with its fire, the bellows, and an anvil on a stump.
    static func forge() -> Drawing {
        var k = Wool()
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

    /// A tree with its limbs in pairs, as the great tree of the Överhogdal
    /// weaving stands. With fruit it is Idun's; without, and taller, the ash.
    static func tree(apples: Bool, rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        let height = apples ? 84.0 : 108.0, tiers = apples ? 4 : 6
        k.form([poly([(-3.2, 0), (3.2, 0), (1.8, -height), (-1.8, -height)]), poly([(-9, 0), (9, 0), (3, -7), (-3, -7)])], .glaze)
        var fruit: [Point] = []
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
        if apples { for p in fruit { k.form([.ellipse(center: p, rx: 3.3, ry: 3.3, rotation: 0)], .red) } }
        return k.done()
    }

    /// A ship as the Gotland stones cut it: a curled stem and stern, shields
    /// along the rail, and a sail woven in lozenges.
    static func longship() -> Drawing {
        var k = Wool()
        // The sail and its yard.
        let l = -34.0, r = 34.0, top = -80.0, foot = -28.0
        k.pale([poly([(l, top), (r, top), (r + 2, foot), (l - 2, foot)])], .clay)
        var x = l - 52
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
            k.form([.line([P(s * 50, -9), P(s * 60, -20), P(s * 63, -33), P(s * 59, -41), P(s * 54, -38), P(s * 56, -33)], width: 3)], .glaze)
        }
        k.form([poly([(-58, -15), (-46, -4), (-28, 0), (28, 0), (46, -4), (58, -15), (44, -11), (-44, -11)])], .glaze)
        k.line([(-44, -5.5), (44, -5.5)], 1, .clay)
        for i in 0..<8 {
            let sx = -35 + Double(i) * 10
            k.form([ell(sx, -12, 3.4, 3.4)], i % 2 == 0 ? .red : .slip, edge: .glaze)
        }
        return squeezed(k.done(), 0.93)
    }

    /// Far fells, in line only, so that whoever stands before them still reads.
    static func mountain() -> Drawing {
        var k = Wool()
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

    static func rock() -> Drawing {
        var k = Wool()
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
    static func fire() -> Drawing {
        var k = Wool()
        k.form([poly([(-15, -5), (-12, -22), (-7, -13), (-3, -36), (3, -18), (7, -29), (11, -12), (15, -19), (16, -5)])], .red)
        k.pale([poly([(-8, -5), (-6, -14), (-2, -24), (2, -13), (5, -18), (8, -5)])])
        for (x, c) in [(-13.0, ThreadColor.glaze), (-5, .glaze), (4, .glaze), (12, .glaze)] {
            k.form([.line([P(x - 3, 0), P(x, -4), P(x + 3.5, -1.5)], width: 1.8)], c)
        }
        return k.done()
    }

    // MARK: Ground

    /// The sea, in curling waves.
    static func sea() -> Drawing {
        var k = Wool()
        for i in -7...6 {
            let x = Double(i) * 15.4 + 7.7
            k.line(arcPts(x, -1, 7.5, 6, from: -100, to: 80, steps: 8) + [P(x + 4.5, -3), P(x + 2.5, -4.5)], 1.7, .glaze)
            k.line([(x - 5, 4), (x + 3, 4)], 1.3, i % 2 == 0 ? .red : .glaze)
        }
        return k.done()
    }

    static func grass(rng: inout SeededRandom) -> Drawing {
        var k = Wool()
        for i in -6...6 {
            let x = Double(i) * 17 + rng.double(in: -4...4)
            k.line([(x - 2.5, -4.5), (x, 0), (x + 2.5, -5.5)], 1.2, .glaze)
            k.line([(x, 0), (x, -6.5)], 1.2, i % 3 == 0 ? .slip : .glaze)
            if i % 3 == 0 { k.dot(x, -7.5, 1, .red) }
        }
        k.line([(-110, 0.5), (110, 0.5)], 1, .glaze)
        return k.done()
    }

    // MARK: Sky

    /// A plain disc with pellets about it: no wheel and no cross.
    static func sun() -> Drawing {
        var k = Wool()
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

    static func stars() -> Drawing {
        var k = Wool()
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
