import XCTest
@testable import LoomKit

final class WordTimingsTests: XCTestCase {
    private let t = WordTimings(starts: [1.0, 2.0, 4.0], ends: [1.5, 2.5, 4.5])

    func testBeforeFirstWordIsNil() {
        XCTAssertNil(t.wordIndex(at: 0))
        XCTAssertNil(t.wordIndex(at: 0.99))
        XCTAssertNil(t.wordIndex(at: -3))
    }

    func testDuringWord() {
        XCTAssertEqual(t.wordIndex(at: 1.0), 0)
        XCTAssertEqual(t.wordIndex(at: 1.2), 0)
        XCTAssertEqual(t.wordIndex(at: 2.4), 1)
    }

    func testHoldsThroughSilence() {
        XCTAssertEqual(t.wordIndex(at: 1.8), 0)
        XCTAssertEqual(t.wordIndex(at: 3.9), 1)
    }

    func testAfterEndIsLastWord() {
        XCTAssertEqual(t.wordIndex(at: 4.5), 2)
        XCTAssertEqual(t.wordIndex(at: 900), 2)
    }

    private func align(_ text: String, words: [String]) throws -> WordTimings {
        let chars = text.map(String.init)
        let starts = chars.indices.map { Double($0) * 0.1 }
        let ends = chars.indices.map { Double($0) * 0.1 + 0.1 }
        return try WordTimings.fromCharacterAlignment(characters: chars, starts: starts, ends: ends, words: words)
    }

    func testAlignmentGroupsCharactersIntoWords() throws {
        let w = try align("Hi there.", words: ["Hi", "there."])
        XCTAssertEqual(w.starts.count, 2)
        XCTAssertEqual(w.starts[0], 0.0, accuracy: 1e-9)
        XCTAssertEqual(w.ends[0], 0.2, accuracy: 1e-9)
        XCTAssertEqual(w.starts[1], 0.3, accuracy: 1e-9)
        XCTAssertEqual(w.ends[1], 0.9, accuracy: 1e-9)
    }

    func testAlignmentIgnoresWhitespaceRuns() throws {
        let w = try align("  Hi  \n\nthere. ", words: ["Hi", "there."])
        XCTAssertEqual(w.starts.count, 2)
        XCTAssertEqual(w.starts[0], 0.2, accuracy: 1e-9)
        XCTAssertEqual(w.starts[1], 0.8, accuracy: 1e-9)
    }

    func testAlignmentMismatchThrows() {
        XCTAssertThrowsError(try align("Hi there.", words: ["Hi", "then."])) { XCTAssertEqual($0 as? TimingError, .mismatch) }
        XCTAssertThrowsError(try align("Hi there.", words: ["Hi"])) { XCTAssertEqual($0 as? TimingError, .mismatch) }
        XCTAssertThrowsError(try WordTimings.fromCharacterAlignment(characters: ["H", "i"], starts: [0], ends: [0.1, 0.2], words: ["Hi"])) {
            XCTAssertEqual($0 as? TimingError, .mismatch)
        }
    }

    func testCodableRoundTrip() throws {
        let data = try JSONEncoder().encode(t)
        XCTAssertEqual(try JSONDecoder().decode(WordTimings.self, from: data), t)
        let plain = try JSONDecoder().decode(WordTimings.self, from: Data(#"{"starts":[0.5,1],"ends":[0.9,1.4]}"#.utf8))
        XCTAssertEqual(plain, WordTimings(starts: [0.5, 1], ends: [0.9, 1.4]))
    }

    func testClampToFewerWords() {
        let ten = WordTimings(starts: (0..<10).map(Double.init), ends: (0..<10).map { Double($0) + 0.5 })
        let six = ten.clamped(toWordCount: 6)
        XCTAssertEqual(six.starts.count, 6)
        XCTAssertEqual(six.ends.count, 6)
        XCTAssertEqual(six.wordIndex(at: 100), 5)
    }

    func testClampToMoreWordsPadsWithLastEnd() {
        let six = WordTimings(starts: (0..<6).map(Double.init), ends: (0..<6).map { Double($0) + 0.5 })
        let ten = six.clamped(toWordCount: 10)
        XCTAssertEqual(ten.starts.count, 10)
        XCTAssertEqual(Array(ten.starts[6...]), [5.5, 5.5, 5.5, 5.5])
        XCTAssertEqual(ten.wordIndex(at: 5.2), 5)
        XCTAssertEqual(ten.wordIndex(at: 5.5), 9)
        XCTAssertEqual(ten.wordIndex(at: 1000), 9)
    }

    func testEmptyTimingsNeverCrash() {
        let none = WordTimings(starts: [], ends: [])
        XCTAssertNil(none.wordIndex(at: 3))
        XCTAssertEqual(none.clamped(toWordCount: 0).starts.count, 0)
        XCTAssertEqual(none.clamped(toWordCount: 3).starts, [0, 0, 0])
        XCTAssertEqual(none.clamped(toWordCount: -2).starts.count, 0)
        // Ragged arrays are cut to the shorter.
        XCTAssertEqual(WordTimings(starts: [1, 2, 3], ends: [1.5]).starts.count, 1)
    }
}
