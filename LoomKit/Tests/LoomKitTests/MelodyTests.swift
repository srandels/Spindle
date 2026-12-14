import XCTest
@testable import LoomKit

final class MelodyTests: XCTestCase {
    private func notes(_ count: Int, seed: UInt64 = 3, mood: Mood = .calm) -> [Note] {
        var generator = MelodyGenerator(seed: seed)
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
        let scale = MelodyGenerator.scale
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
        XCTAssertEqual(MelodyGenerator.scale.count, 15)
        XCTAssertEqual(MelodyGenerator.scale[7] / MelodyGenerator.scale[0], 2, accuracy: 1e-9)
        XCTAssertEqual(MelodyGenerator.scale[0], 146.83, accuracy: 0.01)
    }
}
