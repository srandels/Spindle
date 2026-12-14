import Foundation
import LoomKit

// Shorthand used by the drawing files, so a figure reads as a list of strokes.
extension Drawing {
    mutating func cap(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ r0: Double, _ r1: Double, _ c: ThreadColor = .glaze) {
        add(.capsule(from: Point(x0, y0), to: Point(x1, y1), r0: r0, r1: r1), c)
    }
    mutating func ell(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ c: ThreadColor = .glaze, rot: Double = 0) {
        add(.ellipse(center: Point(x, y), rx: rx, ry: ry, rotation: rot), c)
    }
    mutating func poly(_ pts: [(Double, Double)], _ c: ThreadColor = .glaze) {
        add(.polygon(pts.map { Point($0.0, $0.1) }), c)
    }
    mutating func path(_ pts: [(Double, Double)], _ w: Double, _ c: ThreadColor = .glaze) {
        add(.line(pts.map { Point($0.0, $0.1) }, width: w), c)
    }
    /// A limb of several joints, tapering along `radii` (one per joint).
    mutating func limb(_ pts: [(Double, Double)], _ radii: [Double], _ c: ThreadColor = .glaze) {
        for i in 0..<(pts.count - 1) {
            cap(pts[i].0, pts[i].1, pts[i + 1].0, pts[i + 1].1, radii[i], radii[i + 1], c)
        }
    }
    mutating func ground() { anchors["feet"] = Point(0, 0) }
}

/// Points along a circle, angles in degrees measured clockwise from straight up.
func arc(_ cx: Double, _ cy: Double, _ r: Double, from: Double, to: Double, steps: Int = 16) -> [(Double, Double)] {
    (0...steps).map { i in
        let a = (from + (to - from) * Double(i) / Double(steps)) * .pi / 180
        return (cx + sin(a) * r, cy - cos(a) * r)
    }
}
