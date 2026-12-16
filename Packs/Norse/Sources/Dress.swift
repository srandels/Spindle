import Foundation
import LoomKit

/// What cloth is worked with. The first is always plain, as the cast was
/// first drawn.
enum Work: Int, CaseIterable, Sendable {
    case plain, bars, checks, pales, lozenges, pellets
}

/// How a hem is finished: a line, a tablet-woven band, two lines, or beads.
enum Hem: Int, CaseIterable, Sendable {
    case line, tablet, twin, beaded
}

/// One person's choices for a night. All zeros is how they were first drawn.
struct Attire {
    var dye = 0, work = Work.plain, workWool = 0, hem = Hem.line, hair = 0, beard = 0, cloak = Work.plain
    var brooch = 0, beads = 0, legs = 0, cape = 0, build = 0, shawl = Work.plain, hat = 0

    init(_ who: Who, _ look: Look) {
        // Wildfire and a thought are not dressed by anybody.
        if who == .logi || who == .hugi { return }
        dye = look.choice(0, of: 4)
        work = [.plain, .bars, .checks, .pales, .lozenges, .pellets, .plain, .bars][look.choice(1, of: 8)]
        workWool = look.choice(2, of: 2)
        hem = Hem(rawValue: look.choice(3, of: 4))!
        hair = look.choice(4, of: 4)
        beard = look.choice(5, of: 4)
        cloak = [.plain, .bars, .checks, .lozenges, .pellets][look.choice(6, of: 5)]
        brooch = look.choice(7, of: 3)
        beads = look.choice(8, of: 3)
        legs = look.choice(9, of: 4)
        cape = [0, 0, 1, 2, 0][look.choice(10, of: 5)]
        build = look.choice(11, of: 4)
        shawl = [.plain, .bars, .lozenges, .checks][look.choice(12, of: 4)]
        hat = look.choice(13, of: 3)
        if Attire.twice.contains(who) {
            // The loom knows these under two names, and each name is dressed
            // by itself: so what would show as a change of clothes stays.
            (dye, work, cape, build, shawl) = (0, .plain, 0, 0, .plain)
            if who != .skadiSkis { (hair, beard) = (0, 0) }
        }
        if who == .sif { hair = look.choice(4, of: 4) }
        // Known by their beards, so nobody plaits them.
        if [.odin, .thor, .thorBride, .loki, .lokiMaid].contains(who) { beard = 0 }
        if who == .loki || who == .odin { hair = 0 }
    }

    /// People a story calls by one name before something happens and another after.
    static let twice: Set<Who> = [.sif, .sifShorn, .tyr, .tyrOneHand, .builder, .builderGiant, .skadi, .skadiArmed, .skadiSkis, .thorBride, .lokiMaid]
}

extension Wool {
    /// The part of a line through `p` along `dir` that lies inside a convex
    /// outline, `inset` in from its edges.
    static func chord(_ p: Point, _ dir: Point, in outline: [Point], inset: Double = 1.2) -> (Point, Point)? {
        var ts: [Double] = []
        for i in outline.indices {
            let a = outline[i], b = outline[(i + 1) % outline.count], e = b - a
            let cross = dir.x * e.y - dir.y * e.x
            if abs(cross) < 1e-9 { continue }
            let q = a - p
            let t = (q.x * e.y - q.y * e.x) / cross, u = (q.x * dir.y - q.y * dir.x) / cross
            if u >= 0, u <= 1 { ts.append(t) }
        }
        guard let lo = ts.min(), let hi = ts.max(), hi - lo > inset * 2 + 0.6 else { return nil }
        return (p + dir * (lo + inset), p + dir * (hi - inset))
    }

    static func inside(_ p: Point, _ outline: [Point], margin: Double) -> Bool {
        for dir in [Point(1, 0), Point(0, 1)] {
            guard let (a, b) = chord(p, dir, in: outline, inset: margin) else { return false }
            let t = (p - a).x * dir.x + (p - a).y * dir.y, n = (b - a).x * dir.x + (b - a).y * dir.y
            if t < 0 || t > n { return false }
        }
        return true
    }

    /// Works a pattern into a piece of cloth. `origin` is where it is counted
    /// from and `up` which way the warp runs, so that it leans with whoever wears it.
    mutating func work(_ kind: Work, in outline: [Point], origin o: Point, up: Point, _ c: ThreadColor, reach: Double = 60) {
        let across = Point(-up.y, up.x)
        func lines(_ dir: Point, _ step: Point, every gap: Double, width: Double) {
            let n = Int(reach / gap)
            for i in -n...n {
                if let (a, b) = Wool.chord(o + step * (Double(i) * gap), dir, in: outline) { line([a, b], width, c) }
            }
        }
        func spots(_ gap: Double, _ draw: (inout Wool, Point) -> Void) {
            let n = Int(reach / gap)
            for i in -n...n { for j in -n...n {
                let p = o + up * (Double(i) * gap) + across * ((Double(j) + (mod(i, 2) == 0 ? 0 : 0.5)) * gap * 1.15)
                if Wool.inside(p, outline, margin: 2.4) { draw(&self, P(p.x.rounded(), p.y.rounded())) }
            } }
        }
        switch kind {
        case .plain: break
        case .bars: lines(across, up, every: 6.5, width: 2.4)
        case .checks:
            lines(across, up, every: 5.2, width: 1)
            lines(up, across, every: 5.2, width: 1)
        case .pales: lines(up, across, every: 4.6, width: 1.6)
        case .lozenges: spots(6.4) { $0.flat(poly([($1.x, $1.y - 2.5), ($1.x + 2.5, $1.y), ($1.x, $1.y + 2.5), ($1.x - 2.5, $1.y)]), c) }
        case .pellets: spots(4.8) { $0.dot($1, 1.1, c) }
        }
    }

    /// A band along an edge from `a` to `b`, `rise` pointing away from the edge into the cloth.
    mutating func hem(_ kind: Hem, _ a: Point, _ b: Point, rise: Point, _ c: ThreadColor, on ground: ThreadColor) {
        switch kind {
        case .line: line([a, b], 1.6, c)
        case .twin:
            line([a, b], 1.4, c)
            line([a + rise * 3.2, b + rise * 3.2], 1.2, c)
        case .tablet:
            // A band woven on tablets: solid, with a zigzag of the cloth's own wool in it.
            line([a + rise * 1.8, b + rise * 1.8], 5, c)
            let length = ((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y)).squareRoot(), n = max(2, Int(length / 2.6))
            let zigzag: [Point] = (0...n).map { i in
                let up: Double = i % 2 == 0 ? 0.9 : 3.1
                return a.lerp(b, Double(i) / Double(n)) + rise * up
            }
            let pale = c == .slip || c == .clay
            let wool: ThreadColor = ground == .slip ? .slip : .clay
            line(zigzag, 1, pale ? .glaze : wool)
        case .beaded:
            line([a, b], 1.2, c)
            let length = ((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y)).squareRoot(), n = max(2, Int(length / 4))
            for i in 0..<n { dot(a.lerp(b, (Double(i) + 0.5) / Double(n)) + rise * 3.6, 1.2, c) }
        }
    }
}
