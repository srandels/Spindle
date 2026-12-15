import Foundation

public enum DetailError: Error, Equatable {
    /// A line it cannot do without, or the chart itself.
    case missing(String)
    /// A line of the header that means nothing to the loom.
    case unreadable(String)
    /// The chart with this number, from 1, has rows of different lengths or a
    /// character that is no thread.
    case badChart(Int)
}

/// On how many nights a hidden detail comes.
public enum Rarity: String, CaseIterable, Sendable {
    case uncommon, rare
    case onceInALifetime = "once-in-a-lifetime"

    /// One night in this many.
    public var oneIn: Int {
        switch self {
        case .uncommon: return 15
        case .rare: return 100
        case .onceInALifetime: return 1_000
        }
    }
}

/// Where in a scene a hidden detail can be.
public enum DetailSpot: String, CaseIterable, Sendable {
    /// Standing on the ground, or anywhere on empty cloth.
    case ground, air
    /// Sitting on the one thread that wanders through the cloth, or hanging from it.
    case thread, underThread = "under-thread"
    /// Set into the border before a scene.
    case border
}

/// A small picture in any of the threads, with nothing where the ground shows.
public struct DetailChart: Equatable, Sendable {
    public let width: Int
    public let height: Int
    private let cells: [ThreadColor?]

    /// `#` is the figures' thread, `o` the light one, `+` the accent, and `.` the ground.
    init?(rows: [String]) {
        guard let first = rows.first, !first.isEmpty, rows.allSatisfy({ $0.count == first.count }) else { return nil }
        var cells: [ThreadColor?] = []
        for character in rows.joined() {
            switch character {
            case "#": cells.append(.glaze)
            case "o": cells.append(.slip)
            case "+": cells.append(.red)
            case ".": cells.append(nil)
            default: return nil
            }
        }
        (width, height, self.cells) = (first.count, rows.count, cells)
    }

    public subscript(x: Int, y: Int) -> ThreadColor? {
        guard x >= 0, x < width, y >= 0, y < height else { return nil }
        return cells[y * width + x]
    }
}

/// Something small and seldom seen that the weaver slips into a cloth, and
/// the app never mentions. One text file each, in a pack's `Details/`:
///
///     rarity: rare
///     where: thread
///     about: A wren asleep on the thread.
///     by: A. Weaver
///
///     .oo+
///     ###.
///
/// Several charts with an empty line between them are a tale, told one to a
/// scene. `places:`, `not-in:` and `dark: yes` are optional.
public struct Detail: Equatable, Sendable {
    /// Lowercase letters, digits and hyphens: the file's name.
    public let id: String
    public let rarity: Rarity
    public let spot: DetailSpot
    /// The kinds of scene it belongs in. Empty means any.
    public let places: Set<Place>
    /// The ids of the stories it would say something wrong in.
    public let keptOutOf: Set<String>
    /// Whether it may come into a scene whose mood is dark.
    public let inTheDark: Bool
    /// What it is and why it is there: for whoever reads the file, and never shown.
    public let about: String
    public let by: String
    public let charts: [DetailChart]
    private var always = false

    public init(id: String, text: String) throws {
        var lines = text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        var header: [String: String] = [:]
        while let line = lines.first {
            lines.removeFirst()
            if line.isEmpty { break }
            guard let colon = line.firstIndex(of: ":") else { throw DetailError.unreadable(line) }
            let word = String(line[..<colon])
            guard ["rarity", "where", "places", "not-in", "dark", "about", "by"].contains(word) else { throw DetailError.unreadable(line) }
            header[word] = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
        }
        func needed(_ word: String) throws -> String {
            guard let value = header[word], !value.isEmpty else { throw DetailError.missing(word) }
            return value
        }
        func list(_ word: String) -> [String] {
            (header[word] ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        let often = try needed("rarity"), place = try needed("where")
        guard let rarity = Rarity(rawValue: often) else { throw DetailError.unreadable("rarity: \(often)") }
        guard let spot = DetailSpot(rawValue: place) else { throw DetailError.unreadable("where: \(place)") }
        places = try Set(list("places").map {
            guard let place = Place(rawValue: $0) else { throw DetailError.unreadable("places: \($0)") }
            return place
        })
        if let dark = header["dark"], !["yes", "no"].contains(dark) { throw DetailError.unreadable("dark: \(dark)") }
        inTheDark = header["dark"] == "yes"
        keptOutOf = Set(list("not-in"))
        about = try needed("about")
        by = try needed("by")
        (self.id, self.rarity, self.spot) = (id, rarity, spot)

        let blocks = lines.split(separator: "", omittingEmptySubsequences: true).map(Array.init)
        guard !blocks.isEmpty else { throw DetailError.missing("chart") }
        charts = try blocks.enumerated().map { n, rows in
            guard let chart = DetailChart(rows: rows) else { throw DetailError.badChart(n + 1) }
            return chart
        }
    }

    /// The same detail, coming every night: for pictures of it, and tests.
    public func everyNight() -> Detail {
        var other = self
        other.always = true
        return other
    }

    /// Its own chance for this cloth. It depends on no other detail, so one
    /// more in the folder changes no night but those it comes on.
    private func chance(_ seed: UInt64) -> UInt64 { hash2(0, 0xDE7A, seed: seed ^ Night.code(id)) }

    /// At most two, the rarest first.
    static func tonight(of details: [Detail], seed: UInt64, story: Story?) -> [Detail] {
        let able = details.filter { d in
            guard d.always || d.chance(seed) % UInt64(d.rarity.oneIn) == 0 else { return false }
            return story.map { !d.keptOutOf.contains($0.id) && !$0.without.contains(d.id) } ?? true
        }
        return Array(able.sorted { ($1.rarity.oneIn, $0.id) < ($0.rarity.oneIn, $1.id) }.prefix(2))
    }
}

/// A detail that comes tonight, and how much of it is woven so far.
struct HiddenDetail: Sendable {
    private let detail: Detail
    private let seed: UInt64
    /// The scene from which each chart is looked for.
    private let due: [Int]
    private var next = 0
    private var last = -1

    /// For the endless loom `scenes` is how many it should be found within.
    init(_ detail: Detail, seed: UInt64, scenes: Int) {
        self.detail = detail
        self.seed = hash2(1, 0xDE7A, seed: seed ^ Night.code(detail.id))
        let count = detail.charts.count
        let step = max(1, scenes / count)
        // Early enough that it can wait a scene or two for room.
        let first = Int(self.seed % UInt64(count == 1 ? max(1, scenes * 2 / 3) : step))
        due = (0..<count).map { first + $0 * step }
    }

    /// The chart that should go into scene `k`, if there is one.
    private func chart(for k: Int, place: Place, mood: Mood) -> DetailChart? {
        guard next < due.count, k >= due[next], k > last, mood != .dark || detail.inTheDark,
              detail.places.isEmpty || detail.places.contains(place) else { return nil }
        return detail.charts[next]
    }

    private mutating func wove(in k: Int) {
        next += 1
        last = k
    }

    /// Weaves the next chart into a scene that is otherwise finished, if this
    /// is the place for it and there is room.
    mutating func join(_ panel: inout Panel, scene k: Int, place: Place, mood: Mood) {
        guard detail.spot != .border, let chart = chart(for: k, place: place, mood: mood) else { return }
        var rng = SeededRandom(seed: hash2(k, 0xDE7B, seed: seed))
        let spots = HiddenDetail.room(for: chart, spot: detail.spot, in: panel)
        guard !spots.isEmpty else { return }
        let (x, y) = spots[rng.int(in: 0...(spots.count - 1))]
        for cy in 0..<chart.height { for cx in 0..<chart.width { if let thread = chart[cx, cy] { panel[x + cx, y + cy] = thread } } }
        wove(in: k)
    }

    /// The same for the border before a scene, or the gap after it, where the
    /// chart stands on a patch of plain ground. `isFree` says whether a patch
    /// would cover nothing that has to show.
    mutating func border(width: Int, height: Int, scene k: Int, place: Place, mood: Mood, isFree: (Range<Int>, Range<Int>) -> Bool) -> BorderPatch? {
        // The first border has the weaver's mark.
        guard detail.spot == .border, k > 0, let chart = chart(for: k, place: place, mood: mood),
              chart.width + 2 <= width, chart.height + 2 <= height else { return nil }
        var rng = SeededRandom(seed: hash2(k, 0xDE7C, seed: seed))
        for _ in 0..<40 {
            // In the middle of the band, anywhere along it.
            let x = width > height ? rng.int(in: 0...(width - chart.width - 2)) : (width - chart.width - 2) / 2
            let y = width > height ? (height - chart.height - 2) / 2 : rng.int(in: 0...(height - chart.height - 2))
            guard isFree(x..<(x + chart.width + 2), y..<(y + chart.height + 2)) else { continue }
            wove(in: k)
            return BorderPatch(chart: chart, x: x, y: y)
        }
        return nil
    }

    /// Every place a chart fits without touching anything.
    static func room(for chart: DetailChart, spot: DetailSpot, in panel: Panel) -> [(Int, Int)] {
        let W = panel.width, H = panel.height, w = chart.width, h = chart.height
        // How many threads of each kind lie above and to the left of a point.
        var drawn = [Int32](repeating: 0, count: (W + 1) * (H + 1)), light = drawn
        for y in 0..<H {
            var rowDrawn: Int32 = 0, rowLight: Int32 = 0
            for x in 0..<W {
                if panel[x, y] != .clay { rowDrawn += 1 }
                if panel[x, y] == .slip { rowLight += 1 }
                let i = (y + 1) * (W + 1) + x + 1
                drawn[i] = drawn[i - W - 1] + rowDrawn
                light[i] = light[i - W - 1] + rowLight
            }
        }
        func count(_ sums: [Int32], _ x: Int, _ y: Int, _ w: Int, _ h: Int) -> Int {
            let x0 = max(0, x), y0 = max(0, y), x1 = min(W, x + w), y1 = min(H, y + h)
            guard x1 > x0, y1 > y0 else { return 0 }
            return Int(sums[y1 * (W + 1) + x1] - sums[y0 * (W + 1) + x1] - sums[y1 * (W + 1) + x0] + sums[y0 * (W + 1) + x0])
        }
        let ground = Composer.groundY
        let rows: [Int]
        switch spot {
        case .ground: rows = [ground - h]
        case .air: rows = Array(stride(from: 3, through: ground - h - 6, by: 1))
        case .thread: rows = Array(stride(from: 2, through: ground - h - 2, by: 1))
        case .underThread: rows = Array(stride(from: 3, through: ground - h - 2, by: 1))
        case .border: rows = []
        }
        var found: [(Int, Int)] = []
        for y in rows where y >= 2 {
            for x in stride(from: 3, through: W - w - 3, by: 1) {
                switch spot {
                case .ground: guard count(drawn, x - 2, y - 2, w + 4, h + 2) == 0 else { continue }
                case .air: guard count(drawn, x - 3, y - 3, w + 6, h + 6) == 0 else { continue }
                // The thread runs straight past, with open ground on its other side.
                case .thread:
                    guard count(light, x, y + h, w, 1) == w, count(drawn, x - 1, y - 2, w + 2, h + 2) == 0,
                          count(drawn, x, y + h + 1, w, 2) == 0 else { continue }
                case .underThread:
                    guard count(light, x, y - 1, w, 1) == w, count(drawn, x - 1, y, w + 2, h + 2) == 0,
                          count(drawn, x, y - 3, w, 2) == 0 else { continue }
                case .border: continue
                }
                found.append((x, y))
            }
        }
        return found
    }
}

/// A detail set into a border: its chart on a patch one thread wider all round.
struct BorderPatch: Sendable {
    let chart: DetailChart
    let x: Int, y: Int

    subscript(px: Int, py: Int) -> ThreadColor? {
        guard px >= x, px < x + chart.width + 2, py >= y, py < y + chart.height + 2 else { return nil }
        return chart[px - x - 1, py - y - 1] ?? .clay
    }
}
