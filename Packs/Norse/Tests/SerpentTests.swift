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
                    XCTAssertGreaterThan(count(cross, .red), 20, what)
                    XCTAssertGreaterThan(count(back, .clay), back.width * back.height * 8 / 10, what)
                    XCTAssertEqual(cross, serpent.crossing(s), what)
                    XCTAssertEqual(back, serpent.backdrop(s), what)
                    let along = layout == .hanging ? 152 : 236, deep = layout == .hanging ? 8 : 25
                    for side in [EdgeSide.leading, .trailing] {
                        var red = 0
                        for j in 0..<along {
                            let threads = try XCTUnwrap(serpent.edge(s, side: side, at: j, count: deep), what)
                            XCTAssertEqual(threads.count, deep, what)
                            red += threads.filter { $0 == .red }.count
                        }
                        XCTAssertGreaterThan(red, along / 2, "\(what) \(side)")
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
            XCTAssertEqual(count(cross, .slip), 0, "the pellets belong to the serpent")
            let edge = try XCTUnwrap(serpent.edge(stretch(layout, after: true), side: .leading, at: 60, count: layout == .hanging ? 8 : 25))
            XCTAssertTrue(edge.contains(.clay))
            let loom = try XCTUnwrap(serpent.crossing(stretch(layout, story: nil)))
            XCTAssertGreaterThan(count(loom, .slip), 0)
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

    func testWholeNumbersRoundDown() {
        XCTAssertEqual(floorDiv(-1, 30), -1)
        XCTAssertEqual(floorDiv(31, 30), 1)
        XCTAssertEqual(mod(-1, 30), 29)
    }
}
