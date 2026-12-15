import Foundation
import Observation
import SwiftUI

/// What makes the cloth feel alive at one moment: a candle somewhere behind
/// it, and a slow breath that swells it and lets it settle. Both are meant to
/// be felt and not noticed.
///
/// Worked out here, from a clock that never wraps, because the shader's does.
struct ClothLife: Equatable {
    /// The candle: 0 out … 1 as bright as it ever is.
    var light: Double
    /// How far the cloth moves at most, in points.
    var swell: Double
    /// Where the breath is, in radians: 0..<2 pi.
    var phase: Double

    static let breathSeconds = 9.0
    private static let candleByFirelight = 0.55

    /// How a flame wavers: slow drifts with a little quickness on top. The
    /// periods, in seconds, share no common beat, and the weights add up to 1.
    private static let wavers: [(period: Double, weight: Double, start: Double)] = [
        (10.91, 0.32, 0.4), (6.37, 0.26, 2.1), (3.83, 0.20, 4.4), (2.09, 0.12, 1.3), (1.27, 0.06, 5.2), (0.71, 0.04, 3.0),
    ]

    /// `dim` is how far the screen has gone to black; `still` leaves the light
    /// steady and the cloth at rest.
    static func at(_ time: Double, firelight: Bool, dim: Double, still: Bool) -> ClothLife {
        let full = (firelight ? candleByFirelight : 1) * (1 - min(max(dim, 0), 1))
        guard !still else { return ClothLife(light: full, swell: 0, phase: 0) }
        let waver = wavers.reduce(0) { $0 + $1.weight * sin(2 * .pi * time / $1.period + $1.start) }
        let breath = time / breathSeconds
        // No two breaths are quite as deep.
        let depth = 1.2 + 0.25 * sin(2 * .pi * time / 41.3)
        // The sum is mostly near its middle; the sine spreads it over the whole of a tenth either way.
        return ClothLife(light: full * (0.9 + 0.1 * sin(2.4 * waver)), swell: depth,
                         phase: 2 * .pi * max(min(breath - breath.rounded(.down), 1.0.nextDown), 0))
    }

    static func isStill(reduceMotion: Bool, lowPower: Bool) -> Bool { reduceMotion || lowPower }
}

/// Time for a cloth that nothing else moves: a finished one in the Gallery.
/// It runs only while the cloth can be seen and may move.
@Observable
final class ClothClock {
    /// Seconds it has run for. Time spent stopped is not counted, so the cloth
    /// goes on from where it was.
    private(set) var time = 0.0

    @ObservationIgnored private let driver = FrameDriver()
    @ObservationIgnored private var last: TimeInterval?

    var isRunning: Bool { driver.isRunning }

    func run(active: Bool, still: Bool) {
        guard active, !still else { return stop() }
        guard !driver.isRunning else { return }
        driver.calm = true
        driver.start { [weak self] in self?.tick(at: $0) }
    }

    func stop() {
        driver.stop()
        last = nil
    }

    func tick(at now: TimeInterval) {
        if let last { time += min(max(now - last, 0), 0.1) }
        last = now
    }

    deinit { driver.stop() }
}

/// The weave's own sheen, the ripples under fingers, and the cloth's life. If
/// there is a clock only this is redrawn as it ticks, never the cloth.
struct WeaveEffect: ViewModifier {
    let state: ClothViewState
    let geometry: ClothGeometry
    let ripples: [Ripple]
    /// Given outright, or worked out from the time.
    var life: ClothLife?
    var still = false
    var clock: ClothClock?

    @Environment(\.displayScale) private var displayScale

    func body(content: Content) -> some View {
        content.layerEffect(shader, maxSampleOffset: CGSize(width: 12, height: 12))
    }

    private var shader: Shader {
        let life = life ?? ClothLife.at(clock?.time ?? state.time, firelight: state.firelight, dim: state.dim, still: still)
        var fingers = [Shader.Argument](repeating: .float4(0, 0, 0, 0), count: 4)
        for (i, ripple) in ripples.prefix(4).enumerated() {
            fingers[i] = .float4(ripple.point.x, ripple.point.y, ripple.strength, ripple.reach)
        }
        let hanging = state.layout == .hanging
        let start = geometry.position(ofPick: 0)
        let origin = hanging ? CGPoint(x: geometry.margin, y: start) : CGPoint(x: start, y: geometry.margin)
        // Where there is cloth: beyond it the light falls on bare warp and the loom's dark.
        let first = geometry.position(ofPick: Double(state.cloth.firstPick))
        let edge = geometry.position(ofPick: min(state.wovenPicks.rounded(.down), Double(state.cloth.endPick)))
        let side = geometry.margin, far = side + CGFloat(state.layout.across) * geometry.threadSize
        let cloth: Shader.Argument = hanging ? .float4(side, first, far, edge) : .float4(first, side, edge, far)
        return ShaderLibrary.weave(
            .boundingRect, .float(Float(geometry.threadSize)), .float2(origin), .float(Float(state.time.truncatingRemainder(dividingBy: 600))),
            .float(Float(displayScale)), cloth, .float3(Float(life.light), Float(life.swell), Float(life.phase)),
            fingers[0], fingers[1], fingers[2], fingers[3])
    }
}
