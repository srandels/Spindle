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
