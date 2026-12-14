import AVFoundation
import LoomKit

/// Stands in until a story has a recorded narration: the device reads it
/// aloud and says which word it has reached. Scaffolding, not a feature.
final class SpeechNarrationPlayer: NSObject, NarrationPlayer, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private let text: String
    private let wordCount: Int
    private var word: Int?
    private var begun = false
    private var finished = false

    init(story: Story) {
        text = story.narrationText
        wordCount = story.words.count
        super.init()
        synthesizer.delegate = self
    }

    var currentWordIndex: Int? { word }
    var isPlaying: Bool { synthesizer.isSpeaking && !synthesizer.isPaused }
    var isFinished: Bool { finished }

    var progress: Double {
        if finished { return 1 }
        guard let word, wordCount > 0 else { return 0 }
        return min(Double(word + 1) / Double(wordCount), 1)
    }

    var remaining: TimeInterval? { nil }
    var volume: Float = 1

    func play() {
        guard !finished else { return }
        if begun {
            synthesizer.continueSpeaking()
            return
        }
        begun = true
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-GB") ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.45
        synthesizer.speak(utterance)
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .word)
    }

    func stop() {
        finished = true
        synthesizer.stopSpeaking(at: .immediate)
    }

    func seek(by seconds: TimeInterval) {}

    /// The index of the word at a character position, counting words
    /// separated by white space. A position in white space belongs to the
    /// word before it.
    static func wordIndex(forCharacterLocation location: Int, in text: String) -> Int {
        var count = 0
        var inWord = false
        for (offset, unit) in text.utf16.enumerated() {
            if offset > location { break }
            let isSpace = unit == 0x20 || unit == 0x0A || unit == 0x0D || unit == 0x09
            if !isSpace && !inWord { count += 1 }
            inWord = !isSpace
        }
        return max(count - 1, 0)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
        let index = SpeechNarrationPlayer.wordIndex(forCharacterLocation: characterRange.location, in: text)
        word = min(index, max(wordCount - 1, 0))
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finished = true
        if wordCount > 0 { word = wordCount - 1 }
    }
}
