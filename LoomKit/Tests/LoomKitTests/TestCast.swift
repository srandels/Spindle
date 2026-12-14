import Foundation
import XCTest
@testable import LoomKit

/// A small cast that belongs to no tradition, for testing the engine alone:
/// people drawn on the posable body, and everything else as plain blocks.
struct TestCast: Cast {
    let entries = [
        CastEntry(name: "walker", category: .figure, poses: Pose.names + ["bow"], canHold: true),
        CastEntry(name: "shepherd", category: .figure, poses: Pose.names + ["bow"], canHold: true),
        CastEntry(name: "hare", category: .creature),
        CastEntry(name: "hill", category: .setPiece, alwaysBehind: true),
        CastEntry(name: "wall", category: .setPiece),
        CastEntry(name: "lark", category: .creature, stagedAs: .sky, flits: true),
        CastEntry(name: "comet", category: .sky),
        CastEntry(name: "grass", category: .ground),
    ]
    let heldNames: Set<String> = ["stick", "yarn"]
    static let calm = ["hare", "lark"]

    /// `bow` is this cast's own: the engine has no such pose.
    func pose(named name: String) -> Pose? {
        guard name == "bow" else { return Pose.named(name) }
        var pose = Pose.named("stand")!
        pose.lean = 100
        return pose
    }

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard isFigure(name) else { return nil }
        let body = Skeleton(pose: pose, build: name == "walker" ? Build() : Build(thigh: 24, shin: 23, torso: 29, limb: 1.2))
        var d = Drawing()
        body.arm(front: false, into: &d, .glaze)
        body.leg(front: false, into: &d, .glaze)
        d.add(.capsule(from: body.hip, to: body.shoulder, r0: 6, r1: 8), .glaze)
        body.leg(front: true, into: &d, .glaze)
        d.add(.ellipse(center: body.headCentre, rx: 5, ry: 6, rotation: body.headAngle), .glaze)
        let hand = body.frontHand
        if holds == "stick" { d.add(.line([hand + Point(0, 20), hand + Point(0, -30)], width: 2), .red) }
        body.arm(front: true, into: &d, .glaze)
        if holds == "yarn" {
            // A ball in slip. The cloth's own thread runs through this anchor.
            d.add(.ellipse(center: hand, rx: 4, ry: 4, rotation: 0), .slip)
            d.anchors["thread"] = hand
        }
        d.anchors["feet"] = Point(0, 0)
        return d
    }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "hare": return block(width: 20, height: 16)
        case "hill", "wall": return block(width: 70, height: 60)
        case "lark", "comet": return block(width: 12, height: 8)
        case "grass": return block(width: 200, height: 6)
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

extension Style {
    /// A look that belongs to no tradition, to go with `TestCast`. Its bands
    /// add up as every style's must, but fall in places of their own.
    static let test: Style = {
        func chart(_ name: String, _ rows: [String]) -> Motif { try! Motif(name: name, chart: rows.joined(separator: "\n")) }
        let steps = (0..<14).map { y in String((0..<14).map { x in (x + y) % 14 < 7 ? "#" : "." }) }
        let posts = [String](repeating: "###.", count: 12)
        return Style(
            id: "test",
            palette: try! Palette(day: [0xFFFFFF, 0x000000, 0xFFFF00, 0xFF0000], firelight: [0x000000, 0xFFFFFF, 0x777700, 0x770000]),
            ornaments: try! MotifLibrary(charts: [
                "leaf": (0..<12).map { y in String((0..<12).map { x in abs(x - 6) + abs(y - 6) < 6 ? "#" : "." }) }.joined(separator: "\n"),
                "square": (0..<20).map { y in String((0..<20).map { x in min(x, y, 19 - x, 19 - y) < 3 ? "#" : "." }) }.joined(separator: "\n"),
            ]),
            friezeBands: [
                Band(2, .solid(.red)), Band(14, .meander), Band(2, .solid(.glaze)),
                Band(128, .field),
                Band(4, .solid(.glaze)), Band(12, .rays), Band(16, .solid(.clay)),
            ],
            registerBorder: [Band(3, .solid(.glaze)), Band(14, .meander), Band(7, .solid(.clay))],
            selvedge: [.red, .glaze, .glaze, .clay, .clay, .glaze, .clay, .clay],
            meanders: [.calm: chart("steps", steps), .storm: chart("steps-mirrored", steps.map { String($0.reversed()) })],
            rayTiles: [.calm: chart("posts", posts), .storm: chart("posts-mirrored", posts.map { String($0.reversed()) })]
        )
    }()
}

extension Weaver {
    /// Weaves with the test cast in the test style.
    init(seed: UInt64, layout: Layout, story: Story?) {
        self.init(seed: seed, style: .test, cast: TestCast(), calmCast: TestCast.calm, layout: layout, story: story)
    }

    static func weave(story: Story, seed: UInt64, layout: Layout) -> Weaver {
        weave(story: story, seed: seed, style: .test, cast: TestCast(), calmCast: TestCast.calm, layout: layout)
    }
}
