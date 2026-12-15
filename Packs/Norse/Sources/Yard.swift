import Foundation
import LoomKit

/// What stands about a northern farm, a shore and the edge of a wood.
extension Things {
    // MARK: Buildings

    /// A house with grass growing on its roof.
    static func turfHouse(_ look: Look) -> Drawing {
        var k = Wool()
        // A thread of smoke from the hole in the roof.
        k.line((0...12).map { (i: Int) -> Point in let px: Double = -12 + (1 + Double(i) * 0.28) * sin(Double(i) * 0.75), py: Double = -54 - Double(i) * 2.2; return P(px, py) }, 1.4, .glaze)
        k.cut([.polygon(arcPts(0, -16, 47, 38, from: -90, to: 90, steps: 20))], .glaze)
        let blades = look.choice(0, of: 3)
        for i in 1..<14 {
            let a = -84.0 + Double(i) * 12
            let p = arcPts(0, -16, 47, 38, from: a, to: a, steps: 1)[0]
            k.line([p, p + P(-2, -4.6)], 1.2, .glaze)
            k.line([p, p + P(2, -5.4)], 1.2, .glaze)
            if blades > 0, i % 3 == 0 { k.line([p, p + P(0, -8)], 1, .glaze); k.dot(p + P(0, -9), 1.5, blades == 1 ? .red : .slip) }
        }
        for t in [0.5, 0.76] { let row = arcPts(0, -16, 47 * t, 38 * t, from: -80, to: 80, steps: 18); for i in stride(from: 0, to: 18, by: 2) { k.line([row[i], row[i + 1]], 1, .clay) } }
        k.cut([poly([(-42, 0), (42, 0), (40, -17), (-40, -17)])], .glaze)
        for (row, y) in [-5.6, -11.2].enumerated() {
            k.line([(-41, y), (41, y)], 1, .clay)
            for x in stride(from: -36.0 + Double(row) * 5, through: 38, by: 11) { k.line([(x, y), (x, y + 5)], 1, .clay) }
        }
        k.cut([poly([(-9, 0), (9, 0), (9, -20), (0, -27), (-9, -20)])], .red)
        k.cut([poly([(-6, 0), (6, 0), (6, -18), (0, -23), (-6, -18)])], .slip, edge: .glaze)
        k.line([(0, 0), (0, -21)], 1, .glaze)
        return k.done()
    }

    /// A storehouse up on posts, out of reach of mice.
    static func storehouse(_ look: Look) -> Drawing {
        var k = Wool()
        let c: ThreadColor = [.red, .slip, .clay][look.choice(0, of: 3)], e = rim(c)
        for x in [-17.0, 17] {
            k.cut([poly([(x - 2.6, 0), (x + 2.6, 0), (x + 2, -14), (x - 2, -14)])], .glaze)
            k.cut([ell(x, -14.6, 6, 1.9)], .slip, edge: .glaze)
        }
        k.cut([poly([(-22, -17), (22, -17), (26, -46), (-26, -46)])], c, edge: e)
        for x in [-18.0, -12, 12, 18] { k.line([(x, -18), (x * 1.14, -45)], 1, e) }
        k.cut([poly([(-30, -44), (30, -44), (0, -76)])], .glaze)
        for y in [-50.0, -57, -64] { let w = (76 + y) * 0.9; k.line([(-w + 3, y), (w - 3, y)], 1, .clay) }
        for s in [-1.0, 1] { k.cut([.line([P(-s * 4, -70), P(s * 6, -83)], width: 2.2)], .glaze) }
        k.cut([poly([(-7, -18), (7, -18), (7, -37), (-7, -37)])], c == .red ? .slip : .red, edge: c == .red ? .glaze : .clay)
        k.dot(4, -27, 1.2, .glaze)
        // The steps stand a little way off from the sill.
        k.cut([poly([(-6, 0), (6, 0), (6, -5), (3, -5), (3, -10), (-6, -10)])], .glaze)
        return k.done()
    }

    // MARK: Work

    static func fishRack(_ look: Look) -> Drawing {
        var k = Wool()
        for x in [-27.0, 27] {
            k.cut([.line([P(x - 8, 0), P(x + 2, -51)], width: 2)], .red)
            k.cut([.line([P(x + 8, 0), P(x - 2, -51)], width: 2)], .red)
        }
        k.cut([cap(-35, -46, 35, -46, 1.3, 1.3)], .red)
        let many = 5 + look.choice(0, of: 2)
        for i in 0..<many {
            let x = -19 + Double(i) * 38 / Double(many - 1), c: ThreadColor = i % 2 == 0 ? .glaze : .slip
            k.line([(x, -45), (x, -40)], 1, .glaze)
            k.cut([ell(x, -29, 2.9, 8), poly([(x, -38), (x - 3.4, -42), (x + 3.4, -42)])], c, edge: rim(c))
            k.dot(x, -23.6, 0.8, c == .glaze ? .slip : .glaze)
        }
        return k.done()
    }

    /// A skep of coiled straw on a bench.
    static func beehive(_ look: Look) -> Drawing {
        var k = Wool()
        k.cut([poly([(-15, -10), (15, -10), (15, -7), (-15, -7)]), poly([(-12, -8), (-9, -8), (-9, 0), (-12, 0)]), poly([(9, -8), (12, -8), (12, 0), (9, 0)])], .glaze)
        k.cut([.polygon(arcPts(0, -11, 12.4, 21, from: -90, to: 90, steps: 16))], .slip, edge: .glaze)
        for t in [0.18, 0.38, 0.58, 0.78] { let w = 12 * (1 - t * t).squareRoot(); k.line([(-w, -11 - 21 * t), (w, -11 - 21 * t)], 1, .red) }
        k.flat(ell(0, -13.6, 2.8, 2.4), .glaze)
        for (x, y) in [[(17.0, -22.0), (23, -30), (19, -38), (-18, -31)], [(-17, -22), (-22, -33), (16, -31), (21, -17)]][look.choice(0, of: 2)] {
            k.dot(x, y, 1.3, .glaze)
            k.line([(x - 1.6, y - 2.2), (x + 1.4, y - 2)], 1, .red)
        }
        return k.done()
    }

    /// A warp-weighted loom with a cloth begun on it, hung with its stones.
    static func loom(_ look: Look) -> Drawing {
        var k = Wool()
        // The warp, and the rings of stone or clay that keep it straight.
        for i in 0..<9 {
            let x = -18 + Double(i) * 4.5
            k.line([(x, -48), (x, -11)], 1, .glaze)
            k.cut([ell(x, -9 + Double(i % 2) * 2, 2, 2.4)], i % 2 == 0 ? .red : .slip, edge: i % 2 == 0 ? .clay : .glaze)
        }
        // What is woven so far.
        let cloth = [P(-21, -82), P(21, -82), P(21, -46), P(-21, -46)]
        let kind = look.choice(0, of: 4), c: ThreadColor = [.slip, .red, .glaze, .clay][kind]
        k.cut([.polygon(cloth)], c, edge: rim(c))
        let thread: ThreadColor = [.red, .slip, .slip, .glaze][kind]
        k.work([.lozenges, .bars, .checks, .pellets][kind], in: cloth, origin: P(0, -64), up: P(0, -1), thread)
        k.line([(-20, -48), (20, -48)], 1.4, kind == 1 ? .glaze : .red)
        for x in [-26.0, 26] { k.cut([cap(x, 0, x * 0.96, -86, 2, 1.8)], .glaze) }
        k.cut([cap(-31, -84, 31, -84, 2.2, 2.2)], .red)
        for x in [-31.0, 31] { k.dot(x, -84, 1.4, .slip) }
        k.cut([cap(-28, -36, 28, -36, 1.3, 1.3)], .red)
        k.cut([cap(-28, -19, 28, -19, 1.1, 1.1)], .glaze)
        return k.done()
    }

    /// A kettle on its chain over a fire.
    static func cauldron(_ look: Look) -> Drawing {
        var k = Wool()
        for (x0, x1) in [(-23.0, 1.0), (23, -1)] { k.cut([.line([P(x0, 0), P(x1, -60)], width: 2.2)], .red) }
        k.line([(0, -57), (0, -42)], 1.4, .glaze)
        k.cut([.line(arcPts(0, -31, 11, 12, from: -84, to: 84, steps: 10), width: 1.8)], .glaze)
        k.cut([poly([(-10, -2), (-8, -11), (-5, -6), (-1, -14), (3, -7), (6, -12), (10, -2)])], .red)
        k.cut([poly([(-5, -2), (-3, -6), (-0.6, -9), (2, -5.4), (4, -2)])], .slip, edge: .glaze)
        k.cut([cap(-12, -1, 12, -1, 1.4, 1.4)], .glaze)
        k.cut([poly([(-15, -32), (15, -32), (14, -22), (7, -16), (-7, -16), (-14, -22)])], .glaze)
        k.cut([ell(0, -32, 14, 3)], .slip, edge: .glaze)
        if look.choice(0, of: 2) == 0 {
            k.line([(-12, -25), (12, -25)], 1.2, .slip)
        } else {
            for x in [-8.0, 0, 8] { k.dot(x, -25, 1.4, .slip) }
        }
        return k.done()
    }

    static func barrels(_ look: Look) -> Drawing {
        var k = Wool()
        func standing(_ x: Double, _ c: ThreadColor) {
            let hoop: ThreadColor = c == .slip ? .red : .slip
            k.cut([poly([(x - 9, 0), (x + 9, 0), (x + 11, -13), (x + 9, -27), (x - 9, -27), (x - 11, -13)])], c, edge: rim(c))
            for dx in [-4.0, 3] { k.line([(x + dx, -5), (x + dx * 1.2, -22)], 1, rim(c)) }
            for y in [-5.0, -22] { k.line([(x - 9.6, y), (x + 9.6, y)], 2, hoop) }
        }
        let c: [ThreadColor] = [[.red, .glaze], [.glaze, .slip], [.slip, .red]][look.choice(0, of: 3)]
        standing(-13, c[0])
        standing(11, c[1])
        // One on its side in front, with its end to us.
        k.cut([ell(31, -9, 9, 9)], c[0], edge: rim(c[0]))
        k.line(arcPts(31, -9, 6.6, 6.6, from: 0, to: 360, steps: 18), 1.2, c[0] == .slip ? .red : .slip)
        k.dot(31, -9, 1.5, rim(c[0]))
        return k.done()
    }

    static func churn(_ look: Look) -> Drawing {
        var k = Wool()
        let c: ThreadColor = [.slip, .red][look.choice(0, of: 2)]
        k.cut([cap(1, -27, 2, -47, 1.1, 1.1), cap(-3, -47, 7, -47, 1.2, 1.2)], .glaze)
        k.cut([poly([(-9, 0), (9, 0), (6, -27), (-6, -27)])], c, edge: rim(c))
        for (y, w) in [(-5.0, 8.4), (-15, 7.2), (-24, 6.2)] { k.line([(-w, y), (w, y)], 1.8, c == .slip ? .red : .slip) }
        k.cut([ell(0, -28, 7.4, 2)], .glaze)
        return k.done()
    }

    /// A chest with carved sides, for linen.
    static func chest(_ look: Look) -> Drawing {
        var k = Wool()
        let c: ThreadColor = [.red, .glaze][look.choice(0, of: 2)]
        for x in [-19.0, 19] { k.cut([poly([(x - 3.4, 0), (x + 3.4, 0), (x + 3, -8), (x - 3, -8)])], .glaze) }
        k.cut([poly([(-23, -4), (23, -4), (23, -20), (-23, -20)])], c)
        k.cut([.polygon(arcPts(0, -20, 25, 8, from: -90, to: 90, steps: 12))], c == .red ? .glaze : .red)
        switch look.choice(1, of: 3) {
        case 0: for x in [-15.0, -5, 5, 15] { k.cut([poly([(x, -17), (x + 3.6, -12), (x, -7), (x - 3.6, -12)])], .slip, edge: .glaze) }
        case 1: k.line((0...14).map { (i: Int) -> Point in let px: Double = -20 + Double(i) * 40 / 14, py: Double = i % 2 == 0 ? -8.4 : -15.6; return P(px, py) }, 1.5, .slip)
        default: for x in [-14.0, 0, 14] { k.line(arcPts(x, -7, 6, 9, from: -90, to: 90, steps: 8), 1.5, .slip) }
        }
        k.cut([ell(0, -20.6, 2.4, 2.8)], .slip, edge: .glaze)
        return k.done()
    }

    /// A dish of oil with a flame in it, on an iron spike.
    static func lamp(_ look: Look) -> Drawing {
        var k = Wool()
        let dish: ThreadColor = [.red, .glaze][look.choice(0, of: 2)], tall = [36.0, 46][look.choice(1, of: 2)]
        k.line([(0, 0), (0, -tall)], 2.4, .glaze)
        for side in [-1.0, 1] { k.line([(0, -7), (6 * side, -3), (7 * side, 0)], 1.8, .glaze) }
        switch look.choice(2, of: 3) {
        case 0: k.cut([ell(0, -tall / 2, 3, 3)], .glaze)
        case 1: for n in 0..<3 { k.cut([ell(0, -tall / 2 + Double(n - 1) * 5, 2.4, 1.6)], .glaze) }
        default: for side in [-1.0, 1] { k.line([(0, -tall / 2 + 5), (4 * side, -tall / 2), (0, -tall / 2 - 5)], 1.5, .glaze) }
        }
        k.cut([poly([(-9, -tall - 5), (9, -tall - 5), (5, -tall + 1), (-5, -tall + 1)])], dish)
        k.cut([poly([(-3.6, -tall - 6), (-3, -tall - 11), (0.6, -tall - 18), (3.4, -tall - 11), (3.2, -tall - 6)])], .slip, edge: .red)
        return k.done()
    }

    /// Bars of metal waiting for the fire.
    static func ingots(_ look: Look) -> Drawing {
        var k = Wool()
        let wools: [ThreadColor] = [[.slip, .glaze], [.glaze, .slip], [.slip, .slip]][look.choice(0, of: 3)]
        for (row, xs) in [[-10.0, 10], [0.0]].enumerated() {
            for x in xs {
                let y = -Double(row) * 9.4
                k.cut([poly([(x - 9, y), (x + 9, y), (x + 6, y - 8), (x - 6, y - 8)])], wools[row], edge: rim(wools[row]))
                k.line([(x - 3, y - 4.2), (x + 3, y - 4.2)], 1.3, .red)
            }
        }
        return k.done()
    }

    // MARK: Overhead, under a roof

    /// What flies up from a forge.
    static func sparks(_ look: Look) -> Drawing {
        var k = Wool()
        let shapes: [[(Double, Double)]] = [
            [(-26, -4), (-19, -17), (-9, -8), (-3, -22), (6, -12), (13, -26), (20, -6), (27, -17)],
            [(-20, -3), (-13, -13), (-22, -22), (-4, -8), (0, -20), (10, -28), (14, -11), (23, -20)],
            [(-28, -14), (-17, -6), (-12, -21), (-1, -14), (7, -4), (11, -19), (21, -12), (24, -25)],
        ]
        for (n, at) in shapes[look.choice(0, of: 3)].enumerated() {
            let (x, y) = at
            if n % 3 == 2 { k.cut([poly([(x, y - 4), (x + 2.6, y), (x, y + 4), (x - 2.6, y)])], .slip, edge: .red) }
            else { k.line([(x - 1.2, y + 2.4), (x + 1.2, y - 2.4)], 1.6, n % 2 == 0 ? .red : .slip) }
        }
        return k.done()
    }

    /// A lamp on three chains.
    static func hangingLamp(_ look: Look) -> Drawing {
        var k = Wool()
        let bowl: ThreadColor = [.red, .glaze][look.choice(0, of: 2)], drop = [34.0, 42][look.choice(1, of: 2)]
        for x in [-10.0, 10] { k.line([(0, -drop), (x, -6)], 1.2, .glaze) }
        k.line([(0, -drop), (0, -drop - 4)], 2, .glaze)
        k.cut([.polygon(arcPts(0, -6, 12, 9, from: 90, to: 270, steps: 12))], bowl)
        k.cut([poly([(-13, -8), (13, -8), (13, -5), (-13, -5)])], .slip, edge: .glaze)
        k.cut([poly([(-3.4, -9), (-2.8, -14), (0.6, -21), (3.2, -14), (3, -9)])], .slip, edge: .red)
        return k.done()
    }

    /// Roots of some tree above, come through the roof.
    static func roots(_ look: Look) -> Drawing {
        var k = Wool()
        let shapes: [[(Double, Double, Double)]] = [
            [(-27, -16, -7), (-13, -6, 5), (2, -20, -4), (15, -3, 6), (28, -18, 4)],
            [(-28, -4, 6), (-15, -19, -5), (-1, -8, 7), (13, -22, -4), (26, -10, -6)],
            [(-26, -20, 5), (-14, -12, -6), (0, -2, 4), (14, -14, 6), (27, -8, -5)],
        ]
        let wool: ThreadColor = [.glaze, .red][look.choice(1, of: 2)]
        for (x, y, sway) in shapes[look.choice(0, of: 3)] {
            k.line([(x, -32), (x + sway * 0.6, (y - 32) / 2), (x + sway, y)], 1.7, wool)
            k.line([(x + sway * 0.6, (y - 32) / 2), (x - sway * 0.7, y - 5)], 1.1, wool)
        }
        k.line([(-33, -32), (-12, -33.4), (10, -31.6), (34, -32.6)], 2.4, wool)
        return k.done()
    }

    /// A smith's tongs, shears and ladle on their pegs.
    static func toolRack(_ look: Look) -> Drawing {
        var k = Wool()
        k.cut([poly([(-29, -34), (29, -34), (29, -30), (-29, -30)])], [.red, .slip][look.choice(0, of: 2)], edge: .glaze)
        let order = [[0, 1, 2], [2, 0, 1], [1, 2, 0]][look.choice(1, of: 3)]
        for (n, tool) in order.enumerated() {
            let x = Double(n - 1) * 19
            switch tool {
            case 0:
                for s in [-1.0, 1] { k.line([(x - 3.4 * s, -29), (x, -14), (x + 4 * s, -8), (x + 1.4 * s, -2)], 1.6, .glaze) }
            case 1:
                for s in [-1.0, 1] { k.line([(x, -28), (x + 5 * s, -24), (x + 3 * s, -18)], 1.4, .glaze) }
                for s in [-1.0, 1] { k.cut([poly([(x + 0.8 * s, -18), (x + 4.4 * s, -18), (x + 0.8 * s, -3)])], .glaze) }
            default:
                k.line([(x, -29), (x, -10)], 1.8, .glaze)
                k.cut([.polygon(arcPts(x, -10, 6, 7, from: 90, to: 270, steps: 8))], .red)
            }
        }
        return k.done()
    }

    /// Bunches tied to a beam to dry.
    static func herbs(_ look: Look) -> Drawing {
        var k = Wool()
        let count = 3 + look.choice(0, of: 3), step = 15.0, half = Double(count - 1) * step / 2
        for n in 0..<count {
            let x = Double(n) * step - half, c: ThreadColor = [[.glaze, .red], [.red, .slip], [.slip, .glaze]][look.choice(1, of: 3)][n % 2]
            k.line([(x, -24), (x, -18)], 1.2, .glaze)
            for side in [-5.0, -2.6, 0, 2.6, 5] { k.line([(x, -18), (x + side, -4 + abs(side) * 0.5)], 1.2, .glaze) }
            for (dx, y) in [(-5.0, -2.0), (0, -3), (5, -2), (-2.6, -8), (2.6, -8)] { k.dot(x + dx, y, 1.6, c) }
        }
        k.cut([poly([(-half - 9, -28), (half + 9, -28), (half + 9, -24), (-half - 9, -24)])], .red)
        return k.done()
    }

    static func woodpile(_ look: Look) -> Drawing {
        var k = Wool()
        let rows = [5, 4, 3 - look.choice(0, of: 2)]
        for (r, n) in rows.enumerated() {
            for i in 0..<n {
                let x = (Double(i) - Double(n - 1) / 2) * 10.4, y = -5 - Double(r) * 8.8
                let c: ThreadColor = (i + r) % 2 == 0 ? .red : .slip
                k.cut([ell(x, y, 4.9, 4.7)], c, edge: .glaze)
                k.line(arcPts(x, y, 2.3, 2.2, from: 20, to: 300, steps: 8), 1, c == .red ? .slip : .glaze)
            }
        }
        for x in [-27.6, 27.6] { k.cut([cap(x, 0, x, -24, 1.4, 1.2)], .glaze) }
        return k.done()
    }

    static func fence(_ look: Look) -> Drawing {
        var k = Wool()
        // Wattle: rods bent in and out between stakes.
        for (r, y) in [-5.0, -10, -15, -20].enumerated() {
            let c: ThreadColor = r % 2 == 0 ? .red : .slip
            let pts = (0...16).map { P(-31 + Double($0) * 62 / 16, y + 1.5 * sin(Double($0) * .pi / 2 + Double(r) * .pi)) }
            k.cut([.line(pts, width: 2)], c, edge: rim(c))
        }
        for i in 0..<5 {
            let x = -28 + Double(i) * 14
            k.cut([poly([(x - 1.9, 0), (x + 1.9, 0), (x + 1.9, -25), (x, -29), (x - 1.9, -25)])], .glaze)
        }
        if look.choice(0, of: 2) == 1 {
            // Something hung out to dry.
            let c: ThreadColor = [.clay, .slip, .red][look.choice(1, of: 3)]
            let cloth = [P(-12, -27), P(12, -27), P(13, -7), P(-11, -6)]
            k.cut([.polygon(cloth)], c, edge: rim(c))
            k.work(.bars, in: cloth, origin: P(0, -16), up: P(0, -1), c == .red ? .slip : .red)
        }
        return k.done()
    }

    static func sledge(_ look: Look) -> Drawing {
        var k = Wool()
        if look.choice(0, of: 2) == 0 {
            // Loaded with sacks and a fur.
            k.cut([ell(-12, -16, 9, 7.6)], .red)
            k.cut([ell(4, -16, 9, 7.2)], .slip, edge: .glaze)
            k.line([(-2, -21), (8, -12)], 1, .glaze)
        } else {
            for (x, y) in [(-13.0, -13.0), (-4, -13), (5, -13), (-8.6, -20), (0.4, -20)] { k.cut([ell(x, y, 4.4, 4)], .red); k.dot(x, y, 1.2, .slip) }
        }
        k.cut([cap(-24, -8.6, 16, -8.6, 1.6, 1.6)], .glaze)
        for x in [-18.0, 10] { k.cut([cap(x, -8, x - 1, -2, 1.5, 1.5)], .glaze) }
        k.cut([.line([P(-29, -1.6), P(20, -1.6), P(28, -5), P(31, -12), P(27, -17)], width: 2.8)], .slip, edge: .glaze)
        k.line([P(30, -11), P(38, -8), P(46, -2)], 1.2, .glaze)
        return k.done()
    }

    /// A pair of skis and a pole, stood up in the snow.
    static func skis(_ look: Look) -> Drawing {
        var k = Wool()
        let c: [ThreadColor] = [[.glaze, .red], [.red, .slip]][look.choice(0, of: 2)]
        k.cut([cap(11, 0, 15, -66, 1, 1)], .glaze)
        k.cut([ell(11.4, -7, 5, 1.8, 4)], .slip, edge: .glaze)
        for (i, x) in [-8.0, 1].enumerated() {
            k.cut([.line([P(x, -1), P(x + 1, -76), P(x + 4, -83), P(x + 9, -86)], width: 4)], c[i], edge: rim(c[i]))
            k.line([(x - 0.8, -36), (x + 2, -36)], 2, c[i] == .slip ? .red : .slip)
            k.line([(x + 0.4, -8), (x + 0.9, -30)], 1, rim(c[i]))
        }
        k.line(arcPts(-2, 2, 17, 6, from: -84, to: 84, steps: 10), 1.6, .glaze)
        return k.done()
    }

    /// A standing stone, in the shape the Gotlanders gave theirs, with a ship
    /// on it and no writing.
    static func pictureStone(_ look: Look) -> Drawing {
        var k = Wool()
        k.cut([poly([(-17, 0), (17, 0), (13, -42), (19, -50), (17, -62), (8, -70), (0, -72), (-8, -70), (-17, -62), (-19, -50), (-13, -42)])], .clay, edge: .glaze)
        k.line([(-14.6, -5), (14.6, -5)], 1.4, .red)
        k.line([(-12, -38), (12, -38)], 1.4, .red)
        // The ship.
        k.line([P(-11, -20), P(-8, -13), P(-4, -11), P(4, -11), P(8, -13), P(11, -20)], 2, .glaze)
        k.line([(0, -12), (0, -32)], 1.2, .glaze)
        k.flat(poly([(-7, -32), (7, -32), (8, -19), (-8, -19)]), .red)
        for x in [-4.0, 0, 4] { k.line([(x, -31), (x, -20)], 1, .slip) }
        if look.choice(0, of: 2) == 0 {
            // A horse, above.
            k.line([P(-8, -44), P(-7, -51), P(5, -52), P(6, -44)], 1.8, .glaze)
            k.line([P(-3, -45), P(-3, -51)], 1.4, .glaze)
            k.line([P(5, -52), P(9, -60), P(13, -57)], 2.2, .glaze)
            k.line([P(-7, -51), P(-11, -46)], 1.2, .glaze)
        } else {
            // Two birds, above.
            for x in [-8.0, 6] { k.flat(ell(x, -54, 4.4, 2.4, -12), .glaze); k.line([P(x + 4, -56), P(x + 7, -60)], 1.8, .glaze); k.line([P(x, -52), P(x, -47)], 1, .glaze) }
        }
        return k.done()
    }

    // MARK: Growing things

    static func birch(_ look: Look) -> Drawing {
        var k = Wool()
        let leaf: ThreadColor = [.glaze, .slip, .red][look.choice(0, of: 3)]
        // Hanging twigs, with their leaves in pairs.
        let limbs: [(Double, Double, Double, Double)] = [(0, -38, -21, -54), (0, -46, 22, -62), (1, -58, -19, -74), (1, -66, 18, -82), (1, -78, -12, -92), (1, -82, 11, -96)]
        for l in limbs {
            k.cut([.line([P(l.0, l.1), P(l.2 * 0.6, l.3 - 1), P(l.2, l.3 + 4), P(l.2 * 1.05, l.3 + 17)], width: 1.6)], .glaze)
            for t in [0.25, 0.62, 1.0] {
                let x = l.2 * 1.03, y = l.3 + 4 + 14 * t
                for s in [-1.0, 1] { k.cut([ell(x + s * 3.2, y + 1.4, 2.8, 1.7, s * 48)], leaf, edge: rim(leaf)) }
            }
            k.cut([ell(l.2 * 0.55, l.3 - 4.4, 2.8, 1.8, -30)], leaf, edge: rim(leaf))
        }
        k.cut([poly([(-4.4, 0), (4.4, 0), (1.2, -99)])], .clay, edge: .glaze)
        for (x, y) in [(-1.4, -9.0), (1, -18), (-0.8, -27), (1.4, -37), (0, -47), (1, -58), (0.6, -70), (1, -82)] { k.line([(x - 1.6, y), (x + 1.4, y - 0.6)], 1.6, .glaze) }
        return k.done()
    }

    /// A rowan, red with berries.
    static func rowan(_ look: Look) -> Drawing {
        var k = Wool()
        k.cut([poly([(-4, 0), (4, 0), (2, -44), (-2, -44)])], .glaze)
        for (x, y) in [(-18.0, -52.0), (18, -54), (-9, -70), (10, -72)] { k.cut([cap(0, -34, x, y, 2.2, 1.4)], .glaze) }
        // Feathered leaves.
        func spray(_ x: Double, _ y: Double, _ turn: Double) {
            let a = turn * .pi / 180, d = P(sin(a), -cos(a)), n = P(cos(a), sin(a))
            k.line([P(x, y), P(x, y) + d * 17], 1.1, .glaze)
            for i in 1...4 { for s in [-1.0, 1] { let p = P(x, y) + d * (Double(i) * 4) + n * (s * 3.4); k.cut([.ellipse(center: p, rx: 3, ry: 1.5, rotation: turn + s * 28 - 10 * s)], .glaze) } }
        }
        for s in [(-18.0, -52.0, -70.0), (-18, -54, -22), (18, -54, 72), (18, -56, 24), (-9, -70, -32), (10, -72, 34), (0, -70, 2), (-6, -50, -60), (7, -50, 58)] { spray(s.0, s.1, s.2) }
        let berry: ThreadColor = [.red, .slip][look.choice(0, of: 2)]
        for (x, y) in [(-25.0, -52.0), (24, -54), (-14, -66), (15, -68), (0, -76), (0, -56)] {
            for (dx, dy) in [(0.0, -2.6), (-2.8, 0.4), (2.8, 0.4), (0, 3.4)] { k.cut([ell(x + dx, y + dy, 1.5, 1.5)], berry, edge: rim(berry)) }
        }
        return k.done()
    }

    static func ferns(_ look: Look) -> Drawing {
        var k = Wool()
        let sets: [[(Double, Double)]] = [[(-34, 20), (-12, 27), (14, 26), (36, 19)], [(-42, 17), (-18, 23), (6, 30), (30, 22)]]
        for (n, (lean, len)) in sets[look.choice(0, of: 2)].enumerated() {
            let root = P(Double(n) * 7 - 10, 0), a = lean * .pi / 180
            let pts = (0...8).map { i -> Point in let t = Double(i) / 8; return root + P(sin(a * (0.4 + t)) * len * t, -cos(a * (0.4 + t)) * len * t) }
            k.line(pts, 1.4, .glaze)
            for i in 1..<8 {
                let d = pts[i + 1] - pts[i - 1], size = (9 - Double(i)) * 0.82, len2 = (d.x * d.x + d.y * d.y).squareRoot(), u = P(d.x / len2, d.y / len2)
                for s in [-1.0, 1] { k.line([pts[i], pts[i] + P(-u.y, u.x) * (s * size) + u * (size * 0.5)], 1.3, n % 2 == 0 ? .glaze : .red) }
            }
        }
        return k.done()
    }

    static func mushrooms(_ look: Look) -> Drawing {
        var k = Wool()
        let c: ThreadColor = [.red, .slip][look.choice(0, of: 2)]
        for (x, h, w) in [(8.0, 11.0, 6.0), (-5, 17, 8.4)] {
            k.cut([poly([(x - 2.4, 0), (x + 2.4, 0), (x + 1.6, -h), (x - 1.6, -h)])], .clay, edge: .glaze)
            k.cut([.polygon(arcPts(x, -h, w, w * 0.86, from: -90, to: 90, steps: 12))], c, edge: rim(c))
            for (dx, dy) in [(-0.5, -0.36), (0.1, -0.62), (0.5, -0.3)] { k.dot(x + dx * w, -h + dy * w, 1, c == .red ? .clay : .red) }
        }
        k.line([(-16, 0), (-14, -6)], 1.2, .glaze)
        k.line([(-15, 0), (-18, -5)], 1.2, .glaze)
        return k.done()
    }

    static func reeds(_ look: Look) -> Drawing {
        var k = Wool()
        let heights: [[Double]] = [[26, 38, 31, 43, 29], [34, 27, 42, 33, 24]]
        for (i, h) in heights[look.choice(0, of: 2)].enumerated() {
            let x = -16 + Double(i) * 8, lean = Double(i - 2) * 1.6
            k.line([P(x, 0), P(x + lean * 0.3, -h * 0.5), P(x + lean, -h)], 1.3, .glaze)
            k.cut([cap(x + lean * 0.9, -h + 2, x + lean * 1.1, -h - 6, 2, 2)], .red)
            k.line([P(x + 1, 0), P(x + 5, -h * 0.34), P(x + 9 + lean, -h * 0.42)], 1.4, i % 2 == 0 ? .glaze : .slip)
        }
        return k.done()
    }
}
