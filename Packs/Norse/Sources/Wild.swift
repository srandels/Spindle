import Foundation
import LoomKit

/// The edge a wool needs to read on linen, and the wool its eye is put in with.
func rim(_ c: ThreadColor) -> ThreadColor { c == .slip || c == .clay ? .glaze : .clay }

/// The creatures of the country round about, which no story names. Drawn
/// like the rest: whole bodies in one wool, parted by a line. None of them is
/// anyone in disguise.
extension Things {
    private static func legs(_ k: inout Wool, _ feet: [(Double, Double, Double, Double)], _ r0: Double, _ r1: Double, _ c: ThreadColor) {
        for f in feet { k.cut([cap(f.0, f.1, f.2, f.3, r0, r1)], c, edge: rim(c)) }
    }

    private static func tint(_ look: Look, _ wools: [ThreadColor]) -> ThreadColor { wools[look.choice(0, of: wools.count)] }

    // MARK: Small ones

    static func hare(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .glaze, .slip, .clay]), e = rim(c)
        if look.choice(1, of: 2) == 1 {
            // Running, stretched out.
            k.cut([cap(-14, -11, -27, -5, 3, 1.6), cap(12, -10, 25, -5, 2.6, 1.4)], c, edge: e)
            k.cut([cap(-11, -13, 9, -14, 6.4, 5.4), cap(10, -15, 18, -18, 4.6, 4)], c, edge: e)
            k.cut([cap(-12, -12, -22, -3, 3.4, 1.6), cap(8, -11, 19, -2.6, 2.4, 1.4)], c, edge: e)
            k.cut([ell(19, -19, 5.2, 4, 14)], c, edge: e)
            k.cut([cap(16, -22, 3, -29, 1.9, 1.6)], c, edge: e)
            k.cut([cap(17, -22, 7, -32, 1.9, 1.5)], c, edge: e)
            k.cut([ell(-18.5, -16, 2.6, 2.2)], c == .clay ? .slip : .clay, edge: .glaze)
            k.dot(21, -20, 0.9, e)
            return k.done()
        }
        // Sitting up, listening.
        k.cut([ell(-13, -6, 2.8, 2.6)], c == .clay ? .slip : .clay, edge: .glaze)
        k.cut([cap(-4, -10, 5, -18, 8, 5)], c, edge: e)
        k.cut([cap(6, -13, 8, -2, 2.2, 1.6)], c, edge: e)
        k.cut([ell(-5, -8, 6.6, 6.4), cap(-6, -2, 3, -1.6, 1.9, 1.6)], c, edge: e)
        k.cut([ell(10, -24, 5.4, 4.3, 14)], c, edge: e)
        k.cut([cap(7, -27, 2, -40, 2, 1.5)], c, edge: e)
        k.cut([cap(10, -27.5, 9, -41, 2, 1.5)], c, edge: e)
        k.dot(12, -25, 0.95, e)
        return k.done()
    }

    static func hedgehog(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .red])
        let back = arcPts(-1, -2, 14, 13, from: -90, to: 84, steps: 12)
        for i in 0...11 { let p = back[i]; k.line([p, p + P((p.x + 1) * 0.22 - 1.4, (p.y + 2) * 0.24)], 1.5, c) }
        k.cut([poly([(8, -8), (14, -7), (22, -2.6), (14, -0.6), (6, -0.6)])], .clay, edge: .glaze)
        k.cut([.polygon(back + [P(11, -1), P(-15, -1)])], c)
        for (x, y) in [(-9.0, -5.0), (-3, -5), (3, -5), (-6, -9), (0, -9.4), (6, -8)] { k.line([(x, y), (x - 1.8, y - 2)], 1, .slip) }
        k.dot(15, -4.6, 0.9, .glaze)
        k.dot(22, -2.8, 1.2, .glaze)
        for x in [-8.0, 5.0] { k.cut([ell(x, -0.8, 2.6, 1.2)], .glaze) }
        return k.done()
    }

    /// Up on its hind legs, with a grain of barley.
    static func mouse(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .red])
        k.line([(-5, -2), (-12, -1.4), (-17, -5), (-14, -10)], 1.5, c)
        // One body, and a big round ear.
        for s in [ell(-1, -6.6, 6.6, 6.6), cap(-1, -9, 4, -15, 5, 4.4), poly([(1, -18.6), (6, -18.4), (13, -13), (6, -11), (1, -11)]), cap(-4, -1, 6, -1, 1.4, 1.2)] { k.flat(s, c) }
        k.cut([ell(0, -20, 4.4, 4.4)], c)
        k.dot(0, -20, 1.8, c == .red ? .slip : .red)
        k.dot(6, -15.4, 1, .clay)
        k.dot(13, -13, 1.3, c == .red ? .glaze : .red)
        k.cut([ell(8.6, -7, 2, 3.2)], .slip, edge: .glaze)
        k.flat(cap(2, -8.4, 7, -7.6, 1.2, 1), c)
        return k.done()
    }

    static func squirrel(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .glaze])
        k.cut([.line([P(-5, -3), P(-13, -7), P(-14, -17), P(-9, -24), P(-4, -22), P(-5.6, -18)], width: 5.4)], c)
        k.cut([ell(0, -8.6, 5.6, 8)], c)
        k.cut([ell(-1, -4.6, 5.4, 4.6), cap(-2, -1.6, 4.4, -1.5, 1.5, 1.3)], c)
        k.cut([ell(5.4, -18, 4.8, 4), poly([(1.6, -20), (1.4, -27), (5.4, -21.4)])], c)
        k.dot(6.8, -18.8, 0.9, .clay)
        k.cut([cap(3, -11.4, 8, -11, 1.5, 1.2)], c)
        k.cut([ell(10.4, -11.6, 2.5, 2.7)], .slip, edge: .glaze)
        return k.done()
    }

    static func otter(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .red])
        legs(&k, [(-12, -7, -15, -1.4), (11, -8, 14, -1.4)], 2.4, 1.8, c)
        k.cut([cap(-16, -8, -40, -2.2, 4, 1.2)], c)
        k.cut([.line([P(-17, -8), P(-8, -12.5), P(5, -11), P(15, -15), P(20, -20)], width: 10.4)], c)
        legs(&k, [(-15, -7, -11, -1.4), (8, -8, 6, -1.4)], 2.6, 1.8, c)
        k.cut([ell(23, -22, 6.6, 5), ell(28.4, -20.4, 3.2, 2.6)], c)
        k.cut([ell(19, -26.4, 1.8, 1.6)], c)
        k.dot(25, -23.2, 0.95, .clay)
        k.line([(21, -16), (12, -11), (1, -8)], 1, .clay)
        if look.choice(1, of: 2) == 1 {
            k.cut([ell(33, -18, 6.6, 2.5, 8), poly([(38, -17), (43.5, -20), (42.6, -13.4)])], .slip, edge: .glaze)
        } else {
            for dy in [-1.6, 1.2] { k.line([(30, -19.4 + dy * 0.4), (35, -19 + dy * 1.4)], 1, .glaze) }
        }
        return k.done()
    }

    // MARK: Wood and fell

    static func fox(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .red, .clay]), e = rim(c), sock: ThreadColor = .glaze
        func leg(_ x: Double, _ kx: Double, _ fx: Double) {
            k.cut([.line([P(x, -15), P(kx, -8), P(fx, -2)], width: 3)], c, edge: e)
            k.cut([cap(fx + (kx - fx) * 0.35, -4.6, fx + 1.2, -1.5, 1.5, 1.4)], sock)
        }
        leg(-11, -15, -18); leg(12, 16, 19)
        k.cut([cap(-15, -18, -27, -14, 2.8, 5), cap(-27, -14, -39, -12, 5, 1.6)], c, edge: e)
        k.cut([poly([(-32, -17), (-42, -11.4), (-32, -8.4)])], c == .clay ? .red : .clay, edge: .glaze)
        k.cut([cap(-12, -19, 10, -19.6, 6.2, 5.8), cap(10, -21, 17, -27, 5.2, 4.4)], c, edge: e)
        leg(-14, -13, -11); leg(9, 9.6, 7)
        k.cut([poly([(13, -31), (21, -32.6), (34, -24), (33.6, -21.6), (21, -22), (14, -24)])], c, edge: e)
        k.cut([poly([(13, -30), (12.4, -40), (18.4, -32.4)])], c, edge: e)
        k.cut([poly([(18, -31.6), (19.6, -41), (23.8, -31)])], c, edge: e)
        k.dot(23, -28, 1, e)
        k.dot(33.4, -23, 1.3, .glaze)
        return k.done()
    }

    static func bear(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .red])
        legs(&k, [(-20, -22, -16, -4), (24, -22, 29, -4)], 7, 5, c)
        k.cut([ell(-6, -32, 31, 17), ell(16, -35, 18, 17.5), cap(26, -38, 40, -36, 12, 9.4)], c)
        k.cut([cap(44, -33, 54, -30.6, 5.4, 4)], c)
        k.cut([ell(33, -47.4, 4, 4)], c)
        k.cut([ell(41, -46, 3.8, 3.8)], c)
        legs(&k, [(-27, -24, -29, -4), (12, -24, 12, -4)], 8, 5.4, c)
        for x in [-29.0, -16, 12, 29] {
            k.cut([ell(x + 3, -3, 6.6, 3)], c)
            for dx in [5.0, 7.4] { k.line([(x + dx, -2.4), (x + dx + 1.4, -0.4)], 1, .slip) }
        }
        k.dot(57, -32, 1.8, c == .glaze ? .red : .glaze)
        k.dot(46, -38, 1.1, .slip)
        for (x, y) in [(-24.0, -38.0), (-14, -43), (-2, -42), (-8, -33), (6, -35)] { k.line([(x, y), (x - 4, y + 5)], 1.2, .clay) }
        return k.done()
    }

    /// A bull elk, with his broad horns.
    static func elk(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .red]), horn: ThreadColor = .slip
        func leg(_ x: Double, _ kx: Double, _ fx: Double) {
            k.cut([.line([P(x, -42), P(kx, -22), P(fx, -4)], width: 4.6)], c)
            k.cut([poly([(fx - 2.6, -4), (fx + 3, -4), (fx + 4, 0), (fx - 2.6, 0)])], horn, edge: .glaze)
        }
        leg(-17, -21, -17); leg(17, 22, 25)
        func antler(_ dx: Double, _ dy: Double) {
            k.cut([poly([(35, -79), (30, -87), (19, -88), (9, -97), (16, -96), (14, -105), (22, -98), (23, -108), (29, -99), (33, -108), (36, -97), (43, -103), (41, -91), (39, -82)]
                         .map { ($0.0 + dx, $0.1 + dy) })], horn, edge: .glaze)
        }
        antler(7, 2)
        k.cut([ell(-2, -50, 26, 13.6), ell(15, -56, 14.4, 14.4), cap(22, -60, 34, -73, 9, 6.6)], c)
        k.cut([cap(36, -74, 51, -62, 6.2, 4.6), ell(53, -60.6, 5.4, 4.8)], c)
        k.cut([poly([(34, -66), (41, -63), (36.4, -51)])], c)
        k.cut([poly([(31, -78), (22, -82), (28, -74)])], c)
        antler(0, 0)
        k.dot(41, -72, 1.1, .slip)
        k.cut([poly([(-26, -54), (-31, -46), (-25, -46)])], c)
        leg(-21, -27, -24); leg(12, 13, 11)
        k.line([(2, -62), (-1, -50), (3, -40)], 1, .clay)
        return k.done()
    }

    static func reindeer(_ look: Look, white: Bool = false) -> Drawing {
        var k = Wool()
        let c: ThreadColor = white ? .clay : tint(look, [.red, .slip, .glaze]), e = rim(c)
        let horn: ThreadColor = white ? .slip : c == .slip ? .red : .slip
        func leg(_ x: Double, _ kx: Double, _ fx: Double) {
            k.cut([.line([P(x, -28), P(kx, -15), P(fx, -3)], width: 3.2)], c, edge: e)
            k.cut([poly([(fx - 2.4, -3), (fx + 2.6, -3), (fx + 3.6, 0), (fx - 2.4, 0)])], .glaze)
        }
        leg(-14, -18, -15); leg(13, 18, 20)
        func antler(_ dx: Double) {
            for pts in [[(25.0, -56.0), (17, -64), (15, -75), (21, -84)], [(17, -66), (9, -71)], [(15, -75), (8, -82)], [(18.4, -80), (26, -85)], [(25, -57), (35, -63), (36, -69)]] {
                k.cut([.line(pts.map { P($0.0 + dx, $0.1) }, width: 1.9)], horn, edge: horn == .slip ? .glaze : .clay)
            }
        }
        antler(6)
        k.cut([ell(0, -35, 20, 9.8), cap(13, -39, 24, -50, 7, 4.8)], c, edge: e)
        k.cut([cap(24, -51, 36, -46.6, 4.4, 2.9)], c, edge: e)
        k.cut([poly([(15, -34), (22, -44), (25, -42), (20, -29)])], c == .clay || c == .slip ? .clay : .slip, edge: .glaze)
        k.cut([poly([(21, -53), (14, -55.6), (20, -49)])], c, edge: e)
        antler(0)
        k.dot(28, -50.6, 1, e)
        k.cut([poly([(-18, -39), (-24, -36), (-18, -32)])], .clay, edge: .glaze)
        leg(-17, -22, -20); leg(9, 10, 8)
        return k.done()
    }

    static func owl(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .glaze, .clay]), e = rim(c), face: ThreadColor = c == .clay ? .clay : .slip
        // The stump it has chosen.
        k.cut([poly([(-9, 0), (9, 0), (7, -17), (-7, -15)])], c == .glaze ? .red : .glaze)
        k.line([(-2, -2), (-1, -12)], 1, .clay)
        k.cut([poly([(-5, -18), (5, -18), (3, -10), (-3, -10)])], c, edge: e)
        k.cut([ell(0, -26, 8.4, 10.6), poly([(-8, -33), (-7.4, -43), (-1, -37)]), poly([(8, -33), (7.4, -43), (1, -37)])], c, edge: e)
        k.cut([ell(-3.4, -32, 3.8, 3.8), ell(3.4, -32, 3.8, 3.8)], face, edge: e)
        for x in [-3.4, 3.4] { k.dot(x, -32, 1.5, .glaze) }
        k.cut([poly([(-1.3, -30), (1.3, -30), (0, -26.6)])], .red, edge: e)
        for (x, y) in [(-3.6, -23.4), (0, -23.4), (3.6, -23.4), (-1.8, -20), (1.8, -20)] { k.line([(x - 1.2, y - 0.8), (x, y + 0.8), (x + 1.2, y - 0.8)], 1, e) }
        return k.done()
    }

    static func ptarmigan(_ look: Look) -> Drawing {
        var k = Wool()
        // White in winter, speckled in summer.
        let c = tint(look, [.clay, .red]), e = rim(c)
        for x in [-2.0, 4.0] { k.cut([cap(x, -5, x + 0.6, -2, 1.7, 1.5), cap(x, -1.2, x + 4, -1.2, 1.2, 1)], .clay, edge: .glaze) }
        k.cut([poly([(-9, -12), (-21, -13), (-19, -6.6), (-8, -6)])], .glaze)
        k.cut([ell(0, -11, 11, 7.4, -10), cap(7, -15, 11, -20, 4.4, 3.4), ell(12, -21, 4, 3.6)], c, edge: e)
        k.cut([poly([(15, -22.6), (20, -20.6), (15, -19.4)])], .glaze)
        k.dot(12.8, -21.4, 0.9, e)
        k.line([(10, -24.6), (14, -24.8)], 1.6, c == .red ? .slip : .red)
        k.line([(-7, -12), (2, -9), (6, -12)], 1, e)
        if c == .red { for (x, y) in [(-6.0, -14.6), (-1, -15.4), (3, -14)] { k.dot(x, y, 0.8, .slip) } }
        return k.done()
    }

    static func crane(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.clay, .glaze]), e = rim(c), feeding = look.choice(1, of: 2) == 1
        k.line([(-1, -28), (2, -15), (-1, 0), (4, 0)], 1.4, .glaze)
        k.line([(4, -28), (6, -15), (4, 0), (9, 0)], 1.4, .glaze)
        k.cut([poly([(-9, -36), (-22, -28), (-19, -24), (-23, -21), (-6, -27)])], c == .clay ? .glaze : .red)
        let neck = feeding ? [P(9, -36), P(18, -38), P(23, -29), P(23, -17)] : [P(9, -36), P(16, -42), P(14, -52), P(17, -61)]
        k.cut([.line(neck, width: 3.6), ell(0, -33, 13, 7, -8)], c, edge: e)
        let h = neck[3]
        if feeding {
            k.cut([ell(h.x, h.y + 1, 3, 3.6)], .glaze)
            k.cut([poly([(h.x - 1.2, h.y + 4), (h.x + 1.6, h.y + 4), (h.x + 1.4, h.y + 14)])], .slip, edge: .glaze)
            k.dot(h.x - 1.4, h.y - 1, 1.2, .red)
        } else {
            k.cut([ell(h.x + 1, h.y, 3.8, 3)], .glaze)
            k.cut([poly([(h.x + 4, h.y - 1.4), (h.x + 4, h.y + 1.6), (h.x + 15, h.y + 1.6)])], .slip, edge: .glaze)
            k.dot(h.x, h.y - 2.4, 1.3, .red)
        }
        k.line([(-8, -33), (5, -31)], 1, e)
        return k.done()
    }

    // MARK: Farm

    static func sheep(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.clay, .slip, .glaze]), e = rim(c), face: ThreadColor = c == .glaze ? .red : .glaze
        legs(&k, [(-10, -10, -11, -1.4), (9, -10, 11, -1.4)], 1.9, 1.6, face)
        var fleece: [Shape] = [ell(-1, -20, 15, 8.6)]
        for i in 0..<12 { let a = Double(i) * 30 * .pi / 180; fleece.append(ell(-1 + sin(a) * 14, -20 - cos(a) * 8, 4.4, 4.2)) }
        k.cut(fleece, c, edge: e)
        legs(&k, [(-13, -11, -14, -1.4), (6, -11, 6, -1.4)], 2, 1.6, face)
        k.cut([cap(16, -27, 23, -21.6, 5, 3.4)], face)
        k.cut([poly([(13, -30), (6.6, -28.6), (13, -25.6)])], face)
        if look.choice(1, of: 2) == 1 { k.cut([.line([P(15, -32), P(9, -35), P(6, -30), P(9, -26.6), P(12, -28)], width: 2.6)], .slip, edge: .glaze) }
        k.dot(19.4, -26, 0.95, .slip)
        for (x, y) in [(-10.0, -22.0), (-4, -25), (2, -21), (-6, -17), (6, -25)] { k.line([P(x - 2, y), P(x, y + 1.6), P(x + 2, y)], 1, c == .glaze ? .clay : .glaze) }
        return k.done()
    }

    static func cow(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .clay, .glaze]), e = rim(c), patch: ThreadColor = c == .clay ? .red : .clay
        func leg(_ x: Double, _ f: Double) {
            k.cut([cap(x, -20, f, -4, 3.6, 2.4)], c, edge: e)
            k.cut([poly([(f - 2.8, -3.6), (f + 2.8, -3.6), (f + 3.4, 0), (f - 2.8, 0)])], c == .glaze ? .red : .glaze)
        }
        leg(-20, -21); leg(17, 19)
        k.line([(-27, -40), (-34, -33), (-34, -16)], 1.8, .glaze)
        k.cut([ell(-34, -13, 2, 3.6)], c == .glaze ? .red : .glaze)
        k.cut([poly([(-27, -42), (24, -43), (25, -24), (16, -17), (-24, -18), (-29, -26)])], c, edge: e)
        k.cut([ell(-12, -16.4, 5.4, 3.4)], .slip, edge: .glaze)
        leg(-24, -26); leg(12, 11)
        for s in [ell(-12, -35, 7.4, 5, 10), ell(8, -27, 6, 5, -14), ell(13, -38, 4.6, 3)] { k.flat(s, patch) }
        k.cut([cap(22, -38, 30, -44, 8, 5.6), cap(31, -45, 41, -36, 5.8, 4)], c, edge: e)
        k.cut([ell(43, -34.6, 3.4, 3.2)], .slip, edge: .glaze)
        k.cut([poly([(27, -49), (20, -50), (25, -45)])], c, edge: e)
        k.cut([.line([P(30, -50), P(29, -57), P(34, -61)], width: 2.2)], .slip, edge: .glaze)
        k.dot(35, -44, 1.1, e)
        return k.done()
    }

    static func hen(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .clay, .glaze, .slip]), e = rim(c), comb: ThreadColor = c == .red ? .slip : .red
        for x in [-1.0, 3.6] { k.line([(x, -6), (x, 0), (x + 3, 0)], 1.2, .glaze) }
        k.cut([poly([(-5, -9), (-13, -22), (-17, -18), (-18, -13), (-8, -7)])], c == .glaze ? .red : .glaze)
        k.cut([ell(0, -11, 9.4, 6.6, -12), cap(6, -13, 9.6, -20, 4.2, 2.8), ell(10, -21, 3.2, 3)], c, edge: e)
        for x in [8.0, 10.4, 12.6] { k.dot(x, -24.6, 1.3, comb) }
        k.cut([poly([(13, -22), (17.4, -20.4), (13, -19.4)])], .slip, edge: .glaze)
        k.dot(12.6, -17.6, 1.3, comb)
        k.dot(10.8, -21.4, 0.8, e)
        k.line([(-6, -12), (0, -8.4), (4.6, -12)], 1, e)
        return k.done()
    }

    /// The small dog of the northern farms, its tail in a curl.
    static func dog(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.clay, .red, .slip]), e = rim(c), collar: ThreadColor = c == .red ? .slip : .red
        legs(&k, [(-9, -12, -8, -1.6), (9, -12, 12, -1.6)], 2.3, 1.7, c)
        k.cut([.line([P(-11, -18), P(-17, -24), P(-15, -30), P(-9, -29), P(-9, -25)], width: 4)], c, edge: e)
        k.cut([cap(-9, -16, 8, -17, 6, 6.4), cap(9, -18, 13, -26, 5.6, 4.6)], c, edge: e)
        legs(&k, [(-12, -13, -14, -1.6), (7, -13, 7, -1.6)], 2.5, 1.7, c)
        k.cut([ell(14, -28, 5.6, 4.8), poly([(16, -31), (25, -26.6), (24.6, -24), (15, -23.6)])], c, edge: e)
        k.cut([poly([(9, -30), (8, -38.6), (14, -32.4)])], c, edge: e)
        k.cut([poly([(14, -32), (16, -39.6), (19, -31)])], c, edge: e)
        k.dot(17, -28.4, 1, .glaze)
        k.dot(24.4, -26, 1.3, .glaze)
        k.line([(7.4, -24.4), (15, -20.4)], 2, collar)
        return k.done()
    }

    // MARK: Shore and water

    static func seal(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .clay, .red]), e = rim(c)
        k.cut([poly([(-24, -8), (-40, -15), (-34, -7), (-41, -2), (-26, -2)])], c, edge: e)
        k.cut([cap(-24, -6, -2, -10, 4.6, 9.4), cap(-2, -10, 14, -17, 9.4, 8), cap(14, -17, 20, -26, 7.4, 5.6)], c, edge: e)
        k.cut([ell(21, -28, 6.6, 5.6), ell(26.6, -26.4, 3.4, 2.8)], c, edge: e)
        k.cut([poly([(8, -9), (3, 0), (17, -0.6), (15, -8)])], c, edge: e)
        k.dot(23.4, -29.6, 1.2, e)
        for dy in [0.0, 2.2] { k.line([(28, -26 + dy), (33.6, -26.6 + dy * 2)], 1, .glaze) }
        for (x, y) in [(-16.0, -9.0), (-8, -13), (-5, -6), (3, -15), (8, -20)] { k.dot(x, y, 1.1, c == .clay ? .glaze : .slip) }
        return k.done()
    }

    /// Leaping clear of the water.
    static func salmon(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.red, .slip]), e = rim(c), spot: ThreadColor = c == .red ? .slip : .red
        let pts = arcPts(0, -10, 19, 22, from: -62, to: 62, steps: 12)
        func r(_ i: Int) -> Double { [2.0, 2.2, 3, 4, 5, 5.8, 6.2, 6.2, 5.8, 5.2, 4.4, 3.4, 2.4][i] }
        k.cut([poly([(-16, -20), (-29, -16), (-23, -13), (-25, -5)])], c, edge: e)
        k.cut([poly([(-3, -37), (2, -43), (7, -36)])], c, edge: e)
        k.cut((0..<12).map { cap(pts[$0], pts[$0 + 1], r($0), r($0 + 1)) }, c, edge: e)
        k.cut([poly([(4, -28), (1, -20), (9, -26)])], c, edge: e)
        for i in [3, 5, 7] { k.dot(pts[i] + P(0, -1), 1, spot) }
        k.dot(pts[11] + P(-0.4, -1), 1.1, e)
        k.line([pts[10] + P(-4, 2), pts[10] + P(1.4, -4)], 1, e)
        // Where it came out, and where it will go in.
        for x in [-20.0, 18] {
            k.line(arcPts(x - 4, -1, 5, 5, from: -100, to: 70, steps: 6), 1.5, .glaze)
            k.line(arcPts(x + 6, -1, 5, 5, from: -70, to: 100, steps: 6), 1.5, .glaze)
            k.dot(x + 1, -10, 1, .glaze)
        }
        return k.done()
    }

    static func whale(_ look: Look) -> Drawing {
        var k = Wool()
        let c = tint(look, [.glaze, .red])
        // The tail, standing out of the sea a little way behind.
        k.cut([poly([(-53, 0), (-51, -14), (-46, -21), (-58, -31), (-44, -30), (-38, -24), (-33, -31), (-19, -33), (-30, -22), (-36, -14), (-38, 0)])], c)
        // The back and the great blunt head.
        let back = [P(-28, 0), P(-18, -9), P(-4, -18), P(12, -25), P(28, -28), P(42, -26), P(52, -19), P(56, -9), P(55, 0)]
        k.cut([.polygon(back)], c)
        k.cut([poly([(-6, -17), (-9, -25), (4, -21)])], c)
        k.line([(56, -9), (42, -9), (32, -12), (28, -16)], 1.2, .clay)
        for i in 0..<4 { k.line([(30 + Double(i) * 6, -6 + Double(i % 2)), (28 + Double(i) * 6, 0)], 1, .slip) }
        k.dot(30, -18.6, 1.4, .slip)
        // Its breath.
        for s in [-1.0, 1.0] { k.line([P(30, -30), P(30 + s * 2, -40), P(30 + s * 7, -46), P(30 + s * 12, -44), P(30 + s * 12, -40)], 1.6, .glaze) }
        for (x, y) in [(30.0, -50.0), (22, -52), (38, -52)] { k.dot(x, y, 1, .glaze) }
        return k.done()
    }

    static func puffin(_ look: Look) -> Drawing {
        var k = Wool()
        // On its own bit of rock.
        k.cut([poly([(-14, 0), (-11, -7), (-2, -10), (9, -8), (14, 0)])], tint(look, [.red, .clay]), edge: look.choice(0, of: 2) == 0 ? .clay : .glaze)
        for x in [-1.0, 3.6] { k.cut([cap(x, -13, x + 2.4, -9.6, 1.2, 1.2)], .red) }
        k.cut([ell(-0.6, -20.6, 6.4, 9, 12), poly([(-5, -16), (-11, -10), (-4, -12.4)])], .glaze)
        k.cut([ell(2.4, -18.8, 3.6, 6.4, 12)], .clay, edge: .glaze)
        k.cut([ell(3.4, -31, 5.4, 5)], .glaze)
        k.cut([ell(4.8, -30.6, 3, 3)], .clay, edge: .glaze)
        k.dot(5.2, -31.2, 0.9, .glaze)
        k.cut([poly([(8, -34), (13, -32.4), (15.4, -28), (8, -27)])], .red)
        k.line([(10.8, -33), (10.8, -27.6)], 1, .slip)
        return k.done()
    }

    // MARK: In the air

    static func swallow(_ look: Look) -> Drawing {
        var k = Wool()
        k.cut([poly([(-6, -8), (-21, -14), (-12, -8.4), (-22, -3), (-6, -6)])], .glaze)
        k.cut([poly([(-1, -9), (6, -9), (3, -18), (-9, -28), (-5, -17)])], .glaze)
        k.cut([ell(0, -7.4, 8, 3.4, -8), ell(8, -9, 3.4, 3)], .glaze)
        k.cut([poly([(-3, -6), (5, -7), (0, 2), (-10, 7), (-6, 1)])], .glaze)
        k.cut([ell(9.6, -7.6, 1.8, 1.4)], .red)
        k.line([(11, -9.4), (14, -8.8)], 1.2, .glaze)
        return k.done()
    }

    /// Wild geese, going over in a long line.
    static func geese(_ look: Look) -> Drawing {
        var k = Wool()
        let spots: [(Double, Double)] = look.choice(0, of: 2) == 0
            ? [(30, -22), (12, -15), (-6, -8), (-24, -1), (14, -31), (-4, -37)] : [(34, -8), (16, -13), (-2, -18), (-20, -23), (-38, -28)]
        for (i, s) in spots.enumerated() {
            k.cut([.line([P(s.0 - 7, s.1 + 1), P(s.0, s.1), P(s.0 + 8, s.1 - 2.4)], width: 2.6), ell(s.0 - 1.6, s.1 + 0.4, 4.6, 2.4)], .glaze)
            let up = i % 2 == 0
            k.cut([poly([(s.0 - 3, s.1), (s.0 + 2, s.1 - 0.6), (s.0 - 4, s.1 + (up ? -9 : 8))])], .glaze)
        }
        return k.done()
    }

    static func cloud(_ look: Look) -> Drawing {
        var k = Wool()
        // Laid in rolls, like a fleece.
        let rolls: [(Double, Double, Double)] = look.choice(0, of: 2) == 0
            ? [(-20, -8, 7), (-8, -14, 9), (7, -15, 10), (21, -9, 7)] : [(-26, -7, 6), (-13, -11, 8), (1, -9, 7), (14, -13, 9), (28, -7, 6)]
        k.cut(rolls.map { ell($0.0, $0.1, $0.2, $0.2 * 0.82) } + [cap(rolls[0].0, -5, rolls[rolls.count - 1].0, -5, 4, 4)], .clay, edge: .glaze)
        for r in rolls { k.line(arcPts(r.0, r.1 + 1, r.2 * 0.5, r.2 * 0.46, from: -80, to: 100, steps: 7), 1, .glaze) }
        return k.done()
    }

    /// The northern lights: a hanging of light, with no wind in it.
    static func northernLights(_ look: Look) -> Drawing {
        var k = Wool()
        let turn = Double(look.choice(0, of: 4)) * 1.3
        for i in 0..<24 {
            let x = -46 + Double(i) * 4, t = Double(i) / 23
            let foot = -12 + 6 * sin(t * 7 + turn), height = 15 + 8 * sin(t * 11 + turn * 2) + 6 * sin(t * .pi)
            k.line([(x, foot), (x + 2, foot - height)], 1.5, [.slip, .red, .slip, .glaze][i % 4])
        }
        k.line((0..<24).map { i in P(-46 + Double(i) * 4, -10 + 6 * sin(Double(i) / 23 * 7 + turn)) }, 1.3, .glaze)
        return k.done()
    }
}
