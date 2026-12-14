import XCTest
@testable import LoomKit

final class MotifTests: XCTestCase {
    func testParsesChart() throws {
        let m = try Motif(name: "x", chart: "#.\n.#\n")
        XCTAssertEqual(m.width, 2)
        XCTAssertEqual(m.height, 2)
        XCTAssertTrue(m.isSet(x: 0, y: 0))
        XCTAssertFalse(m.isSet(x: 1, y: 0))
        XCTAssertTrue(m.isSet(x: 1, y: 1))
    }

    func testTrailingNewlineIsOptional() throws {
        XCTAssertEqual(try Motif(name: "x", chart: "#.\n.#"), try Motif(name: "x", chart: "#.\n.#\n"))
    }

    func testRaggedThrows() {
        XCTAssertThrowsError(try Motif(name: "x", chart: "##\n#\n")) { XCTAssertEqual($0 as? MotifError, .ragged) }
    }

    func testBadCharacterThrows() {
        XCTAssertThrowsError(try Motif(name: "x", chart: "#x\n..\n")) { XCTAssertEqual($0 as? MotifError, .badCharacter) }
    }

    func testEmptyThrows() {
        XCTAssertThrowsError(try Motif(name: "x", chart: "")) { XCTAssertEqual($0 as? MotifError, .empty) }
        XCTAssertThrowsError(try Motif(name: "x", chart: "\n\n")) { XCTAssertEqual($0 as? MotifError, .empty) }
    }

    func testOutOfBoundsIsUnset() throws {
        let m = try Motif(name: "x", chart: "##\n##\n")
        XCTAssertFalse(m.isSet(x: -1, y: 0))
        XCTAssertFalse(m.isSet(x: 2, y: 0))
        XCTAssertFalse(m.isSet(x: 0, y: 2))
    }

    func testLibraryLookup() throws {
        let lib = try MotifLibrary(charts: ["b": "#\n", "a": "##\n"])
        XCTAssertEqual(lib.names, ["a", "b"])
        XCTAssertEqual(lib["a"]?.width, 2)
        XCTAssertNil(lib["zzz"])
    }

    func testBundledHasFourteen() throws {
        XCTAssertEqual(try MotifLibrary.bundled().names, [
            "bull", "crown", "flower", "labyrinth", "loom", "owl", "pomegranate",
            "ship", "spider", "star", "sword", "thread", "torch", "wheat",
        ])
    }

    func testBundledFitInField() throws {
        let lib = try MotifLibrary.bundled()
        for name in lib.names {
            let m = try XCTUnwrap(lib[name])
            XCTAssertLessThanOrEqual(m.height, 76, name)
            XCTAssertLessThanOrEqual(m.width, 80, name)
        }
    }
}
