import CoreHaptics
import QuartzCore

/// The feel of thread under a finger: one soft tick as a finger crosses onto
/// a figure or over its edge. Never more than eight a second, silent on
/// hardware without a haptic engine, and never an error to its callers.
final class LoomHaptics {
    static let ticksPerSecond = 8

    private let clock: () -> TimeInterval
    private var recent: [TimeInterval] = []
    private var engine: CHHapticEngine?
    private var prepared = false
    /// Set when the system stops the engine (a phone call, Siri, the app leaving the screen).
    private(set) var needsRestart = false

    init(clock: @escaping () -> TimeInterval = { CACurrentMediaTime() }) {
        self.clock = clock
    }

    func handle(_ events: [TouchEvent]) {
        for _ in events where shouldTick(now: clock()) {
            tick()
        }
    }

    /// Whether a tick may be played now. Answering yes counts as playing one.
    func shouldTick(now: TimeInterval) -> Bool {
        recent.removeAll { now - $0 >= 1 || $0 > now }
        guard recent.count < LoomHaptics.ticksPerSecond else { return false }
        recent.append(now)
        return true
    }

    /// Let the engine go when the session ends.
    func stop() {
        engine?.stop(completionHandler: nil)
        engine = nil
        prepared = false
        needsRestart = false
    }

    /// The system has stopped the engine. It is started again at the next tick.
    func engineStopped() {
        needsRestart = true
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            let engine = try CHHapticEngine()
            engine.playsHapticsOnly = true
            engine.isAutoShutdownEnabled = true
            engine.resetHandler = { [weak engine] in try? engine?.start() }
            engine.stoppedHandler = { [weak self] _ in
                DispatchQueue.main.async { self?.engineStopped() }
            }
            try engine.start()
            self.engine = engine
        } catch {
            engine = nil
        }
    }

    private func tick() {
        prepare()
        if needsRestart {
            needsRestart = false
            do {
                try engine?.start()
            } catch {
                // Start afresh at the next tick.
                engine = nil
                prepared = false
            }
        }
        guard let engine else { return }
        let intensity = Float.random(in: 0.25...0.4)
        let event = CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3),
        ], relativeTime: 0)
        do {
            let player = try engine.makePlayer(with: CHHapticPattern(events: [event], parameters: []))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // A missed tick is not worth telling anyone about, but the engine may
            // have stopped without saying so: make sure of it before the next one.
            needsRestart = true
        }
    }
}
