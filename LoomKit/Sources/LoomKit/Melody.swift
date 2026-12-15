import Foundation

/// One plucked note.
public struct Note: Equatable, Sendable {
    public let frequency: Double
    /// Seconds since the previous note began.
    public let gapBefore: Double
    public let velocity: Double
    public let duration: Double
}

/// An endless, unhurried melody that never repeats and is never the same
/// twice for two seeds.
///
/// The notes are its tuning's, over two octaves. Mood changes how high and how
/// often they fall, never the scale.
public struct MelodyGenerator: Sendable {
    public var mood: Mood = .calm
    private let tuning: Tuning
    private let scale: [Double]
    private var rng: SeededRandom
    /// Where the melody is in the scale. It starts on the middle tonic.
    private var degree: Int

    public init(seed: UInt64, tuning: Tuning = .dorian) {
        self.tuning = tuning
        scale = tuning.scale
        degree = tuning.ratios.count
        rng = SeededRandom(seed: seed ^ 0x3E10D7)
    }

    public mutating func next() -> Note {
        let range: ClosedRange<Int>
        let gaps: ClosedRange<Double>
        let octave = tuning.ratios.count
        switch mood {
        case .calm: range = 0...2 * octave; gaps = 1.6...3.4
        // Off the lowest notes: the first three of seven, the first two of five.
        case .wonder: range = octave * 3 / 7...2 * octave; gaps = 1.0...2.4
        case .storm: range = 0...octave; gaps = 0.5...1.4
        case .dark: range = 0...octave; gaps = 2.4...4.5
        }
        // Mostly a step up or down, sometimes the same note again, now and then a leap.
        let roll = rng.int(in: 0...99)
        var move: Int
        switch roll {
        case 0..<12: move = 0
        case 12..<80: move = 1
        case 80..<93: move = 2
        default: move = rng.int(in: 3...4)
        }
        if rng.int(in: 0...1) == 0 { move = -move }
        var next = degree + move
        if next > range.upperBound { next = degree - abs(move) }
        if next < range.lowerBound { next = degree + abs(move) }
        // Coming from another mood's register, walk toward this one a step at a time.
        if next > range.upperBound { next = max(degree - 1, range.upperBound) }
        if next < range.lowerBound { next = min(degree + 1, range.lowerBound) }
        degree = min(max(next, 0), 2 * octave)

        let gap = rng.double(in: gaps) * tuning.pace
        let velocity = rng.double(in: 0.35...0.8)
        let duration = min(max(gap * rng.double(in: 1.4...2.4), 1), 6) * tuning.ring
        return Note(frequency: scale[degree], gapBefore: gap, velocity: velocity, duration: duration)
    }
}
