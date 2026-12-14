import XCTest
@testable import LoomKit

final class SkeletonTests: XCTestCase {
    func testStandingFigureStandsOnTheGround() {
        let s = Skeleton(pose: Pose.named("stand")!, build: Build())
        XCTAssertLessThan(s.headCentre.y, s.shoulder.y)
        XCTAssertLessThan(s.shoulder.y, s.hip.y)
        XCTAssertFalse(s.isSeated)
    }

    func testEveryPoseRestsOnTheGroundWhateverTheBuild() {
        for build in [Build(), Build(thigh: 20, shin: 32, torso: 40, limb: 1.3)] {
            for name in Pose.names {
                let s = Skeleton(pose: Pose.named(name)!, build: build)
                XCTAssertEqual(max(s.frontAnkle.y + 2.4, s.backAnkle.y + 2.4, s.frontToe.y + 1.8, s.backToe.y + 1.8,
                                   s.frontKnee.y + 4.2, s.backKnee.y + 4.2), 0, accuracy: 1e-9, name)
            }
        }
    }

    func testSittingIsSeated() {
        XCTAssertTrue(Skeleton(pose: Pose.named("sit")!, build: Build()).isSeated)
        XCTAssertFalse(Skeleton(pose: Pose.named("kneel")!, build: Build()).isSeated)
    }

    func testTheBuildSetsTheProportions() {
        func length(_ a: Point, _ b: Point) -> Double { hypot(a.x - b.x, a.y - b.y) }
        let build = Build(thigh: 21, shin: 22, torso: 35, upperArm: 17, foreArm: 12, shoulderHalf: 13)
        let s = Skeleton(pose: Pose.named("stride")!, build: build)
        XCTAssertEqual(length(s.hip, s.frontKnee), 21, accuracy: 1e-9)
        XCTAssertEqual(length(s.backKnee, s.backAnkle), 22, accuracy: 1e-9)
        XCTAssertEqual(length(s.hip, s.shoulder), 35, accuracy: 1e-9)
        XCTAssertEqual(length(s.frontShoulder, s.frontElbow), 17, accuracy: 1e-9)
        XCTAssertEqual(length(s.backElbow, s.backWrist), 12, accuracy: 1e-9)
        XCTAssertEqual(length(s.frontShoulder, s.backShoulder), 20, accuracy: 1e-9)
    }

    func testTheHeadsFrameTurnsWithTheHead() {
        var pose = Pose.named("stand")!
        pose.headTilt = 90
        let s = Skeleton(pose: pose, build: Build())
        XCTAssertEqual(s.headAngle, 90)
        XCTAssertEqual(s.head(0, 0), s.headCentre)
        // Bowed right over, the face looks at the ground.
        XCTAssertEqual(s.head(5, 0).x, s.headCentre.x, accuracy: 1e-9)
        XCTAssertEqual(s.head(5, 0).y, s.headCentre.y + 5, accuracy: 1e-9)
    }

    func testAPackCanDrawItsOwnFigureOnTheBody() {
        let s = Skeleton(pose: Pose.named("stride")!, build: Build(shoulderHalf: 12, limb: 1.2))
        var d = Drawing()
        s.leg(front: false, into: &d, .glaze); s.leg(front: true, into: &d, .glaze); s.arm(front: true, into: &d, .glaze)
        XCTAssertFalse(d.marks.isEmpty)
        XCTAssertTrue(d.marks.allSatisfy { $0.color == .glaze })
        XCTAssertEqual(d.bounds!.maxY, 0, accuracy: 1, "it stands on the ground")
    }
}
