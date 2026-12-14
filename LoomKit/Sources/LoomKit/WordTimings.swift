import Foundation

public enum TimingError: Error, Equatable {
    /// The narration's characters do not spell the story's words.
    case mismatch
}

/// When each word of a narration is spoken, in seconds from its start.
/// Stored beside the audio as `<id>.timings.json`: `{"starts":[…],"ends":[…]}`.
public struct WordTimings: Codable, Equatable, Sendable {
    public let starts: [Double]
    public let ends: [Double]

    public init(starts: [Double], ends: [Double]) {
        let n = min(starts.count, ends.count)
        self.starts = Array(starts.prefix(n))
        self.ends = Array(ends.prefix(n))
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(starts: try c.decode([Double].self, forKey: .starts), ends: try c.decode([Double].self, forKey: .ends))
    }

    private enum CodingKeys: String, CodingKey { case starts, ends }

    /// The word being spoken at `time`: the last word that has started. It is
    /// held through any silence, and after the end. Nil before the first word.
    public func wordIndex(at time: Double) -> Int? {
        var lo = 0, hi = starts.count
        while lo < hi {
            let mid = (lo + hi) / 2
            if starts[mid] <= time { lo = mid + 1 } else { hi = mid }
        }
        return lo == 0 ? nil : lo - 1
    }

    /// Timings for exactly `n` words: cut short, or padded so the extra words
    /// all arrive as the narration ends.
    public func clamped(toWordCount n: Int) -> WordTimings {
        let n = max(n, 0)
        if n <= starts.count { return WordTimings(starts: Array(starts.prefix(n)), ends: Array(ends.prefix(n))) }
        let last = ends.last ?? 0
        let pad = [Double](repeating: last, count: n - starts.count)
        return WordTimings(starts: starts + pad, ends: ends + pad)
    }

    /// Builds word timings from per-character timings, as a speech service
    /// returns them. Whitespace separates words and is otherwise ignored.
    public static func fromCharacterAlignment(characters: [String], starts: [Double], ends: [Double],
                                              words: [String]) throws -> WordTimings {
        guard characters.count == starts.count, characters.count == ends.count else { throw TimingError.mismatch }
        var wordStarts: [Double] = [], wordEnds: [Double] = []
        var spelled: [String] = []
        var open = false
        for (i, ch) in characters.enumerated() {
            if ch.allSatisfy({ $0.isWhitespace }) {
                open = false
                continue
            }
            if open {
                spelled[spelled.count - 1] += ch
                wordEnds[wordEnds.count - 1] = ends[i]
            } else {
                spelled.append(ch)
                wordStarts.append(starts[i])
                wordEnds.append(ends[i])
                open = true
            }
        }
        guard spelled == words else { throw TimingError.mismatch }
        return WordTimings(starts: wordStarts, ends: wordEnds)
    }
}
