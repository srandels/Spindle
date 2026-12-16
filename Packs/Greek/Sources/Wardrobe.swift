import Foundation
import LoomKit

/// What someone has on tonight. Choice 0 of everything is how the role was
/// first drawn. Beards, crowns, wings and shields are not here: they say who
/// somebody is, and never change.
struct Wardrobe {
    enum Cloth { case black, red }
    enum Pattern: Int, CaseIterable { case folds, dots, crosses, bands, checks, zigzag }
    enum Hem: Int, CaseIterable { case single, double, dotted, deep }
    enum Wrap: Int, CaseIterable { case none, cloak, shawl }
    enum Hair: Int, CaseIterable { case own, kerchief, wreath, band }

    let cloth: Cloth
    let pattern: Pattern
    let hem: Hem
    let wrap: Wrap
    let hair: Hair
    /// −1 to 1: slighter or sturdier than most.
    let build: Double

    init(_ look: Look, role: Role) {
        // Black is the commoner, as it was on the pots.
        cloth = look.choice(0, of: 5) >= 3 ? .red : .black
        pattern = Pattern(rawValue: look.choice(1, of: Pattern.allCases.count))!
        hem = Hem(rawValue: look.choice(2, of: Hem.allCases.count))!
        switch role {
        // What these wear on their backs or heads is already theirs.
        case .athena, .eros, .minotaur: wrap = .none
        default: wrap = Wrap(rawValue: look.choice(3, of: Wrap.allCases.count))!
        }
        switch role {
        case .hero, .youth, .elder, .maiden, .weaver, .crone: hair = Hair(rawValue: look.choice(4, of: Hair.allCases.count))!
        default: hair = .own
        }
        build = [0, -0.7, 0.8][look.choice(5, of: 3)]
    }
}

extension Wardrobe {
    /// The cloth's pattern, in threads that keep inside its outline.
    func weave(on outline: [Point], from top: Double, to bottom: Double, into d: inout Drawing) {
        guard pattern != .folds else { return }
        let ink: ThreadColor = .slip, other: ThreadColor = cloth == .red ? .glaze : .red
        let low = min(bottom, outline.map(\.y).max() ?? bottom)
        guard low - top > 5 else { return }
        func span(_ y: Double) -> (Double, Double)? {
            var xs: [Double] = []
            for i in outline.indices {
                let a = outline[i], b = outline[(i + 1) % outline.count]
                if (a.y <= y) != (b.y <= y) { xs.append(a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y)) }
            }
            guard let lo = xs.min(), let hi = xs.max(), hi - lo > 5 else { return nil }
            return (lo + 1.8, hi - 1.8)
        }
        func spot(_ x: Double, _ y: Double, _ c: ThreadColor) {
            d.add(.polygon([Point(x - 0.6, y - 0.6), Point(x + 0.6, y - 0.6), Point(x + 0.6, y + 0.6), Point(x - 0.6, y + 0.6)]), c)
        }
        switch pattern {
        case .folds:
            break
        case .dots, .crosses:
            let step = pattern == .dots ? 4.0 : 7.0
            for (row, y) in stride(from: top + 2, through: low - 2, by: step).enumerated() {
                guard let (lo, hi) = span(y) else { continue }
                var x = (lo / step).rounded(.up) * step + (row % 2 == 0 ? 0 : step / 2)
                while x <= hi {
                    if pattern == .dots {
                        spot(x, y, ink)
                    } else if x - 1.2 >= lo, x + 1.2 <= hi {
                        d.add(.line([Point(x - 1.2, y), Point(x + 1.2, y)], width: 1), ink)
                        d.add(.line([Point(x, y - 1.2), Point(x, y + 1.2)], width: 1), ink)
                    }
                    x += step
                }
            }
        case .bands:
            for (i, y) in stride(from: top + 4, through: low - 3, by: 6.5).enumerated() {
                if let (lo, hi) = span(y) { d.add(.line([Point(lo, y), Point(hi, y)], width: i % 2 == 0 ? 2.2 : 1), i % 2 == 0 ? other : ink) }
            }
        case .checks:
            for (row, y) in stride(from: top + 2, through: low - 3, by: 3.4).enumerated() {
                guard let (lo, hi) = span(y) else { continue }
                var x = lo + 1.2 + (row % 2 == 0 ? 0 : 3.4)
                while x <= hi - 1 {
                    d.add(.polygon([Point(x - 1.5, y - 1.5), Point(x + 1.5, y - 1.5), Point(x + 1.5, y + 1.5), Point(x - 1.5, y + 1.5)]), row % 4 == 0 ? other : ink)
                    x += 6.8
                }
            }
        case .zigzag:
            for y in stride(from: top + 4, through: low - 4, by: 8.0) {
                guard let (lo, hi) = span(y) else { continue }
                var pts: [Point] = [], x = lo, up = true
                while x <= hi { pts.append(Point(x, y + (up ? -1.6 : 1.6))); x += 3; up.toggle() }
                if pts.count > 1 { d.add(.line(pts, width: 1), ink) }
            }
        }
    }

    /// The border along the lowest edge of a garment.
    func border(_ a: Point, _ b: Point, width: Double, into d: inout Drawing) {
        let main: ThreadColor = cloth == .red ? .glaze : .red
        let up = Point(0, -1)
        switch hem {
        case .single:
            d.add(.line([a, b], width: width), main)
        case .double:
            d.add(.line([a, b], width: width), main)
            d.add(.line([a + up * 3.4, b + up * 3.4], width: 1), .slip)
        case .dotted:
            d.add(.line([a, b], width: width + 0.6), main)
            let n = max(2, Int(abs(b.x - a.x) / 3.5))
            for i in 0...n { d.add(.ellipse(center: a.lerp(b, Double(i) / Double(n)), rx: 0.7, ry: 0.7, rotation: 0), .slip) }
        case .deep:
            d.add(.line([a + up * 1.2, b + up * 1.2], width: width + 2.6), main)
            d.add(.line([a + up * 4, b + up * 4], width: 1), .slip)
        }
    }

    /// A cloak down the back, drawn before the body so that the body covers it.
    func cloak(_ body: Skeleton, half: Double, into d: inout Drawing) {
        guard wrap == .cloak else { return }
        let back = body.shoulder + body.forward * -(half - 1), colour: ThreadColor = cloth == .red ? .glaze : .red
        let foot = min(-5, body.hip.y + (body.isSeated ? 24 : 34))
        let out = min(back.x, body.hip.x, body.backKnee.x) - 7
        let shape = [body.shoulder + body.up * 2, back + Point(-1.5, 1), Point(out + 1, (back.y + foot) / 2), Point(out - 2, foot - 2), Point(out + 4, foot + 1.5),
                     Point(body.hip.x + 1, foot - 1), body.hip + Point(2, 0)]
        d.add(.polygon(shape), colour)
        // Its edge, so that it stays apart from what is dark beside it.
        d.add(.line([back + Point(-1, 2), Point(out + 2.2, (back.y + foot) / 2), Point(out - 0.4, foot - 2.6)], width: 1), .slip)
        d.add(.line([Point(out - 1, foot - 1.6), Point(out + 4, foot + 0.6), Point(body.hip.x, foot - 2)], width: 1.2), colour == .red ? .glaze : .red)
    }

    /// A wide band of cloth over one shoulder and across the body.
    func shawl(_ body: Skeleton, half: Double, into d: inout Drawing) {
        guard wrap == .shawl else { return }
        let colour: ThreadColor = cloth == .red ? .glaze : .red
        let s = body.shoulder, f = body.forward, w = body.waist
        d.add(.polygon([s + f * (half - 1) + body.up * 1, s + f * (half - 6) + body.up * 2.5, s + f * -2 + body.up * 1, w + f * -6, w + f * -4 + body.up * -5,
                        w + f * 1 + body.up * 2]), colour)
        d.add(.line([s + f * (half - 1.5) + body.up * -0.5, w + f * 0.5 + body.up * 1, w + f * -4.5 + body.up * -5], width: 1), .slip)
    }

    /// Something on the head, over the hair.
    func headwear(woman: Bool, at head: (Double, Double) -> Point, angle: Double, into d: inout Drawing) {
        switch hair {
        case .own:
            break
        case .kerchief:
            d.add(.polygon([head(5.2, -6), head(0, -9.4), head(-6.6, -7.4), head(-10.4, -1), head(-8.6, 4), head(-5, 2), head(-2.6, -4)]), .red)
            d.add(.line([head(5, -5.6), head(-2.4, -3.8), head(-5, 2)], width: 1), .slip)
            d.add(.line([head(-9, -3), head(-4.5, -6)], width: 1), .slip)
        case .wreath:
            d.add(.line([head(-7, -1), head(-5.4, -6.4), head(0, -8.6), head(5.6, -6)], width: 1.2), .red)
            // Leaves lying along it, all pointing to the brow.
            for (x, y, r) in [(-8.6, -2.6, -65.0), (-6.4, -7.6, -38), (-1.4, -9.9, -8), (4.2, -8.6, 24)] {
                d.add(.ellipse(center: head(x, y), rx: 3.2, ry: 1.5, rotation: angle + r - 14), .glaze)
                d.add(.ellipse(center: head(x * 1.12 + 1, y * 1.18 + 1), rx: 0.8, ry: 0.8, rotation: 0), .slip)
            }
        case .band:
            d.add(.line([head(-7.4, -2.6), head(-1, -6.6), head(5.8, -4.6)], width: 2), woman ? .slip : .red)
            // Its ends hang behind.
            d.add(.line([head(-7.4, -2.6), head(-11.5, 1), head(-11, 5)], width: 1.2), .red)
            d.add(.line([head(-7.4, -2.6), head(-13, -1.5)], width: 1.2), .red)
        }
    }
}
