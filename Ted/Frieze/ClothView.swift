import SwiftUI
import LoomKit

/// Draws a cloth. This is the only type other code uses to put weaving on
/// screen, and nothing outside this folder knows how it is drawn: that is the
/// seam a different renderer would replace.
struct ClothView: View {
    let state: ClothViewState
    var onTouches: (([CGPoint], ClothGeometry) -> Void)?
    var onDrag: ((Double) -> Void)?
    var onRelease: (() -> Void)?
    var onTap: (() -> Void)?

    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cache = TileCache()
    @State private var tracker = TouchTracker()

    init(state: ClothViewState,
         onTouches: (([CGPoint], ClothGeometry) -> Void)? = nil,
         onDrag: ((Double) -> Void)? = nil,
         onRelease: (() -> Void)? = nil,
         onTap: (() -> Void)? = nil) {
        self.state = state
        self.onTouches = onTouches
        self.onDrag = onDrag
        self.onRelease = onRelease
        self.onTap = onTap
    }

    var body: some View {
        GeometryReader { proxy in
            let geometry = state.geometry(in: proxy.size)
            canvas(geometry)
                .layerEffect(shader(geometry), maxSampleOffset: CGSize(width: 3, height: 3))
                .contentShape(Rectangle())
                .gesture(touchGesture(geometry))
        }
        .accessibilityHidden(true)
    }

    // MARK: Drawing

    private func canvas(_ geometry: ClothGeometry) -> some View {
        Canvas(opaque: true, rendersAsynchronously: false) { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.kiln))
            let ts = geometry.threadSize
            let hanging = state.layout == .hanging
            let whole = reduceMotion ? state.wovenPicks.rounded(.down) : state.wovenPicks
            let woven = min(Int(whole.rounded(.down)), state.cloth.endPick)
            let visible = geometry.visiblePicks
            let first = max(visible.lowerBound, state.cloth.firstPick, 0)
            let last = min(visible.upperBound, woven)

            func frame(picks: Range<Int>) -> CGRect {
                let start = geometry.position(ofPick: Double(picks.lowerBound))
                let extent = CGFloat(picks.count) * ts
                let cross = CGFloat(state.layout.across) * ts
                return hanging ? CGRect(x: 0, y: start, width: cross, height: extent) : CGRect(x: start, y: 0, width: extent, height: cross)
            }

            if last > first {
                let n = cache.tilePicks
                for tile in (first / n)...((last - 1) / n) {
                    let range = (tile * n)..<((tile + 1) * n)
                    if range.upperBound <= woven,
                       let image = cache.image(tile: tile, cloth: state.cloth, layout: state.layout, seed: state.seed,
                                               threadSize: ts, scale: displayScale, firelight: state.firelight) {
                        context.draw(Image(decorative: image, scale: displayScale), in: frame(picks: range))
                    } else if let image = cache.partialImage(tile: tile, endPick: woven, cloth: state.cloth, layout: state.layout,
                                                             seed: state.seed, threadSize: ts, scale: displayScale, firelight: state.firelight) {
                        let start = max(range.lowerBound, state.cloth.firstPick)
                        context.draw(Image(decorative: image, scale: displayScale), in: frame(picks: start..<min(woven, range.upperBound)))
                    }
                }
            }

            guard state.showsGrowingEdge else {
                dim(&context, size)
                return
            }

            // The pick on the loom now: the shuttle carries it across, from one
            // side on even picks and from the other on odd ones.
            let edge = geometry.position(ofPick: Double(woven))
            let fraction = whole - whole.rounded(.down)
            if fraction > 0, woven < state.cloth.endPick {
                let across = state.layout.across
                let reach = Int((Double(across) * fraction).rounded(.down))
                let fromStart = woven % 2 == 0
                for i in 0..<reach {
                    let at = fromStart ? i : across - 1 - i
                    let colour = Theme.color(state.cloth.color(pick: woven, at: at), firelight: state.firelight)
                    let rect = hanging ? CGRect(x: CGFloat(at) * ts, y: edge, width: ts, height: ts)
                                       : CGRect(x: edge, y: CGFloat(at) * ts, width: ts, height: ts)
                    context.fill(Path(rect), with: .color(colour))
                }
                // The shuttle itself.
                let lead = CGFloat(fromStart ? reach : across - reach) * ts
                let boat = hanging ? CGRect(x: lead - ts * 5, y: edge - ts * 0.6, width: ts * 10, height: ts * 2.2)
                                   : CGRect(x: edge - ts * 0.6, y: lead - ts * 5, width: ts * 2.2, height: ts * 10)
                context.fill(Path(ellipseIn: boat), with: .color(Theme.ink(firelight: state.firelight).opacity(0.9)))
            }

            // Beyond the edge: bare warp, gathered and tied to the loom weights.
            let warpStart = edge + (fraction > 0 ? ts : 0)
            let far = geometry.length
            if warpStart < far {
                var warp = Path()
                let across = state.layout.across
                let weightLine = far - max(ts * 9, 18)
                for at in stride(from: 0, to: across, by: 2) {
                    let c = (CGFloat(at) + 0.5) * ts
                    if hanging {
                        let group = at / 12
                        let gather = (CGFloat(group * 12) + 6) * ts
                        let knot = max(warpStart, weightLine)
                        warp.move(to: CGPoint(x: c, y: warpStart))
                        warp.addLine(to: CGPoint(x: gather + (c - gather) * 0.25, y: knot))
                    } else {
                        warp.move(to: CGPoint(x: warpStart, y: c))
                        warp.addLine(to: CGPoint(x: far, y: c))
                    }
                }
                context.stroke(warp, with: .color(Theme.slip.opacity(state.firelight ? 0.16 : 0.3)), lineWidth: max(ts * 0.35, 0.5))
                if hanging, weightLine > warpStart {
                    var weights = Path()
                    for group in 0..<(across / 12) {
                        let x = (CGFloat(group * 12) + 6) * ts
                        let w = ts * 3.2, h = max(ts * 6, 12)
                        weights.move(to: CGPoint(x: x - w * 0.6, y: weightLine))
                        weights.addLine(to: CGPoint(x: x + w * 0.6, y: weightLine))
                        weights.addLine(to: CGPoint(x: x + w, y: weightLine + h))
                        weights.addLine(to: CGPoint(x: x - w, y: weightLine + h))
                        weights.closeSubpath()
                    }
                    context.fill(weights, with: .color(Theme.clay.opacity(state.firelight ? 0.35 : 0.7)))
                }
            }

            // Figures under a finger glow a little.
            for (id, amount) in state.glow where amount > 0 {
                guard let scene = state.scenes.first(where: { $0.index == id.scene }), id.region < scene.regions.count else { continue }
                let r = scene.regions[id.region]
                let rect = geometry.viewRect(x: Double(r.x), y: Double(r.y), width: Double(r.width), height: Double(r.height))
                context.fill(Path(roundedRect: rect.insetBy(dx: -ts, dy: -ts), cornerRadius: ts * 4),
                             with: .color(Theme.slip.opacity(0.16 * amount)))
            }

            dim(&context, size)
        }
    }

    private func dim(_ context: inout GraphicsContext, _ size: CGSize) {
        if state.dim > 0 {
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.kiln.opacity(min(state.dim, 1))))
        }
    }

    private func shader(_ geometry: ClothGeometry) -> Shader {
        var points = [CGPoint](repeating: .zero, count: 4)
        var strengths = [Float](repeating: 0, count: 4)
        if !reduceMotion {
            for (i, ripple) in state.ripples.prefix(4).enumerated() {
                points[i] = ripple.point
                strengths[i] = Float(ripple.strength)
            }
        }
        let start = geometry.position(ofPick: 0)
        let origin = state.layout == .hanging ? CGPoint(x: 0, y: start) : CGPoint(x: start, y: 0)
        return ShaderLibrary.weave(
            .float(Float(geometry.threadSize)), .float2(origin), .float(Float(state.time.truncatingRemainder(dividingBy: 600))),
            .float2(points[0]), .float(strengths[0]), .float2(points[1]), .float(strengths[1]),
            .float2(points[2]), .float(strengths[2]), .float2(points[3]), .float(strengths[3]))
    }

    // MARK: Touch

    private func touchGesture(_ geometry: ClothGeometry) -> some Gesture {
        SpatialEventGesture(coordinateSpace: .local)
            .onChanged { events in
                tracker.update(events, geometry: geometry, view: self)
            }
            .onEnded { events in
                tracker.update(events, geometry: geometry, view: self)
            }
    }
}

/// Follows fingers: reports where they are, tells a drag along the cloth from
/// a touch, and a quick touch from a held one.
final class TouchTracker {
    private struct Finger {
        var start: CGPoint
        var last: CGPoint
        var began: TimeInterval
        var dragging: Bool
    }

    private var fingers: [SpatialEventCollection.Event.ID: Finger] = [:]

    func update(_ events: SpatialEventCollection, geometry: ClothGeometry, view: ClothView) {
        var ended: [(Finger, TimeInterval)] = []
        for event in events {
            let now = event.timestamp
            switch event.phase {
            case .active:
                if var finger = fingers[event.id] {
                    let total = CGSize(width: event.location.x - finger.start.x, height: event.location.y - finger.start.y)
                    let alongTotal = geometry.layout == .hanging ? total.height : total.width
                    if !finger.dragging, abs(alongTotal) > 12, fingers.count == 1 { finger.dragging = true }
                    if finger.dragging {
                        let step = CGSize(width: event.location.x - finger.last.x, height: event.location.y - finger.last.y)
                        view.onDrag?(geometry.picks(forDrag: step))
                    }
                    finger.last = event.location
                    fingers[event.id] = finger
                } else {
                    fingers[event.id] = Finger(start: event.location, last: event.location, began: now, dragging: false)
                }
            default:
                if let finger = fingers.removeValue(forKey: event.id) { ended.append((finger, now)) }
            }
        }
        view.onTouches?(fingers.values.map(\.last), geometry)
        for (finger, time) in ended {
            if finger.dragging {
                view.onRelease?()
            } else if time - finger.began < 0.3, hypot(finger.last.x - finger.start.x, finger.last.y - finger.start.y) < 12 {
                view.onTap?()
            }
        }
        if fingers.isEmpty, ended.contains(where: { $0.0.dragging }) == false, !ended.isEmpty {
            view.onRelease?()
        }
    }
}

#Preview("Hanging") {
    let story = try! Story(id: "preview", markup: """
        title: Preview

        [[scene: ariadne reach thread | theseus stand | labyrinth]]
        Ariadne gave him a ball of thread and he tied one end to the door.
        [[scene: theseus grapple | minotaur grapple]]
        Deep in the maze he met the Minotaur and they wrestled until it grew tired.
        """)
    let woven = Weaver.weave(story: story, seed: 7, style: try! Style.greekBlackFigure(), layout: .hanging)
    return ClothView(state: ClothViewState(cloth: woven.cloth, scenes: woven.scenes, layout: .hanging, seed: 7,
                                           wovenPicks: 250.5, edgePick: 250.5))
        .ignoresSafeArea()
}
