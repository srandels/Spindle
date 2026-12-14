import XCTest
import AVFoundation
import LoomKit
@testable import Spindle

/// The recordings shipped in the app: one audio file and one timings file a story.
final class BundledNarrationTests: XCTestCase {
    private func url(_ name: String, _ ext: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "Narration")
            ?? Bundle.main.url(forResource: name, withExtension: ext)
    }

    func testEveryStoryHasARecordingThatMatchesItsWords() throws {
        for id in Story.bundledIDs {
            let story = try Story.bundled(id: id)
            let audio = try XCTUnwrap(url(id, "m4a"), "\(id) has no audio")
            let timingsURL = try XCTUnwrap(url("\(id).timings", "json"), "\(id) has no timings")
            let timings = try StoredTimings.decode(Data(contentsOf: timingsURL))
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

    func testFactoryUsesTheRecording() throws {
        for id in Story.bundledIDs {
            let player = NarrationFactory.make(for: try Story.bundled(id: id))
            XCTAssertTrue(player is BundledNarrationPlayer, "\(id) should play its recording")
            XCTAssertNotNil(player.remaining)
        }
    }
}
