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

    private func folder(_ files: [String: String]) throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("charts-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        for (name, text) in files { try Data(text.utf8).write(to: folder.appendingPathComponent(name)) }
        return folder
    }

    func testAFolderOfCharts() throws {
        let lib = try MotifLibrary(folder: try folder(["owl.motif": "#.\n.#\n", "star.motif": "#\n", "README.md": "not a chart"]))
        XCTAssertEqual(lib.names, ["owl", "star"])
        XCTAssertEqual(lib["owl"], try Motif(name: "owl", chart: "#.\n.#"))
    }

    func testAFolderWithoutChartsThrows() throws {
        let empty = try folder(["README.md": "not a chart"])
        XCTAssertThrowsError(try MotifLibrary(folder: empty)) { XCTAssertEqual($0 as? MotifError, .missingResources) }
        let missing = empty.appendingPathComponent("nowhere")
        XCTAssertThrowsError(try MotifLibrary(folder: missing)) { XCTAssertEqual($0 as? MotifError, .missingResources) }
        let bad = try folder(["bad.motif": "#x\n"])
        XCTAssertThrowsError(try MotifLibrary(folder: bad)) { XCTAssertEqual($0 as? MotifError, .badCharacter) }
    }
}
