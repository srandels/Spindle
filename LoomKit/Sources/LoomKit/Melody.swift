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
/// The scale is the Dorian mode in just intonation over D3 (146.83 Hz):
/// 1, 9/8, 6/5, 4/3, 3/2, 5/3, 9/5. It is minor but not mournful, and every
/// note sits well over a drone of the tonic and its fifth. Mood changes how
/// high and how often the notes fall, never the scale.
public struct MelodyGenerator: Sendable {
    public static let tonic = 146.83
    private static let ratios: [Double] = [1.0, 1.125, 1.2, 4.0 / 3.0, 1.5, 5.0 / 3.0, 1.8]

    /// Fifteen notes: two octaves and the tonic above.
    public static let scale: [Double] = (0..<15).map { (index: Int) -> Double in
        let octave: Double = index >= 14 ? 4 : (index >= 7 ? 2 : 1)
        let ratio: Double = ratios[index % 7]
        return tonic * ratio * octave
    }

    public var mood: Mood = .calm
    private var rng: SeededRandom
    private var degree = 7

    public init(seed: UInt64) {
        rng = SeededRandom(seed: seed ^ 0x3E10D7)
    }

    public mutating func next() -> Note {
        let range: ClosedRange<Int>
        let gaps: ClosedRange<Double>
        switch mood {
        case .calm: range = 0...14; gaps = 1.6...3.4
        case .wonder: range = 3...14; gaps = 1.0...2.4
        case .storm: range = 0...7; gaps = 0.5...1.4
        case .dark: range = 0...7; gaps = 2.4...4.5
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
        degree = min(max(next, 0), 14)

        let gap = rng.double(in: gaps)
        let velocity = rng.double(in: 0.35...0.8)
        let duration = min(max(gap * rng.double(in: 1.4...2.4), 1), 6)
        return Note(frequency: MelodyGenerator.scale[degree], gapBefore: gap, velocity: velocity, duration: duration)
    }
}
