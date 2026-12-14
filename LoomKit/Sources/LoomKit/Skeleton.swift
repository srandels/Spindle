import Foundation

/// The proportions of a body, in threads.
public struct Build: Equatable, Sendable {
    public var thigh, shin, torso, upperArm, foreArm, shoulderHalf: Double
    /// Thickness of limbs: 1 is the ordinary man of the Greek cast.
    public var limb: Double

    public init(thigh: Double = 26, shin: Double = 25, torso: Double = 31, upperArm: Double = 15,
                foreArm: Double = 14, shoulderHalf: Double = 9.5, limb: Double = 1) {
        self.thigh = thigh
        self.shin = shin
        self.torso = torso
        self.upperArm = upperArm
        self.foreArm = foreArm
        self.shoulderHalf = shoulderHalf
        self.limb = limb
    }
}

/// Where the joints fall for a pose. Faces right, feet on y = 0, head toward
/// negative y. A cast draws whatever body, dress and attributes it likes on
/// it, or ignores it and draws figures some other way.
public struct Skeleton: Equatable, Sendable {
    public let pose: Pose
    public let build: Build
    public let hip, waist, shoulder, frontShoulder, backShoulder: Point
    public let frontElbow, frontWrist, frontHand, backElbow, backWrist, backHand: Point
    public let frontKnee, frontAnkle, frontToe, backKnee, backAnkle, backToe: Point
    public let neckTop, headCentre: Point
    /// Unit vectors of the leaning torso.
    public let up, forward: Point
    /// How far the head is turned from upright, in degrees, leaning forward.
    public let headAngle: Double
    public let isSeated: Bool

    /// Every figure on every cloth hangs from this arithmetic: the same sums
    /// in another order give other threads.
    public init(pose: Pose, build: Build) {
        self.pose = pose
        self.build = build

        // Hip at the origin for now.
        let hip0 = Point(0, 0)
        let fKnee0 = hip0.stepped(build.thigh, degrees: pose.frontThigh)
        let fShinAngle = pose.frontThigh - pose.frontKnee
        let fAnkle0 = fKnee0.stepped(build.shin, degrees: fShinAngle)
        let bKnee0 = hip0.stepped(build.thigh, degrees: pose.backThigh)
        let bShinAngle = pose.backThigh - pose.backKnee
        let bAnkle0 = bKnee0.stepped(build.shin, degrees: bShinAngle)

        func footAngle(_ shin: Double) -> Double { 90 + max(-62, min(0, shin)) * 0.95 }
        let fToe0 = fAnkle0.stepped(7.5, degrees: footAngle(fShinAngle))
        let bToe0 = bAnkle0.stepped(7.5, degrees: footAngle(bShinAngle))

        // Stand the figure on the ground.
        let lowest = max(fAnkle0.y + 2.4, bAnkle0.y + 2.4, fToe0.y + 1.8, bToe0.y + 1.8, fKnee0.y + 4.2, bKnee0.y + 4.2)
        let shift = Point(0, -lowest)
        hip = hip0 + shift
        frontKnee = fKnee0 + shift
        frontAnkle = fAnkle0 + shift
        frontToe = fToe0 + shift
        backKnee = bKnee0 + shift
        backAnkle = bAnkle0 + shift
        backToe = bToe0 + shift

        let leanR = pose.lean * .pi / 180
        up = Point(sin(leanR), -cos(leanR))
        forward = Point(cos(leanR), sin(leanR))
        waist = hip + up * 6
        shoulder = hip + up * build.torso
        frontShoulder = shoulder + forward * (build.shoulderHalf - 3) + up * -2.5
        backShoulder = shoulder + forward * -(build.shoulderHalf - 3) + up * -2.5

        frontElbow = frontShoulder.stepped(build.upperArm, degrees: pose.frontArm)
        frontWrist = frontElbow.stepped(build.foreArm, degrees: pose.frontArm + pose.frontElbow)
        frontHand = frontElbow.stepped(build.foreArm + 2.4, degrees: pose.frontArm + pose.frontElbow)
        backElbow = backShoulder.stepped(build.upperArm, degrees: pose.backArm)
        backWrist = backElbow.stepped(build.foreArm, degrees: pose.backArm + pose.backElbow)
        backHand = backElbow.stepped(build.foreArm + 2.4, degrees: pose.backArm + pose.backElbow)

        headAngle = pose.lean * 0.6 + pose.headTilt
        let neckR = headAngle * .pi / 180
        neckTop = shoulder + Point(sin(neckR), -cos(neckR)) * 4.5
        headCentre = neckTop + Point(sin(neckR), -cos(neckR)) * 6.6

        isSeated = pose.hipDrop > 0.3 && pose.frontThigh > 60 && pose.backThigh > 60
    }

    /// A point in the head's own frame: x toward the face, y toward the chin.
    public func head(_ x: Double, _ y: Double) -> Point {
        let neckR = headAngle * .pi / 180
        return Point(headCentre.x + x * cos(neckR) - y * sin(neckR), headCentre.y + x * sin(neckR) + y * cos(neckR))
    }

    /// Draws one arm, with its hand, as the Greek figures' limbs are drawn
    /// (capsules), in `color`.
    public func arm(front: Bool, into drawing: inout Drawing, _ color: ThreadColor) {
        let (s, e, w, h) = front ? (frontShoulder, frontElbow, frontWrist, frontHand) : (backShoulder, backElbow, backWrist, backHand)
        let limb = build.limb
        drawing.add(.capsule(from: s, to: e, r0: 3.5 * limb, r1: 2.7 * limb), color)
        drawing.add(.capsule(from: e, to: w, r0: 2.7 * limb, r1: 2.0 * limb), color)
        drawing.add(.ellipse(center: h, rx: 2.5 * limb, ry: 2.5 * limb, rotation: 0), color)
    }

    /// Draws one leg, with its foot, in the same way.
    public func leg(front: Bool, into drawing: inout Drawing, _ color: ThreadColor) {
        let (knee, ankle, toe) = front ? (frontKnee, frontAnkle, frontToe) : (backKnee, backAnkle, backToe)
        let limb = build.limb
        drawing.add(.capsule(from: hip, to: knee, r0: 6.6 * limb, r1: 4.4 * limb), color)
        let calf = knee.lerp(ankle, 0.3)
        drawing.add(.capsule(from: knee, to: calf, r0: 4.3 * limb, r1: 4.5 * limb), color)
        drawing.add(.capsule(from: calf, to: ankle, r0: 4.5 * limb, r1: 2.3 * limb), color)
        drawing.add(.capsule(from: ankle, to: toe, r0: 2.3, r1: 1.6), color)
    }
}
