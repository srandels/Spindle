import SwiftUI
import SwiftData
import QuartzCore
import LoomKit

/// A sitting at the loom: the cloth, full screen, and nothing else until it
/// is tapped.
struct SessionView: View {
    let entry: HomeEntry
    let layout: LoomKit.Layout
    @Binding var sleep: SleepSetting
    let onClose: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var modelContext
    @State private var model: SessionModel?
    @State private var driver = FrameDriver()
    @State private var haptics = LoomHaptics()
    @State private var controlsShown = false
    @State private var hideControls: Task<Void, Never>?
    @State private var setUpFailed = false

    var body: some View {
        ZStack {
            Theme.kiln.ignoresSafeArea()
            if let model {
                ClothView(state: model.viewState,
                          onTouches: { points, geometry in
                              let events = model.touches(points, geometry: geometry)
                              if !model.firelight { haptics.handle(events) }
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
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onAppear(perform: begin)
        .onDisappear {
            driver.stop()
            haptics.stop()
            hideControls?.cancel()
            model?.close()
            AudioSession.shared.deactivate()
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
            .background(Theme.kiln.opacity(0.8))
    }

    private func begin() {
        guard model == nil else { return }
        guard let style = try? Style.greekBlackFigure() else {
            setUpFailed = true
            return
        }
        let seed = UInt64.random(in: 1...UInt64.max)
        var narration: NarrationPlayer?
        if case .story(let story) = entry.kind { narration = NarrationFactory.make(for: story) }
        let context = modelContext
        let hour = Calendar.current.component(.hour, from: Date())
        let session = SessionModel(kind: entry.kind, seed: seed, style: style, layout: layout,
                                   firelight: Firelight.isDefault(hour: hour), narration: narration,
                                   music: MusicEngine(seed: seed), sleep: sleep, reduceMotion: reduceMotion,
                                   setIdleTimerDisabled: { UIApplication.shared.isIdleTimerDisabled = $0 },
                                   onStoryFinished: { finished in
                                       context.insert(SavedTapestry(finished, date: Date()))
                                       try? context.save()
                                   })
        let audio = AudioSession.shared
        try? audio.activate()
        audio.setNowPlaying(title: entry.title)
        audio.onInterruptionBegan = { [weak session] in session?.interruptionBegan() }
        audio.onInterruptionEnded = { [weak session] in session?.interruptionEnded(shouldResume: $0) }
        audio.onRouteLost = { [weak session] in session?.pause() }
        audio.onRemotePlay = { [weak session] in session?.resume() }
        audio.onRemotePause = { [weak session] in session?.pause() }
        audio.onRemoteToggle = { [weak session] in session?.togglePlayPause() }

        model = session
        session.start(now: CACurrentMediaTime())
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
