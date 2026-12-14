import XCTest
@testable import LoomKit

/// The cast, like the style, is handed on to everything that weaves.
final class CastIsCarriedTests: XCTestCase {
    private let style = Style.test
    private let story = try! Story(id: "t", markup: """
        title: Short

        [[scene: walker stand | wall]] one two three four
        [[scene: hare | walker bow stick]] five six seven
        [[scene: hill | hare | lark]] eight nine ten
        """, cast: TestCast())

    private func weaver(_ layout: Layout, story: Story?, seed: UInt64 = 9) -> Weaver {
        Weaver(seed: seed, style: style, cast: TestCast(), calmCast: TestCast.calm, layout: layout, story: story)
    }

    private func compose(_ actors: [ActorSpec], seed: UInt64 = 3) -> ComposedScene {
        Composer.compose(SceneSpec(actors: actors, firstWord: 0, wordCount: 1), mood: .calm, ornaments: style.ornaments,
                         cast: TestCast(), flow: .right, threadIn: 40, seed: seed, mistake: false)
    }

    private func names(_ scenes: [WovenScene]) -> [Set<String>] { scenes.map { Set($0.regions.map(\.name)) } }

    // MARK: Weaving

    func testAStoryIsWovenFromItsOwnCast() {
        for layout in [Layout.hanging, .frieze] {
            let woven = Weaver.weave(story: story, seed: 9, style: style, cast: TestCast(), calmCast: TestCast.calm, layout: layout)
            XCTAssertEqual(names(woven.scenes), [["walker", "wall"], ["hare", "walker"], ["hill", "hare", "lark"]])
        }
    }

    func testTurningTheClothKeepsTheCast() {
        for (from, to) in [(Layout.hanging, Layout.frieze), (.frieze, .hanging)] {
            var begun = weaver(from, story: story)
            begun.advance(throughWord: 5)
            var turned = begun.turned(to: to)
            XCTAssertEqual(names(turned.scenes), [["walker", "wall"], ["hare", "walker"]])
            turned.advance(throughWord: story.words.count - 1)
            var straight = weaver(to, story: story)
            straight.advance(throughWord: story.words.count - 1)
            XCTAssertEqual(turned.cloth, straight.cloth)
        }
    }

    func testTheEndlessLoomDrawsFromTheCalmCastHoweverItWasReached() {
        var loom = weaver(.hanging, story: nil)
        for _ in 0..<(20 * 152) { loom.tick() }
        var after = weaver(.hanging, story: story)
        after.carryOnEndlessly()
        for _ in 0..<(23 * 152) { after.tick() }
        let turned = after.turned(to: .frieze)
        for woven in [names(loom.scenes), names(Array(after.scenes.dropFirst(3))), names(Array(turned.scenes.dropFirst(3)))] {
            XCTAssertEqual(woven.reduce(into: Set<String>()) { $0.formUnion($1) }, ["hare", "lark"])
        }
    }

    func testTakingUpASavedClothKeepsTheCast() {
        var first = weaver(.hanging, story: story)
        first.advance(throughWord: 4)
        var second = weaver(.hanging, story: story)
        XCTAssertTrue(second.takeUp(first.cloth, scenes: first.scenes))
        second.advance(throughWord: story.words.count - 1)
        var straight = weaver(.hanging, story: story)
        straight.advance(throughWord: story.words.count - 1)
        XCTAssertEqual(second.cloth, straight.cloth)
        XCTAssertEqual(second.scenes, straight.scenes)
    }

    func testAnEmptyCalmCastWeavesOrnament() {
        var loom = Weaver(seed: 9, style: style, cast: TestCast(), calmCast: [], layout: .hanging, story: nil)
        for _ in 0..<(20 * 152) { loom.tick() }
        XCTAssertEqual(loom.scenes.count, 20)
        XCTAssertTrue(loom.scenes.allSatisfy(\.regions.isEmpty))
    }

    // MARK: Staging

    func testThePoseIsTheCasts() {
        for seed in 0..<5 {
            let standing = compose([ActorSpec(name: "walker")], seed: UInt64(seed)).regions[0]
            let bowing = compose([ActorSpec(name: "walker", pose: "bow")], seed: UInt64(seed)).regions[0]
            XCTAssertLessThan(bowing.height, standing.height * 2 / 3)
        }
    }

    func testAnUnknownPoseStandsAndAnUnknownThingIsNotHeld() {
        XCTAssertEqual(compose([ActorSpec(name: "walker", pose: "cartwheel", holds: "anvil")]),
                       compose([ActorSpec(name: "walker", pose: "stand")]))
    }

    func testOnlyWhatIsAlwaysBehindStandsBehindTheRow() {
        func overlaps(_ name: String) -> Int {
            (0..<16).filter { seed in
                let r = compose([ActorSpec(name: "walker"), ActorSpec(name: name)], seed: UInt64(seed)).regions
                return r[0].x < r[1].x + r[1].width && r[1].x < r[0].x + r[0].width
            }.count
        }
        XCTAssertEqual(overlaps("wall"), 0, "it stands beside the walker")
        XCTAssertGreaterThan(overlaps("hill"), 3, "it lies behind, wherever the walker is")
    }

    func testWhatFlitsHangsLowerThanTheOtherSkyThings() {
        for seed in 0..<8 {
            XCTAssertGreaterThanOrEqual(compose([ActorSpec(name: "lark")], seed: UInt64(seed)).regions[0].y, 16)
            XCTAssertLessThanOrEqual(compose([ActorSpec(name: "comet")], seed: UInt64(seed)).regions[0].y, 8)
        }
    }
}
