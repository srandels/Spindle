import XCTest
@testable import LoomKit

/// A small cast with no name in common with the Greek one, drawn as plain
/// blocks, so that a place still reaching for the Greek cast shows itself.
struct MeadowCast: Cast {
    let entries = [
        CastEntry(name: "walker", category: .figure, poses: ["stand", "bow"], canHold: true),
        CastEntry(name: "hare", category: .creature),
        CastEntry(name: "hill", category: .setPiece, alwaysBehind: true),
        CastEntry(name: "wall", category: .setPiece),
        CastEntry(name: "lark", category: .creature, stagedAs: .sky, flits: true),
        CastEntry(name: "comet", category: .sky),
    ]
    let heldNames: Set<String> = ["stick"]
    static let calm = ["hare", "lark"]

    /// `bow` is this cast's own: the engine has no such pose.
    func pose(named name: String) -> Pose? {
        guard name == "bow" else { return Pose.named(name) }
        var pose = Pose.named("stand")!
        pose.hipDrop = 0.5
        return pose
    }

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard name == "walker" else { return nil }
        var drawing = block(width: 24, height: pose.hipDrop > 0 ? 40 : 80)
        if holds == "stick" { drawing.add(.line([Point(16, 0), Point(16, -60)], width: 2), .red) }
        return drawing
    }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "hare": return block(width: 20, height: 16)
        case "hill", "wall": return block(width: 70, height: 60)
        case "lark", "comet": return block(width: 12, height: 8)
        default: return nil
        }
    }

    private func block(width: Double, height: Double) -> Drawing {
        var drawing = Drawing()
        drawing.add(.polygon([Point(-width / 2, 0), Point(width / 2, 0), Point(width / 2, -height), Point(-width / 2, -height)]), .glaze)
        drawing.anchors["feet"] = Point(0, 0)
        return drawing
    }
}

final class CastIsCarriedTests: XCTestCase {
    private let style = try! Style.greekBlackFigure()
    private let story = try! Story(id: "t", markup: """
        title: Short

        [[scene: walker stand | wall]] one two three four
        [[scene: hare | walker bow stick]] five six seven
        [[scene: hill | hare | lark]] eight nine ten
        """, cast: MeadowCast())

    private func weaver(_ layout: Layout, story: Story?, seed: UInt64 = 9) -> Weaver {
        Weaver(seed: seed, style: style, cast: MeadowCast(), calmCast: MeadowCast.calm, layout: layout, story: story)
    }

    private func compose(_ actors: [ActorSpec], seed: UInt64 = 3) -> ComposedScene {
        Composer.compose(SceneSpec(actors: actors, firstWord: 0, wordCount: 1), mood: .calm, ornaments: style.ornaments,
                         cast: MeadowCast(), flow: .right, threadIn: 40, seed: seed, mistake: false)
    }

    private func names(_ scenes: [WovenScene]) -> [Set<String>] { scenes.map { Set($0.regions.map(\.name)) } }

    // MARK: Weaving

    func testAStoryIsWovenFromItsOwnCast() {
        for layout in [Layout.hanging, .frieze] {
            let woven = Weaver.weave(story: story, seed: 9, style: style, cast: MeadowCast(), calmCast: MeadowCast.calm, layout: layout)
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
        var loom = Weaver(seed: 9, style: style, cast: MeadowCast(), calmCast: [], layout: .hanging, story: nil)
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
