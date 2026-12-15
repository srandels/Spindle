import Foundation

/// How a figure holds its body. Angles are in degrees. For limbs, 0 hangs
/// straight down and positive swings forward (the way the figure faces). For
/// the torso and head, 0 is upright and positive leans forward. Knees bend the
/// shin backward; elbows bend the forearm forward.
public struct Pose: Equatable, Sendable {
    public var lean, frontThigh, frontKnee, backThigh, backKnee: Double
    public var frontArm, frontElbow, backArm, backElbow, headTilt: Double
    /// 0 standing … 1 seated or kneeling, as a fraction of leg length.
    public var hipDrop: Double

    public init(lean: Double, frontThigh: Double, frontKnee: Double, backThigh: Double, backKnee: Double,
                frontArm: Double, frontElbow: Double, backArm: Double, backElbow: Double,
                headTilt: Double = 0, hipDrop: Double = 0) {
        self.lean = lean
        self.frontThigh = frontThigh
        self.frontKnee = frontKnee
        self.backThigh = backThigh
        self.backKnee = backKnee
        self.frontArm = frontArm
        self.frontElbow = frontElbow
        self.backArm = backArm
        self.backElbow = backElbow
        self.headTilt = headTilt
        self.hipDrop = hipDrop
    }

    public static let names = ["stand", "stride", "reach", "grapple", "kneel", "sit", "carry", "fall"]

    public static func named(_ name: String) -> Pose? {
        switch name {
        case "stand":
            return Pose(lean: 0, frontThigh: 9, frontKnee: 5, backThigh: -7, backKnee: 3,
                        frontArm: 14, frontElbow: 28, backArm: -10, backElbow: 14)
        case "stride":
            return Pose(lean: 7, frontThigh: 34, frontKnee: 16, backThigh: -30, backKnee: 16,
                        frontArm: 42, frontElbow: 44, backArm: -38, backElbow: 30)
        case "reach":
            return Pose(lean: 9, frontThigh: 16, frontKnee: 5, backThigh: -14, backKnee: 8,
                        frontArm: 78, frontElbow: 12, backArm: -12, backElbow: 22)
        case "grapple":
            return Pose(lean: 24, frontThigh: 46, frontKnee: 40, backThigh: -34, backKnee: 10,
                        frontArm: 88, frontElbow: 22, backArm: 58, backElbow: 46, headTilt: -10)
        case "kneel":
            return Pose(lean: 8, frontThigh: 86, frontKnee: 84, backThigh: 6, backKnee: 96,
                        frontArm: 52, frontElbow: 40, backArm: 8, backElbow: 24, headTilt: 12, hipDrop: 0.5)
        case "sit":
            return Pose(lean: -2, frontThigh: 86, frontKnee: 78, backThigh: 82, backKnee: 90,
                        frontArm: 44, frontElbow: 48, backArm: 12, backElbow: 62, hipDrop: 0.5)
        case "carry":
            return Pose(lean: -3, frontThigh: 22, frontKnee: 10, backThigh: -18, backKnee: 10,
                        frontArm: 40, frontElbow: 78, backArm: 28, backElbow: 86)
        case "fall":
            // Sinking to the ground: folded over one knee, arms dropped, head bowed.
            return Pose(lean: 46, frontThigh: 82, frontKnee: 104, backThigh: 12, backKnee: 100,
                        frontArm: 24, frontElbow: 14, backArm: -6, backElbow: 22, headTilt: 22, hipDrop: 0.55)
        default:
            return nil
        }
    }

    /// Ways to stand in one of the eight poses, for a cast to give as its
    /// `forms(of:)`. The first is the pose itself. The others say the same
    /// thing with another body: whoever reaches still reaches. The front hand
    /// stays near where it was, since it may be holding something.
    public static func forms(of name: String) -> [Pose] {
        guard let first = named(name) else { return [] }
        func form(_ change: (inout Pose) -> Void) -> Pose {
            var pose = first
            change(&pose)
            return pose
        }
        switch name {
        case "stand":
            return [first,
                    // Weight on the back leg, hand on the hip.
                    form { $0.lean = -3; $0.frontThigh = 18; $0.frontKnee = 14; $0.backThigh = -3; $0.backArm = -48; $0.backElbow = 96 },
                    // Arms raised a little, speaking.
                    form { $0.frontArm = 34; $0.frontElbow = 62; $0.backArm = 22; $0.backElbow = 40; $0.headTilt = -5 },
                    // Feet together, head bowed.
                    form { $0.frontThigh = 4; $0.frontKnee = 3; $0.backThigh = -3; $0.lean = 2; $0.headTilt = 12; $0.backArm = 8; $0.backElbow = 52 }]
        case "stride":
            return [first,
                    // A long stride, arms swinging wide.
                    form { $0.lean = 11; $0.frontThigh = 42; $0.frontKnee = 22; $0.backThigh = -36; $0.backKnee = 20; $0.backArm = -56; $0.backElbow = 44 },
                    // A walk, in no hurry.
                    form { $0.lean = 3; $0.frontThigh = 22; $0.frontKnee = 8; $0.backThigh = -20; $0.backKnee = 14; $0.backArm = -20; $0.backElbow = 18 },
                    // Looking about on the way.
                    form { $0.headTilt = -12; $0.backArm = 30; $0.backElbow = 70 }]
        case "reach":
            return [first,
                    // Both hands held out.
                    form { $0.backArm = 62; $0.backElbow = 24; $0.lean = 12 },
                    // Higher, up on the front foot.
                    form { $0.frontArm = 98; $0.frontElbow = 16; $0.frontThigh = 22; $0.frontKnee = 12; $0.backThigh = -20; $0.backKnee = 14; $0.headTilt = -8 },
                    // The other hand at the heart.
                    form { $0.backArm = 18; $0.backElbow = 112; $0.lean = 6 }]
        case "grapple":
            return [first,
                    form { $0.lean = 32; $0.frontThigh = 56; $0.frontKnee = 52; $0.backThigh = -42; $0.backKnee = 6; $0.headTilt = -16 },
                    form { $0.lean = 17; $0.backArm = 92; $0.backElbow = 30; $0.frontThigh = 38; $0.frontKnee = 30 }]
        case "kneel":
            return [first,
                    // Hands together.
                    form { $0.backArm = 46; $0.backElbow = 48; $0.headTilt = 20 },
                    // Upright, looking up.
                    form { $0.lean = 0; $0.headTilt = -12; $0.backArm = -14; $0.backElbow = 20 }]
        case "sit":
            return [first,
                    // Leaning in to listen.
                    form { $0.lean = 10; $0.headTilt = 4; $0.backArm = 40; $0.backElbow = 70 },
                    // Leaning back, one hand behind.
                    form { $0.lean = -9; $0.backArm = -28; $0.backElbow = 10 },
                    // A hand raised, telling something.
                    form { $0.backArm = 52; $0.backElbow = 84; $0.headTilt = -5 }]
        case "carry":
            return [first,
                    form { $0.lean = -7; $0.frontThigh = 28; $0.frontKnee = 14; $0.backThigh = -24; $0.headTilt = 5 },
                    form { $0.lean = 4; $0.frontThigh = 14; $0.backThigh = -12; $0.headTilt = 8 }]
        case "fall":
            return [first,
                    form { $0.lean = 34; $0.headTilt = 30; $0.backArm = -30; $0.backElbow = 8 },
                    form { $0.lean = 54; $0.frontArm = 40; $0.frontElbow = 10; $0.headTilt = 14 }]
        default:
            return [first]
        }
    }

    /// The ten angles in declaration order.
    public var angles: [Double] {
        [lean, frontThigh, frontKnee, backThigh, backKnee, frontArm, frontElbow, backArm, backElbow, headTilt]
    }

    /// The same pose with every angle moved by at most `degrees`, so no two
    /// weavings hold a figure quite the same way.
    public func jittered(by degrees: Double, using rng: inout SeededRandom) -> Pose {
        guard degrees > 0 else { return self }
        var p = self
        func j(_ rng: inout SeededRandom) -> Double { rng.double(in: -degrees...degrees) }
        p.lean += j(&rng)
        p.frontThigh += j(&rng)
        p.frontKnee += j(&rng)
        p.backThigh += j(&rng)
        p.backKnee += j(&rng)
        p.frontArm += j(&rng)
        p.frontElbow += j(&rng)
        p.backArm += j(&rng)
        p.backElbow += j(&rng)
        p.headTilt += j(&rng)
        return p
    }
}
