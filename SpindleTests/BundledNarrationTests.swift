import XCTest
import AVFoundation
import LoomKit
import Packs
@testable import Spindle

/// The recordings shipped in the app: one audio file and one timings file a
/// story. A story may have none, and is then read by the device's own voice.
final class BundledNarrationTests: XCTestCase {
    /// The recordings Spindle began with. One added since needs no line here.
    private let firstTen = ["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche", "orpheus", "orpheus-sirens"]

    func testTheFirstTenPlayTheirRecordings() throws {
        for id in firstTen {
            XCTAssertNotNil(greek.recording(for: id), "\(id) has no recording")
            XCTAssertTrue(NarrationFactory.make(for: try greek.story(id: id), in: greek) is BundledNarrationPlayer, "\(id) should play its recording")
        }
    }

    func testEveryRecordingMatchesItsWords() throws {
        for (pack, story) in try Packs.all().flatMap({ pack in pack.stories().map { (pack, $0) } }) {
            let id = "\(pack.id)/\(story.id)"
            guard let recording = pack.recording(for: story.id) else { continue }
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

    func testEveryStoryIsToldByItsRecordingOrElseTheDevicesVoice() throws {
        for (pack, story) in try Packs.all().flatMap({ pack in pack.stories().map { (pack, $0) } }) {
            let player = NarrationFactory.make(for: story, in: pack)
            if pack.recording(for: story.id) != nil {
                XCTAssertTrue(player is BundledNarrationPlayer, "\(pack.id)/\(story.id) should play its recording")
                XCTAssertNotNil(player.remaining)
            } else {
                XCTAssertTrue(player is SpeechNarrationPlayer, "\(pack.id)/\(story.id) has no recording and should be spoken")
            }
        }
    }

    func testStoryWithoutRecordingIsSpoken() throws {
        let quiet = try pack("one", stories: ["theseus": script("Not the Greek one")])
        XCTAssertTrue(NarrationFactory.make(for: try quiet.story(id: "theseus"), in: quiet) is SpeechNarrationPlayer)
    }
}
