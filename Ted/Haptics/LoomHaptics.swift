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
            try engine.start()
            self.engine = engine
        } catch {
            engine = nil
        }
    }

    private func tick() {
        prepare()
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
            // A missed tick is not worth telling anyone about.
        }
    }
}
