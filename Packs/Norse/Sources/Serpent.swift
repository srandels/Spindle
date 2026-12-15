import Foundation
import LoomKit

/// One serpent, folded double, as the rune stones frame their pictures: its
/// bend is at the cloth's first pick, its two halves run down both edges and
/// cross over each other between scenes, and after the last scene the head
/// takes the tail in its mouth. So every scene sits inside a loop of its body.
///
/// The body is a band of one width, the stones' band with a plain pattern
/// where the runes would be. Which pattern, in which wool, how it coils and
/// what head it has are the night's own (`Hide`), so no two cloths are in the
/// same serpent. At the beginning it makes one small loop, round the mark of
/// whoever wove the cloth. The mood shows in how often the halves cross:
/// once when calm, and a tight plait when dark.
struct Serpent: Dressing {
    private let sheets = Sheets()

    func crossing(_ s: Stretch) -> Panel? {
        let sheet = sheets.sheet(for: s)
        return s.layout == .hanging ? sheet.cut(x: 8, y: 0, width: 224, height: 24) : sheet.cut(x: 224, y: 25, width: 12, height: 128)
    }

    func backdrop(_ s: Stretch) -> Panel? {
        let sheet = sheets.sheet(for: s)
        return s.layout == .hanging ? sheet.cut(x: 8, y: 24, width: 224, height: 128) : sheet.cut(x: 0, y: 25, width: 224, height: 128)
    }

    func edge(_ s: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? {
        let sheet = sheets.sheet(for: s)
        // Outer edge first, on either side.
        if s.layout == .hanging {
            return (0..<count).map { side == .leading ? sheet[$0, j] : sheet[239 - $0, j] }
        }
        return (0..<count).map { side == .leading ? sheet[j, $0] : sheet[j, 177 - $0] }
    }
}

extension Panel {
    func cut(x: Int, y: Int, width: Int, height: Int) -> Panel {
        var out = Panel(width: width, height: height, fill: .clay)
        for py in 0..<height { for px in 0..<width { out[px, py] = self[x + px, y + py] } }
        return out
    }
}

/// A stretch of cloth drawn whole, edges and all, so that the serpent is one
/// drawing and not three. A hanging stretch is 240 across by 152 picks; a
/// frieze's is 236 picks along by 178 across. Kept, because the weaver asks
/// for the edge a pick at a time.
final class Sheets: @unchecked Sendable {
    private struct Key: Hashable {
        let hanging: Bool, scene: Int, mood: Mood, seed: UInt64, after: Bool, closes: Bool, loom: Bool, thread: Int, names: [String]
    }

    private let lock = NSLock()
    private var kept: [Key: Panel] = [:]

    func sheet(for s: Stretch) -> Panel {
        let key = Key(hanging: s.layout == .hanging, scene: s.scene, mood: s.mood, seed: s.seed, after: s.afterStory,
                      closes: s.closesStory, loom: s.story == nil, thread: s.scene == 0 ? s.threadIn : 0, names: s.names)
        lock.lock()
        defer { lock.unlock() }
        if let sheet = kept[key] { return sheet }
        let sheet = s.layout == .hanging ? SerpentDrawing.hanging(s) : SerpentDrawing.frieze(s)
        if kept.count > 48 { kept.removeAll() }
        kept[key] = sheet
        return sheet
    }
}

enum SerpentDrawing {
    // MARK: The band

    /// A length of the body: a dark line each side, madder between, and a
    /// pellet of weld every few threads. `taper` thins the last threads of it
    /// to a tail.
    static func body(_ p: inout Panel, _ pts: [Point], width w: Double, from: Int = 0, to: Int? = nil, taper: Int = 0, joined: Int = 0, hide: Hide) {
        let end = to ?? pts.count - 1
        guard end > from else { return }
        func radius(_ i: Int) -> Double {
            guard taper > 0 else { return w / 2 }
            let left = Double(pts.count - 1 - i)
            return max(0.6, w / 2 * min(1, 0.25 + 0.75 * left / Double(taper)))
        }
        for i in from..<end { p.draw(.capsule(from: pts[i], to: pts[i + 1], r0: radius(i), r1: radius(i + 1)), .glaze) }
        // Where a length is laid afresh on the body, the wool runs on past the
        // dark line's end, so that no seam shows.
        let start = max(0, from - joined), stop = min(pts.count - 1, end + joined)
        for i in start..<stop where radius(i) > 1.6 {
            p.draw(.capsule(from: pts[i], to: pts[i + 1], r0: radius(i) - 1, r1: max(0.3, radius(i + 1) - 1)), hide.dye.field)
        }
        guard hide.skin != .pellets else {
            for i in start...stop where i % 7 == 3 && radius(i) > 2.2 {
                p.draw(.ellipse(center: Point(pts[i].x.rounded(), pts[i].y.rounded()), rx: 1.1, ry: 1.1, rotation: 0), hide.dye.detail)
            }
            return
        }
        pattern(&p, pts, from: start, to: stop, radius: radius, hide: hide)
    }

    /// Weaves the night's pattern along the body: each thread inside its edges
    /// is told how far along it is, and how far from the middle.
    private static func pattern(_ p: inout Panel, _ pts: [Point], from: Int, to end: Int, radius: (Int) -> Double, hide: Hide) {
        // Measured from the beginning of the half, so that a stretch laid
        // over another carries the pattern on.
        var far = [0.0]
        for i in 1..<pts.count { far.append(far[i - 1] + ((pts[i].x - pts[i - 1].x) * (pts[i].x - pts[i - 1].x) + (pts[i].y - pts[i - 1].y) * (pts[i].y - pts[i - 1].y)).squareRoot()) }
        let wide = p.width, high = p.height
        var near = [Double](repeating: .infinity, count: wide * high), threads = [ThreadColor](repeating: .clay, count: wide * high)
        for i in from..<end {
            let a = pts[i], b = pts[i + 1], dx = b.x - a.x, dy = b.y - a.y, long = (dx * dx + dy * dy).squareRoot(), r = radius(i) - 1
            guard long > 0.001, r > 0.6 else { continue }
            let x0 = max(0, Int(min(a.x, b.x) - r - 1)), x1 = min(wide - 1, Int(max(a.x, b.x) + r + 1))
            let y0 = max(0, Int(min(a.y, b.y) - r - 1)), y1 = min(high - 1, Int(max(a.y, b.y) + r + 1))
            guard x0 <= x1, y0 <= y1 else { continue }
            for y in y0...y1 {
                for x in x0...x1 {
                    let px = Double(x) + 0.5 - a.x, py = Double(y) + 0.5 - a.y
                    let along = min(1, max(0, (px * dx + py * dy) / (long * long))), ox = px - along * dx, oy = py - along * dy
                    let d = (ox * ox + oy * oy).squareRoot()
                    guard d <= r, d < near[y * wide + x] else { continue }
                    near[y * wide + x] = d
                    threads[y * wide + x] = hide.thread(along: far[i] + along * long, off: (px * -dy + py * dx) / long)
                }
            }
        }
        for y in 0..<high { for x in 0..<wide where near[y * wide + x] < .infinity { p[x, y] = threads[y * wide + x] } }
    }

    /// Lays `over` across `under` near index `at` of `over`, with bare ground
    /// either side of it, as a carver shows which strand is on top.
    static func lay(_ p: inout Panel, _ over: [Point], at: Int, width w: Double, reach: Int, hide: Hide) {
        let a = max(0, at - reach), b = min(over.count - 1, at + reach)
        p.draw(.line(Array(over[a...b]), width: w + 2.8), .clay)
        body(&p, over, width: w, from: max(0, a - 3), to: min(over.count - 1, b + 3), joined: 2, hide: hide)
    }

    /// Points round part of a circle, by angle in degrees: 0 is to the right
    /// and 90 is down the cloth.
    static func arc(_ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double) -> [Point] {
        let steps = max(2, Int(abs(a1 - a0) / 15))
        return (0...steps).map { i in
            let a = (a0 + (a1 - a0) * Double(i) / Double(steps)) * .pi / 180
            return Point(cx + r * cos(a), cy + r * sin(a))
        }
    }

    /// Where along a crossing the halves change sides, from 0 to 1: once in
    /// the middle when calm, a knot of three for wonder, two knots and a
    /// turn for a storm, and a plait from edge to edge when dark.
    static func knees(_ mood: Mood) -> [Double] {
        switch mood {
        case .calm: return [0.5]
        case .wonder: return [0.41, 0.5, 0.59]
        case .storm: return [0.17, 0.26, 0.5, 0.74, 0.83]
        case .dark: return (0..<9).map { 0.1 + Double($0) * 0.1 }
        }
    }

    /// From 1 to -1 as `u` goes from 0 to 1, turning over at each knee and
    /// running level between them, as a rune band does.
    static func swing(_ u: Double, _ knees: [Double], sharp: Double = 46) -> Double {
        var v = 1.0
        for k in knees { v *= -tanh((u - k) * sharp) }
        return v
    }

    // MARK: The head and the tail

    /// The head in profile, as the stones of the middle eleventh century cut
    /// it: an almond eye, the nose turned up, a lappet curling from the lip
    /// and an ear laid back. `at` is where the neck ends; `turn` is the way it
    /// looks, in degrees.
    static func head(_ p: inout Panel, at o: Point, turn: Double, scale k: Double = 1, hide: Hide) {
        let r = turn * .pi / 180, field = hide.dye.field, eye: ThreadColor = field == .slip ? .clay : .slip
        func q(_ x: Double, _ y: Double) -> Point { Point(o.x + (x * cos(r) - y * sin(r)) * k, o.y + (x * sin(r) + y * cos(r)) * k) }
        func skin(_ skull: [Shape]) {
            for s in skull { p.draw(grown(s, by: 1), .glaze) }
            for s in skull { p.draw(s, field) }
        }
        let pupil: ThreadColor = .glaze
        switch hide.head {
        case .turnedUp: break
        case .fromAbove:
            // Seen from above, as the older stones have it: both eyes, and an
            // ear on either side.
            for s in [-1.0, 1] { p.draw(.line([q(2, 4 * s), q(-3, 8.5 * s), q(-8, 8 * s), q(-9, 5.4 * s)], width: 1.8 * k), .glaze) }
            skin([.ellipse(center: q(4, 0), rx: 7.4 * k, ry: 6 * k, rotation: turn), .polygon([q(7, -5.4), q(18, -2.8), q(21, 0), q(18, 2.8), q(7, 5.4)])])
            for s in [-1.0, 1] {
                p.draw(.ellipse(center: q(7, 2.9 * s), rx: 2 * k, ry: 1.6 * k, rotation: turn), eye)
                p.draw(.ellipse(center: q(7.4, 2.9 * s), rx: 0.8, ry: 0.8, rotation: 0), pupil)
                p.draw(.ellipse(center: q(18, 1.4 * s), rx: 0.6, ry: 0.6, rotation: 0), pupil)
            }
            p.draw(.line([q(-2, 0), q(3, 0)], width: 1.2), hide.dye.detail)
            return
        case .slender:
            // Long and narrow, all eye, the lips running out in tendrils: the
            // last style the stones were cut in.
            p.draw(.line([q(0, -3), q(-5, -8), q(-12, -9), q(-15, -6.6)], width: 1.4 * k), .glaze)
            p.draw(.line([q(18, 1.6), q(17, 6), q(12, 8.6), q(6, 8)], width: 1.4 * k), .glaze)
            p.draw(.line([q(20, -2), q(25, -4), q(26, -7.4)], width: 1.4 * k), .glaze)
            skin([.polygon([q(-2, -3.4), q(6, -5), q(13, -3.8), q(23, -1.8), q(23, 0.6), q(13, 2.4), q(5, 3.8), q(-2, 3.4)])])
            p.draw(.polygon([q(3, -1), q(7, -3.6), q(13, -1), q(8, 1.2)]), eye)
            p.draw(.ellipse(center: q(8, -1), rx: 1, ry: 1, rotation: 0), pupil)
            return
        case .open:
            // Jaws wide, with teeth, and a crest down the neck.
            for x in [-6.0, -1, 4] { p.draw(.polygon([q(x - 2.4, -3.6), q(x - 2, -9.6), q(x + 2.4, -4)]), .glaze) }
            skin([.ellipse(center: q(4, 0), rx: 6.6 * k, ry: 5.4 * k, rotation: turn),
                  .polygon([q(5, -5), q(18, -8.4), q(22, -6.4), q(19, -4), q(9, -0.6)]), .polygon([q(6, 1.6), q(17, 6), q(19, 8.6), q(14, 8.4), q(4, 5)])])
            for x in [12.0, 16] { p.draw(.polygon([q(x - 1.2, -2.4 - (x - 12) * 0.4), q(x + 1.2, -3.2 - (x - 12) * 0.4), q(x + 0.4, 0.4)]), .glaze) }
            p.draw(.ellipse(center: q(5, -1.6), rx: 2.2 * k, ry: 2 * k, rotation: 0), eye)
            p.draw(.ellipse(center: q(5.4, -1.6), rx: 0.9, ry: 0.9, rotation: 0), pupil)
            return
        }
        // The ear and the lappet first, so that the skull lies over their roots.
        p.draw(.line([q(1, -4), q(-4, -8), q(-9, -8.5), q(-11, -6)], width: 1.7 * k), .glaze)
        p.draw(.line([q(21, -5), q(24, -7.5), q(23.5, -10.5), q(21, -11)], width: 1.5 * k), .glaze)
        let skull: [Shape] = [
            .ellipse(center: q(5, -0.5), rx: 7 * k, ry: 5.2 * k, rotation: turn),
            .polygon([q(8, -5), q(17, -4.6), q(22, -6.4), q(21.5, -3), q(17, -0.6), q(9, 0.4)]),
            .polygon([q(6, 1.6), q(16, 4.2), q(19, 6.6), q(15, 7), q(5, 5.2)]),
        ]
        skin(skull)
        p.draw(.ellipse(center: q(7, -2), rx: 2.6 * k, ry: 1.7 * k, rotation: turn - 12), eye)
        p.draw(.ellipse(center: q(7.6, -2), rx: 0.9, ry: 0.9, rotation: 0), .glaze)
    }

    /// A shape a thread larger all round, for the dark line about a form.
    static func grown(_ s: Shape, by w: Double) -> Shape {
        switch s {
        case .ellipse(let c, let rx, let ry, let rot): return .ellipse(center: c, rx: rx + w, ry: ry + w, rotation: rot)
        case .capsule(let a, let b, let r0, let r1): return .capsule(from: a, to: b, r0: r0 + w, r1: r1 + w)
        case .line(let pts, let width): return .line(pts, width: width + 2 * w)
        case .polygon(let pts):
            let cx = pts.map(\.x).reduce(0, +) / Double(pts.count), cy = pts.map(\.y).reduce(0, +) / Double(pts.count)
            return .polygon(pts.map { pt in
                let dx = pt.x - cx, dy = pt.y - cy, d = max(0.001, (dx * dx + dy * dy).squareRoot())
                return Point(pt.x + dx / d * w * 1.3, pt.y + dy / d * w * 1.3)
            })
        }
    }

    // MARK: The quiet border

    /// After the story the serpent is done, and the cloth goes on inside a
    /// plain twisted cord, the border the old weavings have.
    static func cord(_ a: Int, _ b: Int) -> ThreadColor {
        switch mod(a + b, 8) {
        case 0, 1: return .glaze
        case 4, 5: return .red
        default: return .clay
        }
    }

    // MARK: Small marks in the open ground

    /// The weavings leave no ground empty: lozenges, small crosses and dots
    /// fill it, in the two wools turn about. Plain shapes only, and none that
    /// hooks or turns.
    static func mark(_ x: Int, _ y: Int, _ s: Stretch) -> ThreadColor? {
        let cw = 30, ch = 25
        let cx = floorDiv(x, cw), cy = floorDiv(y + s.scene * 128, ch)
        let h = hash2(cx, cy, seed: s.seed ^ 0x10E)
        let share: UInt64
        switch s.mood {
        case .calm: share = 34
        case .wonder: share = 50
        case .storm: share = 62
        case .dark: share = 72
        }
        guard h % 100 < share else { return nil }
        let ox = x - (cx * cw + 8 + Int((h >> 8) % 14)), oy = (y + s.scene * 128) - (cy * ch + 7 + Int((h >> 16) % 11))
        let dx = abs(ox), dy = abs(oy), m = dx + dy
        let wool: ThreadColor = s.mood == .dark ? .glaze : (h >> 24) % 2 == 0 ? .glaze : .red
        switch (h >> 28) % 5 {
        case 0:
            // A lozenge with an eye of weld.
            if m == 0 { return .slip }
            return m == 3 ? wool : nil
        case 1:
            // A small filled lozenge.
            return m <= 1 ? wool : nil
        case 2:
            // A cross of five threads, upright.
            if m == 0 { return s.mood == .wonder ? .slip : wool }
            return (dx == 0 && dy <= 2) || (dy == 0 && dx <= 2) ? wool : nil
        case 3:
            // Three pellets in a row.
            return oy == 0 && (ox == -3 || ox == 0 || ox == 3) ? wool : nil
        default:
            // A chevron, the wind's mark when the weather turns.
            guard s.mood == .storm || s.mood == .dark else { return m == 0 ? wool : nil }
            return (oy == dx - 2 || oy == dx - 1) && dx <= 3 ? wool : nil
        }
    }

    // MARK: The loop at the beginning

    /// Up over the mark, down either side of it and back to its course.
    static func loop(_ x: Double, about middle: Double) -> Double {
        let d = abs(x - middle)
        func ease(_ t: Double) -> Double { t * t * (3 - 2 * t) }
        switch d {
        case ..<8: return -8.2
        case ..<16: return -8.2 + 14.8 * ease((d - 8) / 8)
        case ..<30: return 6.6 * (1 - ease((d - 16) / 14))
        default: return 0
        }
    }

    /// Where along the first border the loop is: the night's choice, but never
    /// where the running thread comes through.
    static func markMiddle(_ s: Stretch, from edge: Int) -> Double {
        let places = [112, 60, 164, 86, 138].filter { abs($0 - s.threadIn) > 22 }
        return Double(edge + places[Night(seed: s.seed).choice(0x5B, of: places.count)])
    }

    static func stamp(_ p: inout Panel, _ s: Stretch, _ hide: Hide, x: Int, y: Int) {
        p.stamp(Hide.mark(seed: s.seed), x: x, y: y, hide.dye == .woad ? .red : .glaze)
    }

    /// How far each side of a crossing the upper half is laid afresh: further
    /// where the halves meet at a slant, and never into the next crossing.
    static func reach(_ ks: [Double], over length: Double, _ hide: Hide) -> Int {
        let apart = zip(ks.dropFirst(), ks).map { ($0 - $1) * length }.min() ?? length
        return Int(min(hide.width * (hide.coil == .sharp ? 1.5 : 2), apart * 0.52))
    }

    /// What lies between the halves, `y` from the middle line.
    static func between(_ x: Int, _ y: Int, _ hide: Hide, _ s: Stretch) -> ThreadColor? {
        let m = mod(x, 8) - 4, warm: ThreadColor = hide.dye == .madder ? .glaze : .red, tight = hide.coil == .sharp
        switch hide.between {
        case .bare: return nil
        case .dots: return (m == 0 || m == 1) && (y == 0 || y == -1) ? warm : nil
        case .lozenges: return abs(m) + abs(y) <= (tight ? 1 : 2) ? warm : nil
        case .zigzag: return abs(abs(mod(x, 8) - 4) - 2 - y) < 1 && !tight ? warm : tight && y == 0 && mod(x, 6) < 3 ? warm : nil
        case .bars: return mod(x, 6) < 2 && abs(y) <= (tight ? 1 : 2) ? warm : nil
        }
    }

    // MARK: A hanging cloth

    static func hanging(_ s: Stretch) -> Panel {
        var p = Panel(width: 240, height: 152, fill: .clay)
        let hide = Hide(seed: s.seed), w = hide.width, left = 4.0, right = 236.0
        let loom = s.story == nil
        let quiet = !loom && s.afterStory && !s.closesStory

        for y in 24..<152 { for x in 8..<232 { if let c = hide.band(x - 8, y - 146, s) ?? (y < 144 || hide.ground == .bare ? hide.mark(x - 8, y - 24, s) : nil) { p[x, y] = c } } }

        if quiet {
            for y in 0..<152 { for x in 2..<6 { p[x, y] = hide.cordThread(y, x - 2); p[239 - x, y] = hide.cordThread(y, x - 2) } }
            for y in 10..<14 { for x in 6..<234 { p[x, y] = hide.cordThread(x, y - 10) } }
            return p
        }

        // The lanes down each edge, swaying a little with the weather.
        func lane(_ x: Double, from y0: Double) -> [Point] {
            let sway: Double = [.calm: 0, .wonder: 1, .storm: 1, .dark: 0][s.mood] ?? 0
            let turns: Double = [.calm: 1, .wonder: 2, .storm: 5, .dark: 1][s.mood] ?? 1
            return stride(from: y0, through: 156, by: 1).map { y in
                let t = max(0, (y - 24) / 128)
                return Point(x + (sway * sin(2 * .pi * turns * t)).rounded(), y)
            }
        }

        if s.closesStory {
            // The head takes the tail, and the cord begins below.
            for y in 34..<152 { for x in 2..<6 { p[x, y] = hide.cordThread(y, x - 2); p[239 - x, y] = hide.cordThread(y, x - 2) } }
            var tail = [Point(right, -3), Point(right, 8)] + arc(right - 4, 8, 4, 0, 90)
            tail += stride(from: right - 5, through: 133, by: -1).map { Point($0, 12 + 1.6 * sin(($0 - 133) / 9)) }
            body(&p, tail, width: w, taper: 46, hide: hide)
            var neck = [Point(left, -3), Point(left, 8)] + arc(left + 4, 8, 4, 180, 90)
            neck += stride(from: left + 5, through: 108, by: 1).map { Point($0, 12 - 1.6 * sin(($0 - 108) / 9)) }
            body(&p, neck, width: w, hide: hide)
            head(&p, at: Point(109, 12), turn: 0, hide: hide)
            return p
        }

        if s.scene == 0 {
            // The bend: the serpent's middle, where the cloth begins, lifted in
            // one place over the weaver's mark.
            let middle = markMiddle(s, from: 8)
            var bend = Array(lane(left, from: 16).reversed()) + arc(left + 4, 16, 4, 180, 270)
            bend += stride(from: left + 5, through: right - 5, by: 1).map { Point($0, 12 + loop($0, about: middle)) }
            bend += arc(right - 4, 16, 4, 270, 360) + lane(right, from: 16)
            body(&p, bend, width: w, hide: hide)
            stamp(&p, s, hide, x: Int(middle) - 7, y: 8)
            return p
        }

        // Two halves change sides: A comes down the left edge and leaves by
        // the right, B the other way.
        let ks = hide.knees(s.mood), high = hide.coil == .sharp ? 5.0 : 6.5
        func across(_ x: Double) -> Double { (x - 8) / 224 }
        var a = [Point(left, -3), Point(left, 3)] + arc(left + 4, 3, 4, 180, 90)
        let aFirst = a.count
        func height(_ x: Double) -> Double {
            // Level with the corner at both ends, and further out between.
            let out = 5 + (high - 5) * min(1, max(0, min(x - 14, 226 - x) / 12))
            return out * hide.swing(across(x), ks, sharp: 46)
        }
        func ripple(_ x: Double) -> Double { hide.coil == .ripple && s.mood != .dark ? 1.5 * sin((x - 8) / 224 * 2 * .pi * 11) * min(1, max(0, min(x - 14, 226 - x) / 12)) : 0 }
        a += stride(from: left + 5, through: right - 5, by: 1).map { Point($0, 12 - height($0) + ripple($0)) }
        a += arc(right - 4, 21, 4, -90, 0) + Array(lane(right, from: 22))
        var b = [Point(right, -3), Point(right, 3)] + arc(right - 4, 3, 4, 0, 90)
        let bFirst = b.count
        b += stride(from: right - 5, through: left + 5, by: -1).map { Point($0, 12 + height($0) + ripple($0)) }
        b += arc(left + 4, 21, 4, -90, -180) + Array(lane(left, from: 22))
        for x in 16..<224 where abs(height(Double(x))) > high * 0.94 {
            for y in -2...2 { if let c = between(x, y, hide, s) { p[x, 12 + y + Int(ripple(Double(x)).rounded())] = c } }
        }
        body(&p, a, width: w, hide: hide)
        body(&p, b, width: w, hide: hide)
        let reach = Self.reach(ks, over: 224, hide)
        for (i, k) in ks.enumerated() {
            let x = 8 + 224 * k
            if i % 2 == 0 {
                lay(&p, a, at: aFirst + Int(x - (left + 5)), width: w, reach: reach, hide: hide)
            } else {
                lay(&p, b, at: bFirst + Int((right - 5) - x), width: w, reach: reach, hide: hide)
            }
        }
        return p
    }

    // MARK: A frieze

    static func frieze(_ s: Stretch) -> Panel {
        var p = Panel(width: 236, height: 178, fill: .clay)
        let hide = Hide(seed: s.seed), w = hide.width - 1, top = 12.0, bottom = 165.0
        let loom = s.story == nil
        let quiet = !loom && s.afterStory && !s.closesStory

        for y in 0..<128 { for x in 0..<224 { if let c = hide.band(x, y - 122, s) ?? (y < 120 || hide.ground == .bare ? hide.mark(x, y, s) : nil) { p[x, y + 25] = c } } }

        if quiet {
            for x in 0..<236 { for y in 10..<14 { p[x, y] = hide.cordThread(x, y - 10); p[x, 177 - y] = hide.cordThread(x, y - 10) } }
            return p
        }

        let sway: Double = [.calm: 3, .wonder: 4, .storm: 5, .dark: 2][s.mood] ?? 3
        let turns: Double = [.calm: 1, .wonder: 2, .storm: 4, .dark: 3][s.mood] ?? 1
        let start = s.scene == 0 ? 8.0 : -3.0
        let middle = 44.0 + Double(Night(seed: s.seed).choice(0x5B, of: 5)) * 30
        func lane(_ y: Double, _ sign: Double, to end: Double) -> [Point] {
            stride(from: start, through: end, by: 1).map { x in
                let t = min(1, max(0, (x - start) / (223 - start)))
                let calm = y + sign * (sway * sin(2 * .pi * turns * t)).rounded()
                // Over the mark it leaves its course, and takes it up again beyond.
                guard s.scene == 0, sign > 0 else { return Point(x, calm) }
                let away = min(1, max(0, (abs(x - middle) - 18) / 16))
                return Point(x, 12 + loop(x, about: middle) + (calm - 12) * away)
            }
        }

        if s.scene == 0 {
            // The bend, down the cloth's first threads.
            let bend = arc(8, top + 4, 4, 270, 180) + stride(from: top + 5, through: bottom - 5, by: 1).map { Point(4, $0) } + arc(8, bottom - 4, 4, 180, 90)
            body(&p, bend, width: w, hide: hide)
            stamp(&p, s, hide, x: Int(middle) - 7, y: 8)
        }

        if s.closesStory {
            // The tail climbs the gap and the head, above, takes it.
            var tail = lane(bottom, -1, to: 223) + arc(223, bottom - 4, 4, 90, 0)
            tail += stride(from: bottom - 5, through: top + 9, by: -1).map { Point(227 + 1.2 * sin(($0 - top) / 8), $0) }
            tail += [Point(226, top + 6), Point(223, top + 4)]
            body(&p, tail, width: w, taper: 50, hide: hide)
            body(&p, lane(top, 1, to: 196), width: w, hide: hide)
            head(&p, at: Point(197, top), turn: 0, scale: 0.92, hide: hide)
            return p
        }

        // Two halves change sides down the gap.
        let ks: [Double] = hide.knot == .middle
            ? [.calm: [0.3, 0.5, 0.7], .wonder: [0.2, 0.35, 0.5, 0.65, 0.8]][s.mood] ?? (0..<9).map { 0.1 + Double($0) * 0.1 } : hide.knees(s.mood)
        let reach = Self.reach(ks, over: bottom - top - 8, hide)
        func down(_ y: Double) -> Double { (y - (top + 4)) / (bottom - top - 8) }
        var a = lane(top, 1, to: 223) + arc(223, top + 4, 4, -90, 0)
        let aFirst = a.count
        a += stride(from: top + 5, through: bottom - 5, by: 1).map { Point(230 - 3 * hide.swing(down($0), ks, sharp: 30), $0) }
        a += arc(237, bottom - 4, 4, 180, 90)
        var b = lane(bottom, -1, to: 223) + arc(223, bottom - 4, 4, 90, 0)
        let bFirst = b.count
        b += stride(from: bottom - 5, through: top + 5, by: -1).map { Point(230 + 3 * hide.swing(down($0), ks, sharp: 30), $0) }
        b += arc(237, top + 4, 4, 180, 270)
        body(&p, a, width: w, hide: hide)
        body(&p, b, width: w, hide: hide)
        for (i, k) in ks.enumerated() {
            let y = top + 4 + (bottom - top - 8) * k
            if i % 2 == 0 {
                lay(&p, a, at: aFirst + Int(y - (top + 5)), width: w, reach: reach, hide: hide)
            } else {
                lay(&p, b, at: bFirst + Int((bottom - 5) - y), width: w, reach: reach, hide: hide)
            }
        }
        return p
    }
}

func floorDiv(_ a: Int, _ b: Int) -> Int { Int((Double(a) / Double(b)).rounded(.down)) }
func mod(_ a: Int, _ b: Int) -> Int { ((a % b) + b) % b }
