import XCTest
@testable import LoomKit

final class ComposerTests: XCTestCase {
    private let ornaments = Style.test.ornaments

    private func scene(_ spec: String) -> SceneSpec {
        try! Story(id: "t", markup: "title: T\n\n[[scene: \(spec)]] one two three", cast: TestCast()).scenes[0]
    }

    private func compose(_ spec: String, seed: UInt64 = 7, flow: Flow = .down, threadIn: Int = 40,
                         mood: Mood = .calm, mistake: Bool = false) -> ComposedScene {
        Composer.compose(scene(spec), mood: mood, ornaments: ornaments, cast: TestCast(), flow: flow, threadIn: threadIn, seed: seed, mistake: mistake)
    }

    /// Every slip thread joined to `start` through slip threads.
    private func slipReach(_ panel: Panel, from start: (Int, Int)) -> Set<Int> {
        guard panel[start.0, start.1] == .slip else { return [] }
        var seen: Set<Int> = [start.1 * panel.width + start.0]
        var queue = [start]
        while let (x, y) = queue.popLast() {
            for (nx, ny) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
            where nx >= 0 && ny >= 0 && nx < panel.width && ny < panel.height && panel[nx, ny] == .slip {
                if seen.insert(ny * panel.width + nx).inserted { queue.append((nx, ny)) }
            }
        }
        return seen
    }

    func testDeterministic() {
        let spec = "shepherd reach yarn | walker stand | wall | comet"
        XCTAssertEqual(compose(spec), compose(spec))
        XCTAssertEqual(compose(spec, flow: .right), compose(spec, flow: .right))
    }

    func testPanelSize() {
        let c = compose("walker stand | wall")
        XCTAssertEqual(c.panel.width, 224)
        XCTAssertEqual(c.panel.height, 128)
        XCTAssertEqual(c.overhang.width, 224)
        XCTAssertEqual(c.overhang.height, Composer.overhangRows)
    }

    func testDifferentSeedsStageDifferently() {
        let spec = "walker sit stick | shepherd stand | walker stand | wall"
        var differing = 0
        for seed in 0..<10 {
            if compose(spec, seed: UInt64(seed)).regions != compose(spec, seed: UInt64(seed + 100)).regions { differing += 1 }
        }
        XCTAssertGreaterThanOrEqual(differing, 9)
    }

    func testActorsKeepWrittenOrder() {
        var forward = 0
        for seed in 0..<20 {
            let c = compose("walker sit stick | shepherd stand | walker stand | hare", seed: UInt64(seed))
            let centres = c.regions.map { $0.x + $0.width / 2 }
            XCTAssertEqual(c.regions.map(\.name), ["walker", "shepherd", "walker", "hare"])
            // Left to right as written, or the whole scene the other way round.
            XCTAssertTrue(centres == centres.sorted() || centres == centres.sorted(by: >), "seed \(seed)")
            if centres == centres.sorted() { forward += 1 }
        }
        XCTAssertGreaterThan(forward, 3)
        XCTAssertLessThan(forward, 17)
    }

    func testRegionsInsidePanelExceptBorderBreak() {
        let specs = ["walker stride stick | shepherd sit yarn | wall", "hill | grass | hare | comet",
                     "shepherd bow | walker fall | lark | wall"]
        for spec in specs {
            for seed in 0..<12 {
                for flow in [Flow.down, .right] {
                    let c = compose(spec, seed: UInt64(seed), flow: flow)
                    for r in c.regions {
                        let label = "\(spec) seed \(seed) \(flow) \(r)"
                        XCTAssertGreaterThanOrEqual(r.x, 0, label)
                        XCTAssertLessThanOrEqual(r.x + r.width, 224, label)
                        XCTAssertGreaterThanOrEqual(r.y, flow == .down ? -Composer.overhangRows : 0, label)
                        XCTAssertLessThanOrEqual(r.y + r.height, 128, label)
                        XCTAssertGreaterThan(r.width, 0, label)
                        XCTAssertGreaterThan(r.height, 0, label)
                    }
                }
            }
        }
    }

    func testSomeSeedsBreakTheTopEdgeWhenHanging() {
        var broke = 0
        for seed in 0..<30 {
            let c = compose("walker stand | shepherd stand", seed: UInt64(seed))
            if c.regions.contains(where: { $0.y < 0 }) {
                broke += 1
                XCTAssertTrue((0..<224).contains { x in (0..<Composer.overhangRows).contains { c.overhang[x, $0] != .clay } })
            } else {
                XCTAssertFalse((0..<224).contains { x in (0..<Composer.overhangRows).contains { c.overhang[x, $0] != .clay } })
            }
            let flat = compose("walker stand | shepherd stand", seed: UInt64(seed), flow: .right)
            XCTAssertFalse(flat.regions.contains { $0.y < 0 })
        }
        XCTAssertGreaterThan(broke, 3)
        XCTAssertLessThan(broke, 20)
    }

    func testGrappleOverlapsAndOthersDoNot() {
        for seed in 0..<12 {
            let c = compose("walker grapple | shepherd grapple | walker stand", seed: UInt64(seed))
            let r = c.regions
            XCTAssertEqual(r.count, 3)
            func apart(_ a: Region, _ b: Region) -> Bool { a.x + a.width <= b.x || b.x + b.width <= a.x }
            XCTAssertFalse(apart(r[0], r[1]), "seed \(seed)")
            XCTAssertTrue(apart(r[1], r[2]), "seed \(seed)")
        }
    }

    func testFiguresStandOnGround() {
        let c = compose("walker sit stick | shepherd stand | walker stride | hare")
        for r in c.regions {
            XCTAssertEqual(Double(r.y + r.height), Double(Composer.groundY), accuracy: 2.5, r.name)
        }
    }

    func testThreadConnectsEdges() {
        let specs = ["shepherd reach yarn | walker stand | wall", "hill | grass | hare", "wall | walker stand stick | lark"]
        for spec in specs {
            for seed in 0..<8 {
                let down = compose(spec, seed: UInt64(seed), flow: .down, threadIn: 40)
                XCTAssertTrue((16..<208).contains(down.threadOut))
                XCTAssertTrue(slipReach(down.panel, from: (40, 0)).contains(127 * 224 + down.threadOut), "\(spec) down \(seed)")
                let right = compose(spec, seed: UInt64(seed), flow: .right, threadIn: 51)
                XCTAssertTrue((8..<116).contains(right.threadOut))
                XCTAssertTrue(slipReach(right.panel, from: (0, 51)).contains(right.threadOut * 224 + 223), "\(spec) right \(seed)")
            }
        }
    }

    func testThreadPassesThroughHeldThread() {
        for seed in 0..<8 {
            let c = compose("walker stride yarn | wall", seed: UInt64(seed))
            let reach = slipReach(c.panel, from: (40, 0))
            let r = c.regions[0]
            // Only the ball of thread is a patch of slip on a figure in glaze; the thread itself is one thread wide.
            let inBall = reach.contains { index in
                let x = index % 224, y = index / 224
                guard x > r.x, x < r.x + r.width, y > r.y, y < r.y + r.height else { return false }
                return [(-1, -1), (0, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (0, 1), (1, 1)].filter { c.panel[x + $0.0, y + $0.1] == .slip }.count >= 6
            }
            XCTAssertTrue(inBall, "seed \(seed)")
        }
    }

    func testOrnamentSceneHasNoRegions() {
        let empty = SceneSpec(actors: [], firstWord: 0, wordCount: 10)
        for flow in [Flow.down, .right] {
            let c = Composer.compose(empty, mood: .wonder, ornaments: ornaments, cast: TestCast(), flow: flow, threadIn: 60, seed: 3, mistake: false)
            XCTAssertTrue(c.regions.isEmpty)
            var glaze = 0
            for y in 0..<128 { for x in 0..<224 where c.panel[x, y] == .glaze { glaze += 1 } }
            XCTAssertGreaterThan(glaze, 400)
            let end = flow == .down ? 127 * 224 + c.threadOut : c.threadOut * 224 + 223
            XCTAssertTrue(slipReach(c.panel, from: flow == .down ? (60, 0) : (0, 60)).contains(end))
        }
    }

    func testOrnamentsFollowMood() {
        func glaze(_ mood: Mood) -> Int {
            var total = 0
            for seed in 0..<6 {
                let c = compose("hare", seed: UInt64(seed), mood: mood)
                for y in 0..<128 { for x in 0..<224 where c.panel[x, y] != .clay { total += 1 } }
            }
            return total
        }
        XCTAssertGreaterThan(glaze(.storm), glaze(.dark))
    }

    func testCrowdedSceneStillFits() {
        for seed in 0..<10 {
            let c = compose("walker sit stick | shepherd stand | walker stand | walker stand | shepherd stand | wall | wall | hare", seed: UInt64(seed))
            XCTAssertGreaterThanOrEqual(c.regions.count, 4)
        }
    }

    func testMistakeIsExactlyOneThread() {
        for seed in 0..<6 {
            let a = compose("walker stand | wall", seed: UInt64(seed), mistake: false)
            let b = compose("walker stand | wall", seed: UInt64(seed), mistake: true)
            var changed: [(Int, Int)] = []
            for y in 0..<128 { for x in 0..<224 where a.panel[x, y] != b.panel[x, y] { changed.append((x, y)) } }
            XCTAssertEqual(changed.count, 1)
            if let (x, y) = changed.first {
                XCTAssertEqual(b.panel[x, y], .red)
                XCTAssertEqual(a.panel[x, y], .clay)
            }
            XCTAssertEqual(a.regions, b.regions)
            XCTAssertEqual(a.threadOut, b.threadOut)
        }
    }

    func testEmptyActorsDoNotCrash() {
        let empty = SceneSpec(actors: [], firstWord: 0, wordCount: 0)
        let none = try! MotifLibrary(charts: [:])
        for flow in [Flow.down, .right] {
            for threadIn in [-5, 0, 1, 127, 223, 500] {
                let c = Composer.compose(empty, mood: .dark, ornaments: none, cast: TestCast(), flow: flow, threadIn: threadIn, seed: 1, mistake: true)
                XCTAssertTrue(c.regions.isEmpty)
            }
        }
        // An actor the cast does not know is left out rather than trusted.
        let odd = SceneSpec(actors: [ActorSpec(name: "kraken"), ActorSpec(name: "hare", pose: "cartwheel", holds: "anvil")], firstWord: 0, wordCount: 1)
        let c = Composer.compose(odd, mood: .calm, ornaments: ornaments, cast: TestCast(), flow: .down, threadIn: 10, seed: 1, mistake: false)
        XCTAssertEqual(c.regions.map(\.name), ["hare"])
    }

    // MARK: The vase painters' marks

    private func bare(_ mood: Mood, marks: Bool?, seed: UInt64 = 7, flow: Flow = .down) -> ComposedScene {
        let none = try! MotifLibrary(charts: [:])
        let empty = SceneSpec(actors: [], firstWord: 0, wordCount: 0)
        if let marks {
            return Composer.compose(empty, mood: mood, ornaments: none, cast: TestCast(), flow: flow, threadIn: 40, seed: seed, mistake: false, marks: marks)
        }
        return Composer.compose(empty, mood: mood, ornaments: none, cast: TestCast(), flow: flow, threadIn: 40, seed: seed, mistake: false)
    }

    private func tally(_ panel: Panel, _ colour: ThreadColor) -> Int {
        var n = 0
        for y in 0..<panel.height { for x in 0..<panel.width where panel[x, y] == colour { n += 1 } }
        return n
    }

    func testWithoutMarksNothingIsScattered() {
        for mood in Mood.allCases {
            for flow in [Flow.down, .right] {
                let c = bare(mood, marks: false, flow: flow)
                XCTAssertEqual(tally(c.panel, .glaze), 0, "\(mood)")
                XCTAssertEqual(tally(c.panel, .red), 0, "\(mood)")
                XCTAssertGreaterThan(tally(bare(mood, marks: true, flow: flow).panel, .glaze), 0, "\(mood)")
            }
        }
    }

    func testMarksDoNotMoveWhereTheThreadLeaves() {
        for seed in [UInt64(1), 7, 99] {
            let with = bare(.calm, marks: true, seed: seed), without = bare(.calm, marks: false, seed: seed)
            XCTAssertEqual(with.threadOut, without.threadOut)
            // It still wanders, though with nothing to go round it takes a shorter way.
            XCTAssertGreaterThan(tally(without.panel, .slip), 100)
        }
        // With figures too.
        let spec = scene("walker stand | wall")
        let a = Composer.compose(spec, mood: .storm, ornaments: ornaments, cast: TestCast(), flow: .down, threadIn: 40, seed: 7, mistake: false, marks: true)
        let b = Composer.compose(spec, mood: .storm, ornaments: ornaments, cast: TestCast(), flow: .down, threadIn: 40, seed: 7, mistake: false, marks: false)
        XCTAssertEqual(a.threadOut, b.threadOut)
        XCTAssertEqual(a.regions, b.regions)
        XCTAssertLessThanOrEqual(tally(b.panel, .glaze), tally(a.panel, .glaze))
    }

    func testMarksAreOnUnlessAsked() {
        XCTAssertEqual(bare(.wonder, marks: nil), bare(.wonder, marks: true))
    }
}
