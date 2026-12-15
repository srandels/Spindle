import Foundation
import LoomKit

/// Tattoo drawing: every form is a black line round a flat fill, and bare
/// skin is the fill unless another is asked for. Shapes handed over together
/// share one outline, so a body reads as one form and a limb laid over it
/// afterwards keeps its own line.
struct Ink {
    var d = Drawing()
    /// Half the thickness of the line, in threads.
    var w = 1.2

    mutating func group(_ shapes: [Shape], _ fill: ThreadColor = .clay) {
        for s in shapes {
            switch s {
            case .polygon(let p):
                d.add(s, .glaze)
                d.add(.line(p + [p[0]], width: 2 * w), .glaze)
            case .ellipse(let c, let rx, let ry, let rot):
                d.add(.ellipse(center: c, rx: rx + w, ry: ry + w, rotation: rot), .glaze)
            case .capsule(let a, let b, let r0, let r1):
                d.add(.capsule(from: a, to: b, r0: r0 + w, r1: r1 + w), .glaze)
            case .line(let p, let width):
                d.add(.line(p, width: width + 2 * w), .glaze)
            }
        }
        if fill != .glaze { for s in shapes { d.add(s, fill) } }
    }

    mutating func line(_ pts: [Point], _ width: Double = 1, _ c: ThreadColor = .glaze) { d.add(.line(pts, width: width), c) }
    mutating func line(_ pts: [(Double, Double)], _ width: Double = 1, _ c: ThreadColor = .glaze) { line(pts.map { Point($0.0, $0.1) }, width, c) }
    mutating func dot(_ p: Point, _ r: Double = 1, _ c: ThreadColor = .glaze) { d.add(.ellipse(center: p, rx: r, ry: r, rotation: 0), c) }
    mutating func flat(_ s: Shape, _ c: ThreadColor) { d.add(s, c) }

    func done() -> Drawing {
        var out = d
        out.anchors["feet"] = Point(0, 0)
        return out
    }
}

func P(_ x: Double, _ y: Double) -> Point { Point(x, y) }
func poly(_ pts: [(Double, Double)]) -> Shape { .polygon(pts.map { Point($0.0, $0.1) }) }
func ell(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ rot: Double = 0) -> Shape { .ellipse(center: Point(x, y), rx: rx, ry: ry, rotation: rot) }
func cap(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ r0: Double, _ r1: Double) -> Shape { .capsule(from: Point(x0, y0), to: Point(x1, y1), r0: r0, r1: r1) }
func cap(_ a: Point, _ b: Point, _ r0: Double, _ r1: Double) -> Shape { .capsule(from: a, to: b, r0: r0, r1: r1) }
func path(_ pts: [(Double, Double)], _ w: Double) -> Shape { .line(pts.map { Point($0.0, $0.1) }, width: w) }

/// Points along an ellipse, degrees clockwise from straight up.
func arcPts(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, from: Double, to: Double, steps: Int = 14) -> [(Double, Double)] {
    (0...steps).map { i in
        let a = (from + (to - from) * Double(i) / Double(steps)) * .pi / 180
        return (cx + sin(a) * rx, cy - cos(a) * ry)
    }
}

/// The convex outline of some points.
func hull(_ pts: [Point]) -> [Point] {
    let s = pts.sorted { $0.x == $1.x ? $0.y < $1.y : $0.x < $1.x }
    guard s.count > 2 else { return s }
    func cross(_ o: Point, _ a: Point, _ b: Point) -> Double { (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x) }
    var lower: [Point] = [], upper: [Point] = []
    for p in s { while lower.count >= 2, cross(lower[lower.count - 2], lower[lower.count - 1], p) <= 0 { lower.removeLast() }; lower.append(p) }
    for p in s.reversed() { while upper.count >= 2, cross(upper[upper.count - 2], upper[upper.count - 1], p) <= 0 { upper.removeLast() }; upper.append(p) }
    return Array(lower.dropLast() + upper.dropLast())
}
func path2(_ pts: [Point], _ w: Double) -> Shape { .line(pts, width: w) }
