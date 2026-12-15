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

    /// In decibels, without the lowest bass, which the ear and a phone's
    /// speaker hardly give. The drone lies there, and would drown the notes
    /// in a plain measure.
    private func heardLevel(_ sound: [[Float]]) -> Double {
        let keep = Float(exp(-2 * Double.pi * 200 / Self.rate))
        var sum = 0.0
        for side in sound {
            var lowA: Float = 0, lowB: Float = 0
            for sample in side {
                lowA = sample + (lowA - sample) * keep
                let once = sample - lowA
                lowB = once + (lowB - once) * keep
                sum += Double((once - lowB) * (once - lowB))
            }
        }
        return 10 * log10(sum / Double(sound[0].count * 2))
    }

    /// A listener who goes from one tradition to another never reaches for the volume.
    func testEveryTraditionIsAsSoftAsTheFirst() throws {
        let packs = try Packs.all()
        // The mood a story starts in, and the busiest.
        for mood in [Mood.calm, .storm] {
            var first: Double?
            for pack in packs {
                let takes = [3, 77].map { render(pack.tuning, mood: mood, seed: $0, seconds: 12) }
                let what = "\(pack.id), \(mood)"
                let peak = takes.joined().joined().reduce(0) { max($0, abs($1)) }
                XCTAssertLessThan(peak, 0.15, "nothing sudden: \(what)")
                // From the first note on, some of every second can be heard.
                for take in takes {
                    for second in 2..<12 {
                        let part = take[0][second * 48_000..<(second + 1) * 48_000]
                        XCTAssertGreaterThan(part.reduce(0) { max($0, abs($1)) }, 0.0005, "silence at \(second) s: \(what)")
                    }
                }
                let level = takes.map(heardLevel).reduce(0, +) / Double(takes.count)
                if let first { XCTAssertEqual(level, first, accuracy: 1.5, what) } else { first = level }
            }
        }
    }

    /// Not a check: writes 45 seconds of each tradition to listen to, if asked.
    /// `TEST_RUNNER_MUSIC_TO=<folder> xcodebuild test ... -only-testing:SpindleTests/MusicTests`
    func testWriteMusicToListenTo() throws {
        guard let folder = ProcessInfo.processInfo.environment["MUSIC_TO"] else { throw XCTSkip("MUSIC_TO is not set") }
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: Self.rate, channels: 2))
        for pack in try Packs.all() {
            let sound = render(pack.tuning, seconds: 45, fadeOut: 3)
            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(sound[0].count)))
            buffer.frameLength = buffer.frameCapacity
            for side in 0..<2 { buffer.floatChannelData![side].update(from: sound[side], count: sound[side].count) }
            let file = try AVAudioFile(forWriting: URL(fileURLWithPath: folder).appendingPathComponent("\(pack.id)-calm.m4a"),
                                       settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: Self.rate,
                                                  AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 192_000])
            try file.write(from: buffer)
        }
    }
}
