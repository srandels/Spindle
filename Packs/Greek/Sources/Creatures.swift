import Foundation
import LoomKit

/// Animals and monsters, drawn facing right with their feet on y = 0, at the
/// size they should have beside a 104-thread person.
enum Creatures {
    static func bull() -> Drawing {
        var d = Drawing()
        d.path([(-42, -50), (-52, -42), (-51, -22)], 2.4)
        d.ell(-50.5, -18, 2.6, 4.6, rot: 8)
        // Far legs.
        d.limb([(14, -32), (19, -16), (17, -2)], [5.5, 3.6, 2.8])
        d.limb([(-20, -32), (-15, -16), (-18, -2)], [6, 3.6, 2.8])
        d.ell(-4, -42, 36, 18)
        d.ell(-28, -44, 17, 19)
        d.ell(22, -50, 19, 19)
        d.ell(14, -62, 14, 9, rot: -12)
        // Near legs.
        d.limb([(28, -34), (27, -16), (29, -2)], [6, 3.8, 3])
        d.limb([(-32, -34), (-37, -16), (-32, -2)], [7, 3.8, 3])
        // Neck and lowered head.
        d.cap(34, -52, 50, -42, 13, 9.5)
        d.cap(50, -42, 62, -27, 9, 6)
        d.ell(38, -52, 5.5, 11, .red, rot: -35)
        d.path([(47, -50), (53, -60), (62, -63), (68, -58)], 2.8)
        d.path([(43, -51), (43, -62), (50, -68), (57, -67)], 2.8)
        d.ell(42, -47, 4.4, 2.2, rot: -30)
        d.ell(53, -40, 2.4, 2.0, .slip)
        d.ell(53, -40, 1.1, 1.1)
        d.ell(64, -25, 1, 1, .slip)
        // Incised lines: shoulder, haunch, the folds of the neck.
        d.path(arc(20, -44, 14, from: 200, to: 330, steps: 8), 1, .slip)
        d.path(arc(-28, -42, 13, from: 20, to: 150, steps: 8), 1, .slip)
        d.path([(30, -62), (34, -56)], 1, .slip)
        d.path([(26, -64), (29, -57)], 1, .slip)
        d.ground()
        return d
    }

    /// One horse. `lift` raises the near foreleg, as a prancing horse does.
    static func horse(lift: Bool = true) -> Drawing {
        var d = Drawing()
        // Tail.
        d.limb([(-33, -60), (-43, -46), (-41, -18)], [3, 3.8, 1.2])
        // Far legs.
        d.limb([(18, -46), (15, -24), (17, -2)], [4.6, 2.8, 2.1])
        d.limb([(-18, -46), (-14, -24), (-19, -2)], [5.5, 2.8, 2.1])
        d.ell(0, -54, 30, 12.5)
        d.ell(-22, -55, 14, 14.5)
        d.ell(22, -57, 13, 15)
        // Near legs.
        if lift {
            d.limb([(24, -48), (36, -36), (33, -18)], [4.8, 3, 2.2])
            d.ell(33.5, -16.5, 2.6, 2.2)
        } else {
            d.limb([(24, -48), (27, -24), (25, -2)], [4.8, 3, 2.2])
        }
        d.limb([(-26, -48), (-33, -26), (-27, -2)], [6.2, 3, 2.2])
        for (x, y) in [(17.0, -1.6), (-19.0, -1.6), (-27.0, -1.6)] + (lift ? [] : [(25.0, -1.6)]) {
            d.poly([(x - 2.6, y - 2.4), (x + 2.2, y - 2.4), (x + 3.6, y + 1.2), (x - 2.8, y + 1.2)])
        }
        // Arched neck, long head.
        d.cap(26, -62, 39, -85, 10.5, 6)
        d.cap(39, -86, 53, -75, 5.6, 3.4)
        d.poly([(36, -90), (38.5, -97), (41, -90)])
        d.path([(20, -68), (27, -82), (34, -91)], 3.2, .red)
        d.ell(43, -84.5, 1.5, 1.3, .slip)
        d.path([(52, -76), (46, -74), (40, -78)], 1, .slip)
        d.path(arc(21, -54, 11, from: 200, to: 320, steps: 8), 1, .slip)
        d.path(arc(-23, -53, 11, from: 30, to: 150, steps: 8), 1, .slip)
        d.ground()
        return d
    }

    /// A pair of horses and a car. With a driver, the god stands in the car
    /// holding the reins.
    static func chariot(driven: Bool, rng: inout SeededRandom) -> Drawing {
        var d = Drawing()
        d.append(horse(lift: false).transformed(scale: 0.92, mirrored: false, dx: 42, dy: 0))
        d.append(horse(lift: true).transformed(scale: 0.92, mirrored: false, dx: 34, dy: 0))
        // Pole and car.
        d.path([(-34, -34), (6, -46)], 2)
        d.poly([(-66, -27), (-36, -27), (-33, -50), (-39, -54), (-44, -36), (-62, -34)])
        d.path([(-64, -29), (-37, -29)], 1.6, .red)
        // Wheel.
        d.path(arc(-51, -16, 15, from: 0, to: 360, steps: 28), 2.8)
        for a in stride(from: 0.0, to: 180.0, by: 45.0) {
            let r = a * .pi / 180
            d.path([(-51 + sin(r) * 14, -16 - cos(r) * 14), (-51 - sin(r) * 14, -16 + cos(r) * 14)], 1.4)
        }
        d.ell(-51, -16, 3, 3)
        d.ell(-51, -16, 1.1, 1.1, .slip)
        if driven {
            let pose = Pose(lean: 6, frontThigh: 6, frontKnee: 4, backThigh: -4, backKnee: 2,
                            frontArm: 62, frontElbow: 24, backArm: 40, backElbow: 40)
            let driver = Human.draw(role: .god, pose: pose, holds: nil, rng: &rng)
                .transformed(scale: 0.86, mirrored: false, dx: -50, dy: -28)
            d.append(driver)
            if let hand = driver.anchors["hand"] {
                d.path([(hand.x, hand.y), (30, -62), (76, -70)], 1)
                d.path([(hand.x, hand.y + 1.5), (34, -58), (82, -68)], 1)
            }
            // The car's front rail hides the driver's shins.
            d.poly([(-48, -27), (-36, -27), (-33, -50), (-39, -54), (-43, -38)])
        }
        d.ground()
        return d
    }

    static func owl() -> Drawing {
        var d = Drawing()
        d.poly([(-9, -9), (-15, -1), (-8, -3), (-4, -7)])
        d.ell(-1, -15, 9, 13, rot: 14)
        d.path([(-1, -4), (-2, 0)], 1.6)
        d.path([(3, -4), (3, 0)], 1.6)
        d.path([(-4, 0), (0, 0)], 1.4)
        d.path([(1, 0), (5.5, 0)], 1.4)
        d.ell(2, -27, 10, 8.6)
        d.poly([(-7, -32), (-8.5, -38), (-3, -34)])
        d.poly([(11, -32), (12.5, -38), (7, -34)])
        d.ell(-2.4, -27.5, 3.5, 3.5, .slip)
        d.ell(6.2, -27.5, 3.5, 3.5, .slip)
        d.ell(-2.4, -27.5, 1.5, 1.5)
        d.ell(6.2, -27.5, 1.5, 1.5)
        d.poly([(0.6, -25), (3.2, -25), (1.9, -21)], .red)
        // Feathers: rows of slip dots down the breast, lines on the wing.
        for (x, y) in [(2.0, -16.0), (5.0, -13.0), (1.0, -11.0), (4.0, -8.0), (6.0, -17.0)] {
            d.ell(x, y, 0.8, 0.8, .slip)
        }
        d.path([(-7, -20), (-9, -9)], 1, .slip)
        d.path([(-4, -19), (-6, -7)], 1, .slip)
        d.ground()
        return d
    }

    static func spider() -> Drawing {
        var d = Drawing()
        for i in 0..<4 {
            let k = Double(i)
            d.path([(6, -11), (10 + k * 4.5, -22 + k * 2.5), (15 + k * 6, -1)], 1.4)
            d.path([(2, -11), (-4 - k * 4.5, -23 + k * 2.5), (-12 - k * 6, -1)], 1.4)
        }
        d.ell(-5, -12, 9, 7.6)
        d.ell(7, -11, 5, 4.4)
        d.path([(-9, -12), (-1, -12)], 1.2, .red)
        d.path([(-5, -16), (-5, -8)], 1.2, .red)
        d.ell(9.5, -12, 0.9, 0.9, .slip)
        d.ground()
        return d
    }

    static func dolphin() -> Drawing {
        var d = Drawing()
        // Leaping: tail at the left, beak coming down at the right.
        d.poly([(-31, -12), (-42, -19), (-37, -9), (-41, -1), (-29, -7)])
        d.limb([(-31, -10), (-17, -27), (2, -32), (19, -25), (30, -11)], [2.6, 6.2, 7.8, 6.6, 3.6])
        d.cap(30, -11, 37, -2, 2.6, 1.2)
        d.poly([(-4, -37), (-9, -49), (7, -38)])
        d.poly([(12, -22), (8, -11), (18, -19)])
        d.path([(-22, -19), (-8, -26), (6, -26), (20, -18)], 1, .slip)
        d.ell(25, -20, 1.2, 1.2, .slip)
        d.ground()
        return d
    }

    static func bird() -> Drawing {
        var d = Drawing()
        d.poly([(-8, -11), (-19, -8), (-18, -13)])
        d.poly([(-3, -13), (5, -13), (-3, -31), (-11, -27)])
        d.poly([(0, -12), (7, -12), (11, -26), (4, -25)])
        d.ell(0, -10, 9.5, 4.6, rot: -8)
        d.ell(9.5, -13, 3.4, 3.2)
        d.poly([(12, -14.5), (17.5, -12.5), (12, -11.5)])
        d.ell(10.2, -13.6, 0.8, 0.8, .slip)
        d.path([(-6, -17), (-2, -14)], 1, .slip)
        d.ground()
        return d
    }

    static func snake() -> Drawing {
        var d = Drawing()
        var pts: [(Double, Double)] = []
        for i in 0...28 {
            let x = -34 + Double(i) * 2
            pts.append((x, -4.5 - 3.2 * sin(Double(i) * 0.52)))
        }
        pts += [(26, -9), (30, -16), (35, -20)]
        d.path(pts, 3.6)
        d.cap(-34, -4.5, -42, -3, 1.6, 0.6)
        d.ell(38, -21, 4.6, 2.8, rot: -15)
        d.path([(42, -21.5), (47, -23), (49, -25.5)], 1, .red)
        d.ell(38.6, -22, 0.8, 0.8, .slip)
        for i in stride(from: 2, to: 26, by: 4) {
            d.ell(pts[i].0, pts[i].1, 0.8, 0.8, .slip)
        }
        d.ground()
        return d
    }

    static func cerberus() -> Drawing {
        var d = Drawing()
        // A snake for a tail.
        d.path([(-38, -40), (-49, -46), (-52, -58), (-45, -66)], 3)
        d.ell(-42.5, -67.5, 3.8, 2.4, rot: -25)
        d.ell(-41.5, -68, 0.7, 0.7, .slip)
        // Far legs.
        d.limb([(12, -30), (9, -15), (12, -2)], [5, 3, 2.4])
        d.limb([(-22, -30), (-17, -15), (-21, -2)], [5.5, 3, 2.4])
        d.ell(-6, -36, 30, 11.5)
        d.ell(-28, -36, 12, 13.5)
        d.ell(18, -40, 13, 15)
        // Near legs.
        d.limb([(22, -32), (25, -15), (23, -2)], [5.4, 3.2, 2.6])
        d.limb([(-31, -32), (-37, -15), (-32, -2)], [6.4, 3.2, 2.6])
        for x in [12.0, -21.0, 23.0, -32.0] {
            d.cap(x, -1.8, x + 4.5, -1.4, 2.2, 1.8)
        }
        // Three necks, three heads.
        for (nx, ny, tilt) in [(36.0, -70.0, -14.0), (44.0, -55.0, 4.0), (42.0, -38.0, 22.0)] {
            d.cap(22, -46, nx, ny, 7, 5.2)
            let r = tilt * .pi / 180
            let sx = nx + cos(r) * 13, sy = ny + sin(r) * 13
            d.cap(nx, ny, sx, sy, 5.6, 3)
            d.poly([(nx - 4, ny - 4), (nx - 5, ny - 11), (nx + 0.5, ny - 5.5)])
            d.ell(nx + 2.5, ny - 1.5, 1.3, 1.2, .slip)
            d.path([(sx - 5, sy + 1.6), (sx + 1.5, sy + 1.2)], 1, .slip)
            d.path([(nx - 5.5, ny + 3.5), (nx - 1, ny + 6.5)], 1.6, .red)
        }
        d.path(arc(17, -38, 11, from: 200, to: 320, steps: 8), 1, .slip)
        d.ground()
        return d
    }

    static func deer() -> Drawing {
        var d = Drawing()
        d.poly([(-25, -56), (-31, -60), (-27, -50)])
        d.limb([(14, -44), (11, -22), (13, -1)], [3.8, 2.2, 1.6])
        d.limb([(-16, -44), (-12, -22), (-16, -1)], [4.4, 2.2, 1.6])
        d.ell(0, -50, 24, 9.6)
        d.ell(-16, -51, 11, 11)
        d.ell(17, -53, 10, 11.5)
        d.limb([(19, -46), (22, -22), (20, -1)], [4, 2.3, 1.7])
        d.limb([(-21, -46), (-27, -24), (-22, -1)], [5, 2.3, 1.7])
        d.cap(21, -58, 29, -79, 6.6, 3.8)
        d.cap(29, -80, 41, -75, 4.6, 2.4)
        d.poly([(26, -83), (22, -90), (29, -85)])
        // Antlers.
        d.path([(30, -84), (30, -96), (26, -106)], 1.6)
        d.path([(30, -92), (36, -100)], 1.4)
        d.path([(29, -98), (22, -101)], 1.4)
        d.path([(33, -84), (38, -93), (43, -103)], 1.6)
        d.path([(38, -93), (45, -95)], 1.4)
        d.ell(33, -79.5, 1.2, 1.1, .slip)
        for (x, y) in [(-12.0, -54.0), (-4.0, -51.0), (4.0, -55.0), (11.0, -51.0), (-19.0, -48.0), (-8.0, -46.0)] {
            d.ell(x, y, 1.2, 1.2, .slip)
        }
        d.ground()
        return d
    }

    static func fish() -> Drawing {
        var d = Drawing()
        d.poly([(-13, -8), (-22, -14), (-20, -8), (-22, -2)])
        d.ell(0, -8, 14, 5.6)
        d.poly([(-3, -13), (3, -19), (6, -12.5)])
        d.ell(9, -9, 1.1, 1.1, .slip)
        d.path(arc(11, -8, 6, from: 215, to: 325, steps: 6), 1, .slip)
        for x in [-6.0, -1.0, 4.0] { d.ell(x, -8, 0.8, 0.8, .slip) }
        d.ground()
        return d
    }

    static func goose() -> Drawing {
        var d = Drawing()
        d.path([(-3, -9), (-4, 0), (0, 0)], 1.6, .red)
        d.path([(3, -9), (4, 0), (8, 0)], 1.6, .red)
        d.ell(0, -15, 14, 8, rot: -6)
        d.poly([(-11, -18), (-24, -15), (-13, -11)])
        d.limb([(10, -18), (17, -28), (15, -38), (19, -44)], [4.2, 2.8, 2.3, 2.6])
        d.ell(20.5, -45, 3.6, 3)
        d.poly([(23, -46.5), (30, -44), (23, -43)], .red)
        d.ell(21.3, -45.6, 0.8, 0.8, .slip)
        d.path([(-9, -17), (-2, -12), (7, -13)], 1, .slip)
        d.path([(-7, -13), (0, -9)], 1, .slip)
        d.ground()
        return d
    }
}
