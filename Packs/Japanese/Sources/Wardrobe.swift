import Foundation
import LoomKit

/// What is woven or dyed into a cloth: the everyday patterns of Japanese
/// textiles. They lie flat on the cloth whatever the body does, as they do in
/// the old prints.
enum Weave: CaseIterable, Sendable {
    case plain
    /// Stripes down the cloth (*shima*).
    case stripes
    /// Squares by turns (*ichimatsu*).
    case checks
    /// Waves of the blue sea (*seigaiha*).
    case waves
    /// The hemp leaf (*asanoha*).
    case hemp
    /// A crest here and there (*mon*).
    case crests
    /// Leaves let fall (*chirashi*).
    case leaves
    /// Arrow feathers (*yagasuri*).
    case arrows
    /// The fawn's spots (*kanoko*).
    case dots
    /// A lattice (*koshi*).
    case lattice
    /// Fish scales, which are triangles (*uroko*).
    case scales

    /// What a narrow sleeve shows of it: the larger figures would be a single odd sign there.
    var onSleeve: Weave { self == .lattice || self == .hemp ? .plain : self }
}

extension Ink {
    /// Lays a pattern inside an outline. Only whole figures of it are laid, so
    /// that it never crosses the line round the cloth. `from` is where the
    /// pattern starts, and moves with whoever wears it.
    mutating func lay(_ weave: Weave, in outline: [Point], from o: Point, _ ink: ThreadColor, size s: Double = 1) {
        guard weave != .plain, outline.count > 2, let x0 = outline.map(\.x).min(), let x1 = outline.map(\.x).max(),
              let y0 = outline.map(\.y).min(), let y1 = outline.map(\.y).max() else { return }
        /// Inside, and at least `m` from the edge.
        func inside(_ p: Point, _ m: Double) -> Bool {
            var odd = false
            var a = outline[outline.count - 1]
            for b in outline {
                if (a.y <= p.y) != (b.y <= p.y), p.x < a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x) { odd.toggle() }
                let dx = b.x - a.x, dy = b.y - a.y, l = dx * dx + dy * dy
                let t = l > 0 ? max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / l)) : 0
                let ex = p.x - a.x - dx * t, ey = p.y - a.y - dy * t
                if ex * ex + ey * ey < m * m { return false }
                a = b
            }
            return odd
        }
        /// Every place of a staggered grid that has room for a figure `m` across from its middle.
        func grid(_ w: Double, _ h: Double, stagger: Bool, room m: Double, _ body: (Point, Int, Int) -> Void) {
            let r0 = Int(((y0 - o.y) / h).rounded(.down)), r1 = Int(((y1 - o.y) / h).rounded(.up))
            let c0 = Int(((x0 - o.x) / w).rounded(.down)) - 1, c1 = Int(((x1 - o.x) / w).rounded(.up)) + 1
            guard r0 <= r1, c0 <= c1 else { return }
            for r in r0...r1 {
                for c in c0...c1 {
                    let p = P(o.x + (Double(c) + (stagger && mod(r, 2) == 1 ? 0.5 : 0)) * w, o.y + Double(r) * h)
                    if inside(p, m) { body(p, c, r) }
                }
            }
        }
        switch weave {
        case .plain: break
        case .stripes:
            let step = 5.2 * s
            var x = o.x + ((x0 - o.x) / step).rounded(.up) * step
            while x < x1 {
                var run: [Point] = []
                var y = y0
                while y <= y1 {
                    if inside(P(x, y), 1.2) { run.append(P(x, y)) } else if let a = run.first, let z = run.last { if z.y - a.y > 4 { line([a, z], 1.9 * s, ink) }; run = [] }
                    y += 1
                }
                if let a = run.first, let z = run.last, z.y - a.y > 4 { line([a, z], 1.9 * s, ink) }
                x += step
            }
        case .checks:
            let w = 5.0 * s
            grid(w, w, stagger: false, room: w * 0.45) { p, c, r in
                if mod(c + r, 2) == 0 { flat(.polygon([p + P(-w / 2, -w / 2), p + P(w / 2, -w / 2), p + P(w / 2, w / 2), p + P(-w / 2, w / 2)]), ink) }
            }
        case .waves:
            let r = 4.6 * s
            grid(r * 2, r, stagger: true, room: r * 0.62) { p, _, _ in
                line(arcPts(p.x, p.y + r * 0.5, r * 0.94, r, from: -80, to: 80, steps: 8), 1.1, ink)
                dot(P(p.x, p.y + r * 0.3), 1.1 * s, ink)
            }
        case .hemp:
            let r = 4.6 * s
            grid(r * 2.1, r * 1.8, stagger: true, room: r * 0.8) { p, _, _ in
                for a in [0.0, 60, 120] { let t = a * .pi / 180; line([P(p.x - sin(t) * r, p.y + cos(t) * r), P(p.x + sin(t) * r, p.y - cos(t) * r)], 1.05, ink) }
            }
        case .crests:
            let r = 3.5 * s
            grid(r * 3.4, r * 2.9, stagger: true, room: r) { p, _, _ in
                flat(.ellipse(center: p, rx: r, ry: r, rotation: 0), ink)
                // Two bars in a ring.
                for y in [-0.36, 0.36] { line([P(p.x - r * 0.5, p.y + r * y), P(p.x + r * 0.5, p.y + r * y)], 1, ink == .clay ? .glaze : .clay) }
            }
        case .leaves:
            let r = 3.6 * s
            grid(r * 2.5, r * 2.1, stagger: true, room: r * 0.85) { p, c, r0 in
                let a = Double(mod(c * 3 + r0 * 5, 4)) * 45 + 20
                flat(.ellipse(center: p, rx: r, ry: r * 0.5, rotation: a), ink)
            }
        case .arrows:
            let w = 6.0 * s
            grid(w, w * 1.15, stagger: false, room: w * 0.42) { p, c, _ in
                let up: Double = mod(c, 2) == 0 ? 1 : -1
                line([P(p.x - w * 0.36, p.y + up * w * 0.22), P(p.x, p.y - up * w * 0.22), P(p.x + w * 0.36, p.y + up * w * 0.22)], 1.9 * s, ink)
            }
        case .dots:
            grid(5.4 * s, 4.2 * s, stagger: true, room: 1.7 * s) { p, _, _ in dot(p, 1.25 * s, ink) }
        case .lattice:
            let step = 6.4 * s
            func run(_ from: Double, _ to: Double, _ at: (Double) -> Point) {
                var first: Point?, last = P(0, 0)
                for v in stride(from: from, through: to, by: 0.5) {
                    if inside(at(v), 1) { if first == nil { first = at(v) }; last = at(v) } else if let a = first { line([a, last], 1.1, ink); first = nil }
                }
                if let a = first { line([a, last], 1.1, ink) }
            }
            for x in stride(from: o.x + ((x0 - o.x) / step).rounded(.up) * step, through: x1, by: step) { run(y0, y1) { P(x, $0) } }
            for y in stride(from: o.y + ((y0 - o.y) / step).rounded(.up) * step, through: y1, by: step) { run(x0, x1) { P($0, y) } }
        case .scales:
            let w = 6.4 * s
            grid(w, w * 0.8, stagger: true, room: w * 0.42) { p, _, _ in
                flat(.polygon([p + P(-w / 2, w * 0.36), p + P(0, -w * 0.4), p + P(w / 2, w * 0.36)]), ink)
            }
        }
    }
}

/// What someone has on tonight. Colours and patterns change from night to
/// night; whatever says who a person is does not, and neither do the colours
/// of anyone who is also drawn riding something (the rider is part of that
/// drawing, and does not know what they have on tonight).
struct Dress: Sendable {
    var cloth: ThreadColor, lower: ThreadColor, trunk: ThreadColor, sash: ThreadColor
    /// What is dyed into the robe or the coat, and into the trousers.
    var upperWeave = Weave.plain, lowerWeave = Weave.plain
    var upperInk = ThreadColor.slip, lowerInk = ThreadColor.slip
    /// The colour of a long robe's hem; nil for the one it was first drawn with.
    var band: ThreadColor?
    /// 0 a single band, 1 two, 2 a deep one, 3 a band with spots above it.
    var hem = 0
    /// 0 a narrow sash, 1 a broad one, 2 a broad one with its knot behind.
    var obi = 0
    /// What is in the hair, or how it is worn: 0 as it was first drawn.
    var hair = 0
    /// Longer or shorter in the leg, and broader or slighter: 1 is as first drawn.
    var tall = 1.0, broad = 1.0
    /// Nothing about this dress differs from the first drawing.
    let isPlain: Bool

    private typealias Colours = (cloth: ThreadColor, lower: ThreadColor, trunk: ThreadColor, sash: ThreadColor)

    /// How each was first drawn.
    private static func first(_ who: Who) -> Colours {
        switch who {
        case .momotaro: return (.clay, .slip, .red, .clay)
        case .oldMan: return (.slip, .clay, .slip, .glaze)
        case .oldWoman: return (.clay, .clay, .clay, .red)
        case .oni: return (.red, .red, .red, .glaze)
        case .princess: return (.red, .red, .red, .clay)
        case .lord: return (.slip, .slip, .slip, .red)
        case .youngMan: return (.clay, .slip, .clay, .glaze)
        case .child: return (.red, .clay, .red, .clay)
        case .kaguya: return (.clay, .clay, .clay, .red)
        case .emperor: return (.clay, .clay, .clay, .glaze)
        case .samurai: return (.clay, .slip, .glaze, .red)
        case .fisherman: return (.clay, .clay, .clay, .red)
        case .oldFisherman: return (.clay, .clay, .clay, .glaze)
        case .seaPrincess: return (.slip, .slip, .slip, .red)
        case .seaKing: return (.glaze, .glaze, .glaze, .red)
        case .kintaro: return (.clay, .clay, .clay, .clay)
        case .mother: return (.slip, .slip, .slip, .clay)
        case .daughter: return (.red, .red, .red, .slip)
        case .littleGirl: return (.red, .red, .red, .slip)
        case .villager: return (.slip, .glaze, .slip, .clay)
        case .neighbour: return (.clay, .slip, .glaze, .red)
        case .sparrowLady: return (.slip, .slip, .slip, .red)
        case .hunter: return (.clay, .clay, .clay, .red)
        case .fisher: return (.slip, .slip, .slip, .glaze)
        case .farmer: return (.slip, .clay, .slip, .red)
        case .basketWoman: return (.clay, .clay, .clay, .glaze)
        case .traveller: return (.slip, .slip, .slip, .glaze)
        }
    }

    /// The other colours each may be seen in. Empty where the colour is part
    /// of who they are, or of what the story says they wear.
    private static func others(_ who: Who) -> [Colours] {
        switch who {
        case .momotaro: return [(.clay, .glaze, .red, .clay), (.clay, .clay, .red, .glaze), (.slip, .clay, .red, .glaze)]
        case .oldMan: return [(.slip, .slip, .slip, .glaze), (.slip, .glaze, .slip, .glaze)]
        case .oldWoman: return [(.slip, .slip, .slip, .red), (.glaze, .glaze, .glaze, .red)]
        case .oni: return [(.slip, .slip, .slip, .glaze)]
        case .princess: return [(.red, .clay, .red, .clay), (.red, .red, .red, .glaze), (.red, .slip, .red, .clay)]
        case .lord: return [(.clay, .clay, .clay, .glaze), (.glaze, .glaze, .glaze, .red)]
        case .youngMan: return [(.slip, .clay, .slip, .red), (.clay, .glaze, .clay, .red), (.glaze, .slip, .glaze, .red)]
        case .child: return [(.slip, .clay, .slip, .red), (.clay, .slip, .clay, .red), (.red, .slip, .red, .glaze)]
        case .emperor: return [(.clay, .clay, .clay, .red), (.slip, .slip, .slip, .glaze)]
        case .samurai: return [(.slip, .clay, .glaze, .red), (.clay, .glaze, .glaze, .red), (.red, .slip, .glaze, .clay)]
        case .daughter, .littleGirl: return [(.red, .red, .red, .clay), (.red, .red, .red, .glaze)]
        case .villager: return [(.clay, .slip, .clay, .glaze), (.slip, .clay, .slip, .glaze), (.glaze, .clay, .glaze, .clay)]
        case .neighbour: return [(.slip, .clay, .glaze, .red), (.clay, .glaze, .glaze, .red)]
        case .fisher: return [(.slip, .clay, .slip, .glaze), (.slip, .glaze, .slip, .clay)]
        case .farmer: return [(.clay, .slip, .clay, .red), (.glaze, .clay, .glaze, .red)]
        case .basketWoman: return [(.slip, .slip, .slip, .red), (.red, .red, .red, .glaze), (.glaze, .glaze, .glaze, .red)]
        case .traveller: return [(.clay, .glaze, .clay, .red), (.glaze, .slip, .glaze, .red)]
        case .kaguya, .fisherman, .oldFisherman, .seaPrincess, .seaKing, .kintaro, .mother, .sparrowLady, .hunter: return []
        }
    }

    /// Drawn elsewhere astride something: a soft pattern in grey is as far as they go.
    private static let riders: Set<Who> = [.fisherman, .hunter, .oldMan, .kintaro]

    /// A thread that shows on this one.
    private static func ink(on ground: ThreadColor, _ n: Int) -> ThreadColor {
        switch ground {
        case .clay: return [ThreadColor.slip, .red, .glaze][n % 3]
        case .slip: return [ThreadColor.clay, .glaze][n % 2]
        case .red: return .clay
        case .glaze: return [ThreadColor.clay, .slip][n % 2]
        }
    }

    init(_ who: Who, look: Look) {
        let first = Dress.first(who), others = Dress.others(who)
        let scheme = look.choice(0, of: others.count + 1)
        let c = scheme == 0 ? first : others[scheme - 1]
        (cloth, lower, trunk, sash) = (c.cloth, c.lower, c.trunk, c.sash)
        isPlain = look == .plain
        guard !isPlain else { return }

        let robes: [Weave] = [.plain, .waves, .hemp, .stripes, .crests, .leaves, .checks, .arrows, .dots, .scales, .lattice]
        let trousers: [Weave] = [.plain, .stripes, .checks, .dots, .arrows, .scales, .waves]
        switch who {
        case .oni, .kintaro: break
        // The years took the colour out of his coat.
        case .oldFisherman: break
        case .seaKing: upperWeave = [.plain, .waves, .scales, .crests, .hemp][look.choice(1, of: 5)]
        case .seaPrincess: upperWeave = [.plain, .waves, .scales, .dots, .leaves, .stripes, .hemp][look.choice(1, of: 7)]
        case .momotaro: lowerWeave = trousers[look.choice(1, of: trousers.count)]
        case .fisherman, .hunter: upperWeave = [.plain, .dots, .stripes, .arrows][look.choice(1, of: 4)]
        default:
            upperWeave = robes[look.choice(1, of: robes.count)]
            // A short coat has no room for the larger figures.
            if !who.robed { upperWeave = upperWeave.onSleeve }
        }
        if !who.robed, !who.bareLegged, who != .momotaro, who != .oni { lowerWeave = trousers[look.choice(2, of: trousers.count)] }
        // Two bold patterns on one person is one too many.
        if upperWeave != .plain, lowerWeave != .plain, !who.robed { if look.choice(3, of: 2) == 0 { upperWeave = .plain } else { lowerWeave = .plain } }
        upperInk = Dress.ink(on: trunk, look.choice(4, of: 6))
        lowerInk = Dress.ink(on: lower, look.choice(5, of: 6))
        if Dress.riders.contains(who) {
            if trunk == .clay { upperInk = .slip }
            if lower == .clay { lowerInk = .slip }
        }
        if who.robed {
            hem = look.choice(6, of: 4)
            let bands = [ThreadColor.red, .clay, .glaze, .slip].filter { $0 != lower }
            band = scheme == 0 && look.choice(7, of: 2) == 0 ? nil : bands[look.choice(8, of: bands.count)]
        }
        switch who {
        case .oldWoman, .mother, .daughter, .littleGirl, .sparrowLady, .basketWoman: obi = look.choice(9, of: 3)
        case .princess, .seaPrincess, .lord: obi = look.choice(9, of: 2)
        default: break
        }
        hair = look.choice(10, of: 4)
        if !Dress.riders.contains(who), who != .oldFisherman {
            tall = [1, 0.94, 1.05, 0.98][look.choice(11, of: 4)]
            broad = [1, 1.1, 0.95][look.choice(12, of: 3)]
        }
    }
}
