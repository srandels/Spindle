import XCTest
@testable import LoomKit

final class ComposerTests: XCTestCase {
    private let ornaments = try! MotifLibrary.bundled()

    private func scene(_ spec: String) -> SceneSpec {
        try! Story(id: "t", markup: "title: T\n\n[[scene: \(spec)]] one two three", cast: GreekCast()).scenes[0]
    }

    private func compose(_ spec: String, seed: UInt64 = 7, flow: Flow = .down, threadIn: Int = 40,
                         mood: Mood = .calm, mistake: Bool = false) -> ComposedScene {
        Composer.compose(scene(spec), mood: mood, ornaments: ornaments, cast: GreekCast(), flow: flow, threadIn: threadIn, seed: seed, mistake: mistake)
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
        let spec = "ariadne reach thread | theseus stand | labyrinth | moon"
        XCTAssertEqual(compose(spec), compose(spec))
        XCTAssertEqual(compose(spec, flow: .right), compose(spec, flow: .right))
    }

    func testPanelSize() {
        let c = compose("theseus stand | ship")
        XCTAssertEqual(c.panel.width, 224)
        XCTAssertEqual(c.panel.height, 128)
        XCTAssertEqual(c.overhang.width, 224)
        XCTAssertEqual(c.overhang.height, Composer.overhangRows)
    }

    func testDifferentSeedsStageDifferently() {
        let spec = "minos sit sceptre | ariadne stand | theseus stand | column"
        var differing = 0
        for seed in 0..<10 {
            if compose(spec, seed: UInt64(seed)).regions != compose(spec, seed: UInt64(seed + 100)).regions { differing += 1 }
        }
        XCTAssertGreaterThanOrEqual(differing, 9)
    }

    func testActorsKeepWrittenOrder() {
        var forward = 0
        for seed in 0..<20 {
            let c = compose("minos sit sceptre | ariadne stand | theseus stand | owl", seed: UInt64(seed))
            let centres = c.regions.map { $0.x + $0.width / 2 }
            XCTAssertEqual(c.regions.map(\.name), ["minos", "ariadne", "theseus", "owl"])
            // Left to right as written, or the whole scene the other way round.
            XCTAssertTrue(centres == centres.sorted() || centres == centres.sorted(by: >), "seed \(seed)")
            if centres == centres.sorted() { forward += 1 }
        }
        XCTAssertGreaterThan(forward, 3)
        XCTAssertLessThan(forward, 17)
    }

    func testRegionsInsidePanelExceptBorderBreak() {
        let specs = ["athena stride spear | arachne sit spindle | loom", "ship | waves | dolphin | sun",
                     "hades sit sceptre | persephone stand pomegranate | cerberus | gate", "chariot driven | persephone reach | flowers"]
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
            let c = compose("theseus stand | ariadne stand", seed: UInt64(seed))
            if c.regions.contains(where: { $0.y < 0 }) {
                broke += 1
                XCTAssertTrue((0..<224).contains { x in (0..<Composer.overhangRows).contains { c.overhang[x, $0] != .clay } })
            } else {
                XCTAssertFalse((0..<224).contains { x in (0..<Composer.overhangRows).contains { c.overhang[x, $0] != .clay } })
            }
            let flat = compose("theseus stand | ariadne stand", seed: UInt64(seed), flow: .right)
            XCTAssertFalse(flat.regions.contains { $0.y < 0 })
        }
        XCTAssertGreaterThan(broke, 3)
        XCTAssertLessThan(broke, 20)
    }

    func testGrappleOverlapsAndOthersDoNot() {
        for seed in 0..<12 {
            let c = compose("theseus grapple | minotaur grapple | ariadne stand", seed: UInt64(seed))
            let r = c.regions
            XCTAssertEqual(r.count, 3)
            func apart(_ a: Region, _ b: Region) -> Bool { a.x + a.width <= b.x || b.x + b.width <= a.x }
            XCTAssertFalse(apart(r[0], r[1]), "seed \(seed)")
            XCTAssertTrue(apart(r[1], r[2]), "seed \(seed)")
        }
    }

    func testFiguresStandOnGround() {
        let c = compose("minos sit sceptre | ariadne stand | theseus stride | bull")
        for r in c.regions {
            XCTAssertEqual(Double(r.y + r.height), Double(Composer.groundY), accuracy: 2.5, r.name)
        }
    }

    func testThreadConnectsEdges() {
        let specs = ["ariadne reach thread | theseus stand | labyrinth", "ship | waves | dolphin", "temple | athena stand spear | owl"]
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
            let c = compose("theseus stride thread | labyrinth", seed: UInt64(seed))
            let reach = slipReach(c.panel, from: (40, 0))
            let r = c.regions[0]
            // Only the ball of thread is a patch of slip on a man in glaze; the thread itself is one thread wide.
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
            let c = Composer.compose(empty, mood: .wonder, ornaments: ornaments, cast: GreekCast(), flow: flow, threadIn: 60, seed: 3, mistake: false)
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
                let c = compose("owl", seed: UInt64(seed), mood: mood)
                for y in 0..<128 { for x in 0..<224 where c.panel[x, y] != .clay { total += 1 } }
            }
            return total
        }
        XCTAssertGreaterThan(glaze(.storm), glaze(.dark))
    }

    func testCrowdedSceneStillFits() {
        for seed in 0..<10 {
            let c = compose("minos sit sceptre | ariadne stand | theseus stand | youth stand | maiden stand | column | temple | bull", seed: UInt64(seed))
            XCTAssertGreaterThanOrEqual(c.regions.count, 4)
        }
    }

    func testMistakeIsExactlyOneThread() {
        for seed in 0..<6 {
            let a = compose("theseus stand | ship", seed: UInt64(seed), mistake: false)
            let b = compose("theseus stand | ship", seed: UInt64(seed), mistake: true)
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
                let c = Composer.compose(empty, mood: .dark, ornaments: none, cast: GreekCast(), flow: flow, threadIn: threadIn, seed: 1, mistake: true)
                XCTAssertTrue(c.regions.isEmpty)
            }
        }
        // An actor the cast does not know is left out rather than trusted.
        let odd = SceneSpec(actors: [ActorSpec(name: "kraken"), ActorSpec(name: "owl", pose: "cartwheel", holds: "anvil")], firstWord: 0, wordCount: 1)
        let c = Composer.compose(odd, mood: .calm, ornaments: ornaments, cast: GreekCast(), flow: .down, threadIn: 10, seed: 1, mistake: false)
        XCTAssertEqual(c.regions.map(\.name), ["owl"])
    }
}
