import XCTest
@testable import LoomKit

final class WeaverTests: XCTestCase {
    private let style = try! Style.greekBlackFigure()
    private let story = try! Story(id: "t", markup: """
        title: Short

        [[scene: theseus stand | ship]]
        [[mood:calm]]
        one two three four five six seven eight
        [[scene: ariadne reach thread | theseus stand]]
        nine ten eleven [[mood:storm]] twelve
        [[scene: theseus grapple | minotaur grapple]]
        thirteen fourteen fifteen sixteen seventeen
        [[scene: owl | moon]]
        eighteen nineteen twenty
        """, cast: GreekCast())

    private func picks(_ w: Weaver) -> [[ThreadColor]] {
        (w.cloth.firstPick..<w.cloth.endPick).map { p in (0..<w.layout.across).map { w.cloth.color(pick: p, at: $0) } }
    }

    func testDeterministic() {
        for layout in [Layout.hanging, .frieze] {
            let a = Weaver.weave(story: story, seed: 5, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout)
            let b = Weaver.weave(story: story, seed: 5, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout)
            XCTAssertEqual(a.cloth, b.cloth)
            XCTAssertEqual(a.scenes, b.scenes)
            XCTAssertEqual(a.cloth.endPick, 4 * layout.picksPerScene)
            XCTAssertEqual(a.scenes.count, 4)
        }
    }

    func testDifferentSeedsDiffer() {
        let a = Weaver.weave(story: story, seed: 5, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        let b = Weaver.weave(story: story, seed: 6, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        XCTAssertNotEqual(a.cloth, b.cloth)
        XCTAssertNotEqual(a.scenes, b.scenes)
    }

    func testAcrossMatchesLayout() {
        XCTAssertEqual(Weaver(seed: 1, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story).cloth.across, 240)
        XCTAssertEqual(Weaver(seed: 1, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .frieze, story: nil).cloth.across, 178)
    }

    func testTargetPickEndsSceneOnItsLastWord() {
        let w = Weaver(seed: 1, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
        XCTAssertEqual(w.targetPick(throughWord: -1), 0)
        XCTAssertEqual(w.targetPick(throughWord: 0), 152 / 8)
        XCTAssertEqual(w.targetPick(throughWord: 3), 152 * 4 / 8)
        XCTAssertEqual(w.targetPick(throughWord: 7), 152)
        XCTAssertEqual(w.targetPick(throughWord: 8), 152 + 152 / 4)
        XCTAssertEqual(w.targetPick(throughWord: 11), 304)
        XCTAssertEqual(w.targetPick(throughWord: 19), 608)
        XCTAssertEqual(w.targetPick(throughWord: 5000), 608)
    }

    func testAdvanceIsMonotonic() {
        var w = Weaver(seed: 1, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
        w.advance(throughWord: 9)
        let end = w.cloth.endPick
        let before = picks(w)
        w.advance(throughWord: 2)
        XCTAssertEqual(w.cloth.endPick, end)
        w.advance(throughWord: 12)
        XCTAssertGreaterThan(w.cloth.endPick, end)
        XCTAssertEqual(Array(picks(w).prefix(end)), before)
    }

    func testSkippingAheadEqualsStepping() {
        for layout in [Layout.hanging, .frieze] {
            var stepped = Weaver(seed: 9, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout, story: story)
            for i in 0..<20 { stepped.advance(throughWord: i) }
            var skipped = Weaver(seed: 9, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout, story: story)
            skipped.advance(throughWord: 6)
            skipped.advance(throughWord: 19)
            XCTAssertEqual(stepped.cloth, skipped.cloth)
            XCTAssertEqual(stepped.scenes, skipped.scenes)
        }
    }

    func testWeaveStoryMatchesIncremental() {
        var w = Weaver(seed: 4, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
        w.advance(throughWord: 19)
        XCTAssertEqual(w.cloth, Weaver.weave(story: story, seed: 4, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging).cloth)
    }

    func testHangingSelvedgeOnEveryPick() {
        let w = Weaver.weave(story: story, seed: 2, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        for row in picks(w) {
            XCTAssertEqual(Array(row[0..<3]), [.glaze, .glaze, .glaze])
            XCTAssertEqual(Array(row[237..<240]), [.glaze, .glaze, .glaze])
            XCTAssertEqual(Array(row[0..<8]), Array(row[232..<240].reversed()))
        }
    }

    func testHangingBorderHasMeander() {
        let w = Weaver.weave(story: story, seed: 2, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        let all = picks(w)
        for scene in 0..<4 {
            let tile = style.meander(for: scene == 2 || scene == 3 ? .storm : .calm)
            for r in 0..<14 {
                let row = all[scene * 152 + 4 + r]
                for x in 60..<180 where row[8 + x] != .slip {
                    XCTAssertEqual(row[8 + x], tile.isSet(x: x % tile.width, y: r) ? .glaze : .clay, "scene \(scene) row \(r) x \(x)")
                }
            }
        }
    }

    func testFriezeBandsOnEveryPick() {
        let w = Weaver.weave(story: story, seed: 2, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .frieze)
        for column in picks(w) {
            XCTAssertEqual(Array(column[0..<3]), [.glaze, .glaze, .glaze])
            XCTAssertEqual(column[21], .red)
            XCTAssertEqual(column[150], .red)
            XCTAssertEqual(Array(column[172..<178]), [ThreadColor](repeating: .glaze, count: 6))
        }
    }

    func testThreadRunsUnbrokenThroughTheWholeCloth() {
        for layout in [Layout.hanging, .frieze] {
            let w = Weaver.weave(story: story, seed: 3, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout)
            let all = picks(w)
            // Flood through slip from the first pick; it must reach the last.
            var seen = Set<Int>()
            var queue: [(Int, Int)] = []
            let across = layout.across
            let field = layout == .hanging ? 8..<232 : 22..<150
            for a in field where all[0][a] == .slip { queue.append((0, a)); seen.insert(a) }
            XCTAssertEqual(queue.count, 1, "\(layout)")
            var reachedEnd = false
            while let (p, a) = queue.popLast() {
                if p == all.count - 1 { reachedEnd = true; break }
                for (np, na) in [(p + 1, a), (p - 1, a), (p, a + 1), (p, a - 1)]
                where np >= 0 && np < all.count && na >= 0 && na < across && all[np][na] == .slip {
                    if seen.insert(np * across + na).inserted { queue.append((np, na)) }
                }
            }
            XCTAssertTrue(reachedEnd, "\(layout)")
        }
    }

    func testRegionsAreInClothCoordinates() {
        for layout in [Layout.hanging, .frieze] {
            let w = Weaver.weave(story: story, seed: 2, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout)
            XCTAssertEqual(w.scenes.map(\.index), [0, 1, 2, 3])
            XCTAssertEqual(w.scenes.map(\.firstWord), [0, 8, 12, 17])
            XCTAssertEqual(w.scenes.map(\.wordCount), [8, 4, 5, 3])
            for scene in w.scenes {
                XCTAssertEqual(scene.picks, (scene.index * layout.picksPerScene)..<((scene.index + 1) * layout.picksPerScene))
                XCTAssertFalse(scene.regions.isEmpty)
                for r in scene.regions {
                    if layout == .hanging {
                        XCTAssertGreaterThanOrEqual(r.y, scene.picks.lowerBound + 24 - 6)
                        XCTAssertLessThanOrEqual(r.y + r.height, scene.picks.upperBound)
                        XCTAssertGreaterThanOrEqual(r.x, 8)
                        XCTAssertLessThanOrEqual(r.x + r.width, 232)
                    } else {
                        XCTAssertGreaterThanOrEqual(r.x, scene.picks.lowerBound)
                        XCTAssertLessThanOrEqual(r.x + r.width, scene.picks.lowerBound + 224)
                        XCTAssertGreaterThanOrEqual(r.y, 22)
                        XCTAssertLessThanOrEqual(r.y + r.height, 150)
                    }
                }
            }
        }
    }

    func testExactlyOneMistakeInWholeStory() {
        var chosen = Set<Int>()
        for seed in 0..<24 {
            let w = Weaver(seed: UInt64(seed), style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
            XCTAssertTrue((0..<4).contains(w.mistakeScene))
            XCTAssertEqual(w.mistakeScene, Weaver(seed: UInt64(seed), style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .frieze, story: story).mistakeScene)
            chosen.insert(w.mistakeScene)
        }
        XCTAssertEqual(chosen.count, 4)
        // The scene that carries it differs from the same scene composed without it by one red thread.
        let w = Weaver.weave(story: story, seed: 8, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        var redInField = 0
        let start = w.mistakeScene * 152 + 24
        for p in start..<(start + 128) {
            for a in 8..<232 where w.cloth.color(pick: p, at: a) == .red {
                let lonely = [(-1, 0), (1, 0), (0, -1), (0, 1)].allSatisfy { w.cloth.color(pick: p + $0.0, at: a + $0.1) == .clay }
                if lonely { redInField += 1 }
            }
        }
        XCTAssertGreaterThanOrEqual(redInField, 1)
    }

    func testMoodAppliesFromNextScene() {
        var w = Weaver(seed: 1, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
        w.advance(throughWord: 0)
        XCTAssertEqual(w.mood, .calm)
        w.advance(throughWord: 11)
        XCTAssertEqual(w.mood, .calm)
        w.advance(throughWord: 12)
        XCTAssertEqual(w.mood, .storm)
    }

    func testEndlessTickWeavesAndCapsMemory() {
        for layout in [Layout.hanging, .frieze] {
            var w = Weaver(seed: 77, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout, story: nil)
            w.maxPicks = 600
            for _ in 0..<6000 { w.tick() }
            XCTAssertEqual(w.cloth.endPick, 6000)
            XCTAssertLessThanOrEqual(w.cloth.endPick - w.cloth.firstPick, 600)
            XCTAssertFalse(w.scenes.isEmpty)
            for scene in w.scenes { XCTAssertGreaterThan(scene.picks.upperBound, w.cloth.firstPick) }
            var again = Weaver(seed: 77, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout, story: nil)
            again.maxPicks = 600
            for _ in 0..<6000 { again.tick() }
            XCTAssertEqual(w.cloth, again.cloth)
        }
    }

    func testTickDoesNothingPastTheEndOfAStory() {
        var w = Weaver(seed: 1, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
        for _ in 0..<1000 { w.tick() }
        XCTAssertEqual(w.cloth.endPick, 608)
    }

    func testCarriesOnAsTheEndlessLoomAfterAStory() {
        var w = Weaver.weave(story: story, seed: 9, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        let finished = w.cloth
        let end = finished.endPick
        w.carryOnEndlessly()
        for _ in 0..<400 { w.tick() }
        XCTAssertEqual(w.cloth.endPick, end + 400)
        // What was woven for the story is untouched.
        for p in stride(from: 0, to: end, by: 37) {
            for x in stride(from: 0, to: 240, by: 11) { XCTAssertEqual(w.cloth.color(pick: p, at: x), finished.color(pick: p, at: x)) }
        }
        XCTAssertGreaterThan(w.scenes.count, story.scenes.count)
        var twin = Weaver.weave(story: story, seed: 9, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging)
        twin.carryOnEndlessly()
        for _ in 0..<400 { twin.tick() }
        XCTAssertEqual(twin.cloth, w.cloth)
    }

    func testThreadOffsetRangeAndStability() {
        var distinct = Set<Float>()
        for pick in 0..<40 {
            for at in 0..<40 {
                let o = threadOffset(pick: pick, at: at, seed: 12)
                XCTAssertTrue((-0.18...0.18).contains(o.along))
                XCTAssertTrue((-0.18...0.18).contains(o.across))
                XCTAssertEqual(o.along, threadOffset(pick: pick, at: at, seed: 12).along)
                distinct.insert(o.along)
            }
        }
        XCTAssertGreaterThan(distinct.count, 200)
    }

    func testCarryingOnPartWayThroughAStoryKeepsWeaving() throws {
        // The voice can fail in the middle of a story; the loom must go on from wherever it was.
        let story = try Story.bundled(id: "theseus")
        let style = try Style.greekBlackFigure()
        var weaver = Weaver(seed: 9, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: .hanging, story: story)
        weaver.advance(throughWord: story.scenes[1].firstWord + 3)
        let before = weaver.cloth.endPick
        weaver.carryOnEndlessly()
        for _ in 0..<700 { weaver.tick() }
        XCTAssertEqual(weaver.cloth.endPick, before + 700)
        XCTAssertGreaterThan(weaver.scenes.count, 4)
    }
}
