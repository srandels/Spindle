import SwiftUI

/// What a tap brings up over the cloth: the few things a listener may want,
/// painted rather than built from system parts.
struct ControlsOverlay: View {
    let model: SessionModel
    let onClose: () -> Void
    let onSleep: () -> Void
    /// Any use of a control keeps the controls up a little longer.
    let onTouched: () -> Void
    let onDismiss: () -> Void

    private var ink: Color { Theme.ink(firelight: model.firelight) }

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                HStack(alignment: .top) {
                    IconButton(icon: .close, label: model.isStory ? "Close story" : "Close the loom", firelight: model.firelight, action: onClose)
                    Spacer()
                    IconButton(icon: model.firelight ? .sun : .flame, label: model.firelight ? "By daylight" : "By firelight",
                               firelight: model.firelight) {
                        model.firelight.toggle()
                        Firelight.choose(model.firelight)
                        onTouched()
                    }
                    Button(action: onSleep) {
                        HStack(spacing: 8) {
                            LoomIcon.moon.view(size: 22, color: ink)
                            if model.sleepSetting != .off {
                                Text(model.sleepSetting.label)
                                    .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                                    .foregroundStyle(ink)
                            }
                        }
                        .frame(minWidth: 56, minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressFade())
                    .accessibilityLabel(model.sleepSetting.buttonLabel)
                    .accessibilityHint("Changes when the story and music fade out")
                }

                Spacer(minLength: 12)

                Text(model.title)
                    .font(.fell(FellSize.screenTitle, relativeTo: .largeTitle))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                if model.storyInProgress || model.phase == .paused {
                    HStack(spacing: 28) {
                        if model.storyInProgress {
                            IconButton(icon: .backThirty, label: "Back thirty seconds", size: 30, firelight: model.firelight) {
                                model.backThirtySeconds()
                                onTouched()
                            }
                        }
                        Button {
                            if model.phase == .paused { model.resume() } else { model.pause() }
                            onTouched()
                        } label: {
                            ZStack {
                                RoughCircle(seed: 7).fill(ink)
                                (model.phase == .paused ? LoomIcon.play : LoomIcon.pause).view(size: 28, color: Theme.kiln)
                            }
                            .frame(width: 76, height: 76)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PressFade())
                        .accessibilityLabel(model.phase == .paused ? "Play" : "Pause")
                        if model.storyInProgress {
                            // Keeps the pause button in the middle.
                            Color.clear.frame(width: 56, height: 56).accessibilityHidden(true)
                        }
                    }
                    .padding(.top, 26)
                }

                Spacer(minLength: 12)

                if model.storyInProgress {
                    ProgressThread(progress: model.progress, remaining: model.remaining, ink: ink)
                        .padding(.bottom, 8)
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
        }
    }
}

/// How far the story has come, as a thread with a bead on it.
struct ProgressThread: View {
    let progress: Double
    let remaining: TimeInterval?
    let ink: Color

    /// How much has been told, once that comes to a minute: nobody says "no minutes told".
    static func told(progress: Double, remaining: TimeInterval) -> String? {
        guard progress > 0, progress < 0.999 else { return nil }
        let minutes = Int((remaining * progress / (1 - progress) / 60).rounded())
        return minutes > 0 ? "\(Spoken.minutes(minutes)) told" : nil
    }

    var body: some View {
        VStack(spacing: 10) {
            GeometryReader { proxy in
                let at = min(max(progress, 0), 1)
                ZStack(alignment: .leading) {
                    RoughLine(seed: 3).stroke(ink.opacity(0.3), lineWidth: 2)
                    RoughLine(seed: 3).trim(from: 0, to: at).stroke(ink, lineWidth: 2)
                    RoughCircle(seed: 9, wobble: 0.8).fill(ink)
                        .frame(width: 14, height: 14)
                        .offset(x: (proxy.size.width - 14) * at)
                }
                .frame(height: proxy.size.height)
            }
            .frame(height: 16)
            .accessibilityElement()
            .accessibilityLabel("Story progress")
            .accessibilityValue("\(Int((min(max(progress, 0), 1) * 100).rounded())) percent")

            if let remaining {
                HStack {
                    if let told = ProgressThread.told(progress: progress, remaining: remaining) { Text(told) }
                    Spacer()
                    Text("\(Spoken.minutes(max(Int((remaining / 60).rounded()), 1))) left")
                }
                .font(.fell(FellSize.caption, italic: true, relativeTo: .subheadline))
                .foregroundStyle(ink.opacity(0.85))
            }
        }
        .frame(maxWidth: 560)
    }
}
