import XCTest
import LoomKit
@testable import Spindle

final class NarrationTests: XCTestCase {
    private func story() throws -> Story {
        try Story(id: "t", markup: "title: A Test\n\n[[scene: hero stand]]\nOne two three four five.\n")
    }

    /// One second of silence as a WAV file.
    private func silentAudio() throws -> URL {
        let rate: UInt32 = 8000
        let samples = Int(rate)
        var data = Data()
        func append32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func append16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8)); append32(UInt32(36 + samples * 2))
        data.append(contentsOf: Array("WAVEfmt ".utf8)); append32(16); append16(1); append16(1)
        append32(rate); append32(rate * 2); append16(2); append16(16)
        data.append(contentsOf: Array("data".utf8)); append32(UInt32(samples * 2))
        data.append(Data(count: samples * 2))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("silence-\(UUID().uuidString).wav")
        try data.write(to: url)
        return url
    }

    func testFactoryFallsBackToSpeechWhenNoAudio() throws {
        let player = NarrationFactory.make(for: try story(), bundle: Bundle(for: NarrationTests.self))
        XCTAssertTrue(player is SpeechNarrationPlayer)
        XCTAssertNil(player.currentWordIndex)
        XCTAssertNil(player.remaining)
        XCTAssertFalse(player.isFinished)
    }

    func testSpeechRangeToWordIndex() {
        let text = "One two three\n\nfour  "
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 0, in: text), 0)
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 8, in: text), 2)
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 10, in: text), 2)
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 14, in: text), 2, "white space belongs to the word before")
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 15, in: text), 3)
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 20, in: text), 3)
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 500, in: text), 3)
        XCTAssertEqual(SpeechNarrationPlayer.wordIndex(forCharacterLocation: 0, in: ""), 0)
    }

    func testBundledPlayerClampsTimings() throws {
        let timings = WordTimings(starts: [0, 0.2, 0.4], ends: [0.2, 0.4, 0.6])
        let player = try BundledNarrationPlayer(audioURL: try silentAudio(), timings: timings, wordCount: 5)
        XCTAssertNil(player.currentWordIndex)
        XCTAssertFalse(player.isPlaying)
        XCTAssertFalse(player.isFinished)
        XCTAssertEqual(player.progress, 0, accuracy: 0.001)
        XCTAssertEqual(player.remaining ?? 0, 1, accuracy: 0.05)
    }

    func testSeekBackClampsAtStart() throws {
        let timings = WordTimings(starts: [0, 0.2, 0.4], ends: [0.2, 0.4, 0.6])
        let player = try BundledNarrationPlayer(audioURL: try silentAudio(), timings: timings, wordCount: 3)
        player.seek(by: 0.5)
        XCTAssertEqual(player.progress, 0.5, accuracy: 0.05)
        player.seek(by: -30)
        XCTAssertEqual(player.progress, 0, accuracy: 0.001)
        player.seek(by: 30)
        XCTAssertLessThanOrEqual(player.progress, 1)
        XCTAssertFalse(player.isFinished)
    }

    func testARecordingThatCannotBeDecodedFailsAndFinishes() throws {
        let timings = WordTimings(starts: [0, 0.2, 0.4], ends: [0.2, 0.4, 0.6])
        let player = try BundledNarrationPlayer(audioURL: try silentAudio(), timings: timings, wordCount: 3)
        XCTAssertFalse(player.hasFailed)
        player.decodeFailed()
        XCTAssertTrue(player.hasFailed)
        XCTAssertTrue(player.isFinished, "a session waiting on the voice must not wait for ever")
    }

    func testStoredTimingsDecode() throws {
        let timings = try StoredTimings.decode(Data(#"{"starts":[0,0.5],"ends":[0.4,0.9]}"#.utf8))
        XCTAssertEqual(timings.wordIndex(at: 0.6), 1)
        XCTAssertThrowsError(try StoredTimings.decode(Data("{}".utf8)))
    }

    func testStoppedPlayerIsFinished() throws {
        let player = SpeechNarrationPlayer(story: try story())
        player.stop()
        XCTAssertTrue(player.isFinished)
        XCTAssertEqual(player.progress, 1)
    }
}
