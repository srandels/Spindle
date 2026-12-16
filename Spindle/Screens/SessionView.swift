import SwiftUI
import SwiftData
import QuartzCore
import LoomKit

/// A sitting at the loom: the cloth, full screen, and nothing else until it
/// is tapped.
struct SessionView: View {
    let entry: HomeEntry
    let layout: LoomKit.Layout
    /// A tapestry from the Gallery to carry on with, in place of a new one.
    var resuming: SavedTapestry?
    @Binding var sleep: SleepSetting
    let onClose: () -> Void
    /// Somebody came back to the app after the sleep timer had run out.
    let onComeBack: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: SessionModel?
    @State private var driver = FrameDriver()
    @State private var haptics = LoomHaptics()
    @State private var controlsShown = false
    @State private var hideControls: Task<Void, Never>?
    @State private var setUpFailed = false
    @State private var landscape: Bool?
    @State private var sound: Int?
    @State private var gone = false

    var body: some View {
        ZStack {
            Theme.kiln.ignoresSafeArea()
            if let model {
                ClothView(state: model.viewState,
                          opensHidden: !model.hasTurned,
                          onTouches: { points, geometry in
                              haptics.handle(model.touches(points, geometry: geometry))
                          },
                          onDrag: { model.drag(byPicks: $0) },
                          onRelease: { model.release(velocity: $0) },
                          onTap: { tapped(model) })
                    .ignoresSafeArea()
                    .accessibilityElement()
                    .accessibilityLabel("Tapestry being woven")
                    .accessibilityAddTraits(.isImage)
                    .accessibilityHint("Double tap for the controls")
                    .accessibilityAction { showControls(model) }
                    // Turned, the same tapestry melts into its other shape.
                    .id(model.viewState.layout)
                    .transition(.opacity)

                if model.voiceLost, !controlsShown, model.phase != .asleep {
                    notice(HomeModel.voiceLostMessage)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 28)
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }

                if controlsShown || model.phase == .paused {
                    ControlsOverlay(model: model,
                                    onClose: { close(model) },
                                    onSleep: {
                                        model.cycleSleep()
                                        sleep = model.sleepSetting
                                        showControls(model)
                                    },
                                    onTouched: { showControls(model) },
                                    onDismiss: { if model.phase != .paused { controlsShown = false } })
                        .transition(.opacity)
                }
            } else if setUpFailed {
                VStack(spacing: 22) {
                    notice(HomeModel.sessionFailureMessage)
                    Button("Back", action: onClose)
                        .buttonStyle(PaintedButtonStyle(seed: 13))
                }
                .padding(30)
            }
        }
        .animation(.easeInOut(duration: reduceMotion ? 0.15 : 0.4), value: controlsShown)
        .animation(.easeInOut(duration: reduceMotion ? 0.2 : 0.8), value: model?.viewState.layout)
        .onGeometryChange(for: Bool.self) { $0.size.width > $0.size.height } action: { wide in
            landscape = wide
            model?.turn(to: wide ? .frieze : .hanging)
        }
        .onChange(of: scenePhase) { _, phase in
            guard let model, model.scene(phase, now: CACurrentMediaTime()) else { return }
            driver.stop()
            model.close()
            onComeBack()
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onAppear(perform: begin)
        .onDisappear {
            gone = true
            driver.stop()
            haptics.stop()
            hideControls?.cancel()
            model?.close()
            if let sound { AudioSession.shared.deactivate(sound) }
        }
    }

    private func notice(_ words: String) -> some View {
        Text(words)
            .font(.fell(FellSize.control, italic: true, relativeTo: .body))
            .foregroundStyle(Theme.slip)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Theme.ground)
    }

    private func begin() {
        guard model == nil else { return }
        guard let resuming else { return open(resumption: nil) }
        guard let tapestry = resuming.woven(), case .story(let story) = entry.kind else {
            setUpFailed = true
            return
        }
        let pack = entry.pack
        Task { @MainActor in
            let ready = await Task.detached(priority: .userInitiated) { Resumption(tapestry, story: story, pack: pack) }.value
            guard !gone else { return }
            if let ready { open(resumption: ready) } else { setUpFailed = true }
        }
    }

    private func open(resumption: Resumption?) {
        let seed = resumption?.seed ?? UInt64.random(in: 1...UInt64.max)
        var narration: NarrationPlayer?
        if case .story(let story) = entry.kind { narration = NarrationFactory.make(for: story, in: entry.pack) }
        let context = modelContext
        let palette = entry.pack.style.palette
        let session = SessionModel(kind: entry.kind, seed: seed, pack: entry.pack, layout: layout,
                                   firelight: Firelight.now(), narration: narration,
                                   music: MusicEngine(seed: seed, tuning: entry.pack.tuning), sleep: sleep, reduceMotion: reduceMotion, resuming: resumption,
                                   setIdleTimerDisabled: { UIApplication.shared.isIdleTimerDisabled = $0 },
                                   onSave: { SavedTapestry.keep($0, palette: palette, in: context, now: Date()) })
        let audio = AudioSession.shared
        sound = audio.activate()
        audio.setNowPlaying(title: entry.title)
        audio.onInterruptionBegan = { [weak session] in session?.interruptionBegan() }
        audio.onInterruptionEnded = { [weak session] in session?.interruptionEnded(shouldResume: $0) }
        audio.onRouteLost = { [weak session] in session?.routeLost() }
        audio.onRouteGained = { [weak session] in session?.routeGained() }
        audio.onRemotePlay = { [weak session] in session?.resume() }
        audio.onRemotePause = { [weak session] in session?.pause() }
        audio.onRemoteToggle = { [weak session] in session?.togglePlayPause() }

        model = session
        session.start(now: CACurrentMediaTime())
        if let landscape { session.turn(to: landscape ? .frieze : .hanging) }
        session.startHeartbeat { CACurrentMediaTime() }
        driver.start { [weak session, weak driver] now in
            guard let session else { return }
            session.step(now: now)
            driver?.quick = session.touch.isMoving
        }
    }

    private func tapped(_ model: SessionModel) {
        if model.phase == .asleep {
            close(model)
        } else if controlsShown {
            if model.phase != .paused { controlsShown = false }
        } else {
            showControls(model)
        }
    }

    /// Shows the controls, to fade again after four seconds.
    private func showControls(_ model: SessionModel) {
        controlsShown = true
        hideControls?.cancel()
        // Someone finding their way by VoiceOver needs longer than four seconds.
        guard !UIAccessibility.isVoiceOverRunning else { return }
        hideControls = Task { @MainActor in
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled, model.phase != .paused { controlsShown = false }
        }
    }

    private func close(_ model: SessionModel) {
        driver.stop()
        model.close()
        onClose()
    }
}
