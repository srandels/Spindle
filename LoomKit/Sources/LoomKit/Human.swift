import Foundation

/// Who a figure is. The first group is painted in glaze, as black-figure
/// painters painted men; the second has slip skin, as they painted women.
public enum Role: String, CaseIterable, Sendable {
    case hero, youth, sailor, king, god, hermes, dionysus, minotaur, elder, eros
    case maiden, queen, goddess, athena, weaver, crone

    public var isWoman: Bool {
        switch self {
        case .maiden, .queen, .goddess, .athena, .weaver, .crone: return true
        default: return false
        }
    }
}

/// A thing carried in the front hand.
public enum Held: String, CaseIterable, Sendable {
    case sword, spear, sceptre, thread, torch, wheat, pomegranate, flower, crown, spindle, shuttle, basket, staff, cup
    case lyre, lamp, box
}

/// Draws people (and the Minotaur) from a pose. The figure faces right with
/// its feet on y = 0 and its head toward negative y; the caller mirrors and
/// places it.
public enum Human {
    /// Threads from the ground to the top of a standing head.
    public static let height = 104.0

    private enum Dress { case tunic, robe, peplos, none }

    private static func dress(_ role: Role) -> Dress {
        switch role {
        case .hero, .youth, .sailor, .hermes, .eros: return .tunic
        case .king, .god, .dionysus, .elder: return .robe
        case .minotaur: return .none
        default: return .peplos
        }
    }

    public static func draw(role: Role, pose requested: Pose, holds: Held?, rng: inout SeededRandom) -> Drawing {
        var pose = requested
        if role == .crone { pose.lean += 14; pose.headTilt += 6 }
        if role == .elder { pose.lean += 9; pose.headTilt += 4 }

        let woman = role.isWoman
        let beast = role == .minotaur
        let skin: ThreadColor = woman ? .slip : .glaze
        let incise: ThreadColor = .slip
        let dress = dress(role)

        // Small differences of build, so the same role is never cut from one stencil.
        let build = rng.double(in: -0.5...0.5)
        let thighLen = 26.0, shinLen = 25.0
        let torsoLen = (beast ? 33.0 : 31.0) + build * 0.8
        let upperArm = 15.0, foreArm = 14.0
        let shoulderHalf = (beast ? 11.5 : woman ? 7.5 : 9.5) + build * 0.6
        let limb = beast ? 1.18 : woman ? 0.86 : 1.0

        // Skeleton, hip at the origin for now.
        let hip0 = Point(0, 0)
        let fKnee0 = hip0.stepped(thighLen, degrees: pose.frontThigh)
        let fShinAngle = pose.frontThigh - pose.frontKnee
        let fAnkle0 = fKnee0.stepped(shinLen, degrees: fShinAngle)
        let bKnee0 = hip0.stepped(thighLen, degrees: pose.backThigh)
        let bShinAngle = pose.backThigh - pose.backKnee
        let bAnkle0 = bKnee0.stepped(shinLen, degrees: bShinAngle)

        func footAngle(_ shin: Double) -> Double { 90 + max(-62, min(0, shin)) * 0.95 }
        let fToe0 = fAnkle0.stepped(7.5, degrees: footAngle(fShinAngle))
        let bToe0 = bAnkle0.stepped(7.5, degrees: footAngle(bShinAngle))

        // Stand the figure on the ground.
        let lowest = max(fAnkle0.y + 2.4, bAnkle0.y + 2.4, fToe0.y + 1.8, bToe0.y + 1.8, fKnee0.y + 4.2, bKnee0.y + 4.2)
        let shift = Point(0, -lowest)
        let hip = hip0 + shift
        let fKnee = fKnee0 + shift, fAnkle = fAnkle0 + shift, fToe = fToe0 + shift
        let bKnee = bKnee0 + shift, bAnkle = bAnkle0 + shift, bToe = bToe0 + shift

        let leanR = pose.lean * .pi / 180
        let up = Point(sin(leanR), -cos(leanR))
        let fwd = Point(cos(leanR), sin(leanR))
        let waist = hip + up * 6
        let shoulder = hip + up * torsoLen
        let fShoulder = shoulder + fwd * (shoulderHalf - 3) + up * -2.5
        let bShoulder = shoulder + fwd * -(shoulderHalf - 3) + up * -2.5

        let fElbow = fShoulder.stepped(upperArm, degrees: pose.frontArm)
        let fWrist = fElbow.stepped(foreArm, degrees: pose.frontArm + pose.frontElbow)
        let fHand = fElbow.stepped(foreArm + 2.4, degrees: pose.frontArm + pose.frontElbow)
        let bElbow = bShoulder.stepped(upperArm, degrees: pose.backArm)
        let bWrist = bElbow.stepped(foreArm, degrees: pose.backArm + pose.backElbow)
        let bHand = bElbow.stepped(foreArm + 2.4, degrees: pose.backArm + pose.backElbow)

        let headAngle = pose.lean * 0.6 + pose.headTilt
        let neckR = headAngle * .pi / 180
        let neckTop = shoulder + Point(sin(neckR), -cos(neckR)) * 4.5
        let headC = neckTop + Point(sin(neckR), -cos(neckR)) * 6.6
        /// A point given in the head's own frame: x toward the face, y toward the chin.
        func head(_ x: Double, _ y: Double) -> Point {
            Point(headC.x + x * cos(neckR) - y * sin(neckR), headC.y + x * sin(neckR) + y * cos(neckR))
        }

        var d = Drawing()
        let seated = pose.hipDrop > 0.3 && pose.frontThigh > 60 && pose.backThigh > 60

        // A stool for anyone sitting, so nobody sits on air.
        if seated {
            let seatY = hip.y + 7.5
            d.add(.polygon([Point(hip.x - 11, seatY), Point(hip.x + 12, seatY), Point(hip.x + 12, seatY + 3), Point(hip.x - 11, seatY + 3)]), .glaze)
            d.add(.line([Point(hip.x - 8, seatY + 2), Point(hip.x - 10.5, -0.8)], width: 2.4), .glaze)
            d.add(.line([Point(hip.x + 9, seatY + 2), Point(hip.x + 11.5, -0.8)], width: 2.4), .glaze)
            d.add(.line([Point(hip.x - 11, seatY + 1.5), Point(hip.x + 12, seatY + 1.5)], width: 1), .red)
        }

        // Athena's shield rides the back arm, behind her.
        if role == .athena {
            let c = bElbow.lerp(bWrist, 0.4) + Point(-3, 0)
            d.add(.ellipse(center: c, rx: 13.5, ry: 13.5, rotation: 0), .glaze)
            d.add(.ellipse(center: c, rx: 11, ry: 11, rotation: 0), .red)
            d.add(.ellipse(center: c, rx: 9.2, ry: 9.2, rotation: 0), .glaze)
            d.add(.ellipse(center: c, rx: 3.2, ry: 3.2, rotation: 0), .slip)
            d.add(.ellipse(center: c, rx: 1.4, ry: 1.4, rotation: 0), .glaze)
        }

        // Eros's wings rise from behind his shoulders: two long feathered blades, the far one a little lower.
        if role == .eros {
            let root = bShoulder + Point(-1, 2)
            for (lift, colour) in [(0.0, ThreadColor.red), (6.0, ThreadColor.glaze)] {
                let r = root + Point(0, -lift * 0.3)
                d.add(.polygon([r + Point(2, 4), r + Point(-8, -18 - lift), r + Point(-24, -30 - lift), r + Point(-30, -16 - lift * 0.5),
                                r + Point(-27, -4), r + Point(-22, 4), r + Point(-17, 2), r + Point(-14, 10), r + Point(-9, 8), r + Point(-5, 14)]), colour)
            }
            d.add(.line([root + Point(-6, -14), root + Point(-22, -24)], width: 1), incise)
            d.add(.line([root + Point(-6, -6), root + Point(-24, -12)], width: 1), incise)
            d.add(.line([root + Point(-5, 1), root + Point(-19, -1)], width: 1), incise)
        }

        // The Minotaur's tail.
        if beast {
            let root = hip + Point(-5, -1)
            d.add(.line([root, root + Point(-9, 3), root + Point(-13, 12), root + Point(-12, 22)], width: 2.0), .glaze)
            d.add(.ellipse(center: root + Point(-11.5, 25), rx: 2.6, ry: 4.2, rotation: 10), .glaze)
        }

        func arm(_ s: Point, _ e: Point, _ w: Point, _ h: Point) {
            d.add(.capsule(from: s, to: e, r0: 3.5 * limb, r1: 2.7 * limb), skin)
            d.add(.capsule(from: e, to: w, r0: 2.7 * limb, r1: 2.0 * limb), skin)
            d.add(.ellipse(center: h, rx: 2.5 * limb, ry: 2.5 * limb, rotation: 0), skin)
        }
        func leg(_ knee: Point, _ ankle: Point, _ toe: Point, winged: Bool) {
            d.add(.capsule(from: hip, to: knee, r0: 6.6 * limb, r1: 4.4 * limb), skin)
            let calf = knee.lerp(ankle, 0.3)
            d.add(.capsule(from: knee, to: calf, r0: 4.3 * limb, r1: 4.5 * limb), skin)
            d.add(.capsule(from: calf, to: ankle, r0: 4.5 * limb, r1: 2.3 * limb), skin)
            d.add(.capsule(from: ankle, to: toe, r0: 2.3, r1: 1.6), skin)
            if winged {
                d.add(.polygon([ankle + Point(-1, -3), ankle + Point(-9, -9), ankle + Point(-5, -3), ankle + Point(-10, -4), ankle + Point(-2, 0.5)]), .glaze)
            }
        }

        // Far side first.
        arm(bShoulder, bElbow, bWrist, bHand)
        leg(bKnee, bAnkle, bToe, winged: role == .hermes)

        // Trunk: broad at the shoulders, narrow at the waist.
        let trunk: ThreadColor = .glaze
        d.add(.ellipse(center: hip, rx: 6.8 * (beast ? 1.15 : 1), ry: 6.2, rotation: 0), dress == .none ? skin : trunk)
        d.add(.polygon([shoulder + fwd * -shoulderHalf, shoulder + fwd * shoulderHalf + up * -1,
                        waist + fwd * 5.2, hip + fwd * 6.2, hip + fwd * -6.2, waist + fwd * -5.2]), trunk)
        d.add(.ellipse(center: shoulder + up * -1.5, rx: shoulderHalf, ry: 3.4, rotation: pose.lean), trunk)

        leg(fKnee, fAnkle, fToe, winged: role == .hermes)

        // Clothes.
        switch dress {
        case .tunic:
            let fMid = hip.lerp(fKnee, 0.62), bMid = hip.lerp(bKnee, 0.62)
            let hemF = fMid + Point(6.5, 1), hemB = bMid + Point(-6.5, 1)
            d.add(.polygon(hull([waist + fwd * 5.4, waist + fwd * -5.4, hemF, hemB, fMid + Point(-5, 2), bMid + Point(5, 2)])), .glaze)
            d.add(.line([hemB, hemF], width: 2.2), .red)
            d.add(.line([waist.lerp(hemB, 0.15) + Point(2.5, 0), hemB.lerp(hemF, 0.3) + Point(0, -2)], width: 1), incise)
            d.add(.line([waist.lerp(hemF, 0.15) + Point(-1, 0), hemB.lerp(hemF, 0.68) + Point(0, -2)], width: 1), incise)
        case .robe, .peplos:
            let hemF = Point(max(fAnkle.x, bAnkle.x) + 5, max(fAnkle.y, bAnkle.y) - 2.5)
            let hemB = Point(min(fAnkle.x, bAnkle.x) - 5, max(fAnkle.y, bAnkle.y) - 2.5)
            var pts = [waist + fwd * 5.6, waist + fwd * -5.6, hip + Point(-7.5, 0), hip + Point(7.5, 0)]
            for knee in [fKnee, bKnee] {
                pts += [knee + Point(5.5, -4), knee + Point(5.5, 4), knee + Point(-5.5, 4), knee + Point(-5.5, -4)]
            }
            for ankle in [fAnkle, bAnkle] {
                pts += [ankle + Point(5, -2.5), ankle + Point(-5, -2.5)]
            }
            let skirt = hull(pts)
            d.add(.polygon(skirt), .glaze)
            // Hem along the lowest edge, and folds falling to it.
            let lowF = Point(max(fAnkle.x, bAnkle.x) + 4.2, (fAnkle.x > bAnkle.x ? fAnkle.y : bAnkle.y) - 3.2)
            let lowB = Point(min(fAnkle.x, bAnkle.x) - 4.2, (fAnkle.x > bAnkle.x ? bAnkle.y : fAnkle.y) - 3.2)
            d.add(.line([lowB, lowF], width: 2.4), .red)
            _ = (hemF, hemB)
            let top = [hip + Point(-3.5, 2), hip + Point(0.5, 2), hip + Point(4, 2)]
            let ts = [0.2, 0.5, 0.8]
            for i in 0..<3 {
                let end = lowB.lerp(lowF, ts[i]) + Point(0, -2.5)
                let mid = top[i].lerp(end, 0.5) + Point((fKnee.x + bKnee.x) / 2 - hip.x, 0) * 0.5
                d.add(.line([top[i], mid, end], width: 1), incise)
            }
            if dress == .robe {
                // A red panel down the front, as on a king's himation.
                d.add(.line([shoulder + fwd * (shoulderHalf - 4) + up * -3, waist + fwd * 2.5], width: 2.6), .red)
            } else {
                // The peplos overfold.
                d.add(.line([hip + Point(-6.5, 3), hip + Point(6.5, 3)], width: 1), incise)
            }
        case .none:
            break
        }
        if dress != .none {
            d.add(.line([waist + fwd * -5, waist + fwd * 5], width: role == .hero ? 2 : 1.2), role == .hero || woman ? .red : incise)
        }
        if role == .hero {
            d.add(.line([shoulder + fwd * (shoulderHalf - 2) + up * -1, waist + fwd * -4.5], width: 1), incise)
        }
        if beast {
            d.add(.line([shoulder + fwd * 2 + up * -6, waist + fwd * 1.5], width: 1), incise)
            d.add(.line([fKnee + Point(-2.5, -1.5), fKnee + Point(2.5, -0.5)], width: 1), incise)
        } else if dress == .tunic {
            d.add(.line([fKnee + Point(-2, -1.5), fKnee + Point(2, -0.5)], width: 1), incise)
        }
        // Slip feet show beneath a woman's hem.
        if woman {
            d.add(.capsule(from: fAnkle + Point(0, 0.3), to: fToe, r0: 2.1, r1: 1.6), .slip)
            d.add(.capsule(from: bAnkle + Point(0, 0.3), to: bToe, r0: 2.1, r1: 1.6), .slip)
        }

        // Neck and head.
        d.add(.capsule(from: shoulder + up * 1, to: neckTop, r0: 3.2 * (beast ? 1.5 : 1), r1: 2.7 * (beast ? 1.5 : 1)), skin)
        if beast {
            d.add(.line([head(-3, -4), head(-10, -7), head(-13, -13), head(-10.5, -19)], width: 2.8), .glaze)
            d.add(.line([head(2, -5), head(8, -9), head(10.5, -14), head(8, -19.5)], width: 2.8), .glaze)
            d.add(.ellipse(center: head(-1, 0), rx: 8.2, ry: 7.4, rotation: headAngle), .glaze)
            d.add(.capsule(from: head(3, 1.5), to: head(12.5, 5.5), r0: 5.6, r1: 4.2), .glaze)
            d.add(.ellipse(center: head(-7.5, -3.5), rx: 3.6, ry: 1.9, rotation: headAngle - 25), .glaze)
            d.add(.ellipse(center: head(3, -1.5), rx: 1.9, ry: 1.6, rotation: 0), .red)
            d.add(.ellipse(center: head(13.5, 4.5), rx: 1, ry: 1, rotation: 0), incise)
            d.add(.line([head(8.5, 1.5), head(8.5, 9)], width: 1), incise)
        } else {
            if role == .queen {
                d.add(.polygon([head(1, -9), head(-7, -7), head(-10.5, 2), head(-11.5, 17), head(-3, 16), head(-4, 4)]), .glaze)
            }
            if role == .maiden {
                d.add(.capsule(from: head(-5, 0), to: head(-8.5, 19), r0: 3.4, r1: 1.6), .glaze)
            }
            if role == .weaver || role == .crone || role == .goddess || role == .athena {
                d.add(.ellipse(center: head(-8.2, -2.5), rx: 3.6, ry: 3.2, rotation: 0), .glaze)
            }
            if woman {
                d.add(.ellipse(center: head(-1.2, -1.4), rx: 7.3, ry: 7.4, rotation: headAngle), .glaze)
                d.add(.ellipse(center: head(1.9, 1.3), rx: 5.2, ry: 6.3, rotation: headAngle), .slip)
                d.add(.polygon([head(5.6, -1.8), head(9.2, 1.4), head(5.6, 2.8)]), .slip)
                d.add(.polygon([head(2, 5), head(6.4, 3.4), head(4.6, 8.4), head(1, 7.6)]), .slip)
                d.add(.ellipse(center: head(3.4, -0.6), rx: 1.5, ry: 1.0, rotation: headAngle), .glaze)
                d.add(.line([head(-4.5, -6.5), head(1, -8.3), head(5, -5.6)], width: 1.3), .red)
            } else {
                d.add(.ellipse(center: head(0, 0), rx: 7.0, ry: 7.6, rotation: headAngle), .glaze)
                d.add(.ellipse(center: head(-4.6, 3.6), rx: 3.8, ry: 4.4, rotation: 0), .glaze)
                d.add(.polygon([head(5.6, -2.2), head(9.6, 1.4), head(5.6, 3.0)]), .glaze)
                d.add(.polygon([head(1, 5), head(6.6, 3.2), head(4.8, 8.6), head(0, 8)]), .glaze)
                d.add(.ellipse(center: head(3.2, -1.0), rx: 1.5, ry: 1.3, rotation: 0), incise)
                switch role {
                case .hero, .sailor, .king, .hermes:
                    d.add(.polygon([head(-1, 4.5), head(6.6, 3.6), head(7.2, 12.5 + build * 2), head(1.5, 9.5)]), .glaze)
                case .god, .dionysus:
                    d.add(.polygon([head(-2.5, 4), head(6.8, 3.6), head(8.5, 10), head(6.2, 17 + build * 2), head(0, 11)]), role == .god ? .red : .glaze)
                case .elder:
                    // White with age: a long beard and the hair at the back of the head.
                    d.add(.polygon([head(-2, 4.5), head(6.8, 3.6), head(8, 10), head(5.6, 19 + build * 2), head(0.5, 12)]), .slip)
                    d.add(.ellipse(center: head(-4.8, 1.6), rx: 3.6, ry: 5.2, rotation: 0), .slip)
                default:
                    break
                }
            }
            switch role {
            case .youth, .eros:
                d.add(.line([head(-6, -3.4), head(0.5, -7), head(5.6, -4.4)], width: 1.2), .red)
            case .sailor:
                d.add(.polygon([head(-7.2, -3.6), head(6.6, -5), head(0.8, -14.5)]), .glaze)
            case .king:
                d.add(.polygon([head(-6.6, -5), head(6.4, -5.6), head(7.2, -9), head(-7.2, -8.4)]), .red)
                for x in [-5.4, 0.0, 5.4] {
                    d.add(.polygon([head(x - 2.2, -8.4), head(x + 2.2, -8.6), head(x, -13.5)]), .glaze)
                }
            case .god:
                d.add(.line([head(-7, 0), head(-5.4, -5.6), head(0, -8), head(6, -5.8)], width: 1.8), .red)
                d.add(.ellipse(center: head(-7.6, -6.2), rx: 2.6, ry: 1.5, rotation: headAngle - 40), .glaze)
                d.add(.ellipse(center: head(-2.2, -9.8), rx: 2.6, ry: 1.5, rotation: headAngle - 12), .glaze)
                d.add(.ellipse(center: head(4.2, -9.2), rx: 2.6, ry: 1.5, rotation: headAngle + 22), .glaze)
            case .dionysus:
                d.add(.line([head(-7, 0), head(-5.4, -5.6), head(0, -8), head(6, -5.8)], width: 1.6), .red)
                for (x, y) in [(-8.4, -4.6), (-5.2, -9.2), (0.0, -11.0), (5.0, -9.4), (-9.6, 1.2)] {
                    d.add(.ellipse(center: head(x, y), rx: 2.3, ry: 2.3, rotation: 0), .glaze)
                }
            case .hermes:
                d.add(.ellipse(center: head(0.6, -6.2), rx: 12, ry: 1.9, rotation: headAngle - 4), .glaze)
                d.add(.ellipse(center: head(-0.4, -8.6), rx: 5.4, ry: 3.8, rotation: headAngle), .glaze)
            case .athena:
                d.add(.line([head(6.5, -6.5), head(3, -14), head(-5, -16), head(-12, -10.5), head(-13.5, 1)], width: 3.8), .glaze)
                d.add(.line([head(4, -12), head(-4.6, -14), head(-10.6, -9.6)], width: 1.2), .red)
                d.add(.polygon([head(-7.4, -3), head(6.6, -5.4), head(3.4, -9.4), head(-5, -9.2)]), .glaze)
            case .goddess:
                d.add(.polygon([head(-5.6, -6.4), head(5.2, -7.2), head(6.6, -13.6), head(-6.8, -12.8)]), .glaze)
                d.add(.line([head(-6, -9.6), head(5.8, -10.4)], width: 1.3), .red)
            default:
                break
            }
        }

        // Near arm over everything, then whatever it holds.
        arm(fShoulder, fElbow, fWrist, fHand)

        d.anchors["feet"] = Point(0, 0)
        d.anchors["head"] = headC
        d.anchors["hand"] = fHand
        d.anchors["backHand"] = bHand

        let carried = holds ?? (role == .crone || role == .elder ? .staff : nil)
        if let carried {
            let grip = (carried == .basket || carried == .cup || carried == .lamp || carried == .box) ? fHand : fWrist.lerp(fHand, 0.6)
            let along = pose.frontArm + pose.frontElbow
            hold(carried, at: grip, forearm: along, into: &d)
            // The hand closes over what it holds.
            if carried != .thread && carried != .pomegranate {
                d.add(.ellipse(center: grip, rx: 2.3 * limb, ry: 2.3 * limb, rotation: 0), skin)
            }
        }
        return d
    }

    // MARK: Things carried

    private static func hold(_ held: Held, at h: Point, forearm: Double, into d: inout Drawing) {
        switch held {
        case .sword:
            // The blade carries on from the forearm, lifted a little.
            let a = min(170, forearm + 38)
            let tip = h.stepped(25, degrees: a)
            let base = h.stepped(3, degrees: a)
            let r = a * .pi / 180
            let side = Point(cos(r), -sin(r))
            d.add(.polygon([base + side * 1.9, tip, base + side * -1.9]), .glaze)
            d.add(.line([base + side * 4, base + side * -4], width: 1.8), .glaze)
            d.add(.line([h.stepped(-4.5, degrees: a), base], width: 2.2), .glaze)
            d.add(.ellipse(center: h.stepped(-5.5, degrees: a), rx: 1.8, ry: 1.8, rotation: 0), .red)
        case .spear:
            let top = Point(h.x + 3, min(h.y - 46, -119))
            let foot = Point(h.x - 2, -0.8)
            d.add(.line([foot, top], width: 1.7), .glaze)
            d.add(.polygon([top + Point(0, -9), top + Point(2.6, -1), top + Point(0, 2), top + Point(-2.6, -1)]), .glaze)
            d.add(.line([top + Point(-0.2, 3), top + Point(-0.2, 6)], width: 2.6), .red)
        case .sceptre:
            let top = Point(h.x + 1.5, min(h.y - 30, -96))
            d.add(.line([Point(h.x - 1, -0.8), top], width: 1.8), .glaze)
            d.add(.ellipse(center: top + Point(0, -3), rx: 3.2, ry: 3.2, rotation: 0), .red)
            d.add(.polygon([top + Point(-3.4, -4), top + Point(-5.5, -10), top + Point(-1.2, -6.5), top + Point(0, -12),
                            top + Point(1.2, -6.5), top + Point(5.5, -10), top + Point(3.4, -4)]), .glaze)
            d.add(.line([top + Point(-2.4, 1), top + Point(2.4, 1)], width: 1), .slip)
        case .staff:
            let top = Point(h.x + 2.5, h.y - 13)
            d.add(.line([Point(h.x - 3.5, -0.8), top], width: 1.9), .glaze)
            d.add(.ellipse(center: top + Point(0.4, -1.6), rx: 2.2, ry: 2.2, rotation: 0), .glaze)
        case .thread:
            let c = h + Point(1.5, -1.5)
            d.add(.ellipse(center: c, rx: 5.2, ry: 5.2, rotation: 0), .glaze)
            d.add(.ellipse(center: c, rx: 4.2, ry: 4.2, rotation: 0), .slip)
            d.add(.line([c + Point(-3, -1.6), c + Point(3, 1.2)], width: 1), .glaze)
            d.add(.line([c + Point(-2, 2.4), c + Point(2.4, -2.6)], width: 1), .glaze)
            d.anchors["thread"] = c
        case .torch:
            let a = min(175, forearm + 60)
            let top = h.stepped(15, degrees: a)
            d.add(.line([h.stepped(-5, degrees: a), top], width: 2.6), .glaze)
            d.add(.polygon([top + Point(-4.2, 1), top + Point(-5, -5), top + Point(-2, -3.5), top + Point(-0.5, -13),
                            top + Point(2.2, -5.5), top + Point(4.6, -8), top + Point(4.4, 1)]), .red)
            d.add(.polygon([top + Point(-1.8, 0.5), top + Point(0, -6.5), top + Point(2, 0.5)]), .slip)
            d.add(.line([top + Point(-3.4, 1.6), top + Point(3.6, 1.6)], width: 1.2), .slip)
        case .wheat:
            let top = Point(h.x + 4, h.y - 27)
            d.add(.line([h + Point(-1, 6), h, top.lerp(h, 0.45), top], width: 1.3), .glaze)
            for i in 0..<5 {
                let p = top.lerp(h, Double(i) * 0.085) + Point(0, 1)
                d.add(.ellipse(center: p + Point(-2.2, 0), rx: 2.6, ry: 1.3, rotation: 55), .glaze)
                d.add(.ellipse(center: p + Point(2.2, 0), rx: 2.6, ry: 1.3, rotation: -55), .glaze)
            }
            d.add(.line([top + Point(0, -1), top + Point(0.8, -7)], width: 1), .glaze)
            d.add(.line([top + Point(-2, 0), top + Point(-3.4, -5.5)], width: 1), .glaze)
            d.add(.line([top + Point(2, 0), top + Point(4.4, -5)], width: 1), .glaze)
        case .pomegranate:
            let c = h + Point(1, -4.5)
            d.add(.ellipse(center: c, rx: 5.0, ry: 4.8, rotation: 0), .glaze)
            d.add(.ellipse(center: c, rx: 4.0, ry: 3.8, rotation: 0), .red)
            d.add(.polygon([c + Point(-2.6, -4), c + Point(-3, -8), c + Point(-1, -6), c + Point(0, -8.6), c + Point(1, -6), c + Point(3, -8), c + Point(2.6, -4)]), .glaze)
            d.add(.ellipse(center: c + Point(-1.2, -0.6), rx: 1, ry: 1, rotation: 0), .slip)
        case .flower:
            let top = Point(h.x + 3, h.y - 17)
            d.add(.line([h + Point(-0.5, 4), h, top], width: 1.2), .glaze)
            d.add(.ellipse(center: h.lerp(top, 0.45) + Point(3, 0), rx: 3.2, ry: 1.4, rotation: -30), .glaze)
            for a in stride(from: 0.0, to: 360.0, by: 72.0) {
                d.add(.ellipse(center: top.stepped(3.6, degrees: a), rx: 2.5, ry: 2.5, rotation: 0), .red)
            }
            d.add(.ellipse(center: top, rx: 1.8, ry: 1.8, rotation: 0), .slip)
        case .crown:
            let c = h + Point(2, -3)
            d.add(.polygon([c + Point(-6.5, 2.5), c + Point(6.5, 2.5), c + Point(7, -1), c + Point(-7, -1)]), .red)
            for x in [-5.4, 0.0, 5.4] {
                d.add(.polygon([c + Point(x - 2.3, -1), c + Point(x + 2.3, -1), c + Point(x, -7)]), .glaze)
            }
            d.add(.line([c + Point(-6.5, 3), c + Point(6.5, 3)], width: 1.2), .glaze)
        case .spindle:
            let end = Point(h.x + 0.5, h.y + 22)
            d.add(.line([h, end], width: 1), .slip)
            d.add(.line([end + Point(0, -9), end + Point(0, 5)], width: 1.5), .glaze)
            d.add(.ellipse(center: end + Point(0, -4), rx: 2.6, ry: 4.4, rotation: 0), .slip)
            d.add(.ellipse(center: end + Point(0, 2), rx: 4.4, ry: 1.7, rotation: 0), .glaze)
        case .shuttle:
            let c = h + Point(4, 0)
            d.add(.polygon([c + Point(-10, 0), c + Point(-4, -3), c + Point(4, -3), c + Point(10, 0), c + Point(4, 3), c + Point(-4, 3)]), .glaze)
            d.add(.ellipse(center: c, rx: 4.6, ry: 1.5, rotation: 0), .slip)
        case .basket:
            let c = h + Point(1, 3)
            d.add(.line([c + Point(-6, 0), c + Point(-3.5, -6.5), c + Point(3.5, -6.5), c + Point(6, 0)], width: 1.2), .glaze)
            d.add(.polygon([c + Point(-8.5, 0), c + Point(8.5, 0), c + Point(5, 12), c + Point(-5, 12)]), .glaze)
            d.add(.line([c + Point(-7, 3.2), c + Point(7, 3.2)], width: 1), .slip)
            d.add(.line([c + Point(-6, 7.2), c + Point(6, 7.2)], width: 1), .slip)
            d.add(.line([c + Point(-8.5, 0.6), c + Point(8.5, 0.6)], width: 1.4), .red)
        case .lyre:
            // A tortoise-shell bowl, two curved arms, a crossbar and strings.
            let c = h + Point(3, -3)
            d.add(.ellipse(center: c + Point(0, 5), rx: 6.5, ry: 5.5, rotation: 0), .glaze)
            d.add(.ellipse(center: c + Point(0, 5), rx: 4.2, ry: 3.4, rotation: 0), .red)
            d.add(.line([c + Point(-5, 2), c + Point(-8, -8), c + Point(-6, -17)], width: 1.8), .glaze)
            d.add(.line([c + Point(5, 2), c + Point(8, -8), c + Point(6, -17)], width: 1.8), .glaze)
            d.add(.line([c + Point(-8, -15), c + Point(8, -15)], width: 1.8), .glaze)
            for x in [-3.0, 0.0, 3.0] {
                d.add(.line([c + Point(x, -14), c + Point(x * 0.6, 3)], width: 1), .slip)
            }
        case .lamp:
            // A small clay lamp held flat, with its flame at the spout.
            let c = h + Point(3, -3)
            d.add(.ellipse(center: c, rx: 7, ry: 3.2, rotation: 0), .glaze)
            d.add(.polygon([c + Point(5, -2), c + Point(11, -1.5), c + Point(11, 1.5), c + Point(5, 2)]), .glaze)
            d.add(.line([c + Point(-7, 0), c + Point(-10, -3), c + Point(-7, -4)], width: 1.4), .glaze)
            d.add(.polygon([c + Point(8.6, -2), c + Point(10.4, -10), c + Point(12.6, -2)]), .red)
            d.add(.polygon([c + Point(9.6, -2), c + Point(10.5, -6.5), c + Point(11.6, -2)]), .slip)
        case .box:
            // A small lidded casket.
            let c = h + Point(2, -5)
            d.add(.polygon([c + Point(-7, -3), c + Point(7, -3), c + Point(7, 6), c + Point(-7, 6)]), .glaze)
            d.add(.polygon([c + Point(-8, -6), c + Point(8, -6), c + Point(8, -3), c + Point(-8, -3)]), .red)
            d.add(.ellipse(center: c + Point(0, -7.5), rx: 1.8, ry: 1.8, rotation: 0), .glaze)
            d.add(.line([c + Point(-5.5, 1.5), c + Point(5.5, 1.5)], width: 1), .slip)
        case .cup:
            let c = h + Point(3, -5)
            d.add(.polygon([c + Point(-9, -4), c + Point(9, -4), c + Point(5, 0.6), c + Point(1.4, 2), c + Point(-1.4, 2), c + Point(-5, 0.6)]), .glaze)
            d.add(.line([c + Point(0, 1), c + Point(0, 6)], width: 1.8), .glaze)
            d.add(.line([c + Point(-4, 6.5), c + Point(4, 6.5)], width: 1.6), .glaze)
            d.add(.line([c + Point(-8.5, -3.6), c + Point(8.5, -3.6)], width: 1), .red)
        }
    }

    // MARK: Geometry

    /// The convex outline of a handful of points (monotone chain).
    private static func hull(_ points: [Point]) -> [Point] {
        let p = points.sorted { $0.x == $1.x ? $0.y < $1.y : $0.x < $1.x }
        guard p.count > 2 else { return p }
        func cross(_ o: Point, _ a: Point, _ b: Point) -> Double {
            (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
        }
        var lower: [Point] = []
        for q in p {
            while lower.count >= 2 && cross(lower[lower.count - 2], lower[lower.count - 1], q) <= 0 { lower.removeLast() }
            lower.append(q)
        }
        var upper: [Point] = []
        for q in p.reversed() {
            while upper.count >= 2 && cross(upper[upper.count - 2], upper[upper.count - 1], q) <= 0 { upper.removeLast() }
            upper.append(q)
        }
        lower.removeLast()
        upper.removeLast()
        return lower + upper
    }
}
