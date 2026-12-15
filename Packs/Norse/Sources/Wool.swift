import Foundation
import LoomKit

/// Drawing as the northern weavings and picture stones draw: flat shapes in
/// one wool, with no shading, parted from each other by a line. A form laid
/// over another keeps a thread of bare ground about it, the way a stone
/// carver's cut line parts an arm from the body behind it, and the pale wools
/// (weld, and undyed white) are edged in woad so that they read on linen.
struct Wool {
    var d = Drawing()

    /// Shapes that make one form: edged all round in `edge`, then filled.
    mutating func form(_ shapes: [Shape], _ fill: ThreadColor, edge: ThreadColor = .clay, by w: Double = 1) {
        for s in shapes { d.add(SerpentDrawing.grown(s, by: w), edge) }
        for s in shapes { d.add(s, fill) }
    }

    /// The same, with the edge run evenly round every corner, however thin:
    /// for ears, tails and whatever else has a point.
    mutating func cut(_ shapes: [Shape], _ fill: ThreadColor, edge: ThreadColor = .clay) {
        for s in shapes {
            if case .polygon(let pts) = s, let first = pts.first { d.add(.line(pts + [first], width: 2), edge) } else { d.add(SerpentDrawing.grown(s, by: 1), edge) }
        }
        for s in shapes { d.add(s, fill) }
    }

    /// A pale form, edged in woad.
    mutating func pale(_ shapes: [Shape], _ fill: ThreadColor = .slip) { form(shapes, fill, edge: .glaze) }

    mutating func flat(_ s: Shape, _ c: ThreadColor) { d.add(s, c) }
    mutating func line(_ pts: [Point], _ width: Double = 1, _ c: ThreadColor = .clay) { d.add(.line(pts, width: width), c) }
    mutating func line(_ pts: [(Double, Double)], _ width: Double = 1, _ c: ThreadColor = .clay) { line(pts.map { Point($0.0, $0.1) }, width, c) }
    mutating func dot(_ p: Point, _ r: Double = 1, _ c: ThreadColor = .clay) { d.add(.ellipse(center: p, rx: r, ry: r, rotation: 0), c) }
    mutating func dot(_ x: Double, _ y: Double, _ r: Double = 1, _ c: ThreadColor = .clay) { dot(Point(x, y), r, c) }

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

/// Points along an ellipse, degrees clockwise from straight up.
func arcPts(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, from: Double, to: Double, steps: Int = 14) -> [Point] {
    (0...steps).map { i in
        let a = (from + (to - from) * Double(i) / Double(steps)) * .pi / 180
        return Point(cx + sin(a) * rx, cy - cos(a) * ry)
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
