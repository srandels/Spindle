import Foundation
import LoomKit
import Packs
import XCTest

/// `<id>.credits.json`: who speaks, and what others may do with the recording.
struct Credits: Decodable {
    enum Licence: String, Decodable {
        case ccBy = "CC-BY-4.0"
        case reserved
    }

    struct Narrator: Decodable {
        let name: String
        let generated: Bool
        /// The service that made the voice. Required when it is generated.
        let service: String?
    }

    let licence: Licence
    let contributor: String
    /// By the name the story gives each narrator, or `narrator` if it names none.
    let narrators: [String: Narrator]
}

/// What every recording must keep to. A story needs no recording at all.
final class RecordingRules: XCTestCase {
    private static let endings = [".m4a", ".timings.json", ".credits.json"]

    private func each(_ body: (_ recording: Recording, _ story: Story, _ label: String) throws -> Void) throws {
        for pack in try Packs.all() {
            for story in pack.stories() {
                if let recording = pack.recording(for: story.id) { try body(recording, story, "\(pack.id)/\(story.id)") }
            }
        }
    }

    func testRecordingsAreComplete() throws {
        for pack in try Packs.all() {
            let folder = pack.resources.appendingPathComponent("Narration", isDirectory: true)
            let files = ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).filter { !$0.hasPrefix(".") }
            let ids = Set(files.flatMap { file in Self.endings.filter(file.hasSuffix).map { String(file.dropLast($0.count)) } })
            for id in ids.sorted() {
                for ending in Self.endings { XCTAssertTrue(files.contains(id + ending), "\(pack.id): \(id)\(ending) is missing") }
                XCTAssertTrue(pack.storyIDs().contains(id), "\(pack.id): a recording of \(id), which is not a story")
            }
        }
    }

    func testTimingsMatchWords() throws {
        // Read plainly: `WordTimings` makes the best of a file whose two lists differ in length.
        struct File: Decodable { let starts: [Double], ends: [Double] }
        try each { recording, story, label in
            let timings = try JSONDecoder().decode(File.self, from: try Data(contentsOf: recording.timings))
            XCTAssertEqual(timings.starts.count, story.words.count, "\(label): one start for each word")
            XCTAssertEqual(timings.ends.count, story.words.count, "\(label): one end for each word")
            let back = zip(timings.starts, timings.starts.dropFirst()).enumerated().first { $0.element.0 > $0.element.1 }?.offset
            XCTAssertNil(back, "\(label): the word after this one starts before it")
        }
    }

    func testAudioSize() throws {
        try each { recording, _, label in
            let size = try Data(contentsOf: recording.audio, options: .mappedIfSafe).count
            XCTAssertGreaterThan(size, 0, label)
            XCTAssertLessThanOrEqual(size, 12_000_000, "\(label): \(size) bytes")
        }
    }

    func testCredits() throws {
        try each { recording, story, label in
            guard let file = recording.credits else { return XCTFail("\(label) has no credits") }
            let credits: Credits
            do {
                credits = try JSONDecoder().decode(Credits.self, from: try Data(contentsOf: file))
            } catch {
                return XCTFail("\(label): the credits cannot be read: \(error)")
            }
            func blank(_ text: String?) -> Bool { (text ?? "").trimmingCharacters(in: .whitespaces).isEmpty }
            XCTAssertFalse(blank(credits.contributor), "\(label): who contributed it?")
            let named = Set(story.narrators.values)
            XCTAssertEqual(Set(credits.narrators.keys), named.isEmpty ? ["narrator"] : named, "\(label): one entry for each narrator")
            for (key, narrator) in credits.narrators {
                XCTAssertFalse(blank(narrator.name), "\(label): \(key) has no name")
                if narrator.generated { XCTAssertFalse(blank(narrator.service), "\(label): which service made \(key)'s voice?") }
            }
        }
    }
}
