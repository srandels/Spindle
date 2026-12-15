import LoomKit
import XCTest
@testable import NorsePack

/// The serpent that frames the cloth: one body from the first scene to the last.
final class SerpentTests: XCTestCase {
    private let serpent = Serpent()

    private func stretch(_ layout: Layout, mood: Mood = .calm, scene: Int = 2, story: String? = "sif", after: Bool = false,
                         closes: Bool = false, seed: UInt64 = 11) -> Stretch {
        Stretch(layout: layout, scene: scene, mood: mood, previousMood: .calm, seed: seed, afterStory: story == nil || after || closes,
                closesStory: closes, threadIn: 40, threadOut: 60, story: story, names: [])
    }

    private func count(_ panel: Panel, _ color: ThreadColor) -> Int {
        var n = 0
        for y in 0..<panel.height { for x in 0..<panel.width where panel[x, y] == color { n += 1 } }
        return n
    }

    /// In every mood, on both layouts: the body is in the crossing and along
    /// both edges, the scene's own ground is left mostly bare, and asking
    /// twice gives the same cloth.
    func testEveryMoodOnBothLayouts() throws {
        for layout in [Layout.hanging, .frieze] {
            for mood in Mood.allCases {
                for scene in [0, 2] {
                    let s = stretch(layout, mood: mood, scene: scene), what = "\(layout) \(mood) \(scene)"
                    let cross = try XCTUnwrap(serpent.crossing(s), what), back = try XCTUnwrap(serpent.backdrop(s), what)
                    XCTAssertGreaterThan(count(cross, .red) + count(cross, .glaze), 40, what)
                    XCTAssertGreaterThan(count(back, .clay), back.width * back.height * 8 / 10, what)
                    XCTAssertEqual(cross, serpent.crossing(s), what)
                    XCTAssertEqual(back, serpent.backdrop(s), what)
                    let along = layout == .hanging ? 152 : 236, deep = layout == .hanging ? 8 : 25
                    for side in [EdgeSide.leading, .trailing] {
                        var body = 0
                        for j in 0..<along {
                            let threads = try XCTUnwrap(serpent.edge(s, side: side, at: j, count: deep), what)
                            XCTAssertEqual(threads.count, deep, what)
                            body += threads.filter { $0 != .clay }.count
                        }
                        XCTAssertGreaterThan(body, along, "\(what) \(side)")
                    }
                }
            }
        }
    }

    /// A wilder mood knots the body more often.
    func testStormKnotsMoreThanCalm() {
        XCTAssertLessThan(SerpentDrawing.knees(.calm).count, SerpentDrawing.knees(.wonder).count)
        XCTAssertLessThan(SerpentDrawing.knees(.wonder).count, SerpentDrawing.knees(.storm).count)
        XCTAssertLessThan(SerpentDrawing.knees(.storm).count, SerpentDrawing.knees(.dark).count)
        for seed in 0..<60 as Range<UInt64> {
            let hide = Hide(seed: seed), knots = [Mood.calm, .wonder, .storm, .dark].map { hide.knees($0) }
            for (quiet, wild) in zip(knots, knots.dropFirst()) { XCTAssertLessThan(quiet.count, wild.count, "night \(seed)") }
            for k in knots {
                XCTAssertEqual(k.count % 2, 1, "each half leaves by the other side")
                XCTAssertEqual(k, k.sorted())
            }
        }
        for layout in [Layout.hanging, .frieze] {
            XCTAssertNotEqual(serpent.crossing(stretch(layout, mood: .calm)), serpent.crossing(stretch(layout, mood: .storm)))
        }
    }

    /// Where the story ends the serpent takes its own tail: a head, with its
    /// eye, where there was only body before.
    func testTheStoryClosesWithTheHead() throws {
        for layout in [Layout.hanging, .frieze] {
            let open = stretch(layout), closing = stretch(layout, closes: true)
            XCTAssertNotEqual(serpent.crossing(open), serpent.crossing(closing))
            func whole(_ s: Stretch) -> Panel { layout == .hanging ? SerpentDrawing.hanging(s) : SerpentDrawing.frieze(s) }
            XCTAssertGreaterThan(count(whole(closing), .glaze), 0)
            XCTAssertNotEqual(whole(open), whole(closing))
        }
    }

    /// After the story there is no serpent: a quiet cord in two wools runs
    /// along the edges instead. The endless loom has no end, so there the
    /// serpent runs on.
    func testAfterTheStoryTheEdgeIsACord() throws {
        for layout in [Layout.hanging, .frieze] {
            let body = try XCTUnwrap(serpent.crossing(stretch(layout)))
            let cross = try XCTUnwrap(serpent.crossing(stretch(layout, after: true)))
            XCTAssertLessThan(count(cross, .red) + count(cross, .glaze), count(body, .red) + count(body, .glaze))
            XCTAssertEqual(count(cross, .slip), 0, "the cord is in two wools")
            let edge = try XCTUnwrap(serpent.edge(stretch(layout, after: true), side: .leading, at: 60, count: layout == .hanging ? 8 : 25))
            XCTAssertTrue(edge.contains(.clay))
            let loom = try XCTUnwrap(serpent.crossing(stretch(layout, story: nil)))
            XCTAssertGreaterThan(count(loom, .red) + count(loom, .glaze), count(cross, .red) + count(cross, .glaze))
        }
    }

    /// Each of the heads takes the tail, and each of the cords runs on from
    /// there, the same way all night.
    func testEveryHeadAndCordClosesAStory() throws {
        for layout in [Layout.hanging, .frieze] {
            for head in Hide.Head.allCases {
                let seed = try XCTUnwrap((0..<200 as Range<UInt64>).first { Hide(seed: $0).head == head })
                let open = try XCTUnwrap(serpent.crossing(stretch(layout, seed: seed))), closing = try XCTUnwrap(serpent.crossing(stretch(layout, closes: true, seed: seed)))
                XCTAssertNotEqual(open, closing, "\(head)")
                XCTAssertEqual(closing, serpent.crossing(stretch(layout, closes: true, seed: seed)), "\(head)")
            }
            for cord in Hide.Cord.allCases {
                let seed = try XCTUnwrap((0..<200 as Range<UInt64>).first { Hide(seed: $0).cord == cord })
                let after = stretch(layout, after: true, seed: seed)
                let edge = try (60..<84).flatMap { try XCTUnwrap(serpent.edge(after, side: .leading, at: $0, count: layout == .hanging ? 8 : 25)) }
                XCTAssertEqual(Set(edge), [.clay, .glaze, .red], "\(cord)")
            }
        }
    }

    /// The small marks between the figures: plainer in the dark, and never
    /// the same field for two seeds.
    func testFillerMarks() throws {
        let dark = try XCTUnwrap(serpent.backdrop(stretch(.hanging, mood: .dark)))
        let wonder = try XCTUnwrap(serpent.backdrop(stretch(.hanging, mood: .wonder)))
        XCTAssertLessThan(count(dark, .red), count(wonder, .red))
        XCTAssertGreaterThan(count(dark, .glaze), 0)
        XCTAssertNotEqual(serpent.backdrop(stretch(.hanging, mood: .wonder, seed: 1)), serpent.backdrop(stretch(.hanging, mood: .wonder, seed: 2)))
    }

    /// No two of these nights are in the same serpent, and it keeps its skin,
    /// coils and marks all night.
    func testEveryNightHasItsOwnSerpent() throws {
        var seen: [Panel] = []
        for seed in 0..<24 as Range<UInt64> {
            let cross = try XCTUnwrap(serpent.crossing(stretch(.hanging, seed: seed)))
            XCTAssertFalse(seen.contains(cross), "night \(seed)")
            XCTAssertEqual(cross, serpent.crossing(stretch(.hanging, scene: 5, seed: seed)), "night \(seed)")
            seen.append(cross)
        }
    }

    /// The weaver's mark is in the first border, whole, where the running
    /// thread does not cross it.
    func testTheFirstBorderHoldsTheWeaversMark() throws {
        for seed in 0..<8 as Range<UInt64> {
            for thread in [60, 112, 190] {
                let s = Stretch(layout: .hanging, scene: 0, mood: .calm, previousMood: .calm, seed: seed, afterStory: false, closesStory: false,
                                threadIn: thread, threadOut: 60, story: "sif", names: [])
                let cross = try XCTUnwrap(serpent.crossing(s)), mark = Hide.mark(seed: seed), x0 = Int(SerpentDrawing.markMiddle(s, from: 0)) - 7
                XCTAssertFalse((x0 - 4...x0 + 18).contains(thread))
                for y in 0..<15 { for x in 0..<15 where mark.isSet(x: x, y: y) { XCTAssertNotEqual(cross[x0 + x, 8 + y], .clay, "night \(seed)") } }
            }
        }
    }

    /// A mark is never a cross in a ring, a spoked wheel or one large cross,
    /// and the next seed's is another.
    func testTheWeaversMarkIsNoOtherSign() throws {
        func chart(_ f: (Int, Int) -> Bool) throws -> Motif {
            try Motif(name: "sign", chart: (-7...7).map { y in String((-7...7).map { x in f(x, y) ? "#" : "." }) }.joined(separator: "\n"))
        }
        func ring(_ x: Int, _ y: Int) -> Bool { (34...52).contains(x * x + y * y) }
        XCTAssertTrue(Hide.looksLikeASign(try chart { ring($0, $1) || $0 == 0 || $1 == 0 }), "a sun cross")
        XCTAssertTrue(Hide.looksLikeASign(try chart { ring($0, $1) || $0 == $1 || $0 == -$1 || $0 == 0 || $1 == 0 }), "a wheel")
        XCTAssertTrue(Hide.looksLikeASign(try chart { x, y in abs(x) <= 1 || abs(y) <= 1 }), "a cross")
        XCTAssertTrue(Hide.looksLikeASign(try chart { x, y in min(abs(x), abs(y)) * 2 <= max(abs(x), abs(y)) }), "a flared cross")
        XCTAssertFalse(Hide.looksLikeASign(try chart { abs($0) == abs($1) || abs(abs($0) - 5) + abs(abs($1) - 5) == 2 }), "four lozenges on a slanting cross")
        for seed in 0..<200 as Range<UInt64> {
            XCTAssertFalse(Hide.looksLikeASign(Hide.mark(seed: seed)))
            XCTAssertNotEqual(Hide.mark(seed: seed), Hide.mark(seed: seed + 1))
        }
    }

    func testWholeNumbersRoundDown() {
        XCTAssertEqual(floorDiv(-1, 30), -1)
        XCTAssertEqual(floorDiv(31, 30), 1)
        XCTAssertEqual(mod(-1, 30), 29)
    }

    /// Several single runes are hate signs now, and a small plant drawn as a
    /// bare stem with arms is one of them. No mark may be one, or
    /// within a thread of one, either way up.
    func testNoSmallMarkIsARune() {
        let runes = [
            "y": ["#...#|.#.#.|..#..|..#..", "#...#|#...#|.#.#.|..#..|..#.."],
            "man or yr": ["#.#.#|.###.|..#..|..#..", "#.#.#|#.#.#|.###.|..#..|..#.."],
            "tyr": ["..#..|.###.|#.#.#|..#..|..#..", "..#..|.###.|#####|..#.."],
            "odal": ["..#..|.#.#.|#...#|.#.#.|..#..|.#.#.|#...#"],
        ].mapValues { $0.map { $0.split(separator: "|").map(Array.init) } }
        for (family, charts) in Hide.charts {
            for (i, chart) in charts.enumerated() {
                for (rune, shapes) in runes {
                    for shape in shapes {
                        for turned in [shape, shape.reversed()] {
                            XCTAssertGreaterThan(least(turned, in: chart), 1, "\(family) \(i) looks like \(rune)")
                        }
                    }
                }
            }
        }
    }

    /// The fewest threads to change for `shape` to be all there is in some
    /// stretch of whole rows of `chart`.
    private func least(_ shape: [[Character]], in chart: [[Character]]) -> Int {
        guard chart.count >= shape.count, chart[0].count == shape[0].count else { return .max }
        return (0...chart.count - shape.count).map { top in
            shape.indices.reduce(0) { sum, y in
                sum + shape[y].indices.filter { (shape[y][$0] == ".") != (chart[top + y][$0] == ".") }.count
            }
        }.min() ?? .max
    }
}
