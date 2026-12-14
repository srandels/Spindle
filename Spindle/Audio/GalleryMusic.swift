import Foundation

/// The loom's music, quietly, while a finished cloth is being looked at. It
/// stops when the app is left, so it never plays on through the night.
final class GalleryMusic {
    static let volume: Float = 0.45

    private let music: MusicControlling
    private let audio: AudioSession
    private var held: Int?
    private var wanted = false
    private var playing = false

    init(music: MusicControlling, audio: AudioSession = .shared) {
        self.music = music
        self.audio = audio
    }

    func begin(title: String) {
        guard held == nil else { return }
        held = audio.activate()
        audio.setNowPlaying(title: title)
        audio.onInterruptionBegan = { [weak self] in self?.quieten(over: 0.05) }
        audio.onInterruptionEnded = { [weak self] _ in self?.sound() }
        audio.onRouteLost = { [weak self] in self?.pause() }
        audio.onRouteGained = { [weak self] in self?.play() }
        audio.onRemotePlay = { [weak self] in self?.play() }
        audio.onRemotePause = { [weak self] in self?.pause() }
        audio.onRemoteToggle = { [weak self] in
            guard let self else { return }
            if self.wanted { self.pause() } else { self.play() }
        }
        music.volume = GalleryMusic.volume
        music.mood = .calm
        play()
    }

    func play() {
        wanted = true
        sound()
    }

    func pause() {
        wanted = false
        quieten(over: 0.6)
    }

    /// The app has left the screen, or come back to it.
    func screen(visible: Bool) {
        if visible { sound() } else { quieten(over: 0.6) }
    }

    func end() {
        wanted = false
        quieten(over: 0.8)
        if let held { audio.deactivate(held) }
        held = nil
    }

    private func sound() {
        guard wanted, held != nil, !playing else { return }
        playing = true
        music.start()
    }

    private func quieten(over seconds: TimeInterval) {
        guard playing else { return }
        playing = false
        music.stop(fadeOver: seconds)
    }
}
