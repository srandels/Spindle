import XCTest
@testable import LoomKit

final class MelodyTests: XCTestCase {
    private func notes(_ count: Int, seed: UInt64 = 3, mood: Mood = .calm, tuning: Tuning = .dorian) -> [Note] {
        var generator = MelodyGenerator(seed: seed, tuning: tuning)
        generator.mood = mood
        return (0..<count).map { _ in generator.next() }
    }

    func testDeterministic() {
        XCTAssertEqual(notes(200), notes(200))
        XCTAssertNotEqual(notes(200, seed: 3).map(\.frequency), notes(200, seed: 4).map(\.frequency))
    }

    func testGapsWithinMoodRange() {
        let ranges: [Mood: ClosedRange<Double>] = [.calm: 1.6...3.4, .wonder: 1.0...2.4, .storm: 0.5...1.4, .dark: 2.4...4.5]
        for (mood, range) in ranges {
            let gaps = notes(500, mood: mood).map(\.gapBefore)
            XCTAssertTrue(gaps.allSatisfy { range.contains($0) }, "\(mood)")
            XCTAssertGreaterThan(Set(gaps).count, 400, "every gap a little different")
        }
    }

    func testFrequenciesStayInTwoOctaves() {
        for mood in Mood.allCases {
            XCTAssertTrue(notes(800, mood: mood).allSatisfy { (146.0...590.0).contains($0.frequency) }, "\(mood)")
        }
        // Storm and dark keep to the lower octave.
        XCTAssertTrue(notes(500, mood: .storm).dropFirst(20).allSatisfy { $0.frequency < 300 })
        XCTAssertTrue(notes(500, mood: .dark).dropFirst(20).allSatisfy { $0.frequency < 300 })
    }

    func testMostlyStepwise() {
        let scale = Tuning.dorian.scale
        let all = notes(1000)
        var steps = 0
        for (a, b) in zip(all, all.dropFirst()) {
            let i = scale.firstIndex { abs($0 - a.frequency) < 0.01 }!, j = scale.firstIndex { abs($0 - b.frequency) < 0.01 }!
            if abs(i - j) <= 1 { steps += 1 }
        }
        XCTAssertGreaterThanOrEqual(Double(steps) / 999, 0.7)
    }

    func testNoExactRepetitionOfLongPhrases() {
        let f = notes(2000).map { Int(($0.frequency * 100).rounded()) }
        var seen = Set<[Int]>()
        for start in 0...(f.count - 16) {
            XCTAssertTrue(seen.insert(Array(f[start..<(start + 16)])).inserted, "phrase at \(start) repeats")
        }
    }

    func testVelocityRange() {
        let v = notes(500).map(\.velocity)
        XCTAssertTrue(v.allSatisfy { (0.35...0.8).contains($0) })
        XCTAssertGreaterThan(v.max()! - v.min()!, 0.3)
        XCTAssertTrue(notes(200).allSatisfy { $0.duration >= 1 && $0.duration <= 6 })
    }

    func testScaleIsSevenNotesOverTwoOctaves() {
        XCTAssertEqual(Tuning.dorian.scale.count, 15)
        XCTAssertEqual(Tuning.dorian.scale[7] / Tuning.dorian.scale[0], 2, accuracy: 1e-9)
        XCTAssertEqual(Tuning.dorian.scale[0], 146.83, accuracy: 0.01)
    }

    /// Every bit of the first 200 notes, folded into one number (FNV-1a), as
    /// they were before a tradition could have a tuning of its own.
    private func fingerprint(_ notes: [Note]) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for value in notes.flatMap({ [$0.frequency, $0.gapBefore, $0.velocity, $0.duration] }) {
            for byte in 0..<8 { hash = (hash ^ (value.bitPattern >> UInt64(byte * 8) & 0xff)) &* 0x100_0000_01b3 }
        }
        return hash
    }

    func testDorianPlaysAsItAlwaysHas() {
        let recorded: [UInt64: [Mood: UInt64]] = [
            3: [.calm: 0x3cb3e8db57b638d5, .wonder: 0x85cab534ff4d7a8, .storm: 0x277b52d57af77930, .dark: 0xe4fc53cd91873f2f],
            77: [.calm: 0x2b12b1935db11575, .wonder: 0x7cf2fcac60a026e8, .storm: 0x817f1e89e80ba774, .dark: 0x30925519a226bf0d],
            2026: [.calm: 0x70fa68e9fa0670bc, .wonder: 0xaa5592ce80c3394c, .storm: 0x4e4734eba291092c, .dark: 0x644603c26539e041],
        ]
        for (seed, moods) in recorded {
            for mood in Mood.allCases { XCTAssertEqual(fingerprint(notes(200, seed: seed, mood: mood)), moods[mood], "seed \(seed), \(mood)") }
        }
        // The first few in plain numbers, to see what changed if the above fails.
        XCTAssertEqual(notes(4).map(\.frequency), [264.29400000000004, 293.66, 330.3675, 352.392])
        XCTAssertEqual(notes(4).map(\.gapBefore), [2.751305919105483, 3.046648931957545, 2.9264037191837, 2.3216253245806477])
    }

    /// Five notes to the octave, slower and longer ringing.
    private let fiveNotes = Tuning(tonic: 100, ratios: [1, 9.0 / 8, 6.0 / 5, 3.0 / 2, 8.0 / 5], pace: 1.5, ring: 2, brightness: 0.5, drone: 0)

    func testEveryNoteIsInTheTuning() {
        for tuning in [Tuning.dorian, fiveNotes] {
            for mood in Mood.allCases {
                for note in notes(500, mood: mood, tuning: tuning) {
                    let inFirstOctave = [1.0, 2, 4].map { note.frequency / tuning.tonic / $0 }
                    XCTAssertTrue(inFirstOctave.contains { ratio in tuning.ratios.contains { abs($0 - ratio) < 1e-9 } }, "\(note.frequency), \(mood)")
                }
            }
        }
    }

    func testAFiveNoteScaleStaysInRange() {
        XCTAssertEqual(fiveNotes.scale, [100, 112.5, 120, 150, 160, 200, 225, 240, 300, 320, 400])
        for mood in Mood.allCases {
            for seed in 1...5 as ClosedRange<UInt64> {
                let pitches = notes(800, seed: seed, mood: mood, tuning: fiveNotes).map(\.frequency)
                let top: Double = mood == .storm || mood == .dark ? 200 : 400
                XCTAssertEqual(pitches.max(), top, "\(mood): all of its range is used, and no more")
                // Wonder keeps off the lowest notes, as it does with seven.
                XCTAssertEqual(pitches.min(), mood == .wonder ? 120 : 100, "\(mood)")
            }
        }
    }

    /// A story changes mood as it goes, from any note of the last one's range.
    func testAFiveNoteScaleStaysInRangeAsTheMoodChanges() {
        var generator = MelodyGenerator(seed: 8, tuning: fiveNotes)
        for round in 0..<400 {
            generator.mood = Mood.allCases[round % Mood.allCases.count]
            for _ in 0..<3 { XCTAssertTrue(fiveNotes.scale.contains(generator.next().frequency)) }
        }
    }

    func testPaceAndRingStretchGapsAndNotes() {
        let plain = Tuning(tonic: 100, ratios: fiveNotes.ratios, pace: 1, ring: 1, brightness: 0.5, drone: 0)
        for mood in Mood.allCases {
            for (slow, usual) in zip(notes(300, mood: mood, tuning: fiveNotes), notes(300, mood: mood, tuning: plain)) {
                XCTAssertEqual(slow.frequency, usual.frequency)
                XCTAssertEqual(slow.gapBefore, usual.gapBefore * 1.5, accuracy: 1e-9)
                XCTAssertTrue((2...12).contains(slow.duration), "1 to 6 seconds, times the ring")
                XCTAssertGreaterThanOrEqual(slow.duration, usual.duration * 2 - 1e-9)
            }
        }
    }
}
