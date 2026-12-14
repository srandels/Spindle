import AVFoundation
import LoomKit

/// Plays a recorded narration and reports the word being spoken from the
/// recording's word timings.
final class BundledNarrationPlayer: NSObject, NarrationPlayer, AVAudioPlayerDelegate {
    private let player: AVAudioPlayer
    private let timings: WordTimings
    private var started = false
    private var finished = false
    private(set) var hasFailed = false

    init(audioURL: URL, timings: WordTimings, wordCount: Int) throws {
        player = try AVAudioPlayer(contentsOf: audioURL)
        self.timings = timings.clamped(toWordCount: wordCount)
        super.init()
        player.delegate = self
        player.prepareToPlay()
    }

    var currentWordIndex: Int? {
        guard started else { return nil }
        if finished { return timings.wordIndex(at: player.duration) }
        return timings.wordIndex(at: player.currentTime)
    }

    var isPlaying: Bool { player.isPlaying }

    var volume: Float {
        get { player.volume }
        set { player.volume = min(max(newValue, 0), 1) }
    }
    var isFinished: Bool { finished }

    var progress: Double {
        if finished { return 1 }
        guard player.duration > 0 else { return 0 }
        return min(max(player.currentTime / player.duration, 0), 1)
    }

    var position: TimeInterval { finished ? player.duration : player.currentTime }

    var remaining: TimeInterval? {
        finished ? 0 : max(player.duration - player.currentTime, 0)
    }

    func play() {
        guard !finished else { return }
        started = true
        player.play()
    }

    func pause() {
        player.pause()
    }

    func stop() {
        player.stop()
        finished = true
    }

    func seek(by seconds: TimeInterval) {
        guard !finished else { return }
        player.currentTime = min(max(player.currentTime + seconds, 0), max(player.duration - 0.05, 0))
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if !flag { hasFailed = true }
        finished = true
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        decodeFailed()
    }

    /// The recording cannot be played any further. The session is told, so that it does not wait for ever.
    func decodeFailed() {
        player.stop()
        hasFailed = true
        finished = true
    }
}
