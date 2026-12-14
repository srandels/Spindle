import Foundation
import LoomKit

enum Who: String, CaseIterable, Sendable {
    case momotaro, oldMan = "old-man", oldWoman = "old-woman", oni, princess, lord, youngMan = "young-man", child
}

enum Carried: String, CaseIterable, Sendable { case banner, basket, dumplings, shuttle, fan, staff }

/// People as a tattooist draws them: a black line, bare skin, and a few flat
/// fills for cloth. Faces right, feet on y = 0.
enum Person {
    static func draw(_ who: Who, pose requested: Pose, holds: Carried?, rng: inout SeededRandom) -> Drawing {
        var pose = requested
        if who == .oldMan || who == .oldWoman { pose.lean += 11; pose.headTilt += 5 }
        let oni = who == .oni
        let robe = who == .oldWoman || who == .princess || who == .lord
        let jitter = rng.double(in: -0.5...0.5)
        let build: Build
        switch who {
        case .momotaro: build = Build(thigh: 23, shin: 22, torso: 27, upperArm: 13, foreArm: 12, shoulderHalf: 8.5, limb: 0.95)
        case .oni: build = Build(thigh: 27, shin: 26, torso: 35, upperArm: 17, foreArm: 15, shoulderHalf: 12.5, limb: 1.3)
        case .child: build = Build(thigh: 15, shin: 14, torso: 18, upperArm: 9, foreArm: 8, shoulderHalf: 6, limb: 0.8)
        case .oldMan, .oldWoman: build = Build(thigh: 24, shin: 23, torso: 28 + jitter, shoulderHalf: 8.5)
        default: build = Build(torso: 30 + jitter, shoulderHalf: who == .princess ? 7.5 : 9.5)
        }
        let b = Skeleton(pose: pose, build: build)
        let up = b.up, fwd = b.forward, hip = b.hip, waist = b.waist, shoulder = b.shoulder
        let sh = build.shoulderHalf, limb = build.limb
        func head(_ x: Double, _ y: Double) -> Point { b.head(x, y) }

        let skin: ThreadColor = oni ? .red : .clay
        let cloth: ThreadColor, lower: ThreadColor, trunk: ThreadColor, sash: ThreadColor
        switch who {
        case .momotaro: cloth = .clay; lower = .slip; trunk = .red; sash = .clay
        case .oldMan: cloth = .slip; lower = .clay; trunk = .slip; sash = .glaze
        case .oldWoman: cloth = .clay; lower = .clay; trunk = .clay; sash = .red
        case .oni: cloth = .red; lower = .red; trunk = .red; sash = .glaze
        case .princess: cloth = .red; lower = .red; trunk = .red; sash = .clay
        case .lord: cloth = .slip; lower = .slip; trunk = .slip; sash = .red
        case .youngMan: cloth = .clay; lower = .slip; trunk = .clay; sash = .glaze
        case .child: cloth = .red; lower = .clay; trunk = .red; sash = .clay
        }

        var k = Ink()

        if b.isSeated {
            let y = hip.y + 7.5
            k.line([P(hip.x - 8, y + 2), P(hip.x - 10, -0.8)], 2.2)
            k.line([P(hip.x + 9, y + 2), P(hip.x + 11, -0.8)], 2.2)
            k.group([poly([(hip.x - 12, y), (hip.x + 13, y), (hip.x + 13, y + 3), (hip.x - 12, y + 3)])], .slip)
        }

        func arm(front: Bool) {
            let (s, e, wr, h) = front ? (b.frontShoulder, b.frontElbow, b.frontWrist, b.frontHand) : (b.backShoulder, b.backElbow, b.backWrist, b.backHand)
            if oni {
                k.group([cap(s, e, 4.8, 4.0), cap(e, wr, 4.0, 3.1), .ellipse(center: h, rx: 3.3, ry: 3.3, rotation: 0)], skin)
                k.line([e.lerp(wr, 0.75) + P(-2.5, -1), e.lerp(wr, 0.75) + P(2.5, 1)], 1.6, .clay)
                return
            }
            k.group([.ellipse(center: h, rx: 2.4 * limb, ry: 2.4 * limb, rotation: 0), cap(wr, h, 1.9, 1.9)], skin)
            let drop = robe ? 12.0 : 6.5
            let cuff = e.lerp(wr, 0.82)
            k.group([cap(s, e, 4.3, 3.9), cap(e, cuff, 3.9, 3.7),
                     .polygon([e + P(0, 1), cuff + P(0, -1), cuff + P(0.5, drop), e.lerp(cuff, 0.25) + P(0, drop * 0.9)])], cloth)
            k.line([cuff + P(0.2, 1), cuff + P(0.5, drop - 1)], 1, cloth == .red ? .clay : .red)
        }

        func leg(front: Bool) {
            let (knee, ankle, toe) = front ? (b.frontKnee, b.frontAnkle, b.frontToe) : (b.backKnee, b.backAnkle, b.backToe)
            if oni {
                let calf = knee.lerp(ankle, 0.3)
                k.group([cap(hip, knee, 7.6, 5.2), cap(knee, calf, 5.0, 5.4), cap(calf, ankle, 5.4, 2.8), cap(ankle, toe, 2.8, 2.2)], skin)
                k.line([toe + P(0.5, -1.5), toe + P(3.2, -0.4)], 1, .clay)
                return
            }
            k.group([cap(ankle, toe, 2.2, 1.6)], skin)
            if robe { return }
            let shinEnd = knee.lerp(ankle, 0.8)
            k.group([cap(hip, knee, 7.2, 6.0), cap(knee, shinEnd, 6.0, 4.6)], lower)
            // A fold down the trouser, and a tie below the knee.
            k.line([hip.lerp(knee, 0.3) + P(1, 0), knee.lerp(shinEnd, 0.7) + P(0.6, 0)], 1)
            if who == .momotaro { k.line([shinEnd + P(-4.2, -1), shinEnd + P(4.2, -1)], 1.4, .red) }
        }

        arm(front: false)
        leg(front: false)

        // Trunk, and the skirt of a long robe with it, as one form.
        var body: [Shape] = [
            .polygon([shoulder + fwd * -sh, shoulder + fwd * sh + up * -1, waist + fwd * 5.8, hip + fwd * 6.6, hip + fwd * -6.6, waist + fwd * -5.8]),
            .ellipse(center: shoulder + up * -1.5, rx: sh, ry: 3.4, rotation: pose.lean),
            .ellipse(center: hip, rx: 6.8 * (oni ? 1.2 : 1), ry: 6.2, rotation: 0)
        ]
        var hemLow = P(0, 0), hemHigh = P(0, 0)
        if robe {
            let fA = b.frontAnkle, bA = b.backAnkle, fK = b.frontKnee, bK = b.backKnee
            var pts = [waist + fwd * 5.8, waist + fwd * -5.8, hip + P(-7.8, 0), hip + P(7.8, 0)]
            for knee in [fK, bK] { pts += [knee + P(5.8, -4), knee + P(5.8, 4), knee + P(-5.8, 4), knee + P(-5.8, -4)] }
            for a in [fA, bA] { pts += [a + P(5.5, -2.2), a + P(-5.5, -2.2)] }
            body.append(.polygon(hull(pts)))
            hemLow = P(min(fA.x, bA.x) - 4.6, (fA.x > bA.x ? bA.y : fA.y) - 3.4)
            hemHigh = P(max(fA.x, bA.x) + 4.6, (fA.x > bA.x ? fA.y : bA.y) - 3.4)
        }
        k.group(body, trunk)
        if robe {
            let band: ThreadColor = who == .princess ? .clay : who == .lord ? .red : .slip
            k.line([hemLow, hemHigh], 2.6, band)
            for t in [0.22, 0.5, 0.78] {
                let top = hip + P((t - 0.5) * 9, 3), end = hemLow.lerp(hemHigh, t) + P(0, -2.6)
                k.line([top, top.lerp(end, 0.5) + P(((b.frontKnee.x + b.backKnee.x) / 2 - hip.x) * 0.5, 0), end], 1)
            }
        }

        leg(front: true)

        if oni {
            // A tiger skin about the hips, and the weight of the chest.
            let fM = hip.lerp(b.frontKnee, 0.5) + P(6.5, 1), bM = hip.lerp(b.backKnee, 0.5) + P(-6.5, 1)
            k.group([.polygon(hull([waist + fwd * 7, waist + fwd * -7, fM, bM, hip + P(0, 9)]))], .clay)
            for t in [0.2, 0.45, 0.7] {
                let a = (waist + fwd * -6).lerp(waist + fwd * 6, t) + P(0, 2), z = bM.lerp(fM, t + 0.08) + P(0, -2)
                k.line([a, a.lerp(z, 0.5) + P(1.6, 0), z], 1.5)
            }
            k.line([shoulder + fwd * 2 + up * -6, shoulder + fwd * 3 + up * -15], 1)
            k.line([shoulder + fwd * -4 + up * -12, shoulder + fwd * 8 + up * -13], 1)
        } else {
            // The collar crossing left over right, and the sash.
            let throat = shoulder + fwd * 2.5 + up * 1.5
            k.line([shoulder + fwd * -(sh - 4) + up * 1, waist + fwd * 3.6 + up * 3], 1, trunk == .red ? .clay : .glaze)
            k.line([throat, waist + fwd * 0.5 + up * 6], 1, trunk == .red ? .clay : .glaze)
            k.group([.line([waist + fwd * -5.6 + up * 0.5, waist + fwd * 5.6 + up * 0.5], width: 3.2)], sash)
        }

        // Neck and head.
        k.group([cap(shoulder + up * 1, b.neckTop, 3.0 * (oni ? 1.5 : 1), 2.6 * (oni ? 1.5 : 1)),
                 .ellipse(center: head(0.5, 0), rx: 6.5, ry: 7.3, rotation: b.headAngle),
                 .polygon([head(5.6, -1.8), head(9.0, 1.5), head(5.6, 3.0)]),
                 .polygon([head(1, 5), head(6.4, 3.3), head(4.6, 8.4), head(0, 7.8)])], skin)
        k.d.add(.ellipse(center: head(3.5, -0.8), rx: 1.2, ry: 0.9, rotation: b.headAngle), .glaze)
        k.line([head(1.8, -3.0), head(5.4, oni ? -1.9 : -2.8)], oni ? 1.5 : 1)
        k.line([head(4.2, 5.2), head(6.6, 4.9)], 1)

        let cap0 = [head(4.6, -6.3), head(0, -8.0), head(-5, -6.8), head(-7.6, -2), head(-7.2, 3.6), head(-4.2, 5), head(-3.8, -0.4), head(1.2, -3.8)]
        switch who {
        case .child:
            k.flat(.polygon(cap0), .glaze)
            k.flat(.ellipse(center: head(-4, -7.5), rx: 2.6, ry: 2.4, rotation: 0), .glaze)
        case .momotaro, .youngMan:
            k.flat(.polygon(cap0), .glaze)
            k.flat(cap(head(-3.6, -7.4), head(-8.4, -12.6), 2.4, 1.7), .glaze)
            if who == .momotaro {
                k.line([head(5.8, -4.4), head(0, -5.8), head(-6.8, -3.4)], 1.7, .red)
                k.line([head(-6.8, -3.4), head(-11.5, -1.2), head(-13.5, 3.2)], 1.2, .red)
                k.line([head(-6.8, -3.4), head(-10.5, 1.5), head(-10.2, 6)], 1.2, .red)
            }
        case .oldMan:
            k.flat(.ellipse(center: head(-5.2, 2.2), rx: 2.8, ry: 4.2, rotation: 0), .slip)
            k.group([.polygon([head(1.2, 6.6), head(5.8, 5.8), head(4.8, 13.5), head(1.8, 10.5)])], .slip)
        case .oldWoman:
            k.group([.polygon(cap0), .ellipse(center: head(-8.6, -2.4), rx: 3.2, ry: 3.0, rotation: 0)], .slip)
            k.line([head(-6.5, -5.5), head(-12, -8)], 1, .red)
        case .oni:
            k.flat(.polygon([head(-2, -7.6), head(-7, -8.5), head(-12.5, -4), head(-8.5, -1), head(-14, 4), head(-8, 5),
                             head(-11, 11.5), head(-4, 7), head(-3.6, -0.4), head(0.8, -4.2)]), .glaze)
            k.group([.polygon([head(1.6, -6.4), head(5.2, -5.6), head(5.6, -13.5)]),
                     .polygon([head(-4.6, -7.2), head(-1, -7.6), head(-3.6, -14.5)])], .clay)
            k.flat(.polygon([head(4.4, 5.0), head(6.2, 4.8), head(5.4, 8.2)]), .clay)
        case .princess:
            k.flat(.polygon(cap0), .glaze)
            k.flat(cap(head(-5.6, 1), hip + fwd * -9.5 + up * 4, 3.8, 1.6), .glaze)
            k.dot(head(-1.5, -8.6), 1.8, .red)
            k.line([head(-1.5, -8.6), head(-6, -12)], 1, .red)
        case .lord:
            k.flat(.ellipse(center: head(-5, 0.8), rx: 3.2, ry: 4.4, rotation: 0), .glaze)
            k.flat(.polygon([head(-5.6, -5.4), head(4.6, -6.6), head(3.4, -13.5), head(-2, -17.5), head(-5.4, -13)]), .glaze)
            k.flat(.polygon([head(1.2, 6.6), head(5.8, 5.8), head(5.2, 12), head(2.2, 9.6)]), .glaze)
        }

        arm(front: true)

        var out = k.done()
        out.anchors["head"] = b.headCentre
        out.anchors["hand"] = b.frontHand
        out.anchors["backHand"] = b.backHand

        let carried = holds ?? (who == .oldMan && !b.isSeated ? .staff : nil)
        if let carried {
            var h = Ink()
            hold(carried, at: b.frontHand, into: &h)
            h.group([.ellipse(center: b.frontHand, rx: 2.4 * limb, ry: 2.4 * limb, rotation: 0)], skin)
            out.append(h.d)
        }
        return out
    }

    private static func hold(_ c: Carried, at g: Point, into k: inout Ink) {
        switch c {
        case .banner:
            let top = max(g.y - 54, -100), px = g.x
            k.line([P(px, min(g.y + 16, -1)), P(px, top - 3)], 1.6)
            k.group([poly([(px - 1, top), (px - 15, top), (px - 15, top + 38), (px - 1, top + 38)])], .clay)
            k.line([(px - 15, top + 4), (px - 1, top + 4)], 1.4, .red)
            k.flat(ell(px - 8, top + 20, 4.2, 4.0), .red)
            k.flat(poly([(px - 11, top + 18), (px - 8, top + 12.5), (px - 5, top + 18)]), .red)
            k.line([(px - 8, top + 13.5), (px - 8, top + 23)], 1, .clay)
            k.line([(px - 15, top + 30), (px - 1, top + 30)], 1, .slip)
        case .basket:
            k.line(arcPts(g.x, g.y + 5, 7, 7, from: -90, to: 90), 1.3)
            k.group([poly([(g.x - 8, g.y + 5), (g.x + 8, g.y + 5), (g.x + 6, g.y + 15), (g.x - 6, g.y + 15)])], .clay)
            k.line([(g.x - 7, g.y + 8.5), (g.x + 7, g.y + 8.5)], 1)
            k.line([(g.x - 6.5, g.y + 12), (g.x + 6.5, g.y + 12)], 1)
        case .dumplings:
            k.group([ell(g.x + 1, g.y + 6, 5, 4.4)], .red)
            k.flat(poly([(g.x - 1, g.y + 2), (g.x - 4, g.y - 2), (g.x + 1, g.y)]), .red)
            k.flat(poly([(g.x + 3, g.y + 2), (g.x + 6, g.y - 2), (g.x + 1, g.y)]), .red)
        case .shuttle:
            k.group([cap(g.x - 6, g.y, g.x + 7, g.y - 1, 1.8, 1.8)], .slip)
        case .fan:
            k.group([poly([(g.x, g.y), (g.x + 3, g.y - 13), (g.x + 12, g.y - 9)])], .red)
        case .staff:
            k.line([P(g.x + 1, -1), P(g.x - 1, g.y - 22)], 1.8)
        }
    }
}
