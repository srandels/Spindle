import SwiftUI
import LoomKit
import Packs

/// Draws a cloth. This is the only type other code uses to put weaving on
/// screen, and nothing outside this folder knows how it is drawn: that is the
/// seam a different renderer would replace.
struct ClothView: View {
    let state: ClothViewState
    /// True where nothing else moves time on (the Gallery): the cloth then
    /// keeps a slow clock of its own for its light and breath.
    var keepsOwnTime = false
    var onTouches: (([CGPoint], ClothGeometry) -> Void)?
    var onDrag: ((Double) -> Void)?
    /// Let go, with the speed along the cloth in picks a second.
    var onRelease: ((Double) -> Void)?
    var onTap: (() -> Void)?

    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    @State private var clock = ClothClock()
    @State private var cache = TileCache()
    @State private var tracker = TouchTracker()
    /// Counts the tiles whose relief has taken a flat one's place, so that a still cloth is drawn again.
    @State private var arrivals = 0
    /// A cloth that is already woven when it opens is hidden until its relief is
    /// ready, or for a moment at most, so that it is not seen to change. One
    /// that was there already, and has only been turned, is not (`opensHidden`).
    @State private var isVeiled: Bool

    init(state: ClothViewState,
         keepsOwnTime: Bool = false,
         opensHidden: Bool = true,
         onTouches: (([CGPoint], ClothGeometry) -> Void)? = nil,
         onDrag: ((Double) -> Void)? = nil,
         onRelease: ((Double) -> Void)? = nil,
         onTap: (() -> Void)? = nil) {
        self.state = state
        self.keepsOwnTime = keepsOwnTime
        self.onTouches = onTouches
        self.onDrag = onDrag
        self.onRelease = onRelease
        self.onTap = onTap
        _isVeiled = State(initialValue: opensHidden && state.wovenPicks >= 1)
    }

    var body: some View {
        GeometryReader { proxy in
            let geometry = state.geometry(in: proxy.size).aligned(to: displayScale)
            canvas(geometry)
                .modifier(WeaveEffect(state: state, geometry: geometry, ripples: reduceMotion ? [] : state.ripples,
                                      still: still, clock: keepsOwnTime ? clock : nil))
                // Over the cloth, not instead of it: hidden, it would never be drawn and never be ready.
                .overlay { Theme.kiln.opacity(isVeiled ? 1 : 0).allowsHitTesting(false) }
                .contentShape(Rectangle())
                .gesture(touchGesture(geometry))
        }
        .accessibilityHidden(true)
        .onReceive(ClothView.powerChanges) { _ in lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled }
        .onChange(of: scenePhase == .active, initial: true) { runClock() }
        .onChange(of: still) { runClock() }
        .onDisappear { clock.stop() }
        .onAppear {
            cache.onArrival = {
                arrivals += 1
                if let seen = cache.visible, cache.isReady(seen) { unveil() }
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(0.6))
            unveil()
        }
        .onReceive(ClothView.memoryWarnings) { _ in letGo() }
        .onChange(of: scenePhase == .background) { _, isAway in if isAway { letGo() } else { cache.comeBack() } }
    }

    private static let memoryWarnings = NotificationCenter.default.publisher(for: UIApplication.didReceiveMemoryWarningNotification)

    private func unveil() {
        if isVeiled { withAnimation(.easeOut(duration: 0.25)) { isVeiled = false } }
    }

    private func letGo() {
        if let seen = cache.visible { cache.letGo(except: seen) }
    }

    // MARK: Life

    private static let powerChanges = NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange).receive(on: DispatchQueue.main)

    private var still: Bool { ClothLife.isStill(reduceMotion: reduceMotion, lowPower: lowPower) }

    private func runClock() {
        if keepsOwnTime { clock.run(active: scenePhase == .active, still: still) }
    }

    // MARK: Drawing

    private func canvas(_ geometry: ClothGeometry) -> some View {
        Canvas(opaque: true, rendersAsynchronously: false) { [arrivals] context, size in
            _ = arrivals
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.kiln))
            let ts = geometry.threadSize
            let side = geometry.margin
            let hanging = state.layout == .hanging
            let whole = reduceMotion ? state.wovenPicks.rounded(.down) : state.wovenPicks
            let woven = min(Int(whole.rounded(.down)), state.cloth.endPick)
            let visible = geometry.visiblePicks
            let first = max(visible.lowerBound, state.cloth.firstPick, 0)
            let last = min(visible.upperBound, woven)
            let cloth = state.ahead ?? state.cloth
            // The pick on the loom now, while it is coming up out of the warp.
            let fraction = whole - whole.rounded(.down)
            let isArriving = state.showsGrowingEdge && fraction > 0 && woven < state.cloth.endPick

            /// Where a tile goes: at its own size, from a whole pixel. A tile
            /// reaches just past its last pick, so there is no gap between two.
            func frame(_ image: CGImage, from pick: Int) -> CGRect {
                let start = (geometry.position(ofPick: Double(pick)) * displayScale).rounded(.down) / displayScale
                return CGRect(x: hanging ? side : start, y: hanging ? start : side,
                              width: CGFloat(image.width) / displayScale, height: CGFloat(image.height) / displayScale)
            }

            if last > first {
                let n = cache.tilePicks
                let origin = geometry.position(ofPick: Double(woven))
                // Finished cloth only, so no drawing ever runs past the edge.
                var finished = context
                finished.clip(to: Path(hanging ? CGRect(x: 0, y: 0, width: size.width, height: origin)
                                               : CGRect(x: 0, y: 0, width: origin, height: size.height)))
                for tile in (first / n)...((last - 1) / n) {
                    let range = (tile * n)..<((tile + 1) * n)
                    if range.upperBound <= woven,
                       let image = cache.image(tile: tile, cloth: cloth, layout: state.layout, seed: state.seed, palette: state.palette,
                                               threadSize: ts, scale: displayScale, firelight: state.firelight) {
                        finished.draw(Image(decorative: image, scale: displayScale), in: frame(image, from: range.lowerBound))
                    } else if let image = cache.partialImage(tile: tile, endPick: isArriving ? woven + 1 : woven, cloth: cloth, layout: state.layout,
                                                             seed: state.seed, palette: state.palette, threadSize: ts, scale: displayScale, firelight: state.firelight) {
                        finished.draw(Image(decorative: image, scale: displayScale), in: frame(image, from: range.lowerBound))
                    }
                }
                // Have the neighbours ready before anyone scrolls to them.
                cache.prepare(around: (first / n)...((last - 1) / n), cloth: cloth, layout: state.layout, seed: state.seed, palette: state.palette,
                              threadSize: ts, scale: displayScale, firelight: state.firelight, reach: scenePhase == .background ? 0 : 4, woven: woven)
            }

            guard state.showsGrowingEdge else {
                dim(&context, size)
                return
            }

            let edge = geometry.position(ofPick: Double(woven))

            // Beyond the edge: bare warp, gathered and tied to the loom weights.
            let warpStart = edge
            let far = geometry.length
            if warpStart < far {
                var warp = Path()
                let across = state.layout.across
                let weightLine = far - max(ts * 9, 18)
                for at in stride(from: 0, to: across, by: 2) {
                    let c = side + (CGFloat(at) + 0.5) * ts
                    if hanging {
                        let group = at / 12
                        let gather = side + (CGFloat(group * 12) + 6) * ts
                        let knot = max(warpStart, weightLine)
                        warp.move(to: CGPoint(x: c, y: warpStart))
                        warp.addLine(to: CGPoint(x: gather + (c - gather) * 0.25, y: knot))
                    } else {
                        warp.move(to: CGPoint(x: warpStart, y: c))
                        warp.addLine(to: CGPoint(x: far, y: c))
                    }
                }
                context.stroke(warp, with: .color(Color(hex: state.palette.hex(.slip)).opacity(state.firelight ? 0.16 : 0.3)), lineWidth: max(ts * 0.35, 0.5))
                if hanging, weightLine > warpStart {
                    var weights = Path()
                    for group in 0..<(across / 12) {
                        let x = side + (CGFloat(group * 12) + 6) * ts
                        let w = ts * 3.2, h = max(ts * 6, 12)
                        weights.move(to: CGPoint(x: x - w * 0.6, y: weightLine))
                        weights.addLine(to: CGPoint(x: x + w * 0.6, y: weightLine))
                        weights.addLine(to: CGPoint(x: x + w, y: weightLine + h))
                        weights.addLine(to: CGPoint(x: x - w, y: weightLine + h))
                        weights.closeSubpath()
                    }
                    context.fill(weights, with: .color(Color(hex: state.palette.hex(.clay)).opacity(state.firelight ? 0.35 : 0.7)))
                }
            }

            // The pick on the loom now comes up out of the warp, all along its length.
            let tile = woven / cache.tilePicks
            if isArriving, edge < far,
               let image = cache.partialImage(tile: tile, endPick: woven + 1, cloth: cloth, layout: state.layout, seed: state.seed, palette: state.palette,
                                              threadSize: ts, scale: displayScale, firelight: state.firelight) {
                var arriving = context
                arriving.opacity = fraction
                arriving.clip(to: Path(hanging ? CGRect(x: 0, y: edge, width: size.width, height: ts) : CGRect(x: edge, y: 0, width: ts, height: size.height)))
                arriving.draw(Image(decorative: image, scale: displayScale), in: frame(image, from: tile * cache.tilePicks))
            }

            if state.shuttlePresence > 0.01 { drawSpindle(&context, geometry, edge: geometry.position(ofPick: whole)) }

            // A little light gathers behind a figure under a finger.
            for (id, amount) in state.glow where amount > 0.01 {
                guard let scene = state.scenes.first(where: { $0.index == id.scene }), id.region < scene.regions.count else { continue }
                let r = scene.regions[id.region]
                guard let shape = cache.figure(id, region: r, cloth: state.cloth, layout: state.layout, palette: state.palette, woven: woven) else { continue }
                let rect = geometry.viewRect(x: Double(r.x), y: Double(r.y), width: Double(r.width), height: Double(r.height))
                let picture = Image(decorative: shape, scale: 1).interpolation(.none)
                // Light on the ground just behind the figure. The figure's own
                // threads are left alone: lit, they look selected, not warmed.
                var behind = context
                behind.opacity = (state.firelight ? 0.16 : 0.28) * amount
                behind.drawLayer { light in
                    light.drawLayer { halo in
                        halo.addFilter(.blur(radius: max(ts * 5, 7)))
                        halo.draw(picture, in: rect)
                    }
                    light.blendMode = .destinationOut
                    light.draw(picture, in: rect)
                }
            }

            dim(&context, size)
        }
    }

    /// The spindle, passing quietly to and fro through the warp in its own time,
    /// with the weft paid out behind it.
    private func drawSpindle(_ context: inout GraphicsContext, _ geometry: ClothGeometry, edge: CGFloat) {
        let ts = geometry.threadSize
        let hanging = state.layout == .hanging
        let width = CGFloat(state.layout.across) * ts
        let reach = CGFloat(HandSpindle.halfLength) * ts
        let middle = geometry.margin + reach + (width - 2 * reach) * CGFloat(state.shuttle)
        let depth = edge + ts * 8
        func point(_ along: CGFloat, _ out: CGFloat) -> CGPoint { hanging ? CGPoint(x: along, y: out) : CGPoint(x: out, y: along) }
        func color(_ thread: ThreadColor) -> Color {
            let shown = state.firelight ? HandSpindle.byFirelight(thread) : thread
            return Color(hex: state.palette.hex(shown, firelight: state.firelight))
        }

        // The weft, from the side this pass began. It is beaten into the cloth as the pass ends.
        let start = state.shuttleGoesOut ? geometry.margin : geometry.margin + width
        let left = state.shuttleGoesOut ? 1 - state.shuttle : state.shuttle
        var weft = Path()
        weft.move(to: point(start, edge + ts * 0.5))
        weft.addQuadCurve(to: point(middle, depth), control: point((start + middle) / 2, edge + ts * (1 + 9 * left)))

        // It turns as it goes, as a spindle does.
        let winding = Int((middle / ts / 12).rounded(.down))
        var threads: [ThreadColor: Path] = [:]
        for x in -HandSpindle.halfLength...HandSpindle.halfLength {
            for y in -HandSpindle.halfWidth...HandSpindle.halfWidth {
                guard let thread = HandSpindle.thread(x: x, y: y, winding: winding) else { continue }
                let corner = point(middle + (CGFloat(x) - 0.5) * ts, depth + (CGFloat(y) - 0.5) * ts)
                threads[thread, default: Path()].addRect(CGRect(origin: corner, size: CGSize(width: ts, height: ts)))
            }
        }

        // Faded as one thing, so nothing shows through it.
        var quiet = context
        quiet.opacity = 0.55 * state.shuttlePresence
        quiet.drawLayer { layer in
            layer.stroke(weft, with: .color(color(.slip).opacity(min(left * 3, 1))), lineWidth: max(ts * 0.8, 0.75))
            for (thread, path) in threads { layer.fill(path, with: .color(color(thread)), style: FillStyle(antialiased: false)) }
        }
    }

    /// To black itself, not the loom's dark: asleep, the screen gives no light at all.
    private func dim(_ context: inout GraphicsContext, _ size: CGSize) {
        if state.dim > 0 {
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black.opacity(min(state.dim, 1))))
        }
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
        /// Where the finger was over the last tenth of a second.
        var trail: [(time: TimeInterval, at: CGPoint)]

        /// Points a second as it lifted at `now`; none if it had stopped first.
        func velocity(at now: TimeInterval) -> CGSize {
            let recent = trail.filter { now - $0.time < 0.1 }
            guard let a = recent.first, let b = recent.last, b.time - a.time > 0.01, now - b.time < 0.06 else { return .zero }
            let dt = b.time - a.time
            return CGSize(width: (b.at.x - a.at.x) / dt, height: (b.at.y - a.at.y) / dt)
        }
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
                    finger.trail.append((now, event.location))
                    if finger.trail.count > 16 { finger.trail.removeFirst() }
                    fingers[event.id] = finger
                } else {
                    fingers[event.id] = Finger(start: event.location, last: event.location, began: now, dragging: false,
                                               trail: [(now, event.location)])
                }
            default:
                if let finger = fingers.removeValue(forKey: event.id) { ended.append((finger, now)) }
            }
        }
        view.onTouches?(fingers.values.map(\.last), geometry)
        for (finger, time) in ended {
            if finger.dragging {
                view.onRelease?(geometry.picks(forDrag: finger.velocity(at: time)))
            } else if time - finger.began < 0.3, hypot(finger.last.x - finger.start.x, finger.last.y - finger.start.y) < 12 {
                view.onTap?()
            }
        }
        if fingers.isEmpty, ended.contains(where: { $0.0.dragging }) == false, !ended.isEmpty {
            view.onRelease?(0)
        }
    }
}

#Preview("Hanging") {
    let pack = try! Packs.defaultPack()
    let story = try! Story(id: "preview", markup: """
        title: Preview

        [[scene: ariadne reach thread | theseus stand | labyrinth]]
        Ariadne gave him a ball of thread and he tied one end to the door.
        [[scene: theseus grapple | minotaur grapple]]
        Deep in the maze he met the Minotaur and they wrestled until it grew tired.
        """, cast: pack.cast)
    let woven = Weaver.weave(story: story, seed: 7, pack: pack, layout: .hanging)
    return ClothView(state: ClothViewState(cloth: woven.cloth, scenes: woven.scenes, layout: .hanging, seed: 7, palette: pack.style.palette,
                                           wovenPicks: 250.5, edgePick: 250.5))
        .ignoresSafeArea()
}
