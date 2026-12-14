import AVFoundation
import MediaPlayer

/// The app's dealings with the system about sound: playing with the screen
/// locked, phone calls, pulled headphones and the lock-screen buttons. It
/// only reports what happened; the session decides what to do.
final class AudioSession {
    static let shared = AudioSession()

    var onInterruptionBegan: (() -> Void)?
    var onInterruptionEnded: ((_ shouldResume: Bool) -> Void)?
    var onRouteLost: (() -> Void)?
    var onRemotePlay: (() -> Void)?
    var onRemotePause: (() -> Void)?
    var onRemoteToggle: (() -> Void)?

    private var observing = false

    private init() {}

    func activate() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [])
        try session.setActive(true)
        observe()
    }

    func deactivate() {
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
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
            if reason == .oldDeviceUnavailable { self?.onRouteLost?() }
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
