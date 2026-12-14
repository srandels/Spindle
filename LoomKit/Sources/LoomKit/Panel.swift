import Foundation

/// A small rectangle of threads that shapes are painted onto: one scene's
/// worth of cloth before it is woven in.
///
/// A thread at (x, y) is painted when its centre, (x + 0.5, y + 0.5), lies
/// inside the shape.
public struct Panel: Equatable, Sendable {
    public let width: Int
    public let height: Int
    private let fill: ThreadColor
    private var threads: [ThreadColor]

    public init(width: Int, height: Int, fill: ThreadColor) {
        self.width = width
        self.height = height
        self.fill = fill
        threads = [ThreadColor](repeating: fill, count: width * height)
    }

    /// Reads outside the panel return the fill colour; writes outside are ignored.
    public subscript(x: Int, y: Int) -> ThreadColor {
        get {
            guard x >= 0, x < width, y >= 0, y < height else { return fill }
            return threads[y * width + x]
        }
        set {
            guard x >= 0, x < width, y >= 0, y < height else { return }
            threads[y * width + x] = newValue
        }
    }

    public mutating func draw(_ drawing: Drawing) {
        for mark in drawing.marks { draw(mark.shape, mark.color) }
    }

    public mutating func draw(_ shape: Shape, _ color: ThreadColor) {
        switch shape {
        case .polygon(let points):
            fillPolygon(points, color)
        case .ellipse(let center, let rx, let ry, let rotation):
            fillEllipse(center, rx, ry, rotation, color)
        case .capsule(let a, let b, let r0, let r1):
            fillCapsule(a, b, r0, r1, color)
        case .line(let points, let width):
            guard let first = points.first else { return }
            if points.count == 1 {
                fillCapsule(first, first, width / 2, width / 2, color)
            }
            for index in 1..<max(points.count, 1) {
                fillCapsule(points[index - 1], points[index], width / 2, width / 2, color)
            }
        }
    }

    public mutating func stamp(_ motif: Motif, x: Int, y: Int, _ color: ThreadColor) {
        for my in 0..<motif.height {
            for mx in 0..<motif.width where motif.isSet(x: mx, y: my) {
                self[x + mx, y + my] = color
            }
        }
    }

    // MARK: A backdrop

    /// This panel with `backdrop` showing through its open ground: the clay
    /// threads that are joined to the panel's edge through clay, and have
    /// nothing drawn within `rim` threads of them. So whatever is drawn keeps
    /// a rim of bare ground, and ground shut inside a figure stays bare. A
    /// backdrop of another size is ignored.
    public func underlaid(with backdrop: Panel, rim: Int) -> Panel {
        guard backdrop.width == width, backdrop.height == height, width > 0, height > 0 else { return self }
        let w = width, h = height
        // Ground within `rim` of something drawn, by two passes of a running count.
        var near = [Bool](repeating: false, count: w * h)
        var rowHit = [Bool](repeating: false, count: w * h)
        for y in 0..<h {
            var last = Int.min / 2
            for x in 0..<w { if threads[y * w + x] != .clay { last = x }; if x - last <= rim { rowHit[y * w + x] = true } }
            last = Int.max / 2
            for x in stride(from: w - 1, through: 0, by: -1) { if threads[y * w + x] != .clay { last = x }; if last - x <= rim { rowHit[y * w + x] = true } }
        }
        for x in 0..<w {
            var last = Int.min / 2
            for y in 0..<h { if rowHit[y * w + x] { last = y }; if y - last <= rim { near[y * w + x] = true } }
            last = Int.max / 2
            for y in stride(from: h - 1, through: 0, by: -1) { if rowHit[y * w + x] { last = y }; if last - y <= rim { near[y * w + x] = true } }
        }
        // Ground joined to the edge.
        var open = [Bool](repeating: false, count: w * h)
        var stack: [Int] = []
        func visit(_ x: Int, _ y: Int) {
            let i = y * w + x
            if !open[i], threads[i] == .clay { open[i] = true; stack.append(i) }
        }
        for x in 0..<w { visit(x, 0); visit(x, h - 1) }
        for y in 0..<h { visit(0, y); visit(w - 1, y) }
        while let i = stack.popLast() {
            let x = i % w, y = i / w
            if x > 0 { visit(x - 1, y) }
            if x < w - 1 { visit(x + 1, y) }
            if y > 0 { visit(x, y - 1) }
            if y < h - 1 { visit(x, y + 1) }
        }
        var result = self
        for i in 0..<(w * h) where open[i] && !near[i] { result.threads[i] = backdrop.threads[i] }
        return result
    }

    // MARK: Filling

    private func clampedRows(_ minY: Double, _ maxY: Double) -> Range<Int> {
        let lo = max(0, Int((minY - 0.5).rounded(.up)))
        let hi = min(height - 1, Int((maxY - 0.5).rounded(.down)))
        return lo <= hi ? lo..<(hi + 1) : 0..<0
    }

    private func clampedColumns(_ minX: Double, _ maxX: Double) -> Range<Int> {
        let lo = max(0, Int((minX - 0.5).rounded(.up)))
        let hi = min(width - 1, Int((maxX - 0.5).rounded(.down)))
        return lo <= hi ? lo..<(hi + 1) : 0..<0
    }

    private mutating func fillPolygon(_ points: [Point], _ color: ThreadColor) {
        guard points.count >= 3 else { return }
        let minY = points.map(\.y).min()!, maxY = points.map(\.y).max()!
        for y in clampedRows(minY, maxY) {
            let cy = Double(y) + 0.5
            var crossings = [Double]()
            var previous = points[points.count - 1]
            for current in points {
                if (previous.y <= cy) != (current.y <= cy) {
                    let t = (cy - previous.y) / (current.y - previous.y)
                    crossings.append(previous.x + t * (current.x - previous.x))
                }
                previous = current
            }
            crossings.sort()
            var index = 0
            while index + 1 < crossings.count {
                for x in clampedColumns(crossings[index], crossings[index + 1]) {
                    threads[y * width + x] = color
                }
                index += 2
            }
        }
    }

    private mutating func fillEllipse(_ c: Point, _ rx: Double, _ ry: Double, _ rotation: Double, _ color: ThreadColor) {
        guard rx > 0, ry > 0 else { return }
        let r = rotation * .pi / 180
        let cosR = cos(r), sinR = sin(r)
        let reach = max(rx, ry)
        for y in clampedRows(c.y - reach, c.y + reach) {
            for x in clampedColumns(c.x - reach, c.x + reach) {
                let dx = Double(x) + 0.5 - c.x, dy = Double(y) + 0.5 - c.y
                let u = (dx * cosR + dy * sinR) / rx
                let v = (-dx * sinR + dy * cosR) / ry
                if u * u + v * v <= 1 { threads[y * width + x] = color }
            }
        }
    }

    private mutating func fillCapsule(_ a: Point, _ b: Point, _ r0: Double, _ r1: Double, _ color: ThreadColor) {
        let reach = max(r0, r1)
        let abx = b.x - a.x, aby = b.y - a.y
        let lengthSquared = abx * abx + aby * aby
        for y in clampedRows(min(a.y, b.y) - reach, max(a.y, b.y) + reach) {
            for x in clampedColumns(min(a.x, b.x) - reach, max(a.x, b.x) + reach) {
                let px = Double(x) + 0.5, py = Double(y) + 0.5
                var t = 0.0
                if lengthSquared > 0 {
                    t = max(0, min(1, ((px - a.x) * abx + (py - a.y) * aby) / lengthSquared))
                }
                let dx = px - (a.x + abx * t), dy = py - (a.y + aby * t)
                let radius = r0 + (r1 - r0) * t
                if dx * dx + dy * dy <= radius * radius { threads[y * width + x] = color }
            }
        }
    }
}
