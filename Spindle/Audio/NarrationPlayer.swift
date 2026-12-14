import Foundation
import LoomKit

/// Whatever is telling the story. The session asks it which word is being
/// spoken and weaves to match.
protocol NarrationPlayer: AnyObject {
    /// Nil until the first word begins.
    var currentWordIndex: Int? { get }
    var isPlaying: Bool { get }
    var isFinished: Bool { get }
    /// True when the voice broke off because it could not be played. It is then finished too.
    var hasFailed: Bool { get }
    /// 0...1.
    var progress: Double { get }
    /// Seconds into the recording, to come back to at another sitting; 0 when it cannot be known.
    var position: TimeInterval { get }
    /// Nil when it cannot be known (the speech fallback).
    var remaining: TimeInterval? { get }
    /// 0...1, for fading the voice out at the end of a sleep timer. Players that cannot, ignore it.
    var volume: Float { get set }
    func play()
    func pause()
    func stop()
    /// Negative goes back. Players that cannot seek ignore it.
    func seek(by seconds: TimeInterval)
}

extension NarrationPlayer {
    var hasFailed: Bool { false }
    var position: TimeInterval { 0 }
}

enum NarrationFactory {
    /// The recorded narration when the bundle has both the audio and its
    /// timings; otherwise the device's own voice.
    static func make(for story: Story, bundle: Bundle = .main) -> NarrationPlayer {
        if let audio = audioURL(for: story.id, in: bundle),
           let timingsURL = url(named: "\(story.id).timings", ext: "json", in: bundle),
           let data = try? Data(contentsOf: timingsURL),
           let timings = try? StoredTimings.decode(data),
           let player = try? BundledNarrationPlayer(audioURL: audio, timings: timings, wordCount: story.words.count) {
            return player
        }
        return SpeechNarrationPlayer(story: story)
    }

    private static func audioURL(for id: String, in bundle: Bundle) -> URL? {
        url(named: id, ext: "m4a", in: bundle) ?? url(named: id, ext: "mp3", in: bundle)
    }

    private static func url(named name: String, ext: String, in bundle: Bundle) -> URL? {
        bundle.url(forResource: name, withExtension: ext, subdirectory: "Narration")
            ?? bundle.url(forResource: name, withExtension: ext)
    }
}

/// The timings file written by the narration script: `{"starts": [...], "ends": [...]}`.
enum StoredTimings {
    private struct File: Decodable {
        let starts: [Double]
        let ends: [Double]
    }

    static func decode(_ data: Data) throws -> WordTimings {
        let file = try JSONDecoder().decode(File.self, from: data)
        return WordTimings(starts: file.starts, ends: file.ends)
    }
}
