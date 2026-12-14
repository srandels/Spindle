import XCTest
@testable import LoomKit

final class PanelTests: XCTestCase {
    private func count(_ p: Panel, _ c: ThreadColor) -> Int {
        var n = 0
        for y in 0..<p.height { for x in 0..<p.width where p[x, y] == c { n += 1 } }
        return n
    }

    func testPolygonFillsSquareExactly() {
        var p = Panel(width: 10, height: 10, fill: .clay)
        p.draw(.polygon([Point(2, 2), Point(6, 2), Point(6, 6), Point(2, 6)]), .glaze)
        XCTAssertEqual(count(p, .glaze), 16)
        XCTAssertEqual(p[2, 2], .glaze)
        XCTAssertEqual(p[5, 5], .glaze)
        XCTAssertEqual(p[6, 6], .clay)
        XCTAssertEqual(p[1, 2], .clay)
    }

    func testPolygonIsEvenOddAndHandlesConcave() {
        var p = Panel(width: 12, height: 12, fill: .clay)
        // An L: the top-right quarter is a notch.
        p.draw(.polygon([Point(0, 0), Point(5, 0), Point(5, 5), Point(10, 5), Point(10, 10), Point(0, 10)]), .glaze)
        XCTAssertEqual(p[2, 2], .glaze)
        XCTAssertEqual(p[7, 7], .glaze)
        XCTAssertEqual(p[7, 2], .clay)
        XCTAssertEqual(count(p, .glaze), 75)
    }

    func testEllipseAreaIsClose() {
        var p = Panel(width: 40, height: 40, fill: .clay)
        p.draw(.ellipse(center: Point(20, 20), rx: 10, ry: 6, rotation: 0), .glaze)
        let area = Double.pi * 60
        XCTAssertEqual(Double(count(p, .glaze)), area, accuracy: area * 0.04)
    }

    func testRotatedEllipseDiffers() {
        var a = Panel(width: 40, height: 40, fill: .clay), b = a
        a.draw(.ellipse(center: Point(20, 20), rx: 12, ry: 4, rotation: 0), .glaze)
        b.draw(.ellipse(center: Point(20, 20), rx: 12, ry: 4, rotation: 90), .glaze)
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(a[30, 20], .glaze)
        XCTAssertEqual(b[30, 20], .clay)
        XCTAssertEqual(b[20, 30], .glaze)
    }

    func testCapsuleTapers() {
        var p = Panel(width: 40, height: 20, fill: .clay)
        p.draw(.capsule(from: Point(6, 10), to: Point(32, 10), r0: 4, r1: 1), .glaze)
        func width(atX x: Int) -> Int { (0..<20).filter { p[x, $0] == .glaze }.count }
        XCTAssertGreaterThan(width(atX: 7), width(atX: 30))
        XCTAssertEqual(p[3, 10], .glaze)   // start cap
        XCTAssertEqual(p[32, 10], .glaze)  // end cap
        XCTAssertEqual(p[36, 10], .clay)
    }

    func testLineWidth() {
        var p = Panel(width: 20, height: 12, fill: .clay)
        p.draw(.line([Point(3, 6.5), Point(16, 6.5)], width: 3), .slip) // along the centre of row 6
        XCTAssertEqual((0..<12).filter { p[9, $0] == .slip }.count, 3)
    }

    func testWritesOutsideAreIgnored() {
        var p = Panel(width: 4, height: 4, fill: .clay)
        p[-1, 0] = .red
        p[4, 4] = .red
        p.draw(.ellipse(center: Point(0, 0), rx: 30, ry: 30, rotation: 0), .glaze)
        XCTAssertEqual(count(p, .glaze), 16)
        XCTAssertEqual(p[-5, 2], .clay)
    }

    func testLaterMarksPaintOver() {
        var d = Drawing()
        d.add(.polygon([Point(0, 0), Point(8, 0), Point(8, 8), Point(0, 8)]), .glaze)
        d.add(.polygon([Point(2, 2), Point(4, 2), Point(4, 4), Point(2, 4)]), .slip)
        var p = Panel(width: 8, height: 8, fill: .clay)
        p.draw(d)
        XCTAssertEqual(p[3, 3], .slip)
        XCTAssertEqual(p[6, 6], .glaze)
    }

    func testMirrorFlipsAboutZero() {
        var d = Drawing()
        d.add(.polygon([Point(2, 0), Point(5, 0), Point(5, 3), Point(2, 3)]), .glaze)
        d.anchors["hand"] = Point(4, 1)
        let m = d.transformed(scale: 1, mirrored: true, dx: 0, dy: 0)
        let b = m.bounds!
        XCTAssertEqual(b.minX, -5, accuracy: 0.001)
        XCTAssertEqual(b.maxX, -2, accuracy: 0.001)
        XCTAssertEqual(m.anchors["hand"], Point(-4, 1))
    }

    func testTransformScalesAndOffsets() {
        var d = Drawing()
        d.add(.capsule(from: Point(0, 0), to: Point(10, 0), r0: 2, r1: 2), .glaze)
        d.anchors["feet"] = Point(1, 1)
        let t = d.transformed(scale: 2, mirrored: false, dx: 100, dy: 50)
        let b = t.bounds!
        XCTAssertEqual(b.minX, 96, accuracy: 0.001)
        XCTAssertEqual(b.maxX, 124, accuracy: 0.001)
        XCTAssertEqual(b.minY, 46, accuracy: 0.001)
        XCTAssertEqual(t.anchors["feet"], Point(102, 52))
    }

    func testStampMotif() throws {
        let m = try Motif(name: "x", chart: "#.\n.#\n")
        var p = Panel(width: 6, height: 6, fill: .clay)
        p.stamp(m, x: 2, y: 3, .red)
        XCTAssertEqual(p[2, 3], .red)
        XCTAssertEqual(p[3, 4], .red)
        XCTAssertEqual(p[3, 3], .clay)
        XCTAssertEqual(count(p, .red), 2)
    }

    func testBounds() {
        var d = Drawing()
        XCTAssertNil(d.bounds)
        d.add(.ellipse(center: Point(10, 10), rx: 4, ry: 2, rotation: 0), .glaze)
        d.add(.line([Point(0, 0), Point(0, 20)], width: 2), .slip)
        let b = d.bounds!
        XCTAssertEqual(b.minX, -1, accuracy: 0.001)
        XCTAssertEqual(b.maxX, 14, accuracy: 0.001)
        XCTAssertEqual(b.minY, -1, accuracy: 0.001)
        XCTAssertEqual(b.maxY, 21, accuracy: 0.001)
    }

    // MARK: A backdrop

    private func backdrop(_ w: Int, _ h: Int) -> Panel { Panel(width: w, height: h, fill: .slip) }

    func testBackdropFillsOpenGround() {
        let p = Panel(width: 20, height: 20, fill: .clay).underlaid(with: backdrop(20, 20), rim: 2)
        XCTAssertEqual(count(p, .slip), 400)
    }

    func testBackdropKeepsARimRoundWhatIsDrawn() {
        var p = Panel(width: 20, height: 20, fill: .clay)
        p[10, 10] = .glaze
        let d = p.underlaid(with: backdrop(20, 20), rim: 2)
        XCTAssertEqual(d[10, 10], .glaze)
        for y in 8...12 { for x in 8...12 where (x, y) != (10, 10) { XCTAssertEqual(d[x, y], .clay, "\(x),\(y)") } }
        XCTAssertEqual(d[7, 10], .slip)
        XCTAssertEqual(d[13, 13], .slip)
        XCTAssertEqual(count(d, .slip), 400 - 25)
    }

    func testBackdropStaysOutOfEnclosedGround() {
        var p = Panel(width: 20, height: 20, fill: .clay)
        for i in 4...15 { p[i, 4] = .glaze; p[i, 15] = .glaze; p[4, i] = .glaze; p[15, i] = .glaze }
        let d = p.underlaid(with: backdrop(20, 20), rim: 2)
        XCTAssertEqual(d[10, 10], .clay)
        XCTAssertEqual(d[0, 0], .slip)
        XCTAssertEqual(d[4, 4], .glaze)
    }

    func testBackdropOfTheWrongSizeIsIgnored() {
        var p = Panel(width: 20, height: 20, fill: .clay)
        p[3, 3] = .red
        XCTAssertEqual(p.underlaid(with: backdrop(10, 10), rim: 2), p)
    }

    func testBackdropMayLeaveGroundBare() {
        var b = Panel(width: 20, height: 20, fill: .clay)
        b[5, 5] = .red
        let d = Panel(width: 20, height: 20, fill: .clay).underlaid(with: b, rim: 2)
        XCTAssertEqual(count(d, .red), 1)
        XCTAssertEqual(count(d, .clay), 399)
    }
}
