import AVFoundation
import MediaPlayer

/// The app's dealings with the system about sound: playing with the screen
/// locked, phone calls, pulled headphones and the lock-screen buttons. It
/// only reports what happened; the session decides what to do.
final class AudioSession {
    static let shared = AudioSession()

    var onInterruptionBegan: (() -> Void)?
    var onInterruptionEnded: ((_ shouldResume: Bool) -> Void)?
    /// Headphones, or anything else only the listener hears, were taken away.
    var onRouteLost: (() -> Void)?
    /// Headphones, or another new way of listening, arrived.
    var onRouteGained: (() -> Void)?
    var onRemotePlay: (() -> Void)?
    var onRemotePause: (() -> Void)?
    var onRemoteToggle: (() -> Void)?

    private var observing = false
    /// Whoever asked for sound last. Screens overlap while one unrolls over
    /// another, so the one leaving must not silence the one arriving.
    private var holder = 0

    private init() {}

    /// Takes charge of sound. Keep what it returns, to let go with.
    func activate() -> Int {
        holder += 1
        onInterruptionBegan = nil
        onInterruptionEnded = nil
        onRouteLost = nil
        onRouteGained = nil
        onRemotePlay = nil
        onRemotePause = nil
        onRemoteToggle = nil
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
        observe()
        return holder
    }

    /// Lets go once the music has had time to die away, unless someone else
    /// has taken charge by then.
    func deactivate(_ held: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, self.holder == held else { return }
            try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        }
    }

    /// Ways of listening that the whole room hears.
    private static let open: Set<AVAudioSession.Port> = [.builtInSpeaker, .builtInReceiver]

    /// Whether a story should stop because of a change of route: only when it
    /// would otherwise start up aloud, having been private before.
    static func wouldBlare(from old: [AVAudioSession.Port], to new: [AVAudioSession.Port]) -> Bool {
        let wasPrivate = !old.isEmpty && old.allSatisfy { !open.contains($0) }
        return wasPrivate && new.contains { open.contains($0) }
    }

    func setNowPlaying(title: String) {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: title,
            MPMediaItemPropertyArtist: "Spindle",
        ]
    }

    private func observe() {
        guard !observing else { return }
        observing = true
        let center = NotificationCenter.default
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            switch type {
            case .began:
                self?.onInterruptionBegan?()
            case .ended:
                let rawOptions = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
                // The session must be active again before anything can play.
                try? AVAudioSession.sharedInstance().setActive(true)
                self?.onInterruptionEnded?(options.contains(.shouldResume))
            @unknown default:
                break
            }
        }
        center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
            guard let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                  let reason = AVAudioSession.RouteChangeReason(rawValue: raw) else { return }
            switch reason {
            case .oldDeviceUnavailable:
                let old = note.userInfo?[AVAudioSessionRouteChangePreviousRouteKey] as? AVAudioSessionRouteDescription
                let now = AVAudioSession.sharedInstance().currentRoute
                if AudioSession.wouldBlare(from: old?.outputs.map(\.portType) ?? [], to: now.outputs.map(\.portType)) {
                    self?.onRouteLost?()
                }
            case .newDeviceAvailable:
                self?.onRouteGained?()
            default:
                break
            }
        }

        let commands = MPRemoteCommandCenter.shared()
        commands.playCommand.isEnabled = true
        commands.pauseCommand.isEnabled = true
        commands.playCommand.addTarget { [weak self] _ in
            self?.onRemotePlay?()
            return .success
        }
        commands.pauseCommand.addTarget { [weak self] _ in
            self?.onRemotePause?()
            return .success
        }
        // A headset's one button sends this.
        commands.togglePlayPauseCommand.isEnabled = true
        commands.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.onRemoteToggle?()
            return .success
        }
        for command in [commands.nextTrackCommand, commands.previousTrackCommand, commands.skipForwardCommand,
                        commands.skipBackwardCommand, commands.seekForwardCommand, commands.seekBackwardCommand,
                        commands.changePlaybackPositionCommand] as [MPRemoteCommand] {
            command.isEnabled = false
        }
    }
}
