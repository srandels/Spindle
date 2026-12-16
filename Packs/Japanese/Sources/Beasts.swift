import Foundation
import LoomKit

/// Animals of the mountain, the farmyard and the sea, in the same hand as the dog and the ox.
extension Things {
    /// Someone astride: their hips are set down on the back of what they ride.
    static func riding(_ who: Who, holds: Carried?, at seat: Point, scale: Double = 1, legs: Bool = true) -> Drawing {
        let astride = Pose(lean: 3, frontThigh: 66, frontKnee: 66, backThigh: 52, backKnee: 50,
                           frontArm: 34, frontElbow: 40, backArm: 10, backElbow: 40)
        var rng = SeededRandom(seed: 7)
        let d = Person.draw(who, pose: astride, holds: holds, stool: false, legs: legs, rng: &rng)
        let hip = d.anchors["hip"] ?? P(0, -20)
        return d.transformed(scale: scale, mirrored: false, dx: seat.x - hip.x * scale, dy: seat.y - hip.y * scale)
    }

    /// Puts one drawing over another and keeps its feet on the ground.
    static func laid(_ over: Drawing, on under: Drawing) -> Drawing {
        var d = under
        d.append(over)
        d.anchors = ["feet": P(0, 0)]
        return d
    }

    // MARK: The mountain

    /// The black bear of the mountains, with the bare crescent at her throat.
    static func bear(_ variant: String?) -> Drawing {
        var k = Ink()
        func face(_ x: Double, _ y: Double) {
            k.group([ell(x - 7, y - 10, 4, 4), ell(x + 4, y - 10.5, 4, 4)], .glaze)
            k.flat(ell(x - 7, y - 10, 1.9, 1.9), .clay); k.flat(ell(x + 4, y - 10.5, 1.9, 1.9), .clay)
            k.group([ell(x, y, 12, 10.5)], .glaze)
            k.group([cap(x + 7, y + 3, x + 13.5, y + 4, 5.2, 4)], .clay)
            k.flat(ell(x + 16, y + 2, 2.4, 2), .glaze)
            k.line([(x + 9, y + 6.4), (x + 15, y + 6)], 1)
            k.dot(P(x + 3.4, y - 2.6), 1.7, .clay); k.dot(P(x + 3.9, y - 2.6), 0.8)
        }
        if variant == "sit" {
            k.group([ell(-2, -25, 21, 24)], .glaze)
            k.group([cap(-2, -9, 16, -8, 9, 7), ell(21, -9, 5.5, 8)], .glaze)
            k.line(arcPts(-2, -9, 19, 9.5, from: -20, to: 60, steps: 8), 1.2, .clay)
            k.flat(ell(22, -9, 2.6, 4.4), .clay)
            k.group([cap(4, -38, 19, -24, 7, 5.5)], .glaze)
            k.line([(-1, -35), (15, -19)], 1.2, .clay)
            for y in [-27.0, -24, -21] { k.line([(21.5, y), (25.5, y + 0.6)], 1, .clay) }
            face(8, -58)
            k.line([(-1, -46), (6, -42), (14, -46)], 2.8, .clay)
            return k.done()
        }
        k.group([cap(15, -22, 11, -4, 6.5, 5), cap(-23, -22, -26, -4, 7, 5.2)], .glaze)
        k.group([ell(-5, -30, 31, 17), ell(13, -33, 15, 15.5), ell(-32, -34, 4, 3.4), cap(18, -36, 30, -38, 11, 10),
                 cap(20, -20, 21, -4, 7, 5.4), cap(-18, -20, -17, -4, 8, 5.6)], .glaze)
        k.line(arcPts(-18, -22, 13, 15, from: -30, to: 100, steps: 9), 1.2, .clay)
        k.line([(13, -24), (13.5, -8)], 1.2, .clay)
        for x in [21.0, -17, 11, -26] { for d in [0.0, 3] { k.line([(x + 2 + d, -2.6), (x + 4 + d, -1)], 1, .clay) } }
        face(33, -42)
        k.line([(17, -32), (23, -28), (30, -30)], 2.8, .clay)
        if variant == "ridden" { return laid(riding(.kintaro, holds: .axe, at: P(-6, -50)), on: k.done()) }
        return k.done()
    }

    static func hare(_ look: Look = .plain) -> Drawing {
        let coat = look.choice(0, of: 4)
        var k = Ink()
        k.group([ell(-17, -8, 4, 3.8)], .clay)
        k.group([cap(8, -30, -2, -50, 2.6, 2.8)], .clay)
        k.group([ell(-5, -11, 12.5, 10), cap(3, -15, 9, -25, 7, 5.5), ell(12, -28, 7.4, 6.4), cap(11, -32, 7, -53, 2.8, 3)], .clay)
        k.line([(10.6, -35), (7.4, -51)], 1.6, .red)
        if coat == 1 { k.flat(ell(-7, -14, 7, 4.6, -20), .slip); k.flat(ell(-0.6, -48, 2, 2.4), .slip) }
        if coat == 2 { for (x, y) in [(-9.0, -15.0), (-4, -17), (-11, -9)] { k.flat(ell(x, y, 2, 1.6), .glaze) }; k.flat(ell(7.4, -52.6, 2.2, 2.6), .glaze) }
        if coat == 3 { k.line([(2, -23), (12, -19)], 1.8, .red); k.line([(3, -22), (-2, -18)], 1.4, .red) }
        k.group([cap(6, -12, 9, -2, 2.8, 2.2)], .clay)
        k.group([cap(-9, -3, 3, -2.2, 3.2, 2.2)], .clay)
        k.line(arcPts(-7, -9, 7, 7, from: -20, to: 120, steps: 8), 1)
        k.dot(P(14, -29), 1.5, .red)
        k.line([(18.5, -26), (15.5, -24.6)], 1); k.line([(17, -26.5), (24, -28.5)], 0.8); k.line([(17, -25.5), (24, -25)], 0.8)
        return k.done()
    }

    static func deer() -> Drawing {
        var k = Ink()
        k.group([cap(13, -38, 11, -2, 3, 1.8), cap(-15, -38, -20, -20, 4.4, 2.4), cap(-20, -20, -17, -2, 2.4, 1.8)], .slip)
        k.group([ell(0, -44, 21, 10), cap(14, -47, 24, -68, 7.5, 5), ell(28, -73, 6.6, 5.2), cap(30, -72, 38, -69, 4, 2.6),
                 cap(17, -38, 18, -2, 3.4, 1.9), cap(-13, -40, -14, -20, 5.4, 2.6), cap(-14, -20, -11, -2, 2.6, 1.9)], .slip)
        k.group([poly([(-19, -50), (-26, -46), (-20, -42)])], .clay)
        for (x, y) in [(-12.0, -49.0), (-5, -46), (2, -50), (8, -45), (-9, -41), (0, -40)] { k.dot(P(x, y), 1.7, .clay) }
        k.group([poly([(23, -76), (14, -79), (21, -71)])], .slip)
        // Antlers, branching like the trees he walks under.
        for (dx, w) in [(0.0, 2.2), (-5.0, 1.8)] {
            k.line([(26 + dx, -78), (22 + dx, -90), (27 + dx, -103)], w)
            k.line([(22.5 + dx, -89), (31 + dx, -95)], w * 0.8); k.line([(24 + dx, -96), (16 + dx, -103)], w * 0.8)
        }
        k.dot(P(29.5, -74), 1.1); k.dot(P(39.6, -69.4), 1.5)
        k.line([(33, -68), (38, -67)], 1)
        return k.done()
    }

    // MARK: The farmyard

    /// A sparrow in flight, drawn larger than life: grey cap, bare cheek with its black spot.
    static func sparrow() -> Drawing {
        var k = Ink()
        k.group([poly([(-9, -14), (-25, -17), (-26, -12), (-23, -9), (-9, -9)])], .slip)
        k.group([poly([(3, -17), (10, -17), (14, -33), (6, -33)])], .slip)
        k.group([ell(0, -12, 12, 7.2, -10), ell(12, -17, 7.2, 6.6)], .clay)
        k.flat(poly([(18, -19), (14.5, -23), (9, -23), (5, -19.5), (4.4, -15), (9, -18)]), .slip)
        k.line([(18, -19), (9, -18), (4.4, -15)], 1)
        k.dot(P(10.6, -14.6), 1.5); k.dot(P(14.4, -17.6), 1)
        k.flat(poly([(18.4, -18.4), (24.5, -15.6), (18.2, -14)]), .glaze)
        k.flat(ell(15, -11.6, 2.8, 1.7), .glaze)
        k.group([poly([(-6, -14), (6, -15), (0, -33), (-14, -38), (-13, -24)])], .slip)
        k.line([(-11, -33), (-3, -17)], 1); k.line([(-6, -34), (1, -17)], 1)
        k.line([(-11, -24), (3, -22)], 1.6, .clay)
        return laid(k.done().transformed(scale: 1, mirrored: false, dx: 0, dy: -42), on: Drawing())
    }

    static func swallow() -> Drawing {
        var k = Ink()
        k.flat(poly([(-8, -13), (-32, -22), (-18, -12), (-34, -8), (-8, -9)]), .glaze)
        k.flat(poly([(2, -14), (8, -14), (4, -34), (-10, -44)]), .glaze)
        k.group([ell(0, -11, 11, 4.6, -8), ell(11, -15, 4.8, 4.3)], .glaze)
        k.flat(ell(1, -9, 7, 2.2, -8), .clay); k.flat(ell(12.4, -12.8, 2.4, 1.8), .red)
        k.flat(poly([(15, -16.6), (20, -14.6), (15, -13.4)]), .glaze)
        k.dot(P(12, -16.4), 0.9, .clay)
        return laid(k.done().transformed(scale: 1, mirrored: false, dx: 0, dy: -62), on: Drawing())
    }

    // MARK: The sea

    /// An old turtle, trailing weed, as turtles do in pictures once they are very old.
    static func turtle(_ variant: String?, look: Look = .plain) -> Drawing {
        let shell = look.choice(0, of: 5)
        var k = Ink()
        for (i, y) in [-9.0, -6, -3.4].enumerated() {
            k.line([(-22, -9), (-32, y + 1), (-41 - Double(i) * 2, y - 2), (-50 + Double(i) * 3, y + 1)], 2.2, i == 1 ? .glaze : .slip)
        }
        k.group([cap(-12, -8, -19, -2.6, 4, 3), cap(12, -8, 17, -2.6, 4, 3)], .clay)
        k.group([cap(17, -11, 30, -20, 4.6, 4.2), ell(33, -22.5, 6.4, 5.2)], .clay)
        k.dot(P(35, -23.6), 1.1); k.line([(34, -19.6), (38.6, -20.6)], 1)
        k.line([(21, -11), (25, -14)], 1); k.line([(23, -17), (27, -20)], 1)
        var dome = arcPts(0, -8, 23, 20, from: -90, to: 90, steps: 16)
        dome += [(21, -4.5), (-21, -4.5)]
        k.group([poly(dome)], .slip)
        // The plates of the shell.
        k.line([(-21, -10), (21, -10)], 1.2)
        if shell > 0 {
            let within = arcPts(0, -11, 20, 15, from: -88, to: 88, steps: 16).map { P($0.0, $0.1) }
            switch shell {
            case 1:
                // Six-sided plates, one in another.
                for (x, y) in [(-11.0, -16.5), (0, -20), (11, -16.5)] {
                    let six: [(Double, Double)] = (0...6).map { i in let t = Double(i) * 60 * .pi / 180; return (x + sin(t) * 5, y - cos(t) * 5) }
                    k.line(six, 1.2, .clay); k.dot(P(x, y), 1.4, .red)
                }
            case 2: k.lay(.waves, in: within, from: P(0, -11), .clay)
            case 3:
                for (w, h) in [(19.0, 14.0), (13, 9.5), (7, 5)] { k.line(arcPts(0, -11, w, h, from: -88, to: 88, steps: 12), 1.3, w == 13 ? .red : .clay) }
            default:
                for (x, y) in [(-14.0, -14.0), (-7, -19), (0, -24), (7, -19), (14, -14), (0, -15)] { k.dot(P(x, y), 2.4, .clay); k.dot(P(x, y), 1, .red) }
            }
            for x in [-15.0, -5, 5, 15] { k.line([(x, -10), (x, -5)], 1) }
        } else {
        for x in [-8.0, 8] { k.line([(x * 0.7, -27), (x, -19), (x * 0.7, -10)], 1.2) }
        k.line([(-18, -18), (-8, -19)], 1.2); k.line([(18, -18), (8, -19)], 1.2)
        for x in [-15.0, -5, 5, 15] { k.line([(x, -10), (x, -5)], 1) }
        k.flat(ell(0, -18.5, 3.4, 4.4), .red)
        }
        k.group([cap(-14, -6, -11, -2.4, 4, 3), cap(14, -6, 23, -2.6, 4, 3)], .clay)
        if variant == "ridden" {
            let great = k.done().transformed(scale: 1.5, mirrored: false, dx: 0, dy: 0)
            return laid(riding(.fisherman, holds: nil, at: P(-2, -46)), on: great)
        }
        return k.done()
    }

    /// The jellyfish: with a shell and four legs, as he used to be, or soft, as he is.
    static func jellyfish(_ variant: String?, look: Look = .plain) -> Drawing {
        let pattern = look.choice(0, of: 4)
        var k = Ink()
        if variant == "soft" {
            let y = -62.0
            for (i, x) in [-17.0, -10, -3, 4, 11, 18].enumerated() {
                var pts: [(Double, Double)] = []
                for j in 0...10 { let t = Double(j) / 10; pts.append((x + 3 * sin(t * 7 + Double(i) * 1.1), y + t * (i % 2 == 0 ? 44 : 34))) }
                k.group([path(pts, i % 2 == 0 ? 1.8 : 1)], i % 3 == 1 ? .red : .clay)
            }
            var bell = arcPts(0, y + 2, 27, 28, from: -90, to: 90, steps: 18)
            for i in 0..<6 { let x = 22.5 - Double(i) * 9; bell += [(x, y + 6), (x - 4.5, y + 1)] }
            k.group([poly(bell)], .clay)
            for (x, yy) in [(-9.0, -78.0), (0, -82), (9, -78), (0, -74)] { k.line(arcPts(x, yy, 3, 2.6, from: 0, to: 360, steps: 10), 1.2, .red) }
            k.line(arcPts(0, y + 1, 21, 21, from: -80, to: -35, steps: 6), 1.2, .slip)
            // Eyes shut, and perfectly content.
            k.line(arcPts(7, -67, 2.6, 2.2, from: 90, to: 270, steps: 6), 1.2); k.line(arcPts(17, -67, 2.6, 2.2, from: 90, to: 270, steps: 6), 1.2)
            return k.done()
        }
        k.group([cap(-13, -12, -15, -2.6, 4, 3.2), cap(8, -12, 7, -2.6, 4, 3.2)], .clay)
        k.group([ell(0, -20, 23, 14), cap(-7, -10, -7, -2.6, 4.2, 3.4), cap(15, -11, 17, -2.6, 4.2, 3.4)], .clay)
        // Two round eyes, a willing smile, and a frill where the arms will be.
        k.group([ell(9, -20, 3.2, 3.6), ell(18, -20, 2.8, 3.4)], .clay)
        k.dot(P(10, -19.6), 1.6); k.dot(P(18.8, -19.6), 1.5)
        k.line(arcPts(13.5, -13.4, 4.6, 2.8, from: 100, to: 260, steps: 6), 1.4, .red)
        for x in [-16.0, -9, -2] { k.line(arcPts(x, -13, 3.4, 3, from: 90, to: 270, steps: 6), 1) }
        var dome = arcPts(0, -30, 26, 20, from: -90, to: 90, steps: 16)
        dome += [(23, -26.5), (-23, -26.5)]
        k.group([poly(dome)], .red)
        k.line([(-25, -32.5), (25, -32.5)], 1.2, .clay)
        switch pattern {
        case 1: for (x, y) in [(-17.0, -37.0), (-7, -43), (4, -39), (14, -42), (19, -36), (-2, -35.6)] { k.dot(P(x, y), 1.9, .clay) }
        case 2: k.line(arcPts(0, -31, 18, 13, from: -88, to: 88, steps: 12), 1.3, .clay); k.line(arcPts(0, -31, 9.5, 7, from: -88, to: 88, steps: 10), 1.3, .clay)
        case 3: for x in [-16.0, -5.4, 5.4, 16] { k.flat(poly([(x - 4, -34), (x, -42 + abs(x) * 0.18), (x + 4, -34)]), .clay) }
        default: for x in [-14.0, -5, 5, 14] { k.line([(x * 0.62, -48), (x, -32)], 1.2, .clay) }
        }
        if variant == "ridden" {
            let great = k.done().transformed(scale: 1.35, mirrored: false, dx: 0, dy: 0)
            return laid(monkey("sit").transformed(scale: 1.1, mirrored: false, dx: -2, dy: -65), on: great)
        }
        return k.done()
    }

    /// The doctor: a red octopus with a cloth round his brow.
    static func octopus(_ look: Look = .plain) -> Drawing {
        let cloth = look.choice(0, of: 4)
        var k = Ink()
        let arms: [[(Double, Double)]] = [
            [(-8, -22), (-24, -18), (-30, -6), (-38, -8)], [(8, -22), (24, -18), (28, -5), (37, -6)],
            [(-5, -20), (-15, -10), (-18, -3), (-26, -3)], [(5, -20), (14, -10), (16, -3), (24, -3)],
            [(-2, -19), (-6, -9), (-6, -3), (-11, -3)], [(2, -19), (5, -9), (5, -3), (10, -3)],
            [(10, -27), (26, -32), (33, -44), (27, -50)], [(-10, -27), (-26, -31), (-34, -42), (-29, -49)],
        ]
        for a in arms { k.group([path(a, 5.2)], .red) }
        for (x, y) in [(-27.0, -12.0), (26, -11), (-15.5, -9), (14, -9), (28, -35), (-28.5, -34.5)] { k.dot(P(x, y), 1.1, .clay) }
        k.group([ell(0, -27, 12.5, 9.5), ell(-4, -48, 17, 18)], .red)
        k.group([poly([(-21, -44), (13, -44), (12, -50), (-20.5, -50)])], .clay)
        switch cloth {
        case 1: for x in [-16.0, -9, -2, 5] { k.dot(P(x, -47), 1.5, .slip) }
        case 2: k.line([(-19, -47), (11, -47)], 1.4, .slip)
        case 3: for x in [-17.0, -11, -5, 1, 7] { k.flat(poly([(x, -44.6), (x + 2.4, -49.4), (x + 4.8, -44.6)]), .glaze) }
        default: for x in [-14.0, -6, 2] { k.line([(x, -49.5), (x + 3, -44.5)], 1) }
        }
        k.group([poly([(-20, -47), (-29, -53), (-28, -45)])], .clay)
        k.group([ell(2, -34, 4, 4.2), ell(11.5, -34, 3.4, 4)], .clay)
        k.dot(P(3, -33.6), 1.7); k.dot(P(12.2, -33.6), 1.5)
        k.group([cap(9, -25, 15, -23.6, 2.6, 3.2)], .clay)
        return k.done()
    }

    /// The sea bream, which is red, and swims at the height of a man's chest.
    static func bream() -> Drawing {
        var k = Ink()
        let y = -48.0
        k.group([poly([(-26, y), (-44, y - 16), (-39, y), (-44, y + 16)])], .red)
        k.group([poly([(-18, y - 12), (-10, y - 26), (2, y - 28), (14, y - 22), (18, y - 12)])], .clay)
        for (x, t) in [(-10.0, -24.0), (-3, -27), (4, -26.5), (11, -23)] { k.line([(x, y - 12), (x, y + t)], 1) }
        k.group([poly([(-12, y + 12), (-16, y + 23), (-2, y + 14)]), poly([(6, y + 13), (4, y + 24), (15, y + 13)])], .clay)
        k.group([poly([(-29, y), (-14, y - 13), (4, y - 18), (20, y - 15), (33, y - 3), (34, y + 4), (22, y + 12), (4, y + 16), (-14, y + 11)])], .red)
        k.line([(17, y - 14), (13, y), (17, y + 12)], 1.2, .clay)
        for (x, dy) in [(-12.0, -5.0), (-3, -8), (6, -5), (-8, 4), (2, 4)] { k.line(arcPts(x, y + dy, 3.6, 3.6, from: 10, to: 170, steps: 6), 1, .clay) }
        k.group([ell(24, y - 4, 3.6, 3.6)], .clay); k.dot(P(24.8, y - 4), 1.6)
        k.line([(34, y + 4), (28, y + 5.4)], 1.4)
        for (x, b, r) in [(40.0, -14.0, 2.4), (45, -24, 1.8)] { k.line(arcPts(x, y + b, r, r, from: 0, to: 360, steps: 10), 1) }
        return k.done()
    }

    /// A school, hung in the water overhead.
    static func fishes() -> Drawing {
        var k = Ink()
        for (x, y, c) in [(30.0, -30.0, ThreadColor.slip), (4, -38, .clay), (12, -18, .red), (-22, -27, .slip), (-18, -8, .clay), (-44, -36, .clay)] {
            k.group([poly([(x - 8, y), (x - 15, y - 5), (x - 15, y + 5)])], c)
            k.group([ell(x, y, 9.5, 4.6)], c)
            k.line(arcPts(x + 3, y, 2, 4, from: 180, to: 360, steps: 5), 1); k.dot(P(x + 6, y - 1), 0.9)
        }
        return k.done()
    }

    /// The wani, a great toothed beast of the sea, with waves along its side.
    static func wani(_ variant: String?, look: Look = .plain) -> Drawing {
        let hide = look.choice(0, of: 3)
        var k = Ink()
        k.group([path([(-40, -14), (-60, -13), (-74, -22), (-80, -36)], 7)], .slip)
        k.group([poly([(-86, -33), (-80, -50), (-73, -34)])], .slip)
        var back: [(Double, Double)] = []
        for i in 0...9 { let x = -50 + Double(i) * 9; back += [(x, -24), (x + 4.5, -32)] }
        k.group([poly(back + [(40, -22), (-50, -20)])], .red)
        k.group([ell(-6, -16, 46, 13), cap(30, -20, 46, -27, 12, 10)], .slip)
        // Jaws, a little open, with a good many teeth.
        k.group([poly([(44, -18), (82, -13), (83, -8), (44, -9)])], .slip)
        k.group([poly([(40, -36), (54, -37), (80, -28), (88, -30), (90, -24), (84, -20), (46, -20)])], .slip)
        for x in [54.0, 61, 68, 75, 82] { k.group([poly([(x, -20.5), (x + 4, -20.5), (x + 2, -15)])], .clay) }
        for x in [58.0, 65, 72] { k.flat(poly([(x, -13), (x + 3.6, -12.6), (x + 1.8, -17)]), .clay) }
        k.group([ell(50, -36, 5, 4.6)], .clay); k.dot(P(51, -36), 1.9)
        k.dot(P(85, -27), 1)
        if hide == 1 { for x in [-36.0, -24, -12, 0, 12, 24] { k.dot(P(x, -17 - (Int(x) % 24 == 0 ? 3 : 0)), 2, .clay) } }
        else if hide == 2 { for x in [-36.0, -25, -14, -3, 8, 19] { k.line([(x - 4, -14), (x, -22), (x + 4, -14)], 1.4, .clay) } }
        else { for x in [-34.0, -20, -6, 8, 22] { k.line(arcPts(x, -15, 5, 5, from: 100, to: 260, steps: 6), 1.1) } }
        k.line(arcPts(-6, -14, 42, 10, from: 110, to: 250, steps: 12), 1.4, .clay)
        k.group([cap(26, -8, 33, -2.4, 4.6, 3), cap(-28, -8, -22, -2.4, 4.6, 3)], .slip)
        if variant == "ridden" { return laid(riding(.hunter, holds: nil, at: P(-6, -36), scale: 0.92), on: k.done()) }
        return k.done()
    }
}
