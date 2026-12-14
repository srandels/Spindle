import SwiftUI
import LoomKit

/// Outlines drawn as a brush would: nearly true, never quite. The same seed
/// always gives the same outline, so nothing shimmers from frame to frame.
private func wobbled(_ points: [(point: CGPoint, normal: CGVector)], seed: UInt64, wobble: CGFloat) -> [CGPoint] {
    points.enumerated().map { i, entry in
        let unit = CGFloat(hash2(i, 0x0B, seed: seed) % 2001) / 1000 - 1
        return CGPoint(x: entry.point.x + entry.normal.dx * unit * wobble, y: entry.point.y + entry.normal.dy * unit * wobble)
    }
}

/// A closed curve through the midpoints of a ring of points.
private func closedCurve(_ points: [CGPoint]) -> Path {
    var path = Path()
    guard points.count >= 3 else { return path }
    func mid(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }
    path.move(to: mid(points[points.count - 1], points[0]))
    for i in 0..<points.count {
        path.addQuadCurve(to: mid(points[i], points[(i + 1) % points.count]), control: points[i])
    }
    path.closeSubpath()
    return path
}

struct RoughRectangle: SwiftUI.Shape {
    var seed: UInt64
    var wobble: CGFloat = 1.6
    var cornerRadius: CGFloat = 4

    init(seed: UInt64, wobble: CGFloat = 1.6, cornerRadius: CGFloat = 4) {
        self.seed = seed
        self.wobble = wobble
        self.cornerRadius = cornerRadius
    }

    func path(in rect: CGRect) -> Path {
        guard rect.width > 0, rect.height > 0 else { return Path() }
        let r = min(cornerRadius, rect.width / 2, rect.height / 2)
        var ring: [(point: CGPoint, normal: CGVector)] = []
        func edge(from a: CGPoint, to b: CGPoint, normal: CGVector) {
            let length = hypot(b.x - a.x, b.y - a.y)
            let steps = max(1, Int(length / 8))
            for i in 0..<steps {
                let t = CGFloat(i) / CGFloat(steps)
                ring.append((CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t), normal))
            }
        }
        // Clockwise from the top left; each corner is cut by one point.
        let k = r * 0.3
        edge(from: CGPoint(x: rect.minX + r, y: rect.minY), to: CGPoint(x: rect.maxX - r, y: rect.minY), normal: CGVector(dx: 0, dy: -1))
        ring.append((CGPoint(x: rect.maxX - k, y: rect.minY + k), CGVector(dx: 0, dy: 0)))
        edge(from: CGPoint(x: rect.maxX, y: rect.minY + r), to: CGPoint(x: rect.maxX, y: rect.maxY - r), normal: CGVector(dx: 1, dy: 0))
        ring.append((CGPoint(x: rect.maxX - k, y: rect.maxY - k), CGVector(dx: 0, dy: 0)))
        edge(from: CGPoint(x: rect.maxX - r, y: rect.maxY), to: CGPoint(x: rect.minX + r, y: rect.maxY), normal: CGVector(dx: 0, dy: 1))
        ring.append((CGPoint(x: rect.minX + k, y: rect.maxY - k), CGVector(dx: 0, dy: 0)))
        edge(from: CGPoint(x: rect.minX, y: rect.maxY - r), to: CGPoint(x: rect.minX, y: rect.minY + r), normal: CGVector(dx: -1, dy: 0))
        ring.append((CGPoint(x: rect.minX + k, y: rect.minY + k), CGVector(dx: 0, dy: 0)))
        return closedCurve(wobbled(ring, seed: seed, wobble: wobble))
    }
}

struct RoughCircle: SwiftUI.Shape {
    var seed: UInt64
    var wobble: CGFloat = 1.6

    init(seed: UInt64, wobble: CGFloat = 1.6) {
        self.seed = seed
        self.wobble = wobble
    }

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        guard radius > 0 else { return Path() }
        let count = max(8, Int(2 * .pi * radius / 8))
        var ring: [(point: CGPoint, normal: CGVector)] = []
        for i in 0..<count {
            let a = 2 * CGFloat.pi * CGFloat(i) / CGFloat(count)
            // Control points sit a little outside the circle so the curve through their midpoints lies on it.
            let out = radius / cos(.pi / CGFloat(count))
            ring.append((CGPoint(x: rect.midX + cos(a) * out, y: rect.midY + sin(a) * out), CGVector(dx: cos(a), dy: sin(a))))
        }
        return closedCurve(wobbled(ring, seed: seed, wobble: wobble))
    }
}

/// A horizontal brushed line across the width of its rectangle.
struct RoughLine: SwiftUI.Shape {
    var seed: UInt64
    var wobble: CGFloat = 1.2

    init(seed: UInt64, wobble: CGFloat = 1.2) {
        self.seed = seed
        self.wobble = wobble
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard rect.width > 0 else { return path }
        let steps = max(2, Int(rect.width / 8))
        var ring: [(point: CGPoint, normal: CGVector)] = []
        for i in 0...steps {
            ring.append((CGPoint(x: rect.minX + rect.width * CGFloat(i) / CGFloat(steps), y: rect.midY), CGVector(dx: 0, dy: 1)))
        }
        let points = wobbled(ring, seed: seed, wobble: wobble)
        path.move(to: CGPoint(x: rect.minX, y: points[0].y))
        for i in 1..<points.count {
            let previous = points[i - 1], here = points[i]
            path.addQuadCurve(to: CGPoint(x: (previous.x + here.x) / 2, y: (previous.y + here.y) / 2), control: previous)
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: points[points.count - 1].y))
        return path
    }
}
