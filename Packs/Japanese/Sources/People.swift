import Foundation
import LoomKit

enum Who: String, CaseIterable, Sendable {
    case momotaro, oldMan = "old-man", oldWoman = "old-woman", oni, princess, lord, youngMan = "young-man", child
    case kaguya, emperor, samurai, fisherman, oldFisherman = "old-fisherman", seaPrincess = "sea-princess", seaKing = "sea-king"
    case kintaro, mother, daughter, littleGirl = "little-girl", villager, neighbour, sparrowLady = "sparrow-lady", hunter, fisher
    /// Nobody in any story: people of the small scenes on the endless loom.
    case farmer, basketWoman = "basket-woman", traveller

    /// In a long robe, which hides the legs.
    var robed: Bool {
        switch self {
        case .oldWoman, .princess, .lord, .kaguya, .emperor, .seaPrincess, .seaKing, .mother, .daughter, .littleGirl, .sparrowLady, .basketWoman: return true
        default: return false
        }
    }
    /// Legs bare to the hip.
    var bareLegged: Bool { self == .fisherman || self == .oldFisherman || self == .kintaro }
}

enum Carried: String, CaseIterable, Sendable { 
    case banner, basket, dumplings, shuttle, fan, staff
    case axe, bow, bowl, box, branch, hoe, hook, jewel, letter, mallet, mirror, rod
    case pinwheel, umbrella, lantern, broom, sheaf, fish
}

/// `stool` is false for someone who sits on what they ride, and `legs` for
/// someone seen over the side of a boat.
/// People as a tattooist draws them: a black line, bare skin, and a few flat
/// fills for cloth. Faces right, feet on y = 0.
enum Person {
    static func draw(_ who: Who, pose requested: Pose, holds: Carried?, look: Look = .plain, stool: Bool = true, legs: Bool = true, rng: inout SeededRandom) -> Drawing {
        var pose = requested
        if who == .oldMan || who == .oldWoman { pose.lean += 11; pose.headTilt += 5 }
        if who == .oldFisherman || who == .neighbour { pose.lean += 9; pose.headTilt += 5 }
        let oni = who == .oni
        let robe = who.robed
        let jitter = rng.double(in: -0.5...0.5)
        let dress = Dress(who, look: look)
        var build: Build
        switch who {
        case .momotaro: build = Build(thigh: 23, shin: 22, torso: 27, upperArm: 13, foreArm: 12, shoulderHalf: 8.5, limb: 0.95)
        case .oni: build = Build(thigh: 27, shin: 26, torso: 35, upperArm: 17, foreArm: 15, shoulderHalf: 12.5, limb: 1.3)
        case .child: build = Build(thigh: 15, shin: 14, torso: 18, upperArm: 9, foreArm: 8, shoulderHalf: 6, limb: 0.8)
        case .kintaro: build = Build(thigh: 14, shin: 13, torso: 22, upperArm: 10, foreArm: 9, shoulderHalf: 10, limb: 1.25)
        case .littleGirl: build = Build(thigh: 14, shin: 13, torso: 18, upperArm: 9, foreArm: 8, shoulderHalf: 6, limb: 0.8)
        case .sparrowLady: build = Build(thigh: 20, shin: 19, torso: 25, upperArm: 13, foreArm: 12, shoulderHalf: 8, limb: 0.9)
        case .kaguya, .seaPrincess, .mother, .daughter: build = Build(torso: 30 + jitter, shoulderHalf: 7.5)
        case .seaKing: build = Build(torso: 32 + jitter, shoulderHalf: 11)
        case .oldFisherman, .neighbour: build = Build(thigh: 24, shin: 23, torso: 28 + jitter, shoulderHalf: 8.5)
        case .oldMan, .oldWoman: build = Build(thigh: 24, shin: 23, torso: 28 + jitter, shoulderHalf: 8.5)
        default: build = Build(torso: 30 + jitter, shoulderHalf: who == .princess ? 7.5 : 9.5)
        }
        if !dress.isPlain {
            build.thigh *= dress.tall; build.shin *= dress.tall; build.torso *= dress.tall
            build.shoulderHalf *= dress.broad
        }
        let b = Skeleton(pose: pose, build: build)
        let up = b.up, fwd = b.forward, hip = b.hip, waist = b.waist, shoulder = b.shoulder
        let sh = build.shoulderHalf, limb = build.limb
        func head(_ x: Double, _ y: Double) -> Point { b.head(x, y) }

        let (cloth, lower, trunk, sash) = (dress.cloth, dress.lower, dress.trunk, dress.sash)
        let skin: ThreadColor = oni ? cloth : .clay

        var k = Ink()

        if b.isSeated && stool {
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
            if who == .kintaro {
                // Bare, and round as a dumpling.
                k.group([cap(s, e, 4.8, 4.2), cap(e, wr, 4.2, 3.2), .ellipse(center: h, rx: 3.2, ry: 3.2, rotation: 0)], skin)
                return
            }
            k.group([.ellipse(center: h, rx: 2.4 * limb, ry: 2.4 * limb, rotation: 0), cap(wr, h, 1.9, 1.9)], skin)
            let drop = robe ? 12.0 : 6.5
            let cuff = e.lerp(wr, 0.82)
            k.group([cap(s, e, 4.3, 3.9), cap(e, cuff, 3.9, 3.7),
                     .polygon([e + P(0, 1), cuff + P(0, -1), cuff + P(0.5, drop), e.lerp(cuff, 0.25) + P(0, drop * 0.9)])], cloth)
            let across = P(e.y - s.y, s.x - e.x) * (3.6 / max(1, ((e.x - s.x) * (e.x - s.x) + (e.y - s.y) * (e.y - s.y)).squareRoot()))
            k.lay(dress.upperWeave.onSleeve, in: [s + across, e + across, e - across, s - across], from: s.lerp(e, 0.5), dress.upperInk, size: 0.8)
            k.lay(dress.upperWeave.onSleeve, in: hull([e + P(0, -3), e + P(0, 3), cuff + P(0, -3), cuff + P(0.5, drop), e.lerp(cuff, 0.25) + P(0, drop * 0.9)]),
                  from: e.lerp(cuff, 0.6) + P(0, drop * 0.4), dress.upperInk, size: 0.8)
            k.line([cuff + P(0.2, 1), cuff + P(0.5, drop - 1)], 1, cloth == .red ? .clay : .red)
            // A black sleeve would be lost against a black robe.
            if cloth == .glaze { k.line([s + P(0, 4), e + P(0, 3), cuff.lerp(e, 0.2) + P(0, drop - 1)], 1, .clay) }
        }

        func leg(front: Bool) {
            guard legs else { return }
            let (knee, ankle, toe) = front ? (b.frontKnee, b.frontAnkle, b.frontToe) : (b.backKnee, b.backAnkle, b.backToe)
            if oni {
                let calf = knee.lerp(ankle, 0.3)
                k.group([cap(hip, knee, 7.6, 5.2), cap(knee, calf, 5.0, 5.4), cap(calf, ankle, 5.4, 2.8), cap(ankle, toe, 2.8, 2.2)], skin)
                k.line([toe + P(0.5, -1.5), toe + P(3.2, -0.4)], 1, .clay)
                return
            }
            if who.bareLegged {
                let calf = knee.lerp(ankle, 0.3)
                k.group([cap(hip, knee, 6.6 * limb, 4.4 * limb), cap(knee, calf, 4.3 * limb, 4.4 * limb), cap(calf, ankle, 4.4 * limb, 2.3 * limb),
                         cap(ankle, toe, 2.3, 1.7)], skin)
                return
            }
            k.group([cap(ankle, toe, 2.2, 1.6)], skin)
            if robe { return }
            let shinEnd = knee.lerp(ankle, 0.8)
            k.group([cap(hip, knee, 7.2, 6.0), cap(knee, shinEnd, 6.0, 4.6)], lower)
            // A fold down the trouser, and a tie below the knee.
            if dress.lowerWeave == .plain {
                k.line([hip.lerp(knee, 0.3) + P(1, 0), knee.lerp(shinEnd, 0.7) + P(0.6, 0)], 1, lower == .glaze && !dress.isPlain ? .clay : .glaze)
            } else {
                func limbOutline(_ a: Point, _ z: Point, _ r0: Double, _ r1: Double) -> [Point] {
                    let l = max(1, ((z.x - a.x) * (z.x - a.x) + (z.y - a.y) * (z.y - a.y)).squareRoot())
                    let n = P((z.y - a.y) / l, (a.x - z.x) / l)
                    return [a + n * r0, z + n * r1, z + n * -r1, a + n * -r0]
                }
                k.lay(dress.lowerWeave, in: limbOutline(hip, knee, 7.2, 6), from: hip, dress.lowerInk, size: 0.9)
                k.lay(dress.lowerWeave, in: limbOutline(knee, shinEnd, 6, 4.6), from: knee, dress.lowerInk, size: 0.9)
            }
            if who == .momotaro { k.line([shinEnd + P(-4.2, -1), shinEnd + P(4.2, -1)], 1.4, .red) }
            // The brothers' trousers are tied below the knee, as in the oldest pictures.
            if who == .hunter || who == .fisher {
                let tie = knee.lerp(ankle, 0.22)
                k.line([tie + P(-5.6, 0), tie + P(5.6, 0)], 1.8, who == .hunter ? .red : .glaze)
                k.line([tie + P(4.5, 0), tie + P(7.5, 5)], 1.2, who == .hunter ? .red : .glaze)
            }
        }

        // What hangs behind: a sword in its sash, a scarf on the water.
        if who == .samurai {
            for (dy, len) in [(0.0, 1.0), (-4.5, 0.8)] {
                let a = waist + fwd * 4 + P(0, dy - 1), z = waist + fwd * -4 + P(-24 * len, dy + 10 * len)
                k.group([cap(a, z, 1.2, 1.1)], dy == 0 ? .red : .glaze)
            }
        }
        if who == .basketWoman {
            // A tall basket on her back, full of greens.
            let t = shoulder + fwd * -(sh + 5)
            for (dx, dy) in [(-6.0, -12.0), (-1, -15), (4, -13), (8, -10)] { k.group([cap(t + P(dx * 0.4, 0), t + P(dx, dy), 1.2, 2.6)], .slip) }
            k.group([.polygon([t + P(-8, -2), t + P(7, -2), t + P(6, 24), t + P(-5, 24)])], .clay)
            for y in [4.0, 10, 16] { k.line([t + P(-7.4 + y * 0.1, y), t + P(6.6, y)], 1) }
            for x in [-3.5, 2.0] { k.line([t + P(x, -1), t + P(x * 0.7, 23)], 1) }
        }
        if who == .sparrowLady {
            // Tail feathers, which no robe will hide.
            let t = hip + fwd * -5 + P(0, 4)
            for (dx, dy) in [(-21.0, 17.0), (-23, 10), (-20, 3)] { k.group([.polygon([t + P(0, -4), t + P(dx, dy - 3), t + P(dx - 2, dy + 3), t + P(1, 5)])], .slip) }
        }
        if who == .seaPrincess {
            let a = hip + fwd * -8 + P(0, 6), z = b.headCentre + P(-7, -9)
            var ribbon: [Point] = []
            for i in 0...12 {
                let t = Double(i) / 12
                ribbon.append(a.lerp(z, t) + P(-19 * sin(t * .pi), 0))
            }
            k.group([.line(ribbon, width: 3)], .red)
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
        if robe, lower != trunk {
            // A coat of one colour over a skirt of another.
            k.group([body[3]], lower)
            k.group(Array(body.prefix(3)), trunk)
        } else {
            k.group(body, trunk)
        }
        if trunk == cloth, dress.upperWeave != .plain {
            k.lay(dress.upperWeave, in: [shoulder + fwd * -sh, shoulder + fwd * sh + up * -1, waist + fwd * 5.8 + up * 2, waist + fwd * -5.8 + up * 2], from: hip, dress.upperInk, size: 0.85)
        }
        if robe {
            if dress.upperWeave != .plain {
                // Clear of the sash above and of the hem below.
                let low = max(hemLow.y, hemHigh.y) - (dress.hem == 0 ? 2 : 6)
                let skirt = hull(body.compactMap { if case .polygon(let p) = $0 { return p } else { return nil } }.last ?? [])
                k.lay(dress.upperWeave, in: skirt.map { P($0.x, min($0.y, low)) }, from: hip, lower == trunk ? dress.upperInk : dress.lowerInk)
            }
            var band: ThreadColor
            switch who {
            case .princess, .seaPrincess, .daughter, .littleGirl, .mother: band = .clay
            case .lord, .kaguya, .seaKing, .sparrowLady: band = .red
            case .emperor: band = .glaze
            default: band = .slip
            }
            if let tonight = dress.band { band = tonight }
            k.line([hemLow, hemHigh], 2.6, band)
            switch dress.hem {
            case 1: k.line([hemLow + P(0.6, -4.4), hemHigh + P(-0.6, -4.4)], 1.6, band)
            case 2: k.line([hemLow + P(0.6, -2.4), hemHigh + P(-0.6, -2.4)], 5, band)
            case 3: for t in stride(from: 0.1, through: 0.95, by: 0.2) { k.dot(hemLow.lerp(hemHigh, t) + P(0, -5), 1.3, band) }
            default: break
            }
            // A patterned cloth keeps the one fold where it crosses over.
            for t in dress.upperWeave == .plain ? [0.22, 0.5, 0.78] : [0.62] {
                let top = hip + P((t - 0.5) * 9, 3), end = hemLow.lerp(hemHigh, t) + P(0, -2.6)
                k.line([top, top.lerp(end, 0.5) + P(((b.frontKnee.x + b.backKnee.x) / 2 - hip.x) * 0.5, 0), end], 1, trunk == .glaze ? .clay : .glaze)
            }
        }

        leg(front: true)

        if who == .fisherman || who == .oldFisherman {
            // A skirt of straw over bare legs.
            let fM = hip.lerp(b.frontKnee, 0.62) + P(8, 1), bM = hip.lerp(b.backKnee, 0.62) + P(-8, 1)
            let skirt = hull([waist + fwd * 6.5, waist + fwd * -6.5, fM, bM])
            k.group([.polygon(skirt)], .slip)
            for t in [0.0, 0.2, 0.4, 0.6, 0.8, 1.0] {
                let a = (waist + fwd * -5).lerp(waist + fwd * 5, t), z = bM.lerp(fM, t)
                k.line([a, z + P(0, 2)], 1)
            }
        }

        if who == .traveller {
            // A cape of straw against the weather.
            let low = hip + P(0, 9)
            k.group([.polygon([shoulder + fwd * (sh + 1) + up * 1, low + fwd * 9 + up * 4, low + fwd * 3, low + fwd * -11, shoulder + fwd * -(sh + 3)])], .clay)
            for t in [0.1, 0.3, 0.5, 0.7, 0.9] { k.line([(shoulder + fwd * -sh).lerp(shoulder + fwd * sh, t) + P(0, 5), (low + fwd * -10).lerp(low + fwd * 8, t) + P(0, -2)], 1) }
            for t in [0.2, 0.4, 0.6, 0.8] { k.line([(shoulder + fwd * -sh).lerp(shoulder + fwd * sh, t) + P(0, 15), (low + fwd * -10).lerp(low + fwd * 8, t) + P(0, -2)], 1, .slip) }
        }

        if oni {
            // A tiger skin about the hips, and the weight of the chest.
            let fM = hip.lerp(b.frontKnee, 0.5) + P(6.5, 1), bM = hip.lerp(b.backKnee, 0.5) + P(-6.5, 1)
            k.group([.polygon(hull([waist + fwd * 7, waist + fwd * -7, fM, bM, hip + P(0, 9)]))], .clay)
            if look.choice(20, of: 3) == 2 {
                // Another beast's skin, spotted.
                for (f, y) in [(-4.0, 1.0), (1.0, 3.0), (5.0, 0.0), (-2.0, 9.0), (4.0, 9.0), (0.0, 14.0)] { k.dot(waist + fwd * f + P(0, y + 1), 1.6); k.dot(waist + fwd * f + P(0, y + 1), 0.7, .red) }
            } else {
                for t in [0.2, 0.45, 0.7] {
                    let a = (waist + fwd * -6).lerp(waist + fwd * 6, t) + P(0, 2), z = bM.lerp(fM, t + 0.08) + P(0, -2)
                    k.line([a, a.lerp(z, 0.5) + P(1.6, 0), z], 1.5)
                }
            }
            k.line([shoulder + fwd * 2 + up * -6, shoulder + fwd * 3 + up * -15], 1)
            k.line([shoulder + fwd * -4 + up * -12, shoulder + fwd * 8 + up * -13], 1)
        } else if who == .kintaro {
            // The red bib, with nothing written on it.
            let low = hip + fwd * 4 + P(0, 4)
            k.group([.ellipse(center: waist + fwd * 2.5 + up * 3, rx: 12, ry: 10.5, rotation: pose.lean)], .clay)
            k.group([.polygon([shoulder + fwd * -2 + up * 1, shoulder + fwd * sh + up * -2, waist + fwd * 13 + up * 5, waist + fwd * 13.5, low + fwd * 5, low + fwd * -5, waist + fwd * -6, shoulder + fwd * -4 + up * -7])], .red)
            k.line([waist + fwd * -5, waist + fwd * -9.5 + up * 1], 1.6, .red)
            k.line([shoulder + fwd * 4 + up * 1, shoulder + fwd * -2 + up * 3], 1.4, .red)
            switch dress.hair {
            case 1: k.line([waist + fwd * -2 + up * 2, waist + fwd * 11 + up * 1.5], 1.4, .clay)
            case 2: for f in [0.0, 5, 10] { k.dot(waist + fwd * f + up * 3, 1.2, .clay) }
            case 3: k.line([waist + fwd * 1 + up * -1, waist + fwd * 5 + up * 4, waist + fwd * 9 + up * -1], 1.4, .clay)
            default: break
            }
        } else {
            // The collar crossing left over right, and the sash.
            let throat = shoulder + fwd * 2.5 + up * 1.5
            k.line([shoulder + fwd * -(sh - 4) + up * 1, waist + fwd * 3.6 + up * 3], 1, trunk == .red || trunk == .glaze ? .clay : .glaze)
            k.line([throat, waist + fwd * 0.5 + up * 6], 1, trunk == .red || trunk == .glaze ? .clay : .glaze)
            if dress.obi == 0 {
                k.group([.line([waist + fwd * -5.6 + up * 0.5, waist + fwd * 5.6 + up * 0.5], width: 3.2)], sash)
            } else {
                // Broad, with a cord round it; and on some nights its knot shows behind.
                if dress.obi == 2 { k.group([.ellipse(center: waist + fwd * -9 + up * 4.5, rx: 3.4, ry: 4.6, rotation: pose.lean - 18), .ellipse(center: waist + fwd * -9.5 + up * -2.5, rx: 2.6, ry: 4, rotation: pose.lean + 14)], sash) }
                k.group([.polygon([waist + fwd * -6.2 + up * -1, waist + fwd * 6 + up * -1, waist + fwd * 6.4 + up * 6, waist + fwd * -6.6 + up * 6])], sash)
                k.line([waist + fwd * -5.6 + up * 2.5, waist + fwd * 5.6 + up * 2.5], 1.3, sash == .red ? .clay : .red)
            }
        }

        if who == .samurai {
            // Stiff shoulders, and the two hilts forward.
            k.group([.polygon([shoulder + fwd * 2 + up * 1, shoulder + fwd * -(sh + 6) + up * 2, shoulder + fwd * -(sh + 1) + up * -8, shoulder + fwd * -2 + up * -9])], .glaze)
            k.line([shoulder + fwd * 1 + up * -0.5, shoulder + fwd * -(sh + 4) + up * 0.8, shoulder + fwd * -(sh + 0.5) + up * -6.5], 1, .clay)
            for dy in [0.0, -4.5] { k.group([cap(waist + fwd * 5 + P(0, dy - 1), waist + fwd * 15 + P(0, dy - 5), 1.3, 1.2)], .clay) }
        }
        if who == .hunter || who == .fisher {
            // Curved beads on a cord.
            for (f, u) in [(-2.0, -4.0), (1.5, -6.5), (5.5, -6.0)] { k.dot(shoulder + fwd * f + up * u, 1.7); k.dot(shoulder + fwd * f + up * u, 0.8, who == .hunter ? .red : .clay) }
        }
        if who == .seaKing {
            // Scales on the robe.
            for (f, u) in [(-3.0, 13.0), (3.0, 13.0), (0.0, 18.0), (-5.0, 18.0)] {
                let c = hip + fwd * f + up * u
                k.line(arcPts(c.x, c.y, 2.6, 2.6, from: 90, to: 270, steps: 6), 1, .clay)
            }
        }

        // Neck and head.
        if who == .sparrowLady {
            // A lady to the collar and a sparrow above it: a round head, grey on top, with a
            // bare cheek and its black spot, a short thick beak and a black bib.
            k.group([.ellipse(center: head(-0.5, -0.5), rx: 11.5, ry: 11, rotation: b.headAngle)], .clay)
            k.flat(.polygon([head(9.6, -5), head(6, -9.8), head(0, -11.6), head(-6.6, -9.6), head(-11, -4), head(-11.8, 1), head(-9, 6), head(-6.4, 1), head(-2, -3.4), head(4, -4.8)]), .slip)
            k.flat(.polygon([head(9, 2), head(8, 8), head(2, 11.4), head(-2, 11), head(3, 6.4)]), .glaze)
            k.group([.polygon([head(8.4, -5), head(18.5, 0.6), head(8.4, 4)])], .glaze)
            k.line([head(9.5, -0.6), head(16, 0.4)], 1, .clay)
            k.dot(head(-2.6, 2.6), 2.2)
            k.dot(head(4.6, -2.6), 2.3); k.dot(head(5.2, -3.2), 0.8, .clay)
        } else {
            k.group([cap(shoulder + up * 1, b.neckTop, 3.0 * (oni ? 1.5 : 1), 2.6 * (oni ? 1.5 : 1)),
                     .ellipse(center: head(0.5, 0), rx: 6.5, ry: 7.3, rotation: b.headAngle),
                     .polygon([head(5.6, -1.8), head(9.0, 1.5), head(5.6, 3.0)]),
                     .polygon([head(1, 5), head(6.4, 3.3), head(4.6, 8.4), head(0, 7.8)])], skin)
            k.d.add(.ellipse(center: head(3.5, -0.8), rx: 1.2, ry: 0.9, rotation: b.headAngle), .glaze)
            k.line([head(1.8, -3.0), head(5.4, oni ? -1.9 : -2.8)], oni ? 1.5 : 1)
            k.line([head(4.2, 5.2), head(6.6, 4.9)], 1)
        }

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
            switch dress.hair {
            case 1: k.group([.polygon([head(-1.6, -7.2), head(4.2, -6.2), head(3.4, -18)])], .clay)
            case 2:
                // Curls, as carved guardians wear them.
                for (x, y) in [(-11.0, -2.0), (-10, 4), (-8, 9.5), (-7.5, -8), (-2, -9)] { k.group([.ellipse(center: head(x, y), rx: 3, ry: 3, rotation: 0)], .glaze); k.dot(head(x, y), 1.1, .clay) }
                fallthrough
            default:
                k.group([.polygon([head(1.6, -6.4), head(5.2, -5.6), head(5.6, -13.5)]),
                         .polygon([head(-4.6, -7.2), head(-1, -7.6), head(-3.6, -14.5)])], .clay)
            }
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
        case .kaguya:
            // Hair to the hem, as ladies of the old court wore it.
            k.flat(.polygon(cap0), .glaze)
            k.flat(.line([head(-5.4, 0), shoulder + fwd * -9.5 + up * -2, hip + fwd * -10.5, P(hemLow.x - 2, hemLow.y - 10)], width: 6), .glaze)
            k.line([head(-6.4, 5), head(-3, 6.5)], 1.4, .red)
        case .seaPrincess:
            k.flat(.polygon(cap0), .glaze)
            k.flat(cap(head(-5.6, 1), hip + fwd * -9 + up * 6, 3.6, 1.6), .glaze)
            k.flat(.ellipse(center: head(-1.5, -9.6), rx: 4, ry: 3.2, rotation: 0), .glaze)
            // A sprig of coral.
            k.line([head(2.5, -7), head(4.5, -13)], 1.6, .red); k.line([head(3.4, -9.5), head(7.2, -11.6)], 1.4, .red); k.line([head(3.8, -11), head(1.6, -14)], 1.4, .red)
        case .emperor:
            k.flat(.ellipse(center: head(-5, 0.8), rx: 3.2, ry: 4.4, rotation: 0), .glaze)
            k.flat(.polygon([head(-6.4, -4.6), head(5, -6), head(4.2, -10), head(-1.4, -10.5), head(-2, -14), head(-6.4, -13)]), .glaze)
            // The tall tail of his cap, standing straight up.
            k.flat(.polygon([head(-6.4, -11), head(-3.6, -11.5), head(-3.2, -24), head(-6.6, -25)]), .glaze)
            k.line([head(-5, -13), head(-5, -23)], 1, .clay)
        case .samurai:
            k.flat(.polygon([head(0, -7.8), head(-5, -6.8), head(-7.6, -2), head(-7.2, 3.6), head(-4.2, 5), head(-3.8, -0.4), head(-1.5, -4)]), .glaze)
            k.flat(cap(head(-6.4, -6.8), head(-1.5, -10.6), 2.0, 1.7), .glaze)
            k.line([head(-5.8, -8.6), head(-3.8, -6.6)], 1.2, .red)
        case .fisherman:
            k.flat(.polygon(cap0), .glaze)
            k.flat(cap(head(-3.6, -7.4), head(-7.4, -12), 2.2, 1.6), .glaze)
        case .oldFisherman:
            k.group([.polygon(cap0), cap(head(-4, -6.4), head(-8, -8), 2, 1.5)], .slip)
            k.group([.polygon([head(0.4, 5.6), head(6.4, 5.4), head(8.6, 13), head(8, 27), head(3, 16)])], .slip)
            k.line([head(4, 8), head(6.4, 19)], 1)
        case .seaKing:
            // Wild hair, a long beard, and a small dragon for a crown.
            k.group([.polygon([head(3, -7), head(-5, -7.5), head(-9.5, -2), head(-13, 8), head(-8, 7), head(-9, 14), head(-3.6, 7), head(-3.6, -1), head(0.5, -4.5)])], .slip)
            k.group([.polygon([head(0.4, 5.6), head(6.4, 5), head(8.5, 13), head(5, 24), head(3, 15), head(0.5, 13)])], .slip)
            k.group([path2([head(-9, -7), head(-5, -11.5), head(0, -9.5), head(4, -13), head(8.5, -12.5)], 4)], .red)
            k.line([head(4, -14.5), head(0.5, -20)], 1.6, .red); k.line([head(6, -14.5), head(4.5, -20.5)], 1.6, .red)
            k.dot(head(7, -13.2), 0.8, .clay)
        case .kintaro:
            // Cut round like a bowl, with a tuft left over the brow.
            k.flat(.polygon([head(6, -4.4), head(4.6, -7.4), head(0, -8.8), head(-5.4, -7.6), head(-8.6, -2), head(-8.8, 5), head(-3.4, 5), head(-3.2, -1.6), head(2, -2.6)]), .glaze)
            k.dot(head(3.4, 2.6), 1.5, .red)
        case .littleGirl:
            k.flat(.polygon([head(6, -4), head(4.6, -7.2), head(0, -8.4), head(-5.4, -7), head(-8.4, -2), head(-8.4, 6.5), head(-3, 6.5), head(-3, -1.6), head(2, -2.4)]), .glaze)
            k.dot(head(-4, -6.6), 1.6, .red)
        case .mother:
            k.flat(.polygon(cap0), .glaze)
            k.flat(.ellipse(center: head(-7, -4.6), rx: 4.4, ry: 4.2, rotation: 0), .glaze)
            k.line([head(-2.4, -6.4), head(-12.5, -9.5)], 1.2, .red)
        case .daughter:
            k.flat(.polygon(cap0), .glaze)
            k.flat(cap(head(-5.6, 1), shoulder + fwd * -9 + up * -14, 3.4, 1.8), .glaze)
            k.line([head(-8.6, 6), head(-4.6, 7.4)], 1.8, .clay)
        case .villager:
            // A cloth tied over the head, the knot behind.
            k.group([.polygon([head(6, -4), head(4.4, -7.6), head(-1, -8.8), head(-6.6, -7), head(-8.4, -1), head(-6, 1.4), head(0, -2.6)])], .red)
            k.group([.polygon([head(-7, -1), head(-13.5, 0), head(-11, 5)])], .red)
            k.flat(.ellipse(center: head(-4.2, 3), rx: 2.4, ry: 2.8, rotation: 0), .glaze)
        case .neighbour:
            k.flat(.ellipse(center: head(-5.2, 1.4), rx: 3.2, ry: 5, rotation: 0), .glaze)
            k.flat(cap(head(-3, -7), head(-6.5, -9.5), 1.2, 0.9), .glaze)
            // A scowl, and a long chin.
            k.line([head(1, -4.6), head(6.2, -2)], 1.8)
            k.line([head(4, 6.2), head(6.8, 4.6)], 1.2)
            k.group([.polygon([head(0.5, 6.6), head(5.6, 5.8), head(7.4, 10.4), head(3, 9.6)])], .clay)
        case .sparrowLady: break
        case .farmer, .traveller:
            // A wide hat of sedge, tied under the chin.
            k.flat(.ellipse(center: head(-4.4, 2.4), rx: 3, ry: 4, rotation: 0), .glaze)
            k.line([head(-3, -4), head(1.5, 8)], 1.2, .red)
            let flat = who == .traveller
            k.group([.polygon([head(-15, -2.6), head(-11, flat ? -8 : -6), head(-2, flat ? -11 : -15), head(2, flat ? -11 : -15), head(11, flat ? -8 : -6), head(15, -2.6), head(8, -4), head(-8, -4)])], .clay)
            for x in [-9.0, -4, 0, 4, 9] { k.line([head(x * 0.2, flat ? -10 : -14), head(x, -4.6)], 1, who == .traveller ? .slip : .glaze) }
        case .basketWoman:
            // A cloth over her hair.
            k.flat(.ellipse(center: head(-4.6, 2.6), rx: 3, ry: 3.6, rotation: 0), .glaze)
            k.group([.polygon([head(6.4, -3.6), head(4.6, -7.8), head(-1, -9.2), head(-7.4, -7), head(-9.6, 0), head(-12, 5), head(-6, 3), head(0, -2.6)])], .clay)
            for (x, y) in [(2.0, -6.2), (-3, -6.4), (-6.6, -2.2)] { k.dot(head(x, y), 1, .red) }
        case .hunter, .fisher:
            // Hair looped at the ears, as in the age of the gods.
            k.flat(.polygon(cap0), .glaze)
            k.flat(.ellipse(center: head(-2.6, 3.4), rx: 2.8, ry: 5.2, rotation: b.headAngle), .glaze)
            k.line([head(-5.2, 3.4), head(0, 3.4)], 1.2, who == .hunter ? .red : .clay)
            k.line([head(5.4, -4.6), head(-7.2, -3.6)], 1.4, who == .hunter ? .red : .clay)
        }

        adorn(who, dress, head: head, into: &k)

        arm(front: true)

        var out = k.done()
        out.anchors["head"] = b.headCentre
        out.anchors["hand"] = b.frontHand
        out.anchors["hip"] = hip
        out.anchors["backHand"] = b.backHand

        let carried = holds ?? ((who == .oldMan || who == .traveller) && !b.isSeated ? .staff : nil)
        if let carried {
            var h = Ink()
            hold(carried, at: b.frontHand, into: &h)
            h.group([.ellipse(center: b.frontHand, rx: 2.4 * limb, ry: 2.4 * limb, rotation: 0)], skin)
            out.append(h.d)
        }
        return out
    }

    /// What is in someone's hair tonight, or on their hat. Choice 0 adds nothing.
    private static func adorn(_ who: Who, _ dress: Dress, head: (Double, Double) -> Point, into k: inout Ink) {
        guard dress.hair > 0 else { return }
        func flower(_ x: Double, _ y: Double, _ petals: ThreadColor, _ eye: ThreadColor) {
            let c = head(x, y)
            k.dot(c, 4.4)
            for i in 0..<5 { let t = Double(i) * 72 * .pi / 180; k.dot(P(c.x + sin(t) * 2.1, c.y - cos(t) * 2.1), 1.7, petals) }
            k.dot(c, 0.9, eye)
        }
        func comb(_ c: ThreadColor) {
            k.group([.polygon([head(2.4, -8.4), head(-0.6, -12), head(-4.6, -11.4), head(-5.6, -7.4)])], c)
            k.line([head(0.4, -9.2), head(-4, -8.6)], 1)
        }
        func band(_ c: ThreadColor, tails: Bool) {
            k.line([head(6, -4.2), head(0, -5.4), head(-7, -3.2)], 2, c)
            if tails { k.line([head(-7, -3.2), head(-12, -1), head(-13, 3)], 1.4, c); k.line([head(-7, -3.2), head(-10.4, 2.4)], 1.4, c) }
        }
        switch (who, dress.hair) {
        case (.princess, 1), (.mother, 1), (.daughter, 1), (.basketWoman, 1): flower(-6, -6.4, .clay, .red)
        case (.princess, 2), (.daughter, 2): comb(.clay)
        case (.mother, 2), (.basketWoman, 2): comb(.red)
        case (.princess, 3), (.daughter, 3):
            // Pins with something hanging from them.
            k.line([head(-1, -8), head(-9, -11)], 1.6, .clay)
            for (x, d) in [(-9.0, 7.0), (-6.4, 5.4)] { let a = head(x, -10.4); k.line([a, a + P(0, d)], 1, .clay); k.dot(a + P(0, d), 1.3, .red) }
        case (.oldWoman, 1): k.line([head(-6, -6), head(-12.4, 1)], 1.4, .red)
        case (.oldWoman, 2): comb(.clay)
        case (.oldWoman, 3): band(.red, tails: false)
        case (.seaPrincess, 1): for x in [-5.0, -1.5, 2] { k.dot(head(x, -7.4), 1.3, .clay) }
        case (.seaPrincess, 2): flower(-6.6, -5, .clay, .red)
        case (.seaPrincess, 3):
            // A shell.
            k.group([.polygon([head(-10, -4), head(-11, -9.6), head(-7, -12), head(-3.4, -9.6), head(-5, -4)])], .clay)
            for x in [-9.0, -7.2, -5.4] { k.line([head(-7.4, -4.6), head(x, -10)], 1) }
        case (.kaguya, 1): flower(-6.4, -4.4, .clay, .red)
        case (.kaguya, 2): for x in [-4.6, -1.0, 2.6] { k.dot(head(x, -6.6), 1.1, .clay) }
        case (.kaguya, 3): k.line([head(4.4, -6.4), head(0, -7.6), head(-6.6, -5.4)], 1.6, .red)
        case (.littleGirl, 1): k.group([.ellipse(center: head(-7, -8.4), rx: 3.6, ry: 2.2, rotation: 24), .ellipse(center: head(-1.6, -10), rx: 3.6, ry: 2.2, rotation: -30)], .red)
        case (.littleGirl, 2): flower(-4.6, -7, .clay, .red)
        case (.littleGirl, 3): band(.red, tails: false)
        case (.sparrowLady, 1): flower(-3, -10.6, .clay, .red)
        case (.sparrowLady, 2): k.line([head(-2, -10), head(-9, -15)], 1.6, .red); k.dot(head(-9, -15), 1.8, .red)
        case (.sparrowLady, 3): flower(-6, -8.6, .red, .clay)
        case (.momotaro, 1): k.line([head(-7.4, -8.4), head(-3.6, -11)], 1.8, .red)
        case (.momotaro, 2): k.dot(head(2.4, -5.4), 2.4, .clay); k.dot(head(2.4, -5.4), 1.2, .red)
        case (.momotaro, 3): k.line([head(-7, -3), head(-14.5, -5), head(-18, -1)], 1.4, .red)
        case (.youngMan, 1), (.fisher, 1): band(.red, tails: true)
        case (.youngMan, 2):
            // A soft black cap.
            k.flat(.polygon([head(5.4, -5), head(5, -11), head(0.6, -16), head(-6, -15), head(-8.4, -9), head(-7.6, -4)]), .glaze)
            k.line([head(4.6, -6.6), head(-7, -5.6)], 1.2, .clay)
        case (.youngMan, 3), (.fisher, 2): k.group([.ellipse(center: head(-4, -10), rx: 3.4, ry: 3, rotation: 0)], .glaze); k.line([head(-6.4, -8), head(-1.6, -8)], 1.4, .red)
        case (.fisher, 3): band(.glaze, tails: true)
        case (.fisherman, 1): band(.clay, tails: false)
        case (.child, 1): band(.red, tails: false)
        case (.child, 2): for x in [-7.4, 1.0] { k.flat(.ellipse(center: head(x, -9), rx: 2.6, ry: 2.6, rotation: 0), .glaze); k.dot(head(x, -7), 1, .red) }
        case (.child, 3): k.line([head(-6, -9.6), head(-2, -7)], 1.8, .red)
        case (.oldMan, 1): k.group([.polygon([head(1.4, 8), head(5.8, 7), head(6, 18), head(3.4, 22), head(1.6, 15)])], .slip)
        case (.oldMan, 2): band(.slip, tails: false)
        case (.oldFisherman, 1): k.line([head(5.6, 10), head(6.6, 24)], 1)
        case (.oldFisherman, 2): k.group([.polygon([head(3, 16), head(8, 17), head(9.4, 34), head(5, 30)])], .slip)
        case (.oldFisherman, 3): k.group([.ellipse(center: head(-7.4, 3), rx: 2.6, ry: 5, rotation: 0)], .slip)
        case (.lord, 1): k.flat(.polygon([head(-5.4, -12), head(3.6, -13), head(1.4, -24), head(-4, -26)]), .glaze)
        case (.lord, 2): k.dot(head(-1, -10.6), 2.2, .clay); k.dot(head(-1, -10.6), 1, .red)
        case (.lord, 3): k.group([path2([head(-1, -15.6), head(-8, -17.5), head(-12, -12)], 3.4)], .glaze); k.line([head(4.4, -7.4), head(-5.6, -6.2)], 1.4, .clay)
        case (.emperor, 1): k.line([head(4.6, -6.6), head(-6.2, -5.4)], 1.4, .red)
        case (.emperor, 2): k.dot(head(-1.6, -8), 1.5, .red)
        case (.emperor, 3): k.line([head(-2, -5), head(1.4, 8.2)], 1.2, .red)
        case (.samurai, 1): band(.clay, tails: true)
        case (.samurai, 2): k.line([head(5.6, -4.2), head(-7, -3)], 2, .red)
        case (.samurai, 3): k.group([cap(head(-7.4, -6), head(-12, -9.6), 2, 1.8)], .glaze)
        case (.seaKing, 1): k.group([.polygon([head(2, 14), head(7, 13), head(8.4, 24), head(3, 35), head(2.6, 24)])], .slip)
        case (.seaKing, 2): k.dot(head(-2, -5.4), 1.6, .clay); k.dot(head(2.6, -6), 1.6, .clay)
        case (.seaKing, 3): k.line([head(-9, -7), head(-14, -12), head(-12, -17)], 2.4, .red)
        case (.villager, 1): for (x, y) in [(3.0, -5.8), (-1.4, -7), (-5.2, -4.2)] { k.dot(head(x, y), 1.1, .clay) }
        case (.villager, 2): k.line([head(5, -5.6), head(-1, -6.6), head(-7, -3)], 1.2, .clay)
        case (.villager, 3): k.line([head(0, -8.2), head(-2.6, -3)], 1.2, .clay); k.line([head(-4, -7.6), head(-5.8, -1)], 1.2, .clay)
        case (.neighbour, 1): k.line([head(5.8, -5.6), head(0, -7), head(-7, -4.6)], 1.8, .slip)
        case (.neighbour, 2): k.line([head(2.6, 7.6), head(6, 12)], 1); k.line([head(4, 7.6), head(7.6, 11)], 1)
        default: break
        }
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
        case .axe:
            k.group([cap(g.x - 5, g.y + 13, g.x + 7, g.y - 24, 1.1, 1.1)], .clay)
            k.group([poly([(g.x + 2, g.y - 23), (g.x + 9, g.y - 21), (g.x + 17, g.y - 12), (g.x + 14, g.y - 26), (g.x + 8, g.y - 29)])], .slip)
        case .bow:
            let top = max(g.y - 40, -112), low = min(g.y + 26, -3)
            k.line([(g.x - 4, top), (g.x + 1, top + 10), (g.x + 3, g.y), (g.x + 1, low - 8), (g.x - 4, low)], 2)
            k.line([(g.x - 4, top), (g.x - 4, low)], 0.8)
            k.line([(g.x + 1, g.y - 3), (g.x + 5, g.y - 3)], 1.6, .red); k.line([(g.x + 1, g.y + 3), (g.x + 5, g.y + 3)], 1.6, .red)
        case .bowl:
            k.group([poly(arcPts(g.x + 5, g.y - 3, 8, 8, from: 90, to: 270, steps: 10))], .slip)
            k.line([(g.x - 3, g.y - 3), (g.x + 13, g.y - 3)], 1.2, .clay)
        case .box:
            // Black lacquer, tied with a red cord.
            k.group([poly([(g.x - 2, g.y - 2), (g.x + 15, g.y - 2), (g.x + 15, g.y - 13), (g.x - 2, g.y - 13)])], .glaze)
            k.line([(g.x - 1, g.y - 9), (g.x + 14, g.y - 9)], 1, .clay)
            k.line([(g.x + 6.5, g.y - 2), (g.x + 6.5, g.y - 13)], 2, .red)
            k.group([ell(g.x + 3.5, g.y - 16, 2.6, 1.7, 20), ell(g.x + 9.5, g.y - 16, 2.6, 1.7, -20)], .red)
        case .branch:
            k.line([(g.x - 2, g.y + 5), (g.x + 3, g.y - 9), (g.x + 10, g.y - 24)], 2)
            k.line([(g.x + 3, g.y - 9), (g.x - 5, g.y - 19)], 1.5); k.line([(g.x + 6, g.y - 15), (g.x + 16, g.y - 17)], 1.5)
            for (x, y) in [(10.0, -26.0), (-6.0, -21.0), (17.5, -18.0), (2.0, -17.0), (12.0, -10.0)] { k.group([ell(g.x + x, g.y + y, 2.2, 2.2)], .clay) }
            k.line([(g.x + 4, g.y - 11), (g.x + 11, g.y - 11)], 1)
        case .hoe:
            let end = P(g.x + 16, min(g.y + 22, -3))
            k.group([cap(P(g.x - 9, g.y - 18), end, 1.1, 1.1)], .clay)
            k.group([.polygon([end + P(1, -3), end + P(4, 1), end + P(-6, 5), end + P(-9, 1)])], .slip)
        case .hook:
            // As large as a hand, so that it can be seen at all.
            k.line([(g.x + 7, g.y - 18), (g.x + 7, g.y - 2)] + arcPts(g.x + 2, g.y - 2, 5, 6, from: 90, to: 270, steps: 8), 4.2, .clay)
            k.line([(g.x + 7, g.y - 18), (g.x + 7, g.y - 2)] + arcPts(g.x + 2, g.y - 2, 5, 6, from: 90, to: 270, steps: 8) + [(g.x - 3, g.y - 8), (g.x, g.y - 5)], 2, .red)
            k.dot(P(g.x + 7, g.y - 19), 2, .red)
        case .jewel:
            k.group([ell(g.x + 4, g.y - 8, 6, 6)], .red)
            k.dot(P(g.x + 2, g.y - 10), 1.6, .clay)
            for a in stride(from: -90.0, through: 90.0, by: 45.0) {
                let t = a * .pi / 180
                k.line([(g.x + 4 + sin(t) * 10, g.y - 8 - cos(t) * 10), (g.x + 4 + sin(t) * 14, g.y - 8 - cos(t) * 14)], 1.2)
            }
        case .letter:
            // A folded letter: bare paper.
            k.group([poly([(g.x - 2, g.y - 9), (g.x + 14, g.y - 12), (g.x + 15, g.y - 3), (g.x - 1, g.y)])], .clay)
            k.line([(g.x + 6, g.y - 10), (g.x + 7, g.y - 2)], 2, .red)
        case .mallet:
            k.group([cap(g.x - 10, g.y + 4, g.x + 12, g.y - 8, 1.1, 1.1)], .clay)
            k.group([cap(g.x + 8, g.y - 19, g.x + 17, g.y + 3, 4.2, 4.2)], .slip)
        case .mirror:
            k.group([cap(g.x, g.y + 3, g.x + 2, g.y - 7, 1.4, 1.4)], .red)
            k.group([ell(g.x + 4, g.y - 15, 8.5, 8.5)], .slip)
            k.flat(ell(g.x + 4, g.y - 15, 6, 6), .clay)
            k.line([(g.x + 1, g.y - 13), (g.x + 5, g.y - 19)], 1, .slip)
        case .rod:
            let tip = P(g.x + 30, max(g.y - 34, -110))
            k.line([P(g.x - 9, g.y + 8), g, tip], 1.8)
            k.line([tip, tip + P(1, 34)], 0.8)
            k.dot(tip + P(1, 35), 1.8, .red)
        case .pinwheel:
            // Six round petals of paper, all alike: it must never look like a sign with a direction.
            let c = P(g.x + 5, g.y - 22)
            k.line([g + P(-1, 5), c], 1.4)
            for i in 0..<6 {
                let t = Double(i) * 60 * .pi / 180
                k.group([.ellipse(center: P(c.x + sin(t) * 5.6, c.y - cos(t) * 5.6), rx: 2.2, ry: 4.2, rotation: Double(i) * 60)], i % 2 == 0 ? .red : .clay)
            }
            k.dot(c, 1.6)
        case .umbrella:
            let top = max(g.y - 46, -112), x = g.x - 3
            k.line([P(g.x, g.y + 8), P(x, top)], 1.6)
            let rim = top + 17
            k.group([poly([(x - 31, rim), (x - 20, top + 7), (x, top), (x + 20, top + 7), (x + 31, rim), (x + 15.5, rim - 2.6), (x, rim), (x - 15.5, rim - 2.6)])], .red)
            for dx in [-20.0, -8, 8, 20] { k.line([(x, top + 1), (x + dx, rim - 2)], 1, .clay) }
            k.group([cap(x, top - 3, x, top, 1.8, 2.2)], .glaze)
        case .lantern:
            k.line([P(g.x - 2, g.y), P(g.x + 9, g.y - 3), P(g.x + 9, g.y + 1)], 1.2)
            k.group([ell(g.x + 9, g.y + 10, 6, 8)], .clay)
            for y in [6.0, 10, 14] { k.line([(g.x + 4, g.y + y), (g.x + 14, g.y + y)], 1, .red) }
            k.line([(g.x + 6, g.y + 1.6), (g.x + 12, g.y + 1.6)], 2); k.line([(g.x + 6, g.y + 18.4), (g.x + 12, g.y + 18.4)], 2)
        case .broom:
            let end = P(g.x + 11, -13)
            k.line([P(g.x - 5, g.y - 20), end], 1.8)
            k.group([.polygon([end + P(-2.4, 0), end + P(2.4, -1), end + P(10, 11.4), end + P(-5, 12)])], .slip)
            for x in [-2.0, 1.5, 5] { k.line([end + P(x * 0.3, 2), end + P(x, 11)], 1) }
            k.line([end + P(-3, 2), end + P(3.4, 1)], 1.6, .red)
        case .sheaf:
            for (dx, dy) in [(-9.0, -17.0), (-4, -20), (1, -21), (6, -19), (11, -15)] {
                k.line([P(g.x + 1, g.y), P(g.x + dx, g.y + dy)], 1.6, .slip)
                k.group([.ellipse(center: P(g.x + dx * 1.15, g.y + dy - 1), rx: 1.6, ry: 4, rotation: dx * 5)], .clay)
            }
            k.group([poly([(g.x - 2, g.y - 2), (g.x + 4, g.y - 2), (g.x + 9, g.y + 17), (g.x - 7, g.y + 17)])], .clay)
            for x in [-4.0, 0, 3] { k.line([(g.x + 1 + x * 0.3, g.y + 2), (g.x + 1 + x, g.y + 16)], 1) }
            k.line([(g.x - 3, g.y), (g.x + 5, g.y)], 2, .red)
        case .fish:
            // One for supper, on a straw.
            k.line([g, P(g.x + 3, g.y + 5)], 1.2)
            k.group([poly([(g.x + 3, g.y + 20), (g.x - 4, g.y + 30), (g.x + 3, g.y + 27), (g.x + 10, g.y + 30)])], .slip)
            k.group([poly([(g.x - 2, g.y + 12), (g.x - 7, g.y + 19), (g.x - 1, g.y + 18)])], .slip)
            k.group([ell(g.x + 3, g.y + 14, 5.4, 10)], .slip)
            k.flat(ell(g.x + 5.6, g.y + 15, 2.2, 6.4), .clay)
            k.dot(P(g.x + 2, g.y + 8), 1.5, .clay); k.dot(P(g.x + 2, g.y + 8), 0.8)
            k.line(arcPts(g.x + 3, g.y + 8, 5, 4, from: 110, to: 250, steps: 6), 1)
        case .staff:
            k.line([P(g.x + 1, -1), P(g.x - 1, g.y - 22)], 1.8)
        }
    }
}
