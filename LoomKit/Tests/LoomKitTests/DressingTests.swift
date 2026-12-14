import XCTest
@testable import LoomKit

/// A dressing with fixed answers, to see where the weaver puts them.
private struct Plain: Dressing {
    var crossingColour: (@Sendable (Stretch) -> ThreadColor)?
    var backdropColour: ThreadColor?
    var edgeThreads: (@Sendable (Int) -> [ThreadColor])?
    var wrongSizes = false

    func crossing(_ s: Stretch) -> Panel? {
        guard let crossingColour else { return nil }
        if wrongSizes { return Panel(width: 10, height: 10, fill: .red) }
        return s.layout == .hanging
            ? Panel(width: 224, height: 24, fill: crossingColour(s))
            : Panel(width: 12, height: 128, fill: crossingColour(s))
    }

    func backdrop(_ s: Stretch) -> Panel? {
        guard let backdropColour else { return nil }
        return wrongSizes ? Panel(width: 10, height: 10, fill: .red) : Panel(width: 224, height: 128, fill: backdropColour)
    }

    func edge(_ s: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? {
        guard let edgeThreads else { return nil }
        return wrongSizes ? [.red, .red, .red] : edgeThreads(count)
    }
}

/// A dressing that asks for nothing.
private struct Silent: Dressing {}

final class DressingTests: XCTestCase {
    private let story = try! Story(id: "t", markup: """
        title: Short

        [[scene: walker stand | wall]]
        [[mood:calm]]
        one two three four five six seven eight
        [[scene: shepherd reach yarn | walker stand]]
        nine ten eleven twelve
        [[scene: walker grapple | shepherd grapple]]
        [[mood:storm]]
        thirteen fourteen fifteen sixteen seventeen
        [[scene: hare | comet]]
        eighteen nineteen twenty
        """, cast: TestCast())

    private func style(_ dressing: (any Dressing)?, marks: Bool = true, ornaments: MotifLibrary? = nil) -> Style {
        let t = Style.test
        return Style(id: "dressed", palette: t.palette, ornaments: ornaments ?? t.ornaments, friezeBands: t.friezeBands,
                     registerBorder: t.registerBorder, selvedge: t.selvedge,
                     meanders: [.calm: t.meander(for: .calm)], rayTiles: [.calm: t.rays(for: .calm)],
                     scattersVaseMarks: marks, dressing: dressing)
    }

    private func weave(_ style: Style, _ layout: Layout, story: Story? = nil, calm: [String] = TestCast.calm) -> Weaver {
        Weaver.weave(story: story ?? self.story, seed: 5, style: style, cast: TestCast(), calmCast: calm, layout: layout)
    }

    private func loom(_ style: Style, _ layout: Layout, scenes: Int, calm: [String] = TestCast.calm) -> Weaver {
        var w = Weaver(seed: 5, style: style, cast: TestCast(), calmCast: calm, layout: layout, story: nil)
        for _ in 0..<(scenes * layout.picksPerScene) { w.tick() }
        return w
    }

    /// The field threads of a frieze: rows 18..<146 in the test style.
    private let fieldRows = 18..<146

    func testAStyleThatDeclinesIsWovenAsBefore() {
        for layout in [Layout.hanging, .frieze] {
            let plain = weave(style(nil), layout), silent = weave(style(Silent()), layout)
            XCTAssertEqual(plain.cloth, silent.cloth)
            XCTAssertEqual(plain.scenes, silent.scenes)
        }
    }

    func testTheCrossingIsWoven() {
        let dressed = style(Plain(crossingColour: { _ in .red }))
        let plain = weave(style(nil), .hanging), w = weave(dressed, .hanging)
        // What the plain cloth shows in a border that its bands would not: the thread, or an overhang.
        for k in 0..<4 {
            for j in 0..<24 {
                let p = k * 152 + j
                var reds = 0
                for x in 8..<232 {
                    let c = w.cloth.color(pick: p, at: x)
                    if c == .red { reds += 1 } else {
                        XCTAssertEqual(c, plain.cloth.color(pick: p, at: x), "pick \(p) thread \(x)")
                    }
                }
                XCTAssertGreaterThan(reds, 150, "pick \(p)")
                for x in (0..<8).map({ $0 }) + (232..<240).map({ $0 }) {
                    XCTAssertEqual(w.cloth.color(pick: p, at: x), plain.cloth.color(pick: p, at: x))
                }
            }
            // The scene itself is untouched.
            for j in 24..<152 where j % 16 == 0 {
                let p = k * 152 + j
                for x in 0..<240 { XCTAssertEqual(w.cloth.color(pick: p, at: x), plain.cloth.color(pick: p, at: x)) }
            }
        }

        let pf = weave(style(nil), .frieze), f = weave(dressed, .frieze)
        for k in 0..<4 {
            for j in 224..<236 {
                let p = k * 236 + j
                var slips = 0
                for y in fieldRows {
                    let c = f.cloth.color(pick: p, at: y)
                    if c == .slip { slips += 1; XCTAssertEqual(pf.cloth.color(pick: p, at: y), .slip) } else { XCTAssertEqual(c, .red, "pick \(p) thread \(y)") }
                }
                XCTAssertLessThanOrEqual(slips, 1)
                for y in 0..<178 where !fieldRows.contains(y) { XCTAssertEqual(f.cloth.color(pick: p, at: y), pf.cloth.color(pick: p, at: y)) }
            }
        }
    }

    func testTheEdgesAreWoven() {
        let dressed = style(Plain(edgeThreads: { [ThreadColor](repeating: .slip, count: $0) }))
        let plain = weave(style(nil), .hanging), w = weave(dressed, .hanging)
        for p in 0..<w.cloth.endPick {
            for x in 0..<240 {
                if x < 8 || x >= 232 { XCTAssertEqual(w.cloth.color(pick: p, at: x), .slip) }
                else if p % 37 == 0 { XCTAssertEqual(w.cloth.color(pick: p, at: x), plain.cloth.color(pick: p, at: x)) }
            }
        }
        let pf = weave(style(nil), .frieze), f = weave(dressed, .frieze)
        for p in 0..<f.cloth.endPick {
            for y in 0..<178 {
                if !fieldRows.contains(y) { XCTAssertEqual(f.cloth.color(pick: p, at: y), .slip) }
                else if p % 37 == 0 { XCTAssertEqual(f.cloth.color(pick: p, at: y), pf.cloth.color(pick: p, at: y)) }
            }
        }
    }

    func testEdgesRunOuterEdgeFirst() {
        let dressed = style(Plain(edgeThreads: { [.red] + [ThreadColor](repeating: .clay, count: $0 - 1) }))
        let w = weave(dressed, .hanging)
        XCTAssertEqual((0..<240).filter { w.cloth.color(pick: 60, at: $0) == .red && ($0 < 8 || $0 >= 232) }, [0, 239])
        let f = weave(dressed, .frieze)
        XCTAssertEqual((0..<178).filter { f.cloth.color(pick: 60, at: $0) == .red && !fieldRows.contains($0) }, [0, 177])
    }

    func testTheEdgeIsToldWhichPickAndHowMany() {
        struct Counting: Dressing {
            func edge(_ s: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? {
                [ThreadColor](repeating: j % 2 == 0 ? .red : .slip, count: count)
            }
        }
        let w = weave(style(Counting()), .hanging)
        XCTAssertEqual(w.cloth.color(pick: 152, at: 0), .red)
        XCTAssertEqual(w.cloth.color(pick: 153, at: 239), .slip)
        let f = weave(style(Counting()), .frieze)
        XCTAssertEqual(f.cloth.color(pick: 236, at: 0), .red)
        XCTAssertEqual(f.cloth.color(pick: 237, at: 177), .slip)
        XCTAssertEqual(f.cloth.color(pick: 237, at: 17), .slip)
        XCTAssertEqual(f.cloth.color(pick: 237, at: 146), .slip)
    }

    func testTheBackdropLiesBehindTheFigures() {
        for layout in [Layout.hanging, .frieze] {
            let plain = weave(style(nil), layout), w = weave(style(Plain(backdropColour: .slip)), layout)
            XCTAssertEqual(plain.scenes, w.scenes)
            var ground = 0, covered = 0
            for p in 0..<w.cloth.endPick {
                for x in 0..<layout.across {
                    let before = plain.cloth.color(pick: p, at: x), after = w.cloth.color(pick: p, at: x)
                    if before != .clay { XCTAssertEqual(after, before, "pick \(p) thread \(x)") }
                    else if after != .clay { XCTAssertEqual(after, .slip); covered += 1 }
                    if before == .clay { ground += 1 }
                }
            }
            XCTAssertGreaterThan(covered * 2, ground, "\(layout)")
        }
    }

    func testTheBackdropStaysInsideTheScene() {
        let plain = weave(style(nil), .hanging), w = weave(style(Plain(backdropColour: .slip)), .hanging)
        for k in 0..<4 { for j in 0..<24 { for x in 0..<240 {
            XCTAssertEqual(w.cloth.color(pick: k * 152 + j, at: x), plain.cloth.color(pick: k * 152 + j, at: x))
        } } }
    }

    private let telling = Plain(crossingColour: { $0.closesStory ? .red : ($0.afterStory ? .glaze : .slip) })

    /// The colour that fills most of a crossing.
    private func crossing(_ w: Weaver, scene k: Int) -> ThreadColor {
        var tally: [ThreadColor: Int] = [:]
        if w.layout == .hanging {
            for x in 8..<232 { tally[w.cloth.color(pick: k * 152 + 12, at: x), default: 0] += 1 }
        } else {
            for y in fieldRows { tally[w.cloth.color(pick: k * 236 + 230, at: y), default: 0] += 1 }
        }
        return tally.max { $0.value < $1.value }!.key
    }

    func testTheDressingIsToldWhereTheStoryEnds() {
        for layout in [Layout.hanging, .frieze] {
            var w = weave(style(telling), layout)
            w.carryOnEndlessly()
            for _ in 0..<(2 * layout.picksPerScene) { w.tick() }
            let seen = (0..<6).map { crossing(w, scene: $0) }
            XCTAssertEqual(seen, layout == .hanging ? [.slip, .slip, .slip, .slip, .red, .glaze] : [.slip, .slip, .slip, .red, .glaze, .glaze], "\(layout)")
        }
    }

    func testTheEndlessLoomNeverCloses() {
        for layout in [Layout.hanging, .frieze] {
            let w = loom(style(telling), layout, scenes: 3)
            XCTAssertEqual((0..<3).map { crossing(w, scene: $0) }, [.glaze, .glaze, .glaze])
        }
    }

    func testTheDressingIsToldTheMoods() {
        let moods = Plain(crossingColour: { s in
            if s.previousMood == .calm && s.mood == .storm { return .red }
            return s.mood == .storm ? .glaze : .slip
        })
        for layout in [Layout.hanging, .frieze] {
            let w = weave(style(moods), layout)
            XCTAssertEqual((0..<4).map { crossing(w, scene: $0) }, [.slip, .slip, .red, .glaze], "\(layout)")
        }
    }

    func testTheDressingIsToldTheSceneTheSeedAndTheThread() {
        struct Checking: Dressing {
            func crossing(_ s: Stretch) -> Panel? {
                let ok = s.seed == 5 && s.threadIn >= 0 && s.threadOut >= 0
                let size = s.layout == .hanging ? (224, 24) : (12, 128)
                return Panel(width: size.0, height: size.1, fill: ok ? (s.scene % 2 == 0 ? .red : .glaze) : .clay)
            }
        }
        for layout in [Layout.hanging, .frieze] {
            let w = weave(style(Checking()), layout)
            XCTAssertEqual((0..<4).map { crossing(w, scene: $0) }, [.red, .glaze, .red, .glaze], "\(layout)")
        }
    }

    func testTheDressingIsToldTheStoryAndWhoIsInTheScene() {
        struct Checking: Dressing {
            func crossing(_ s: Stretch) -> Panel? {
                let expected: [[String]] = [["walker", "wall"], ["shepherd", "walker"], ["walker", "shepherd"], ["hare", "comet"]]
                let ok = s.story == "t" && s.scene < expected.count && s.names == expected[s.scene]
                let size = Stretch.crossingSize(s.layout)
                return Panel(width: size.width, height: size.height, fill: ok ? .red : .clay)
            }
        }
        for layout in [Layout.hanging, .frieze] {
            let w = weave(style(Checking()), layout)
            XCTAssertEqual((0..<4).map { crossing(w, scene: $0) }, [.red, .red, .red, .red], "\(layout)")
        }
    }

    func testAClothWithNoStoryNamesNone() {
        struct Checking: Dressing {
            func crossing(_ s: Stretch) -> Panel? {
                let size = Stretch.crossingSize(s.layout)
                return Panel(width: size.width, height: size.height, fill: s.story == nil ? .red : .clay)
            }
        }
        let w = loom(style(Checking()), .hanging, scenes: 2)
        XCTAssertEqual(crossing(w, scene: 0), .red)
    }

    func testAnswersOfTheWrongSizeAreIgnored() {
        let wrong = Plain(crossingColour: { _ in .red }, backdropColour: .red, edgeThreads: { _ in [] }, wrongSizes: true)
        for layout in [Layout.hanging, .frieze] {
            XCTAssertEqual(weave(style(wrong), layout).cloth, weave(style(nil), layout).cloth, "\(layout)")
        }
    }

    private let everything = Plain(crossingColour: { $0.mood == .storm ? .red : .glaze }, backdropColour: .slip,
                                   edgeThreads: { [.red] + [ThreadColor](repeating: .slip, count: $0 - 1) })

    func testTurningAndTakingUpADressedCloth() {
        let dressed = style(everything)
        let hanging = weave(dressed, .hanging), frieze = weave(dressed, .frieze)
        XCTAssertEqual(hanging.turned(to: .frieze).cloth, frieze.cloth)
        XCTAssertEqual(frieze.turned(to: .hanging).cloth, hanging.cloth)
        var fresh = Weaver(seed: 5, style: dressed, cast: TestCast(), calmCast: TestCast.calm, layout: .hanging, story: story)
        XCTAssertTrue(fresh.takeUp(hanging.cloth, scenes: hanging.scenes))
        XCTAssertEqual(fresh.cloth, hanging.cloth)
    }

    func testLettingOldClothGoKeepsTheDressingInStep() {
        let dressed = style(everything)
        let whole = weave(dressed, .hanging)
        var short = Weaver(seed: 5, style: dressed, cast: TestCast(), calmCast: TestCast.calm, layout: .hanging, story: story)
        short.maxPicks = 200
        short.advance(throughWord: story.words.count - 1)
        XCTAssertEqual(short.cloth.endPick, whole.cloth.endPick)
        XCTAssertEqual(short.cloth.endPick - short.cloth.firstPick, 200)
        for p in short.cloth.firstPick..<short.cloth.endPick {
            for x in 0..<240 { XCTAssertEqual(short.cloth.color(pick: p, at: x), whole.cloth.color(pick: p, at: x)) }
        }
    }

    func testAStyleCanRefuseTheVaseMarks() throws {
        let bare = style(nil, marks: false, ornaments: try MotifLibrary(charts: [:]))
        let w = loom(bare, .hanging, scenes: 3, calm: [])
        var reds = 0, glaze = 0
        for k in 0..<3 { for j in 24..<152 { for x in 8..<232 {
            let c = w.cloth.color(pick: k * 152 + j, at: x)
            if c == .red { reds += 1 }
            if c == .glaze { glaze += 1 }
        } } }
        XCTAssertEqual(glaze, 0)
        XCTAssertLessThanOrEqual(reds, 1, "only the kept mistake")
        // With the marks, the same loom scatters them.
        let marked = loom(style(nil, marks: true, ornaments: try MotifLibrary(charts: [:])), .hanging, scenes: 3, calm: [])
        var seen = 0
        for k in 0..<3 { for j in 24..<152 { for x in 8..<232 where marked.cloth.color(pick: k * 152 + j, at: x) == .glaze { seen += 1 } } }
        XCTAssertGreaterThan(seen, 0)
    }
}
