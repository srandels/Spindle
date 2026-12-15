import Foundation

/// Which way the cloth grows through a scene: down a hanging cloth, or to the
/// right along a frieze.
public enum Flow: String, Codable, Sendable { case down, right }

/// Where one actor ended up, in panel threads.
public struct Region: Equatable, Codable, Sendable {
    public let name: String
    public let x: Int, y: Int, width: Int, height: Int

    public init(name: String, x: Int, y: Int, width: Int, height: Int) {
        self.name = name
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

/// One staged scene, ready to be woven in.
public struct ComposedScene: Equatable, Sendable {
    /// 224 × 128, ground in clay.
    public let panel: Panel
    /// The rows just above the panel, for a head or spear that breaks the top
    /// edge. Its last row touches the panel's first. All clay unless something
    /// breaks through.
    public let overhang: Panel
    /// One per actor that was drawn, in the order written, and after them any guests.
    public let regions: [Region]
    /// Where the wandering thread leaves, along the trailing edge.
    public let threadOut: Int
}

/// Stages a scene: who stands where, facing whom, how large; where the thread
/// wanders; what fills the empty ground. Everything follows from the seed.
public enum Composer {
    public static let width = 224, height = 128, groundY = 120
    public static let overhangRows = 6

    private struct Item {
        let index: Int
        let name: String
        /// Where it is staged, which is not always what it is.
        let category: CastCategory
        let alwaysBehind: Bool
        let flits: Bool
        let drawing: Drawing
        var scale: Double
        let interacts: Bool
        /// Not in the script: let in because there was room.
        var isGuest = false
        var w0: Double { drawing.bounds.map { $0.maxX - $0.minX } ?? 0 }
        var h0: Double { drawing.bounds.map { -$0.minY } ?? 0 }
    }

    public static func compose(_ scene: SceneSpec, mood: Mood, ornaments: MotifLibrary, cast: any Cast, flow: Flow,
                               threadIn: Int, seed: UInt64, mistake: Bool, marks: Bool = true, night: Night = .plain,
                               callers: [ActorSpec] = [], mostGuests: Int = 0) -> ComposedScene {
        let W = width, H = height, O = overhangRows
        var rng = SeededRandom(seed: seed)
        // The night's own choices have their own chance, so that a cloth
        // without any is woven as it was before there were nights.
        var guestRandom = SeededRandom(seed: hash2(0, 0x6E57, seed: seed))
        var canvas = Panel(width: W, height: H + O, fill: .clay)
        let ground = Double(groundY + O)
        let heightCap = flow == .down ? Double(groundY + O) : Double(groundY - 2)

        // MARK: Who is in the scene

        var items: [Item] = []
        for (index, actor) in scene.actors.enumerated() {
            guard let entry = cast.entry(actor.name) else { continue }
            let category = entry.stagedAs
            let drawing: Drawing
            var interacts = false
            if entry.category == .figure {
                let nth = scene.actors[..<index].filter { $0.name == actor.name }.count
                var base = actor.pose.flatMap(cast.pose(named:)) ?? cast.pose(named: "stand") ?? Pose.named("stand")!
                let forms = cast.forms(of: actor.pose ?? "stand")
                if night != .plain, forms.count > 1 { base = forms[Int(hash2(index, 0xF024, seed: seed) % UInt64(forms.count))] }
                interacts = actor.pose == "grapple" || actor.pose == "reach"
                guard let d = cast.drawFigure(actor.name, pose: base.jittered(by: 7, using: &rng), holds: actor.holds,
                                              look: night.look(for: actor.name, nth: nth), rng: &rng) else { continue }
                drawing = d
            } else if let d = cast.drawThing(actor.name, variant: actor.pose, look: night.look(for: actor.name), rng: &rng) {
                drawing = d
            } else {
                continue
            }
            var scale = 1.0
            switch category {
            case .figure, .creature: scale = rng.double(in: 0.88...1.06)
            case .setPiece: scale = rng.double(in: 0.9...1.0)
            case .sky, .ground: break
            }
            var item = Item(index: index, name: actor.name, category: category, alwaysBehind: entry.alwaysBehind, flits: entry.flits,
                            drawing: drawing, scale: scale, interacts: interacts)
            if item.h0 > 0 { item.scale = min(item.scale, heightCap / item.h0) }
            items.append(item)
        }

        // Now and then the tallest figure stands a little too tall for its
        // register and breaks into the border above.
        let wantsBreak = rng.int(in: 0...2) == 0
        let breakBy = Double(rng.int(in: 3...6))
        var usualScale: (index: Int, scale: Double)?
        if wantsBreak, flow == .down,
           let tallest = items.indices.filter({ items[$0].category == .figure }).max(by: { items[$0].h0 * items[$0].scale < items[$1].h0 * items[$1].scale }) {
            let wanted = (Double(groundY) + breakBy) / items[tallest].h0
            if wanted <= items[tallest].scale * 1.3 {
                usualScale = (items[tallest].index, items[tallest].scale)
                items[tallest].scale = wanted
            }
        }

        // Everything stands side by side if it can. If the scene is too full
        // for that, the widest set pieces move behind and the rest stand
        // before them. Some things, like a mountain, are always behind.
        let margin = 4.0, minGap = 3.0
        let avail = Double(W) - margin * 2
        func stands(_ item: Item) -> Bool {
            item.category == .figure || item.category == .creature || item.category == .setPiece
        }
        func standsInRow(_ item: Item) -> Bool { stands(item) && !item.alwaysBehind }
        var behind = Set<Int>()
        while true {
            let standing = items.filter { standsInRow($0) && !behind.contains($0.index) }
            let total = standing.reduce(0.0) { $0 + $1.w0 * $1.scale } + Double(max(standing.count - 1, 0)) * minGap
            // On a night, drawing everyone a little smaller comes before
            // standing them in front of a ship.
            if total * (night == .plain ? 0.8 : 0.71) <= avail { break }
            guard let widest = standing.filter({ $0.category == .setPiece && $0.w0 > 120 }).max(by: { $0.w0 < $1.w0 }) else { break }
            behind.insert(widest.index)
        }
        var row = items.filter { standsInRow($0) && !behind.contains($0.index) }
        let backdrops = items.filter { stands($0) && ($0.alwaysBehind || behind.contains($0.index)) }
        let skies = items.filter { $0.category == .sky }
        let grounds = items.filter { $0.category == .ground }

        // MARK: Fitting the row

        let overlapWish = (0..<max(items.count, 1)).map { _ in rng.double(in: 10...22) }
        var paired: [Bool] = []
        var overlaps: [Double] = []
        var shared = 1.0
        func pairUp() {
            paired = [Bool](repeating: false, count: row.count)
            overlaps = [Double](repeating: 0, count: row.count)
            var i = 0
            while i + 1 < row.count {
                let a = row[i], b = row[i + 1]
                let living = a.category != .setPiece && b.category != .setPiece && !a.isGuest && !b.isGuest
                if living && (a.interacts || b.interacts) {
                    paired[i] = true
                    overlaps[i] = min(i < overlapWish.count ? overlapWish[i] : 16, 0.45 * min(a.w0 * a.scale, b.w0 * b.scale))
                    i += 2
                } else {
                    i += 1
                }
            }
        }
        var compress = false
        while true {
            pairUp()
            let widths = row.reduce(0.0) { $0 + $1.w0 * $1.scale } - overlaps.reduce(0, +)
            let gaps = Double(max(row.count - 1, 0) - paired.filter { $0 }.count) * minGap
            guard widths > 0 else { break }
            let s = (avail - gaps) / widths
            if s >= 1 { shared = 1; break }
            if s >= 0.7 { shared = s; break }
            if night != .plain {
                // Whatever the story names is on the cloth: before anything
                // is left out, the tall one stoops, and everyone is smaller.
                if let usual = usualScale, let tall = row.firstIndex(where: { $0.index == usual.index }) {
                    row[tall].scale = usual.scale
                    usualScale = nil
                    continue
                }
                if s >= 0.55 { shared = s; break }
            }
            if let drop = row.lastIndex(where: { $0.category == .setPiece }) {
                row.remove(at: drop)
                continue
            }
            shared = 0.7
            compress = true
            break
        }

        // MARK: Guests

        // Only now, when everyone the script names has their size, and only
        // into room that is left over: nobody is made smaller for a guest.
        var skyGuests: [Item] = [], groundGuests: [Item] = []
        if shared == 1, !compress {
            func rowRoom() -> Double {
                avail - row.reduce(0.0) { $0 + $1.w0 * $1.scale } + overlaps.reduce(0, +)
                    - Double(max(row.count - 1, 0) - paired.filter { $0 }.count) * minGap
            }
            for caller in callers where items.filter(\.isGuest).count < mostGuests {
                guard let entry = cast.entry(caller.name), !entry.alwaysBehind else { continue }
                let look = night.look(for: caller.name)
                let drawing: Drawing?
                if entry.category == .figure {
                    let forms = cast.forms(of: caller.pose ?? "stand")
                    guard !forms.isEmpty else { continue }
                    let pose = forms[guestRandom.int(in: 0...(forms.count - 1))].jittered(by: 7, using: &guestRandom)
                    drawing = cast.drawFigure(caller.name, pose: pose, holds: caller.holds, look: look, rng: &guestRandom)
                } else {
                    drawing = cast.drawThing(caller.name, variant: caller.pose, look: look, rng: &guestRandom)
                }
                guard let drawing else { continue }
                let stands = entry.stagedAs != .sky && entry.stagedAs != .ground
                var guest = Item(index: scene.actors.count + items.count, name: caller.name, category: entry.stagedAs, alwaysBehind: false,
                                 flits: entry.flits, drawing: drawing, scale: stands ? guestRandom.double(in: 0.88...1.0) : 1,
                                 interacts: false, isGuest: true)
                if guest.h0 > 0 { guest.scale = min(guest.scale, heightCap / guest.h0) }
                switch entry.stagedAs {
                case .sky:
                    guard skies.count + skyGuests.count < 2, guest.w0 <= 100 else { continue }
                    skyGuests.append(guest)
                case .ground:
                    guard grounds.isEmpty, groundGuests.isEmpty else { continue }
                    groundGuests.append(guest)
                case .figure, .creature, .setPiece:
                    guard guest.w0 * guest.scale + minGap + 10 <= rowRoom() else { continue }
                    // Standing wheat would swallow it.
                    guard !grounds.contains(where: { $0.h0 > 24 }) else { continue }
                    // Anywhere but between two who have hold of each other.
                    let slots = (0...row.count).filter { $0 == 0 || !paired.indices.contains($0 - 1) || !paired[$0 - 1] }
                    row.insert(guest, at: slots[guestRandom.int(in: 0...(slots.count - 1))])
                    pairUp()
                }
                items.append(guest)
            }
        }

        var lefts: [Double] = []
        do {
            let n = row.count
            let total = row.reduce(0.0) { $0 + $1.w0 * $1.scale * shared } - overlaps.reduce(0, +) * shared
                + Double(max(n - 1, 0) - paired.filter { $0 }.count) * minGap
            let slack = avail - total
            // Slots: left margin, each gap, right margin.
            var weights = (0...n).map { _ in rng.unit() + 0.25 }
            for i in 0..<max(n - 1, 0) where paired[i] { weights[i + 1] = 0 }
            if slack < 0 || compress { weights[0] = 0; if n > 0 { weights[n] = 0 } }
            var sum = weights.reduce(0, +)
            if sum == 0 { weights = [Double](repeating: 1, count: n + 1); sum = Double(n + 1) }
            var cursor = margin + slack * weights[0] / sum
            for i in 0..<n {
                lefts.append(cursor)
                cursor += row[i].w0 * row[i].scale * shared
                if i + 1 < n {
                    cursor += paired[i] ? -overlaps[i] * shared : minGap + slack * weights[i + 1] / sum
                }
            }
        }

        // MARK: Placing

        var placed: [(item: Item, drawing: Drawing)] = []
        func place(_ item: Item, scale: Double, mirrored: Bool, left: Double? = nil, centre: Double? = nil, top: Double? = nil) -> Drawing {
            let probe = item.drawing.transformed(scale: scale, mirrored: mirrored, dx: 0, dy: 0)
            guard let b = probe.bounds else { return probe }
            var dx = left.map { $0 - b.minX } ?? ((centre ?? Double(W) / 2) - (b.minX + b.maxX) / 2)
            // Keep it on the cloth.
            dx = max(dx, -b.minX)
            dx = min(dx, Double(W) - b.maxX)
            if b.maxX - b.minX > Double(W) { dx = (Double(W) - (b.minX + b.maxX)) / 2 }
            let dy = top.map { $0 - b.minY } ?? ground
            return item.drawing.transformed(scale: scale, mirrored: mirrored, dx: dx, dy: dy)
        }

        var rowDrawings: [Drawing] = []
        var tallSpans: [(Double, Double)] = []
        for (i, item) in row.enumerated() {
            let s = item.scale * shared
            let w = item.w0 * s
            let centreX = lefts[i] + w / 2
            var mirrored = centreX > Double(W) / 2
            if i < paired.count, paired[i] { mirrored = false }
            if i > 0, paired[i - 1] { mirrored = true }
            let d = place(item, scale: s, mirrored: mirrored, left: lefts[i])
            rowDrawings.append(d)
            if item.h0 * s > 92 { tallSpans.append((lefts[i], lefts[i] + w)) }
        }

        var backdropDrawings: [Drawing] = []
        for item in backdrops {
            let s = min(item.scale, (avail) / item.w0)
            let room = max(0, (avail - item.w0 * s) / 2)
            let centre = Double(W) / 2 + rng.double(in: -1...1) * room
            backdropDrawings.append(place(item, scale: s, mirrored: rng.int(in: 0...1) == 1, centre: centre))
        }

        var skyDrawings: [Drawing] = []
        var usedSlots: [Double] = []
        for item in skies {
            let w = item.w0
            let jitter = rng.double(in: -12...12)
            let drop = rng.double(in: 0...4)
            let birdDrop = rng.double(in: 14...40)
            let flip = rng.int(in: 0...1) == 1
            var centre = Double(W) / 2 + jitter
            if w <= 100 {
                var slots = [40.0, 112.0, 184.0]
                let turn = rng.int(in: 0...2)
                slots = Array(slots[turn...] + slots[..<turn])
                func score(_ c: Double) -> Double {
                    var total = usedSlots.contains(c) ? 1000.0 : 0
                    for (a, b) in tallSpans { total += max(0, min(b, c + w / 2) - max(a, c - w / 2)) }
                    return total
                }
                var best = slots[0]
                for slot in slots where score(slot) < score(best) { best = slot }
                usedSlots.append(best)
                centre = best + jitter
            }
            let top = Double(O) + 3 + (item.flits ? birdDrop : drop)
            var d = place(item, scale: 1, mirrored: item.flits && flip, centre: centre, top: top)
            if night != .plain, w <= 100 {
                // Look for open sky: a bird behind a black head is lost.
                func hidden(_ d: Drawing) -> Double {
                    guard let b = d.bounds else { return 0 }
                    return (rowDrawings + skyDrawings).compactMap(\.bounds).reduce(0) {
                        $0 + max(0, min($1.maxX, b.maxX + 2) - max($1.minX, b.minX - 2)) * max(0, min($1.maxY, b.maxY + 2) - max($1.minY, b.minY - 2))
                    }
                }
                var least = hidden(d)
                for height in item.flits ? [top, Double(O) + 3] : [top] {
                    for c in stride(from: 24.0, through: 200, by: 11) where least > 0 {
                        let other = place(item, scale: 1, mirrored: item.flits && flip, centre: c, top: height)
                        if hidden(other) < least { (d, least) = (other, hidden(other)) }
                    }
                }
            }
            skyDrawings.append(d)
        }

        var guestsAloft: [(Item, Drawing)] = []
        for item in skyGuests {
            // Over open ground, or not at all: clear of everyone's head and of
            // whatever else is in the sky.
            var slots = [40.0, 112.0, 184.0].filter { !usedSlots.contains($0) }
            while !slots.isEmpty {
                let slot = slots.remove(at: guestRandom.int(in: 0...(slots.count - 1)))
                let top = Double(O) + 3 + (item.flits ? guestRandom.double(in: 8...34) : guestRandom.double(in: 0...4))
                let flip = guestRandom.int(in: 0...1) == 1
                let d = place(item, scale: 1, mirrored: item.flits && flip, centre: slot + guestRandom.double(in: -10...10), top: top)
                guard let b = d.bounds else { break }
                let clear = !(rowDrawings + skyDrawings + guestsAloft.map(\.1)).compactMap(\.bounds).contains {
                    $0.minX < b.maxX + 3 && $0.maxX > b.minX - 3 && $0.minY < b.maxY + 3 && $0.maxY > b.minY - 3
                }
                guard clear else { continue }
                usedSlots.append(slot)
                guestsAloft.append((item, d))
                break
            }
        }

        var groundDrawings: [Drawing] = []
        for item in grounds {
            let s = min(1, Double(W) / max(item.w0, 1))
            let room = max(0, (Double(W) - item.w0 * s) / 2)
            groundDrawings.append(place(item, scale: s, mirrored: false, centre: Double(W) / 2 + rng.double(in: -1...1) * room))
        }

        for item in groundGuests {
            groundDrawings.append(place(item, scale: min(1, Double(W) / max(item.w0, 1)), mirrored: false, centre: Double(W) / 2))
        }

        // Paint order: sky, set pieces, ground, creatures, figures.
        for (item, d) in zip(skies, skyDrawings) { canvas.draw(d); placed.append((item, d)) }
        for (item, d) in guestsAloft { canvas.draw(d); placed.append((item, d)) }
        for (item, d) in zip(backdrops, backdropDrawings) { canvas.draw(d); placed.append((item, d)) }
        for (item, d) in zip(row, rowDrawings) where item.category == .setPiece { canvas.draw(d); placed.append((item, d)) }
        for (item, d) in zip(grounds + groundGuests, groundDrawings) { canvas.draw(d); placed.append((item, d)) }
        for (item, d) in zip(row, rowDrawings) where item.category == .creature { canvas.draw(d); placed.append((item, d)) }
        for (item, d) in zip(row, rowDrawings) where item.category == .figure { canvas.draw(d); placed.append((item, d)) }

        // Half the time the whole scene is staged the other way round.
        let reversed = rng.int(in: 0...1) == 1 && !placed.isEmpty
        if reversed {
            var turned = Panel(width: W, height: H + O, fill: .clay)
            for y in 0..<(H + O) { for x in 0..<W where canvas[x, y] != .clay { turned[W - 1 - x, y] = canvas[x, y] } }
            canvas = turned
        }

        var regions: [Region] = []
        let topLimit = flow == .down ? -O : 0
        for (item, d) in placed.sorted(by: { $0.item.index < $1.item.index }) {
            guard let b = d.bounds else { continue }
            let x0 = max(0, Int(b.minX.rounded(.down))), x1 = min(W, Int(b.maxX.rounded(.up)))
            let y0 = max(topLimit, Int(b.minY.rounded(.down)) - O), y1 = min(H, Int(b.maxY.rounded(.up)) - O)
            guard x1 > x0, y1 > y0 else { continue }
            regions.append(Region(name: item.name, x: reversed ? W - x1 : x0, y: y0, width: x1 - x0, height: y1 - y0))
        }

        // From here on everything works on the panel proper.
        var panel = Panel(width: W, height: H, fill: .clay)
        var overhang = Panel(width: W, height: O, fill: .clay)
        for y in 0..<(H + O) {
            for x in 0..<W where canvas[x, y] != .clay {
                if y < O { if flow == .down { overhang[x, y] = canvas[x, y] } } else { panel[x, y - O] = canvas[x, y] }
            }
        }

        // MARK: Ornament registers

        var waypoints: [(Int, Int)] = []
        if placed.isEmpty {
            waypoints = ornamentRegister(&panel, ornaments: ornaments, flow: flow, marks: marks, rng: &rng)
        }

        // MARK: The wandering thread

        let gw = W / 2, gh = H / 2
        var busy = [Bool](repeating: false, count: W * H)
        for y in 0..<H { for x in 0..<W where panel[x, y] != .clay { busy[y * W + x] = true } }
        let near = dilate(busy, W, H, by: 3)

        var knots: [(Int, Int)] = []
        for (_, d) in placed {
            if let p = d.anchors["thread"] {
                let x = reversed ? Double(W) - p.x : p.x
                knots.append((min(gw - 1, max(0, Int(x) / 2)), min(gh - 1, max(0, (Int(p.y) - O) / 2))))
            }
        }

        var cost = [UInt8](repeating: 0, count: gw * gh)
        for cy in 0..<gh {
            for cx in 0..<gw {
                var body = false, close = false
                for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                    let i = (cy * 2 + dy) * W + cx * 2 + dx
                    if busy[i] { body = true }
                    if near[i] { close = true }
                }
                var c = body ? 90 : close ? 11 : 2 + Int(hash2(cx, cy, seed: seed) % 3)
                if knots.contains(where: { abs($0.0 - cx) <= 3 && abs($0.1 - cy) <= 3 }) { c = 2 }
                if cx == 0 || cy == 0 || cx == gw - 1 || cy == gh - 1 { c += 6 }
                cost[cy * gw + cx] = UInt8(c)
            }
        }

        let entry = min(max(threadIn, 0), (flow == .down ? W : H) - 1)
        let start = flow == .down ? (entry / 2, 0) : (0, entry / 2)
        var threadOut = 0
        var end = (0, 0)
        for _ in 0..<12 {
            threadOut = flow == .down ? 16 + 2 * rng.int(in: 0...95) : 8 + 2 * rng.int(in: 0...53)
            end = flow == .down ? (threadOut / 2, gh - 1) : (gw - 1, threadOut / 2)
            if cost[end.1 * gw + end.0] < 20 { break }
        }

        if !placed.isEmpty {
            // One place it wanders to for no reason at all.
            for _ in 0..<20 {
                let cx = rng.int(in: 6...(gw - 7)), cy = rng.int(in: 4...(gh - 8))
                if cost[cy * gw + cx] < 8 { waypoints.append((cx, cy)); break }
            }
        }
        // Visit the balls of thread, nearest first.
        var stops: [(Int, Int)] = []
        var here = start
        var left = knots
        while !left.isEmpty {
            let i = left.indices.min { abs(left[$0].0 - here.0) + abs(left[$0].1 - here.1) < abs(left[$1].0 - here.0) + abs(left[$1].1 - here.1) }!
            here = left.remove(at: i)
            stops.append(here)
        }
        let rngLate = rng.int(in: 0...1) == 1
        let route: [(Int, Int)] = placed.isEmpty ? waypoints : (rngLate ? stops + waypoints : waypoints + stops)
        var cells: [(Int, Int)] = [start]
        var from = start
        for stop in route + [end] {
            let leg = path(from: from, to: stop, cost: cost, gw: gw, gh: gh)
            cells.append(contentsOf: leg.dropFirst())
            from = stop
        }
        if flow == .down { panel[entry, 0] = .slip } else { panel[0, entry] = .slip }
        for i in 0..<cells.count {
            let (cx, cy) = cells[i]
            panel[cx * 2, cy * 2] = .slip
            if i > 0 {
                let (px, py) = cells[i - 1]
                panel[px + cx, py + cy] = .slip
            }
        }
        if flow == .down { panel[threadOut, H - 1] = .slip } else { panel[W - 1, threadOut] = .slip }

        // MARK: Filling the empty ground

        if !placed.isEmpty {
            var taken = [Bool](repeating: false, count: W * H)
            for y in 0..<H { for x in 0..<W where panel[x, y] != .clay { taken[y * W + x] = true } }
            taken = dilate(taken, W, H, by: 4)
            let count: Int
            switch mood {
            case .calm: count = 3
            case .wonder: count = 5
            case .storm: count = 7
            case .dark: count = 2
            }
            let charts = ornaments.names.compactMap { ornaments[$0] }.filter { $0.width <= 40 && $0.height <= 58 }
            func free(_ x: Int, _ y: Int, _ w: Int, _ h: Int) -> Bool {
                guard x >= 2, y >= 2, x + w <= W - 2, y + h <= groundY - 2 else { return false }
                for yy in y..<(y + h) { for xx in x..<(x + w) where taken[yy * W + xx] { return false } }
                return true
            }
            func claim(_ x: Int, _ y: Int, _ w: Int, _ h: Int) {
                for yy in max(0, y - 4)..<min(H, y + h + 4) { for xx in max(0, x - 4)..<min(W, x + w + 4) { taken[yy * W + xx] = true } }
            }
            for _ in 0..<count {
                var done = false
                if !charts.isEmpty, rng.int(in: 0...4) < 2 {
                    let chart = charts[rng.int(in: 0...(charts.count - 1))]
                    for _ in 0..<10 where !done {
                        let x = rng.int(in: 2...(W - 2)), y = rng.int(in: 2...(groundY - 2))
                        if free(x, y, chart.width, chart.height) {
                            panel.stamp(chart, x: x, y: y, .glaze)
                            claim(x, y, chart.width, chart.height)
                            done = true
                        }
                    }
                }
                let kind = rng.int(in: 0...3)
                for _ in 0..<14 where !done {
                    let x = rng.int(in: 2...(W - 2)), y = rng.int(in: 2...(groundY - 2))
                    if free(x, y, 9, 9) {
                        if marks { filler(&panel, kind: kind, cx: x + 4, cy: y + 4) }
                        claim(x, y, 9, 9)
                        done = true
                    }
                }
            }
        }

        // MARK: The kept mistake

        if mistake {
            var m = SeededRandom(seed: seed ^ 0x9E37_79B9_7F4A_7C15)
            func open(_ x: Int, _ y: Int) -> Bool {
                for yy in (y - 2)...(y + 2) { for xx in (x - 2)...(x + 2) where panel[xx, yy] != .clay { return false } }
                return true
            }
            var spot: (Int, Int)?
            for _ in 0..<300 where spot == nil {
                let x = m.int(in: 4...(W - 5)), y = m.int(in: 4...(groundY - 5))
                if open(x, y) { spot = (x, y) }
            }
            if spot == nil {
                search: for y in 0..<H { for x in 0..<W where panel[x, y] == .clay { spot = (x, y); break search } }
            }
            if let (x, y) = spot { panel[x, y] = .red }
        }

        return ComposedScene(panel: panel, overhang: overhang, regions: regions, threadOut: threadOut)
    }

    // MARK: Ornament registers

    /// Rows of one repeated ornament. Returns places between them for the
    /// thread to weave through, in grid cells.
    private static func ornamentRegister(_ panel: inout Panel, ornaments: MotifLibrary, flow: Flow, marks: Bool, rng: inout SeededRandom) -> [(Int, Int)] {
        let W = width, H = height
        let names = ornaments.names
        let pick = rng.int(in: 0...max(names.count - 1, 0))
        let kind = rng.int(in: 0...3)
        let chart = names.isEmpty ? nil : ornaments[names[pick]]
        let w = chart?.width ?? 9, h = chart?.height ?? 9
        let rows = max(1, min(3, (H - 8) / (h + 10)))
        let cols = max(1, (W - 12) / (w + 12))
        let gapX = (W - cols * w) / (cols + 1), gapY = (H - rows * h) / (rows + 1)
        for r in 0..<rows {
            let y = gapY * (r + 1) + h * r
            let shift = rows > 1 && r % 2 == 1 ? gapX / 3 : (rows > 1 ? -gapX / 3 : 0)
            for c in 0..<cols {
                let x = gapX * (c + 1) + w * c + shift
                if let chart {
                    panel.stamp(chart, x: x, y: y, .glaze)
                } else if marks {
                    filler(&panel, kind: kind, cx: x + 4, cy: y + 4)
                }
                // A small mark between neighbours.
                if marks, c + 1 < cols { filler(&panel, kind: (kind + 1) % 4, cx: x + w + gapX / 2, cy: y + h / 2) }
            }
        }
        var stops: [(Int, Int)] = []
        if flow == .down {
            for r in 1..<max(rows, 1) {
                let y = gapY * r + h * r + gapY / 2
                stops.append(((r % 2 == 1 ? W - 14 : 12) / 2, y / 2))
            }
        } else {
            for c in 1..<min(cols, 4) {
                let x = gapX * c + w * c + gapX / 2
                stops.append((x / 2, (c % 2 == 1 ? H - gapY / 2 - 2 : gapY / 2) / 2))
            }
        }
        return stops
    }

    /// The small marks vase painters scattered in empty ground.
    private static func filler(_ panel: inout Panel, kind: Int, cx: Int, cy: Int) {
        switch kind {
        case 0:  // rosette
            for (dx, dy) in [(0, -3), (3, -1), (2, 3), (-2, 3), (-3, -1)] {
                panel[cx + dx, cy + dy] = .glaze
                panel[cx + dx + 1, cy + dy] = .glaze
                panel[cx + dx, cy + dy + 1] = .glaze
                panel[cx + dx + 1, cy + dy + 1] = .glaze
            }
            panel[cx, cy] = .red
            panel[cx + 1, cy] = .red
            panel[cx, cy + 1] = .red
            panel[cx + 1, cy + 1] = .red
        case 1:  // cross with corner dots
            for d in -2...2 { panel[cx + d, cy] = .glaze; panel[cx, cy + d] = .glaze }
            for (dx, dy) in [(-3, -3), (3, -3), (-3, 3), (3, 3)] { panel[cx + dx, cy + dy] = .glaze }
        case 2:  // diamond
            for d in 0...3 {
                panel[cx - 3 + d, cy - d] = .glaze
                panel[cx + 3 - d, cy - d] = .glaze
                panel[cx - 3 + d, cy + d] = .glaze
                panel[cx + 3 - d, cy + d] = .glaze
            }
            panel[cx, cy] = .red
        default:  // zigzag
            for d in -4...4 { panel[cx + d, cy + (abs(d) % 4 < 2 ? abs(d) % 2 : 2 - abs(d) % 2) - 1] = .glaze }
            for d in -4...4 { panel[cx + d, cy + (abs(d) % 4 < 2 ? abs(d) % 2 : 2 - abs(d) % 2) + 2] = .glaze }
        }
    }

    // MARK: Helpers

    /// Grows every true cell by `r` in each direction.
    private static func dilate(_ mask: [Bool], _ w: Int, _ h: Int, by r: Int) -> [Bool] {
        var across = [Bool](repeating: false, count: w * h)
        for y in 0..<h {
            var last = Int.min / 2
            for x in 0..<w {
                if mask[y * w + x] { last = x }
                if x - last <= r { across[y * w + x] = true }
            }
            last = Int.max / 2
            for x in stride(from: w - 1, through: 0, by: -1) {
                if mask[y * w + x] { last = x }
                if last - x <= r { across[y * w + x] = true }
            }
        }
        var out = [Bool](repeating: false, count: w * h)
        for x in 0..<w {
            var last = Int.min / 2
            for y in 0..<h {
                if across[y * w + x] { last = y }
                if y - last <= r { out[y * w + x] = true }
            }
            last = Int.max / 2
            for y in stride(from: h - 1, through: 0, by: -1) {
                if across[y * w + x] { last = y }
                if last - y <= r { out[y * w + x] = true }
            }
        }
        return out
    }

    /// The cheapest way from one grid cell to another, moving in straight runs
    /// with as few turns as the ground allows.
    private static func path(from: (Int, Int), to: (Int, Int), cost: [UInt8], gw: Int, gh: Int) -> [(Int, Int)] {
        if from == to { return [from] }
        let turn: Int32 = 8
        let moves = [(1, 0), (0, 1), (-1, 0), (0, -1)]
        var dist = [Int32](repeating: .max, count: gw * gh * 4)
        var parent = [Int32](repeating: -1, count: gw * gh * 4)
        var heap: [(Int32, Int32)] = []
        func push(_ item: (Int32, Int32)) {
            heap.append(item)
            var i = heap.count - 1
            while i > 0 {
                let p = (i - 1) / 2
                if heap[p].0 <= heap[i].0 { break }
                heap.swapAt(p, i)
                i = p
            }
        }
        func pop() -> (Int32, Int32) {
            let top = heap[0]
            let last = heap.removeLast()
            if !heap.isEmpty {
                heap[0] = last
                var i = 0
                while true {
                    let l = i * 2 + 1, r = l + 1
                    var m = i
                    if l < heap.count, heap[l].0 < heap[m].0 { m = l }
                    if r < heap.count, heap[r].0 < heap[m].0 { m = r }
                    if m == i { break }
                    heap.swapAt(m, i)
                    i = m
                }
            }
            return top
        }
        let startCell = from.1 * gw + from.0
        for d in 0..<4 {
            dist[startCell * 4 + d] = 0
            push((0, Int32(startCell * 4 + d)))
        }
        let goal = to.1 * gw + to.0
        var found: Int32 = -1
        while !heap.isEmpty {
            let (c, state) = pop()
            if c > dist[Int(state)] { continue }
            let cell = Int(state) / 4, d = Int(state) % 4
            if cell == goal { found = state; break }
            let cx = cell % gw, cy = cell / gw
            for nd in 0..<4 where nd != (d + 2) % 4 {
                let nx = cx + moves[nd].0, ny = cy + moves[nd].1
                guard nx >= 0, ny >= 0, nx < gw, ny < gh else { continue }
                let ncell = ny * gw + nx
                let nc = c + Int32(cost[ncell]) + (nd == d ? 0 : turn)
                let ns = ncell * 4 + nd
                if nc < dist[ns] {
                    dist[ns] = nc
                    parent[ns] = state
                    push((nc, Int32(ns)))
                }
            }
        }
        guard found >= 0 else { return [from, to] }
        var cells: [(Int, Int)] = []
        var s = found
        while s >= 0 {
            let cell = Int(s) / 4
            cells.append((cell % gw, cell / gw))
            if cell == startCell { break }
            s = parent[Int(s)]
        }
        return cells.reversed()
    }
}
