import XCTest
@testable import LoomKit

final class ClothTests: XCTestCase {
    private func pick(_ across: Int, _ fill: ThreadColor, marking index: Int? = nil, as mark: ThreadColor = .slip) -> [ThreadColor] {
        var p = [ThreadColor](repeating: fill, count: across)
        if let index { p[index] = mark }
        return p
    }

    private func sample(across: Int, picks n: Int) -> Cloth {
        var c = Cloth(across: across)
        for i in 0..<n {
            c.append(pick: pick(across, ThreadColor(rawValue: UInt8(i % 4))!, marking: i % across, as: .red))
        }
        return c
    }

    func testAppendAndRead() {
        var c = Cloth(across: 7)
        XCTAssertEqual(c.across, 7)
        XCTAssertEqual(c.firstPick, 0)
        XCTAssertEqual(c.endPick, 0)
        c.append(pick: pick(7, .clay, marking: 5))
        c.append(pick: pick(7, .glaze))
        XCTAssertEqual(c.endPick, 2)
        XCTAssertEqual(c.color(pick: 0, at: 5), .slip)
        XCTAssertEqual(c.color(pick: 0, at: 6), .clay)
        XCTAssertEqual(c.color(pick: 1, at: 6), .glaze)
    }

    func testDropKeepsIndices() {
        var c = sample(across: 9, picks: 10)
        let before = c.color(pick: 7, at: 3)
        c.dropPicks(before: 4)
        XCTAssertEqual(c.firstPick, 4)
        XCTAssertEqual(c.endPick, 10)
        XCTAssertEqual(c.color(pick: 7, at: 3), before)
        c.dropPicks(before: 2)
        XCTAssertEqual(c.firstPick, 4)
        c.dropPicks(before: 99)
        XCTAssertEqual(c.firstPick, 10)
        XCTAssertEqual(c.endPick, 10)
    }

    func testRoundTrip() throws {
        for across in [240, 178, 7] {
            var c = sample(across: across, picks: 37)
            XCTAssertEqual(try Cloth(decoding: c.encoded()), c)
            c.dropPicks(before: 11)
            let back = try Cloth(decoding: c.encoded())
            XCTAssertEqual(back, c)
            XCTAssertEqual(back.firstPick, 11)
            XCTAssertEqual(back.across, across)
            XCTAssertEqual(back.color(pick: 20, at: 5), c.color(pick: 20, at: 5))
        }
    }

    func testEmptyRoundTrip() throws {
        XCTAssertEqual(try Cloth(decoding: Cloth(across: 240).encoded()), Cloth(across: 240))
    }

    func testCorruptDataThrows() {
        XCTAssertThrowsError(try Cloth(decoding: Data([1, 2, 3])))
        var truncated = sample(across: 12, picks: 5).encoded()
        truncated.removeLast(3)
        XCTAssertThrowsError(try Cloth(decoding: truncated))
    }
}
