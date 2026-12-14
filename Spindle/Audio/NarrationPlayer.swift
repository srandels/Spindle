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
    /// The pack's recording of the story when it has one that can be played;
    /// otherwise the device's own voice.
    static func make(for story: Story, in pack: Pack) -> NarrationPlayer {
        if let recording = pack.recording(for: story.id),
           let data = try? Data(contentsOf: recording.timings),
           let timings = try? JSONDecoder().decode(WordTimings.self, from: data),
           let player = try? BundledNarrationPlayer(audioURL: recording.audio, timings: timings, wordCount: story.words.count) {
            return player
        }
        return SpeechNarrationPlayer(story: story)
    }
}
