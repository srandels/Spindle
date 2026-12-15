import AVFoundation
import LoomKit
import Packs
import XCTest
@testable import Spindle

/// The music as the app makes it, rendered without a device.
final class MusicTests: XCTestCase {
    private static let rate = 48_000.0

    /// Left and right, with the timing and the level a story has when nobody is speaking.
    private func render(_ tuning: Tuning, mood: Mood = .calm, seed: UInt64 = 3, seconds: Int, fadeOut: Double = 0) -> [[Float]] {
        let block = 512, total = seconds * Int(Self.rate)
        let synth = Synth(sampleRate: Self.rate, tuning: tuning, seed: seed)
        var melody = MelodyGenerator(seed: seed, tuning: tuning)
        melody.mood = mood
        var note = melody.next(), due = 1.2, fading = false
        var leftSide = [Float](repeating: 0, count: total), rightSide = leftSide
        let buffers = AudioBufferList.allocate(maximumBuffers: 2)
        defer { free(buffers.unsafeMutablePointer) }
        synth.setLevel(SessionModel.musicVolume, over: 2.5)
        leftSide.withUnsafeMutableBufferPointer { left in
            rightSide.withUnsafeMutableBufferPointer { right in
                for start in stride(from: 0, to: total, by: block) {
                    let now = Double(start) / Self.rate
                    while now >= due {
                        synth.pluck(frequency: note.frequency, velocity: note.velocity, duration: note.duration)
                        note = melody.next()
                        due += note.gapBefore
                    }
                    if fadeOut > 0, !fading, now >= Double(seconds) - fadeOut {
                        fading = true
                        synth.setLevel(0, over: fadeOut)
                    }
                    let frames = min(block, total - start)
                    let bytes = UInt32(frames * MemoryLayout<Float>.size)
                    buffers[0] = AudioBuffer(mNumberChannels: 1, mDataByteSize: bytes, mData: left.baseAddress! + start)
                    buffers[1] = AudioBuffer(mNumberChannels: 1, mDataByteSize: bytes, mData: right.baseAddress! + start)
                    synth.render(frames: frames, buffers: buffers)
                }
            }
        }
        return [leftSide, rightSide]
    }

    /// Recorded before a tradition could have a tuning of its own.
    func testGreekSoundsAsItAlwaysHas() {
        let recorded: [Int: (Float, Float)] = [
            96123: (-0.00800625, -0.00366087),
            168123: (0.00208779, 0.00215202),
            216123: (-0.01703568, -0.01529243),
            288123: (-0.00900622, -0.0089868),
            360123: (-0.00247905, -0.00206213),
            432123: (-0.000683, -0.00072736),
            480123: (0.00902343, 0.00756039),
            576123: (0.00833454, 0.01555527),
        ]
        let sound = render(greek.tuning, seconds: 13)
        for (frame, (left, right)) in recorded {
            XCTAssertEqual(sound[0][frame], left, accuracy: 1e-5, "left, frame \(frame)")
            XCTAssertEqual(sound[1][frame], right, accuracy: 1e-5, "right, frame \(frame)")
        }
    }
}
