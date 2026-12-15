import AVFoundation
import LoomKit
import os

/// Everything the audio thread touches. All of its memory is taken up front,
/// so making sound never allocates. Not private, so that tests can render it
/// without a device.
final class Synth {
    static let voiceCount = 8
    static let maxPeriod = 2048
    static let queueSize = 16

    struct Voice {
        var period = 0
        var index = 0
        var decay: Float = 0
        var gain: Float = 0
        var attack: Float = 0
        var age = 0
        var active = false
    }

    struct Pending {
        var frequency: Float = 0
        var velocity: Float = 0
        var duration: Float = 0
    }

    let sampleRate: Float
    private let voices: UnsafeMutablePointer<Voice>
    private let strings: UnsafeMutablePointer<Float>
    private let queue: UnsafeMutablePointer<Pending>
    private var queued = 0
    private let lock: UnsafeMutablePointer<os_unfair_lock>

    // Written from the main thread, read on the audio thread.
    private var target: Float = 0
    private var step: Float = 0.0001

    private var level: Float = 0
    private var noise: UInt32 = 0x2545F491
    private var dronePhaseA: Float = 0
    private var dronePhaseB: Float = 0
    private var swellPhase: Float = 0
    private var lowpassL: Float = 0
    private var lowpassR: Float = 0

    // The tuning, worked out once. Nothing changes it, so both threads may read it.
    private let tonic: Float
    private let fresh: Float
    private let kept: Float
    private let droneRoot: Float
    private let droneFifth: Float
    /// In samples. A string is silent by then, and gives up its voice.
    private let longestRing: Int

    init(sampleRate: Double, tuning: Tuning, seed: UInt64) {
        self.sampleRate = Float(sampleRate)
        tonic = Float(tuning.tonic)
        fresh = Float(tuning.brightness)
        kept = Float(1 - tuning.brightness)
        droneRoot = Float(0.035 * tuning.drone)
        droneFifth = Float(0.02 * tuning.drone)
        longestRing = Int(sampleRate * 8 * max(tuning.ring, 1))
        voices = .allocate(capacity: Synth.voiceCount)
        voices.initialize(repeating: Voice(), count: Synth.voiceCount)
        strings = .allocate(capacity: Synth.voiceCount * Synth.maxPeriod)
        strings.initialize(repeating: 0, count: Synth.voiceCount * Synth.maxPeriod)
        queue = .allocate(capacity: Synth.queueSize)
        queue.initialize(repeating: Pending(), count: Synth.queueSize)
        lock = .allocate(capacity: 1)
        lock.initialize(to: os_unfair_lock())
        noise = UInt32(truncatingIfNeeded: seed) | 1
    }

    deinit {
        voices.deallocate()
        strings.deallocate()
        queue.deallocate()
        lock.deallocate()
    }

    /// Main thread: ask for a note. Dropped if the queue is full.
    func pluck(frequency: Double, velocity: Double, duration: Double) {
        os_unfair_lock_lock(lock)
        if queued < Synth.queueSize {
            queue[queued] = Pending(frequency: Float(frequency), velocity: Float(velocity), duration: Float(duration))
            queued += 1
        }
        os_unfair_lock_unlock(lock)
    }

    /// Main thread: move the overall level to `level` over `seconds`.
    func setLevel(_ newLevel: Float, over seconds: Double) {
        os_unfair_lock_lock(lock)
        target = newLevel
        step = 1 / max(Float(seconds) * sampleRate, 1)
        os_unfair_lock_unlock(lock)
    }

    private func nextNoise() -> Float {
        noise ^= noise << 13
        noise ^= noise >> 17
        noise ^= noise << 5
        return Float(noise & 0xFFFF) / 32768 - 1
    }

    private func start(_ note: Pending) {
        // Take a silent voice, or else the oldest.
        var chosen = 0
        var oldest = -1
        for v in 0..<Synth.voiceCount {
            if !voices[v].active { chosen = v; oldest = Int.max; break }
            if voices[v].age > oldest { oldest = voices[v].age; chosen = v }
        }
        let period = min(max(Int((sampleRate / max(note.frequency, 20) - 0.5).rounded()), 8), Synth.maxPeriod)
        let string = strings + chosen * Synth.maxPeriod
        // A soft pluck: noise smoothed twice, so the attack has no bite.
        var previous: Float = 0
        for i in 0..<period {
            let raw = nextNoise()
            previous = previous * kept + raw * fresh
            string[i] = previous
        }
        var wrap = string[period - 1]
        for i in 0..<period {
            let smoothed = (string[i] + wrap) * 0.5
            wrap = string[i]
            string[i] = smoothed * note.velocity
        }
        let periods = max(note.duration * note.frequency, 1)
        voices[chosen] = Voice(period: period, index: 0, decay: powf(0.001, 1 / periods), gain: 0,
                               attack: 1 / (0.004 * sampleRate), age: 0, active: true)
    }

    func render(frames: Int, buffers: UnsafeMutableAudioBufferListPointer) {
        var goal = target
        var rate = step
        if os_unfair_lock_trylock(lock) {
            goal = target
            rate = step
            for i in 0..<queued { start(queue[i]) }
            queued = 0
            os_unfair_lock_unlock(lock)
        }

        let left = buffers.count > 0 ? buffers[0].mData?.assumingMemoryBound(to: Float.self) : nil
        let right = buffers.count > 1 ? buffers[1].mData?.assumingMemoryBound(to: Float.self) : nil
        let twoPi = Float.pi * 2
        let stepA = twoPi * tonic * 0.5 / sampleRate
        let stepB = twoPi * tonic * 0.75 / sampleRate
        let swellStep = twoPi * 0.05 / sampleRate

        for frame in 0..<frames {
            var l: Float = 0
            var r: Float = 0
            for v in 0..<Synth.voiceCount where voices[v].active {
                let string = strings + v * Synth.maxPeriod
                let i = voices[v].index
                let next = i + 1 == voices[v].period ? 0 : i + 1
                let out = string[i]
                string[i] = (out + string[next]) * 0.5 * voices[v].decay
                voices[v].index = next
                if voices[v].gain < 1 { voices[v].gain = min(voices[v].gain + voices[v].attack, 1) }
                voices[v].age += 1
                if voices[v].age > longestRing { voices[v].active = false }
                let sample = out * voices[v].gain
                // Voices sit a little left or right of centre, by turns.
                let pan: Float = 0.5 + (Float(v % 4) - 1.5) * 0.12
                l += sample * (1 - pan)
                r += sample * pan
            }

            dronePhaseA += stepA
            if dronePhaseA > twoPi { dronePhaseA -= twoPi }
            dronePhaseB += stepB
            if dronePhaseB > twoPi { dronePhaseB -= twoPi }
            swellPhase += swellStep
            if swellPhase > twoPi { swellPhase -= twoPi }
            let swell = 0.75 + 0.25 * sinf(swellPhase)
            let drone = (sinf(dronePhaseA) * droneRoot + sinf(dronePhaseB) * droneFifth) * swell
            l += drone
            r += drone

            // A gentle low-pass rounds everything off.
            lowpassL += (l - lowpassL) * 0.22
            lowpassR += (r - lowpassR) * 0.22

            if level < goal { level = min(level + rate, goal) } else if level > goal { level = max(level - rate, goal) }
            let scale = level * 0.5
            left?[frame] = max(-1, min(1, lowpassL * scale))
            right?[frame] = max(-1, min(1, lowpassR * scale))
        }
    }
}

/// The music under the story: a plucked string wandering through a few
/// old notes over a low drone, in its tradition's tuning. It is made as it
/// plays and never repeats.
final class MusicEngine {
    var mood: Mood = .calm {
        didSet {
            let mood = mood
            scheduler.async { [weak self] in self?.generator.mood = mood }
        }
    }

    /// Master level, 0...1.
    var volume: Float = 0.6 {
        didSet { applyLevel(over: 0.3) }
    }

    /// True while narration is speaking: the music drops to 45% of its volume.
    var ducked = false {
        didSet { if ducked != oldValue { applyLevel(over: 0.8) } }
    }

    private let engine = AVAudioEngine()
    private var synth: Synth?
    private var source: AVAudioSourceNode?
    private var generator: MelodyGenerator
    private let seed: UInt64
    private let tuning: Tuning
    private let scheduler = DispatchQueue(label: "spindle.music")
    private var timer: DispatchSourceTimer?
    private var running = false
    private var generation = 0
    private var upcoming: Note?
    private var changeObserver: NSObjectProtocol?

    init(seed: UInt64, tuning: Tuning = .dorian) {
        self.seed = seed
        self.tuning = tuning
        generator = MelodyGenerator(seed: seed, tuning: tuning)
    }

    private func applyLevel(over seconds: Double) {
        guard running else { return }
        synth?.setLevel(min(max(volume, 0), 1) * (ducked ? 0.45 : 1), over: seconds)
    }

    func start() {
        guard !running else { return }
        generation += 1
        if synth == nil {
            let hardware = engine.outputNode.outputFormat(forBus: 0).sampleRate
            let sampleRate = hardware > 0 ? hardware : 44_100
            guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else { return }
            let synth = Synth(sampleRate: sampleRate, tuning: tuning, seed: seed)
            let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList in
                synth.render(frames: Int(frameCount), buffers: UnsafeMutableAudioBufferListPointer(audioBufferList))
                return noErr
            }
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            self.synth = synth
            source = node
        }
        if changeObserver == nil {
            // Plugging in or pulling out headphones stops the engine. Start it again.
            changeObserver = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine,
                                                                    queue: .main) { [weak self] _ in
                guard let self, self.running else { return }
                self.startEngine(triesLeft: 3, generation: self.generation, fadeIn: 0.8)
            }
        }
        running = true
        scheduleNext(after: 1.2)
        startEngine(triesLeft: 3, generation: generation, fadeIn: 2.5)
    }

    /// Starting can fail for a moment after a phone call, before the system
    /// hands sound back. Try again a few times rather than play on in silence.
    private func startEngine(triesLeft: Int, generation: Int, fadeIn: Double) {
        guard running, generation == self.generation else { return }
        do {
            if !engine.isRunning { try engine.start() }
            applyLevel(over: fadeIn)
        } catch {
            guard triesLeft > 0 else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
                self?.startEngine(triesLeft: triesLeft - 1, generation: generation, fadeIn: fadeIn)
            }
        }
    }

    deinit {
        if let changeObserver { NotificationCenter.default.removeObserver(changeObserver) }
    }

    /// Let the music die away, then stop.
    func stop(fadeOver seconds: TimeInterval) {
        guard running else { return }
        running = false
        generation += 1
        let stopping = generation
        scheduler.async { [weak self] in
            self?.timer?.cancel()
            self?.timer = nil
        }
        synth?.setLevel(0, over: max(seconds, 0.05))
        DispatchQueue.main.asyncAfter(deadline: .now() + max(seconds, 0.05) + 0.1) { [weak self] in
            guard let self, self.generation == stopping else { return }
            self.engine.pause()
        }
    }

    private func scheduleNext(after delay: Double) {
        scheduler.async { [weak self] in
            guard let self else { return }
            self.timer?.cancel()
            let timer = DispatchSource.makeTimerSource(queue: self.scheduler)
            timer.schedule(deadline: .now() + delay)
            timer.setEventHandler { [weak self] in
                guard let self else { return }
                let note = self.upcoming ?? self.generator.next()
                self.synth?.pluck(frequency: note.frequency, velocity: note.velocity, duration: note.duration)
                let next = self.generator.next()
                self.upcoming = next
                self.timer?.schedule(deadline: .now() + next.gapBefore)
            }
            self.timer = timer
            timer.resume()
        }
    }
}
