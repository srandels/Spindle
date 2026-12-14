import Foundation

/// A point in thread units: x to the right, y downward.
public struct Point: Equatable, Sendable {
    public var x: Double
    public var y: Double

    public init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }

    static func + (a: Point, b: Point) -> Point { Point(a.x + b.x, a.y + b.y) }
    static func - (a: Point, b: Point) -> Point { Point(a.x - b.x, a.y - b.y) }
    static func * (a: Point, k: Double) -> Point { Point(a.x * k, a.y * k) }

    /// The point `length` away from here at `degrees`, where 0 points straight
    /// down and positive angles swing toward +x (forward for a figure facing
    /// right).
    func stepped(_ length: Double, degrees: Double) -> Point {
        let r = degrees * .pi / 180
        return Point(x + sin(r) * length, y + cos(r) * length)
    }

    func lerp(_ other: Point, _ t: Double) -> Point {
        Point(x + (other.x - x) * t, y + (other.y - y) * t)
    }
}

/// A flat shape that can be turned into threads.
public enum Shape: Equatable, Sendable {
    case polygon([Point])
    /// `rotation` is in degrees, clockwise on screen.
    case ellipse(center: Point, rx: Double, ry: Double, rotation: Double)
    /// A limb: a line with a round end of radius `r0` at `from` and `r1` at `to`.
    case capsule(from: Point, to: Point, r0: Double, r1: Double)
    /// A polyline of even thickness with round joins.
    case line([Point], width: Double)
}

/// A figure or object as a list of coloured shapes, painted in order, with
/// named points other code can attach things to.
public struct Drawing: Equatable, Sendable {
    public struct Mark: Equatable, Sendable {
        public var shape: Shape
        public var color: ThreadColor
    }

    public var marks: [Mark] = []
    /// Named points: "feet", "head", "hand", "backHand", "thread".
    public var anchors: [String: Point] = [:]

    public init() {}

    public mutating func add(_ shape: Shape, _ color: ThreadColor) {
        marks.append(Mark(shape: shape, color: color))
    }

    /// Adds another drawing's marks on top of this one's. Anchors are not merged.
    public mutating func append(_ other: Drawing) {
        marks.append(contentsOf: other.marks)
    }

    public var bounds: (minX: Double, minY: Double, maxX: Double, maxY: Double)? {
        var box: (Double, Double, Double, Double)?
        func grow(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) {
            if let b = box {
                box = (min(b.0, x0), min(b.1, y0), max(b.2, x1), max(b.3, y1))
            } else {
                box = (x0, y0, x1, y1)
            }
        }
        for mark in marks {
            switch mark.shape {
            case .polygon(let points):
                for p in points { grow(p.x, p.y, p.x, p.y) }
            case .ellipse(let c, let rx, let ry, let rotation):
                let r = rotation * .pi / 180
                let ex = (rx * rx * cos(r) * cos(r) + ry * ry * sin(r) * sin(r)).squareRoot()
                let ey = (rx * rx * sin(r) * sin(r) + ry * ry * cos(r) * cos(r)).squareRoot()
                grow(c.x - ex, c.y - ey, c.x + ex, c.y + ey)
            case .capsule(let a, let b, let r0, let r1):
                grow(a.x - r0, a.y - r0, a.x + r0, a.y + r0)
                grow(b.x - r1, b.y - r1, b.x + r1, b.y + r1)
            case .line(let points, let width):
                for p in points { grow(p.x - width / 2, p.y - width / 2, p.x + width / 2, p.y + width / 2) }
            }
        }
        return box.map { (minX: $0.0, minY: $0.1, maxX: $0.2, maxY: $0.3) }
    }

    /// Mirrors about x = 0 (if asked), then scales, then moves.
    public func transformed(scale: Double, mirrored: Bool, dx: Double, dy: Double) -> Drawing {
        let flip: Double = mirrored ? -1 : 1
        func map(_ p: Point) -> Point { Point(p.x * flip * scale + dx, p.y * scale + dy) }
        var out = Drawing()
        out.marks.reserveCapacity(marks.count)
        for mark in marks {
            let shape: Shape
            switch mark.shape {
            case .polygon(let points):
                shape = .polygon(points.map(map))
            case .ellipse(let c, let rx, let ry, let rotation):
                shape = .ellipse(center: map(c), rx: rx * scale, ry: ry * scale, rotation: mirrored ? -rotation : rotation)
            case .capsule(let a, let b, let r0, let r1):
                shape = .capsule(from: map(a), to: map(b), r0: r0 * scale, r1: r1 * scale)
            case .line(let points, let width):
                shape = .line(points.map(map), width: max(1, width * scale))
            }
            out.marks.append(Mark(shape: shape, color: mark.color))
        }
        for (name, point) in anchors { out.anchors[name] = map(point) }
        return out
    }
}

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
