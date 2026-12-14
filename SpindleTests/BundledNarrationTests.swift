import XCTest
import AVFoundation
import LoomKit
@testable import Spindle

/// The recordings shipped in the app: one audio file and one timings file a story.
final class BundledNarrationTests: XCTestCase {
    func testEveryStoryHasARecordingThatMatchesItsWords() throws {
        for story in greek.stories() {
            let id = story.id
            let recording = try XCTUnwrap(greek.recording(for: id), "\(id) has no recording")
            let audio = recording.audio
            let timings = try JSONDecoder().decode(WordTimings.self, from: Data(contentsOf: recording.timings))
            XCTAssertEqual(timings.starts.count, story.words.count, "\(id): one start for each word")
            XCTAssertEqual(timings.ends.count, story.words.count, "\(id): one end for each word")
            XCTAssertEqual(timings.starts, timings.starts.sorted(), "\(id): starts never run backwards")
            for (start, end) in zip(timings.starts, timings.ends) {
                XCTAssertLessThanOrEqual(start, end, "\(id): a word ends after it starts")
            }
            let duration = try AVAudioPlayer(contentsOf: audio).duration
            let lastEnd = try XCTUnwrap(timings.ends.last)
            XCTAssertLessThanOrEqual(lastEnd, duration + 0.1, "\(id): the last word is inside the audio")
            XCTAssertGreaterThan(lastEnd, duration - 2, "\(id): the audio ends soon after the last word")
            let least: TimeInterval = story.words.count < 900 ? 150 : 300
            XCTAssertGreaterThan(duration, least, "\(id): a story lasts minutes, a short one a few")
        }
    }

    func testEveryRecordedStoryIsPlayedFromItsRecording() throws {
        XCTAssertEqual(greek.stories().count, 10)
        for story in greek.stories() {
            let player = NarrationFactory.make(for: story, in: greek)
            XCTAssertTrue(player is BundledNarrationPlayer, "\(story.id) should play its recording")
            XCTAssertNotNil(player.remaining)
        }
    }

    func testStoryWithoutRecordingIsSpoken() throws {
        let quiet = try pack("one", stories: ["theseus": script("Not the Greek one")])
        XCTAssertTrue(NarrationFactory.make(for: try quiet.story(id: "theseus"), in: quiet) is SpeechNarrationPlayer)
    }
}
