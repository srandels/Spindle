import Foundation
import LoomKit

enum Who: String, CaseIterable, Sendable {
    case odin, thor, loki, frey, sif, sifShorn = "sif-shorn", idun, freyja, dwarf, brokk, sindri
}

enum Carried: String, CaseIterable, Sendable { case hammer, spear, ring, hair, box, apple, staff, horn }

/// Gods and smiths as the picture stones and the weavings draw people: in
/// profile, flat, each known by one thing. Almost no god has a sure portrait
/// from the old north, so each is built from what is sure (how men and women
/// were drawn, and what they wore) with the one mark the poems give: Odin's
/// hat, cloak and long beard, Thor's red beard and belt of strength, Loki's
/// curled moustache from the Snaptun stone, Sif's hair, Freyja's feather
/// cloak and broad necklace. Nobody has horns on a helmet, and the dwarves
/// are as tall as anyone: no old source calls them small.
enum Folk {
    private enum Beard { case none, short, full, long, moustache }
    private enum Hair { case cropped, long, knot, toFeet, covered }
    private enum Hat { case none, brim, cap }

    private struct Look {
        var build = Build()
        var gown = false
        var tunic: ThreadColor = .glaze, legs: ThreadColor = .red, trim: ThreadColor = .slip
        var hair: ThreadColor = .glaze, hairStyle = Hair.cropped
        var beard = Beard.none, beardWool: ThreadColor = .glaze
        var hat = Hat.none, hatWool: ThreadColor = .glaze
        var cloak: ThreadColor? = nil
        var shawl: ThreadColor? = nil
        var apron: ThreadColor? = nil
        var necklace = false
        var feathers = false
        var shoes: ThreadColor = .glaze
    }

    private static func look(_ who: Who) -> Look {
        switch who {
        case .odin:
            return Look(build: Build(torso: 32, shoulderHalf: 10), tunic: .red, legs: .glaze, hair: .clay, beard: .long, beardWool: .clay,
                        hat: .brim, cloak: .glaze)
        case .thor:
            return Look(build: Build(thigh: 25, shin: 24, torso: 33, upperArm: 16, foreArm: 15, shoulderHalf: 12.5, limb: 1.25),
                        tunic: .glaze, legs: .red, hair: .red, hairStyle: .long, beard: .full, beardWool: .red)
        case .loki:
            return Look(build: Build(torso: 30, shoulderHalf: 8.5, limb: 0.9), tunic: .red, legs: .glaze, hair: .slip, hairStyle: .knot,
                        beard: .moustache, beardWool: .glaze, shoes: .slip)
        case .frey:
            return Look(build: Build(shoulderHalf: 10), tunic: .slip, legs: .glaze, trim: .red, hair: .red, hairStyle: .long, beard: .short, beardWool: .red,
                        cloak: .red)
        case .sif:
            return Look(build: Build(shoulderHalf: 8), gown: true, tunic: .red, trim: .slip, hair: .slip, hairStyle: .toFeet, shawl: .glaze)
        case .sifShorn:
            return Look(build: Build(shoulderHalf: 8), gown: true, tunic: .red, trim: .slip, hairStyle: .covered, shawl: .glaze)
        case .idun:
            return Look(build: Build(torso: 29, shoulderHalf: 8), gown: true, tunic: .glaze, trim: .slip, hair: .red, hairStyle: .knot, apron: .slip)
        case .freyja:
            return Look(build: Build(shoulderHalf: 8.5), gown: true, tunic: .red, trim: .slip, hair: .slip, hairStyle: .knot, cloak: .glaze,
                        necklace: true, feathers: true)
        case .dwarf:
            return Look(build: Build(thigh: 24, shin: 23, torso: 30, shoulderHalf: 11, limb: 1.12), tunic: .glaze, legs: .glaze, trim: .red,
                        hair: .glaze, beard: .full, beardWool: .glaze, hat: .cap, hatWool: .red, apron: .slip)
        case .brokk:
            return Look(build: Build(thigh: 24, shin: 23, torso: 30, shoulderHalf: 11.5, limb: 1.15), tunic: .red, legs: .glaze, trim: .glaze,
                        hair: .glaze, beard: .full, beardWool: .glaze, hat: .cap, hatWool: .glaze, apron: .slip)
        case .sindri:
            return Look(build: Build(thigh: 24, shin: 23, torso: 31, shoulderHalf: 10.5, limb: 1.08), tunic: .glaze, legs: .red, trim: .red,
                        hair: .clay, beard: .long, beardWool: .clay, apron: .slip)
        }
    }

    static func draw(_ who: Who, pose requested: Pose, holds: Carried?, rng: inout SeededRandom) -> Drawing {
        var look = look(who)
        look.build.torso += rng.double(in: -0.5...0.5)
        let pose = requested
        let b = Skeleton(pose: pose, build: look.build)
        let up = b.up, fwd = b.forward, hip = b.hip, waist = b.waist, shoulder = b.shoulder
        let sh = look.build.shoulderHalf, limb = look.build.limb
        func head(_ x: Double, _ y: Double) -> Point { b.head(x, y) }
        /// Edged in woad if the wool is pale.
        func edge(_ c: ThreadColor) -> ThreadColor { c == .slip || c == .clay ? .glaze : .clay }

        var k = Wool()

        // Something to sit on: a bench for most, and for Odin a high seat
        // with a carved post behind.
        if b.isSeated {
            let y = hip.y + 7.5
            k.form([poly([(hip.x - 11, y), (hip.x + 13, y), (hip.x + 13, y + 3.4), (hip.x - 11, y + 3.4)]),
                    poly([(hip.x - 9, y + 3), (hip.x - 6, y + 3), (hip.x - 6, 0), (hip.x - 9, 0)]),
                    poly([(hip.x + 8, y + 3), (hip.x + 11, y + 3), (hip.x + 11, 0), (hip.x + 8, 0)])], .glaze)
            k.line([(hip.x - 8, y + 1.7), (hip.x + 10, y + 1.7)], 1, .slip)
            if who == .odin {
                k.form([poly([(hip.x - 15, 0), (hip.x - 11, 0), (hip.x - 11, y - 34), (hip.x - 15, y - 34)])], .glaze)
                k.form([cap(hip.x - 13, y - 34, hip.x - 8, y - 42, 2.4, 1.6)], .red)
                k.dot(hip.x - 13, y - 22, 1.1, .slip)
                k.dot(hip.x - 13, y - 10, 1.1, .slip)
            }
        }

        func arm(front: Bool) {
            let (s, e, wr, h) = front ? (b.frontShoulder, b.frontElbow, b.frontWrist, b.frontHand) : (b.backShoulder, b.backElbow, b.backWrist, b.backHand)
            k.form([cap(s, e, 3.7 * limb, 3.1 * limb), cap(e, wr, 3.1 * limb, 2.3 * limb)], look.tunic, edge: edge(look.tunic))
            k.line([e.lerp(wr, 0.78) + P(-2.4, 0.6), e.lerp(wr, 0.78) + P(2.4, -0.6)], 1.3, look.trim == look.tunic ? .clay : look.trim)
            k.form([.ellipse(center: h, rx: 2.5 * limb, ry: 2.5 * limb, rotation: 0)], .glaze)
        }

        func leg(front: Bool) {
            let (knee, ankle, toe) = front ? (b.frontKnee, b.frontAnkle, b.frontToe) : (b.backKnee, b.backAnkle, b.backToe)
            // A shoe with a pointed toe.
            k.form([cap(ankle, toe, 2.4, 1.5), .polygon([toe + P(0, -1.6), toe + P(4, 0.6), toe + P(0, 1.6)])], look.shoes, edge: edge(look.shoes))
            if look.gown { return }
            // Wide trousers gathered below the knee, as the Gotland stones cut them.
            let gather = knee.lerp(ankle, 0.62)
            k.form([cap(gather, ankle, 2.6 * limb, 2.1 * limb)], look.legs)
            k.form([cap(hip, knee, 7.0 * limb, 6.6 * limb), cap(knee, gather, 6.6 * limb, 4.6 * limb)], look.legs)
            k.line([hip.lerp(knee, 0.35) + P(1.5, 0), knee + P(1.2, 0), gather + P(0.4, -2)], 1, .clay)
            k.line([gather + P(-3.6, 0), gather + P(3.6, 0)], 1.4, look.trim)
        }

        arm(front: false)

        // A cloak hangs behind, from the shoulders to the calf.
        if let cloak = look.cloak {
            let low = hip + P(-12, 0) + up * -22, lowFront = hip + P(-2, 0) + up * -26
            let shape = Shape.polygon([shoulder + fwd * (sh * 0.5) + up * 2.5, shoulder + fwd * -(sh + 3) + up * 1.5, waist + fwd * -(sh + 6), low, lowFront, waist + fwd * 2])
            k.form([shape], cloak)
            if look.feathers {
                // Freyja's cloak of falcon feathers: rows of small pale barbs.
                for row in 0..<5 {
                    let t = 0.12 + Double(row) * 0.19
                    let a = (shoulder + fwd * -(sh + 1)).lerp(low + P(2, -2), t), z = (shoulder + fwd * 1).lerp(lowFront + P(-2, -3), t)
                    for i in 0..<4 {
                        let c = a.lerp(z, (Double(i) + 0.5) / 4)
                        k.line([c + P(-1.8, -1.4), c + P(0, 1.2), c + P(1.8, -1.4)], 1.2, .slip)
                    }
                }
                k.line([low + P(0, 1), lowFront + P(0, 1)], 1.4, .slip)
            } else {
                k.line([low + P(1, -1.5), lowFront + P(-1, -1.5)], 1.4, .slip)
            }
        }

        leg(front: false)
        leg(front: true)

        // The body: a tunic flaring to the thigh, or a gown that trails behind.
        let chest = Shape.polygon([shoulder + fwd * -sh, shoulder + fwd * sh + up * -1, waist + fwd * 6.2, waist + fwd * -6.2])
        let yoke = Shape.ellipse(center: shoulder + up * -1.5, rx: sh, ry: 3.4, rotation: pose.lean)
        if look.gown {
            let fA = b.frontAnkle, bA = b.backAnkle, fK = b.frontKnee, bK = b.backKnee
            let back = min(fA.x, bA.x), front = max(fA.x, bA.x)
            var pts = [waist + fwd * 6.2, waist + fwd * -6.2, hip + P(-8, 0), hip + P(8, 0)]
            for knee in [fK, bK] { pts += [knee + P(6, -4), knee + P(6, 4), knee + P(-6, 4), knee + P(-6, -4)] }
            pts += [P(front + 5.5, -1), P(back - 5, -1)]
            // The train, drawn out behind along the ground.
            let train = Shape.polygon([hip + P(-7, 2), P(back - 4, -14), P(back - 19, -0.6), P(back - 2, -0.6)])
            k.form([chest, yoke, .polygon(hull(pts)), train], look.tunic, edge: edge(look.tunic))
            k.line([P(back - 16, -2.4), P(front + 4.5, -2.4)], 1.6, look.trim)
            for t in [0.3, 0.62] {
                let top = hip + P((t - 0.5) * 10, 4), end = P(back - 4 + (front - back + 8) * t, -5)
                k.line([top, top.lerp(end, 0.5) + P(((fK.x + bK.x) / 2 - hip.x) * 0.5, 0), end], 1, .clay)
            }
            if let apron = look.apron {
                // The front panel of a strap dress, hung from two brooches.
                let a = shoulder + fwd * (sh - 3.5) + up * -6, z = (hip + P(7, 0)).lerp(P(front + 4, -3), 0.72)
                k.form([.polygon([a + fwd * -3.4, a + fwd * 2.2, z + P(1.5, 0), z + P(-5.5, 0)])], apron, edge: .glaze)
                k.dot(a + fwd * -0.6 + up * 1, 1.3, .red)
            }
        } else {
            let hemBack = hip + fwd * -9.5 + up * -12, hemFront = hip + fwd * 9.5 + up * -12
            k.form([chest, yoke, .polygon([waist + fwd * 6.2, waist + fwd * -6.2, hemBack, hemFront])], look.tunic, edge: edge(look.tunic))
            k.line([hemBack + up * 2.2 + fwd * 1, hemFront + up * 2.2 + fwd * -1], 1.6, look.trim == look.tunic ? .clay : look.trim)
            if let apron = look.apron {
                // A smith's leather apron.
                let a = shoulder + fwd * (sh - 5) + up * -9
                k.form([.polygon([a + fwd * -3, a + fwd * 4.5, hemFront + up * -5 + fwd * -1, hemFront + up * -5 + fwd * -9])], apron, edge: .glaze)
            }
        }
        // The belt. Thor's is his belt of strength, broad and gold.
        let beltWool: ThreadColor = look.tunic == .slip ? .red : .slip
        k.line([waist + fwd * -6 + up * 0.5, waist + fwd * 6 + up * 0.5], who == .thor ? 3.6 : 2, beltWool)
        if who == .thor { k.dot(waist + fwd * 4 + up * 0.5, 1.5, .red) }

        if let shawl = look.shawl {
            k.form([.polygon([shoulder + fwd * (sh + 1) + up * 2.5, shoulder + fwd * -(sh + 2) + up * 2.5, waist + fwd * -8.5 + up * -3, waist + fwd * 2 + up * 6])],
                   shawl, edge: edge(shawl))
            k.dot(shoulder + fwd * 2.5 + up * -6.5, 1.4, .slip)
        }
        if look.necklace {
            // Freyja's necklace, row on row, as on the pendant from Aska.
            for (i, r) in [5.5, 8.6, 11.6].enumerated() {
                let c = shoulder + fwd * 2.6 + up * 1
                k.line(arcPts(c.x, c.y, r * 0.8, r, from: 60, to: 210, steps: 10), 1.9, i == 1 ? .red : .slip)
            }
        }

        // Neck and head.
        k.form([cap(shoulder + up * 1, b.neckTop, 3.0 * limb, 2.6 * limb),
                .ellipse(center: head(0.5, 0), rx: 6.3, ry: 6.9, rotation: b.headAngle),
                .polygon([head(5.4, -1.8), head(9.0, 1.2), head(5.4, 3.0)])], .glaze)
        k.dot(head(3.4, -1.0), 1.05, .clay)

        let crown = [head(4.4, -6.6), head(0, -8.4), head(-5.4, -7.0), head(-8.0, -2), head(-8.0, 4.4), head(-4.6, 6.4), head(-4.0, -0.4), head(1.0, -4.2)]
        switch look.hairStyle {
        case .cropped:
            k.form([.polygon(crown)], look.hair, edge: edge(look.hair))
        case .long:
            k.form([.polygon(crown), cap(head(-6.2, 2), head(-8.4, 11.5), 3.4, 2.4)], look.hair, edge: edge(look.hair))
        case .knot:
            // Hair drawn back to a knot at the nape, its end hanging loose.
            k.form([.polygon(crown), .ellipse(center: head(-9.2, 0.6), rx: 3.2, ry: 3.0, rotation: 0),
                    cap(head(-10, 2.5), shoulder + fwd * -(sh + 4.5) + up * -9, 2.2, 1.1)], look.hair, edge: edge(look.hair))
        case .toFeet:
            // Sif's hair: all the way down, and gold.
            let foot = P(min(b.frontAnkle.x, b.backAnkle.x) - 11, -3)
            let mid = hip + fwd * -12.5 + up * 4
            k.form([.polygon(crown), cap(head(-6.4, 1), shoulder + fwd * -(sh + 2.5) + up * -2, 4.6, 5.4),
                    cap(shoulder + fwd * -(sh + 2.5) + up * -2, mid, 5.4, 5.0), cap(mid, foot, 5.0, 2.2)], .slip, edge: .glaze)
            k.line([head(-6, -2), shoulder + fwd * -(sh + 2.5) + up * -4, mid + P(0.5, 0), foot + P(1, -4)], 1, .red)
        case .covered:
            // A linen kerchief, tied under the chin.
            k.form([.polygon([head(5.2, -6.4), head(0, -8.8), head(-6.4, -7.4), head(-9.2, -1), head(-8.6, 6.6), head(-2, 8.2), head(2.4, 6.4), head(0.6, -3.6)])],
                   .clay, edge: .glaze)
        }

        switch look.beard {
        case .none: break
        case .short:
            k.form([.polygon([head(1.0, 5.0), head(6.2, 3.4), head(7.4, 9.5), head(3, 8)])], look.beardWool, edge: edge(look.beardWool))
        case .full:
            k.form([.polygon([head(-1.5, 4.6), head(6.4, 3.0), head(9.2, 8.5), head(6.4, 14.5), head(0.6, 10)])], look.beardWool, edge: edge(look.beardWool))
        case .long:
            k.form([.polygon([head(-1.6, 4.8), head(6.6, 3.0), head(10.2, 11), head(6.4, 25), head(0.4, 14)])], look.beardWool, edge: edge(look.beardWool))
        case .moustache:
            k.line([head(5.2, 3.4), head(9.6, 4.6), head(11.4, 2.6), head(10.2, 1.2)], 1.3, look.beardWool)
        }

        switch look.hat {
        case .none: break
        case .brim:
            // The broad hat Odin wears on his wanderings, low over the eye he lacks.
            k.form([.polygon([head(-6.0, -5.4), head(5.6, -5.0), head(3.4, -11.5), head(-3.6, -13.4), head(-6.6, -10)]),
                    .line([head(-10.5, -2.2), head(-5, -5.4), head(4, -5.4), head(10.5, -1.6)], width: 2.8)], look.hatWool)
            k.line([head(-5, -6.8), head(4.8, -6.4)], 1.2, .slip)
        case .cap:
            k.form([.polygon([head(-6.6, -4.4), head(5.6, -5.4), head(2, -11.5), head(-5, -15.5), head(-9.5, -12.5), head(-5.6, -11)])],
                   look.hatWool, edge: edge(look.hatWool))
        }

        var out = k.done()
        out.anchors["head"] = b.headCentre
        out.anchors["hand"] = b.frontHand
        out.anchors["backHand"] = b.backHand

        var front = Wool()
        if let holds { hold(holds, at: b.frontHand, into: &front) }
        out.append(front.d)

        var a = Wool()
        let (s, e, wr, h) = (b.frontShoulder, b.frontElbow, b.frontWrist, b.frontHand)
        a.form([cap(s, e, 3.7 * limb, 3.1 * limb), cap(e, wr, 3.1 * limb, 2.3 * limb)], look.tunic, edge: edge(look.tunic))
        a.line([e.lerp(wr, 0.78) + P(-2.4, 0.6), e.lerp(wr, 0.78) + P(2.4, -0.6)], 1.3, look.trim == look.tunic ? .clay : look.trim)
        a.form([.ellipse(center: h, rx: 2.5 * limb, ry: 2.5 * limb, rotation: 0)], .glaze)
        out.append(a.d)
        return out
    }

    private static func hold(_ c: Carried, at g: Point, into k: inout Wool) {
        switch c {
        case .hammer:
            // The shape of the hammer pendants: a heavy square head, a little
            // peaked, on a haft that came out short.
            k.form([cap(g.x, g.y + 7, g.x, g.y - 11, 1.6, 1.6)], .glaze)
            k.form([poly([(g.x - 10, g.y - 11), (g.x - 10, g.y - 19), (g.x, g.y - 22.5), (g.x + 10, g.y - 19), (g.x + 10, g.y - 11)])], .glaze)
            k.line([(g.x - 8, g.y - 13.5), (g.x + 8, g.y - 13.5)], 1.2, .slip)
            k.dot(g.x, g.y - 17.5, 1.3, .red)
        case .spear:
            let top = max(g.y - 58, -112)
            k.form([cap(g.x - 1, min(g.y + 22, -1), g.x + 1, top + 9, 1.0, 1.0)], .glaze)
            k.form([poly([(g.x + 1, top - 3), (g.x + 4.4, top + 6), (g.x + 1, top + 11), (g.x - 2.4, top + 6)])], .glaze)
            k.line([(g.x - 1.2, top + 13), (g.x + 3.2, top + 13)], 1.4, .slip)
        case .ring:
            // Draupnir: an arm-ring of gold.
            k.pale([ell(g.x + 1, g.y - 6, 6, 6)])
            k.flat(ell(g.x + 1, g.y - 6, 3.1, 3.1), .glaze)
            k.flat(ell(g.x + 1, g.y - 6, 2.1, 2.1), .clay)
        case .hair:
            // A hank of spun gold.
            k.pale([.line([P(g.x, g.y - 2), P(g.x + 3, g.y + 8), P(g.x - 1, g.y + 18), P(g.x + 2, g.y + 28)], width: 3.6),
                    cap(g.x + 2, g.y + 28, g.x + 4, g.y + 34, 1.8, 0.8)])
            k.line([P(g.x + 0.5, g.y + 2), P(g.x + 2.6, g.y + 9), P(g.x - 0.6, g.y + 18), P(g.x + 1.6, g.y + 26)], 1, .red)
        case .box:
            // Idun's box of ash wood, with the apples showing.
            for (dx, dy) in [(-3.5, -6.5), (2.0, -7.5), (6.5, -6.0)] { k.form([ell(g.x + dx, g.y + dy, 2.7, 2.7)], .red) }
            k.pale([poly([(g.x - 7.5, g.y - 5), (g.x + 10.5, g.y - 5), (g.x + 9.5, g.y + 5), (g.x - 6.5, g.y + 5)])], .clay)
            k.line([(g.x - 6.6, g.y - 1.6), (g.x + 9.8, g.y - 1.6)], 1, .glaze)
            k.dot(g.x + 1.6, g.y + 1.6, 1.1, .slip)
        case .apple:
            k.form([ell(g.x + 1.5, g.y - 3.5, 3.2, 3.2)], .red)
            k.line([(g.x + 1.5, g.y - 6.5), (g.x + 3, g.y - 9)], 1, .glaze)
        case .staff:
            k.form([cap(g.x + 1.5, -1, g.x - 1.5, g.y - 26, 1.2, 1.0)], .glaze)
        case .horn:
            // A drinking horn held out, as a guest is welcomed on the stones:
            // dark horn, with a mount of gold at the mouth and the tip.
            let pts = arcPts(g.x + 3, g.y - 12, 10, 12, from: 200, to: 80, steps: 8)
            let n = Double(pts.count - 1)
            for i in 0..<(pts.count - 1) { k.flat(cap(pts[i], pts[i + 1], 1.8 + 3.2 * Double(i) / n, 1.8 + 3.2 * Double(i + 1) / n), .clay) }
            for i in 0..<(pts.count - 1) { k.flat(cap(pts[i], pts[i + 1], 0.8 + 3.2 * Double(i) / n, 0.8 + 3.2 * Double(i + 1) / n), .glaze) }
            k.line([pts[pts.count - 1] + P(0.6, -4.4), pts[pts.count - 1] + P(0.6, 4.4)], 2, .slip)
            k.dot(pts[0], 1.5, .slip)
        }
    }
}
