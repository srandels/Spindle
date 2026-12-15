import Foundation
import LoomKit

/// People with no name and no part in a story, busy with their own day. Each
/// is a whole drawing, tools and all, so it is staged as one thing.
enum Folk {
    private static func person(_ role: Role, _ pose: Pose, holds: Held? = nil, look: Look, scale: Double = 0.94, rng: inout SeededRandom) -> Drawing {
        Human.draw(role: role, pose: pose, holds: holds, look: look, rng: &rng).transformed(scale: scale, mirrored: false, dx: 0, dy: 0)
    }

    static func shepherd(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("stand")!
        pose.frontArm = 40; pose.frontElbow = 50
        var d = person(.youth, pose, look: look, rng: &rng)
        let h = d.anchors["hand"]!, head = d.anchors["head"]!
        d.path([(h.x - 3, -0.8), (h.x + 1, h.y - 26), (h.x + 5, h.y - 33), (h.x + 10, h.y - 30), (h.x + 9, h.y - 24)], 2)
        // A broad hat against the sun.
        d.ell(head.x, head.y - 7, 12, 2.2); d.ell(head.x - 0.5, head.y - 9.5, 5.6, 4)
        d.path([(head.x - 5, head.y - 7.6), (head.x + 5, head.y - 8)], 1, .slip)
        return d
    }

    static func fisher(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("sit")!
        pose.frontArm = 62; pose.frontElbow = 30
        var d = Drawing()
        d.append(person(.sailor, pose, look: look, scale: 0.9, rng: &rng).transformed(scale: 1, mirrored: false, dx: -16, dy: 0))
        // On a rock, which hides the stool.
        d.poly([(-32, 0), (-31, -22), (-24, -29), (-9, -30), (-3, -22), (-1, 0)])
        d.path([(-26, -24), (-20, -14), (-24, -5)], 1, .slip); d.path([(-12, -26), (-9, -12)], 1, .slip)
        let h = Point(17, -52)
        d.path([(h.x - 8, h.y + 5), (h.x + 12, h.y - 13), (h.x + 33, h.y - 24)], 1.5)
        d.path([(h.x + 33, h.y - 24), (h.x + 34, -13)], 1, .slip)
        d.ell(h.x + 34, -12, 2, 2.6, .red)
        d.ground()
        return d
    }

    static func waterCarrier(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("stride")!
        pose.frontThigh = 20; pose.frontKnee = 8; pose.backThigh = -18; pose.backKnee = 12; pose.lean = 0
        pose.backArm = 12; pose.backElbow = 20; pose.frontArm = 10; pose.frontElbow = 18
        var d = person(.weaver, pose, look: look, scale: 0.84, rng: &rng)
        let head = d.anchors["head"]!
        // A ring of cloth between the jar and the hair.
        d.ell(head.x, head.y - 6.5, 5.4, 1.8, .red)
        d.append(Household.waterJar(look).transformed(scale: 0.6, mirrored: false, dx: head.x, dy: head.y - 5))
        d.ground()
        return d
    }

    static func piper(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("stand")!
        pose.frontArm = 52; pose.frontElbow = 84; pose.backArm = 46; pose.backElbow = 84
        var d = person(.youth, pose, look: look, rng: &rng)
        let head = d.anchors["head"]!
        // The double pipe, one for each hand.
        d.path([(head.x + 8, head.y + 4), (head.x + 31, head.y + 8)], 1.8)
        d.path([(head.x + 8, head.y + 5), (head.x + 28, head.y + 16)], 1.8)
        for t in [0.45, 0.65, 0.85] { d.ell(head.x + 8 + 23 * t, head.y + 4 + 4 * t, 0.7, 0.7, .slip) }
        return d
    }

    static func spinner(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("stand")!
        pose.frontArm = 70; pose.frontElbow = 18; pose.backArm = 34; pose.backElbow = 90
        return person(.maiden, pose, holds: .spindle, look: look, rng: &rng)
    }

    static func potter(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("sit")!
        pose.lean = 14; pose.frontArm = 52; pose.frontElbow = 26; pose.backArm = 40; pose.backElbow = 30
        var d = Drawing()
        d.append(person(.youth, pose, look: look, scale: 0.9, rng: &rng).transformed(scale: 1, mirrored: false, dx: -22, dy: 0))
        // The wheel, and the jar growing on it.
        d.poly([(18, 0), (34, 0), (31, -3), (28, -20), (24, -20), (21, -3)])
        d.poly([(9, -20), (43, -20), (41, -24), (11, -24)])
        d.path([(11, -22), (41, -22)], 1, .slip)
        d.poly([(20, -24), (32, -24), (36, -34), (33, -42), (30, -46), (22, -46), (19, -42), (16, -34)], .red)
        d.path([(17, -35), (35, -35)], 1); d.path([(21, -46), (31, -46)], 1.6)
        d.ground()
        return d
    }

    static func child(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("stride")!
        pose.frontArm = 58; pose.frontElbow = 20
        let girl = look.choice(9, of: 2) == 1
        var d = Drawing()
        // Smaller, with a larger head for its body than a grown person's.
        let small = Human.draw(role: girl ? .maiden : .youth, pose: pose, holds: nil, look: look, rng: &rng)
        d.append(small.transformed(scale: 0.6, mirrored: false, dx: -10, dy: 0))
        // A hoop and the stick that drives it.
        d.path(arc(24, -14, 13, from: 0, to: 360, steps: 26), 1.9)
        d.ell(15, -23.5, 1.4, 1.4, .red); d.ell(33, -4.5, 1.4, 1.4, .red)
        d.path([(7, -36), (15, -24)], 1.5)
        d.ground()
        return d
    }

    static func olivePicker(_ look: Look, rng: inout SeededRandom) -> Drawing {
        var pose = Pose.named("reach")!
        pose.frontArm = 128; pose.frontElbow = 10; pose.backArm = 20
        var d = Drawing()
        d.append(person(.maiden, pose, look: look, scale: 0.86, rng: &rng).transformed(scale: 1, mirrored: false, dx: -8, dy: 0))
        d.append(Household.oliveBasket().transformed(scale: 0.9, mirrored: false, dx: 24, dy: 0))
        d.ground()
        return d
    }
}

extension Household {
    /// A basket half full of olives.
    static func oliveBasket() -> Drawing {
        var d = Drawing()
        for (x, y) in [(-7.0, -17.0), (-2, -19), (3, -18), (8, -17)] { d.ell(x, y, 2.8, 2.6) ; d.ell(x - 0.6, y - 0.8, 0.8, 0.8, .slip) }
        d.poly([(-7, 0), (7, 0), (12, -16), (-12, -16)])
        for (y, w) in [(-5.0, 7.6), (-10.5, 9.4)] { d.path([(-w, y), (w, y)], 1, .slip) }
        d.path([(-12, -16), (12, -16)], 2, .red)
        d.ground()
        return d
    }
}
