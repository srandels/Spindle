import XCTest
@testable import LoomKit

final class FriezeTests: XCTestCase {
    private func column(_ fill: ThreadColor, marking row: Int? = nil, as mark: ThreadColor = .slip) -> [ThreadColor] {
        var c = [ThreadColor](repeating: fill, count: Frieze.rows)
        if let row { c[row] = mark }
        return c
    }

    private func sample(columns n: Int) -> Frieze {
        var f = Frieze()
        for i in 0..<n {
            f.append(column: column(ThreadColor(rawValue: UInt8(i % 4))!, marking: i % Frieze.rows, as: .red))
        }
        return f
    }

    func testAppendAndRead() {
        var f = Frieze()
        XCTAssertEqual(f.firstColumn, 0)
        XCTAssertEqual(f.endColumn, 0)
        f.append(column: column(.clay, marking: 5))
        f.append(column: column(.glaze))
        XCTAssertEqual(f.endColumn, 2)
        XCTAssertEqual(f.color(column: 0, row: 5), .slip)
        XCTAssertEqual(f.color(column: 0, row: 6), .clay)
        XCTAssertEqual(f.color(column: 1, row: 129), .glaze)
    }

    func testDropKeepsIndices() {
        var f = sample(columns: 10)
        let before = f.color(column: 7, row: 3)
        f.dropColumns(before: 4)
        XCTAssertEqual(f.firstColumn, 4)
        XCTAssertEqual(f.endColumn, 10)
        XCTAssertEqual(f.color(column: 7, row: 3), before)
        f.dropColumns(before: 2) // already dropped: no change
        XCTAssertEqual(f.firstColumn, 4)
    }

    func testRoundTrip() throws {
        var f = sample(columns: 37)
        XCTAssertEqual(try Frieze(decoding: f.encoded()), f)
        f.dropColumns(before: 11)
        let back = try Frieze(decoding: f.encoded())
        XCTAssertEqual(back, f)
        XCTAssertEqual(back.firstColumn, 11)
        XCTAssertEqual(back.color(column: 20, row: 20), f.color(column: 20, row: 20))
    }

    func testEmptyRoundTrip() throws {
        XCTAssertEqual(try Frieze(decoding: Frieze().encoded()), Frieze())
    }

    func testCorruptDataThrows() {
        XCTAssertThrowsError(try Frieze(decoding: Data([1, 2, 3])))
        var truncated = sample(columns: 5).encoded()
        truncated.removeLast(10)
        XCTAssertThrowsError(try Frieze(decoding: truncated))
    }
}
