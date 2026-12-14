import LoomKit
import XCTest
@testable import GreekPack

/// How the Greek cast, with its own shapes and sizes, sits in the engine's
/// staging. What staging does for any cast is tested in LoomKit.
final class GreekStagingTests: XCTestCase {
    private let style = try! Style.greekBlackFigure()

    private func compose(_ spec: String, seed: UInt64 = 7, flow: Flow = .down, threadIn: Int = 40) -> ComposedScene {
        let scene = try! Story(id: "t", markup: "title: T\n\n[[scene: \(spec)]] one two three", cast: GreekCast()).scenes[0]
        return Composer.compose(scene, mood: .calm, ornaments: style.ornaments, cast: GreekCast(), flow: flow, threadIn: threadIn, seed: seed, mistake: false)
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

    func testCrowdedSceneStillFits() {
        for seed in 0..<10 {
            let c = compose("minos sit sceptre | ariadne stand | theseus stand | youth stand | maiden stand | column | temple | bull", seed: UInt64(seed))
            XCTAssertGreaterThanOrEqual(c.regions.count, 4)
        }
    }
}
