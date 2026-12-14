import Foundation
import CoreGraphics
import Observation
import LoomKit

enum SessionKind {
    case story(Story)
    case endlessLoom
}

enum SessionPhase: Equatable {
    case telling, paused, afterStory, asleep
}

protocol MusicControlling: AnyObject {
    var mood: Mood { get set }
    var ducked: Bool { get set }
    var volume: Float { get set }
    func start()
    func stop(fadeOver seconds: TimeInterval)
}

extension MusicEngine: MusicControlling {}

enum Firelight {
    /// Evenings and nights are by firelight unless the listener says otherwise.
    static func isDefault(hour: Int) -> Bool {
        hour >= 19 || hour < 7
    }
}

/// A story's cloth at the moment its last word was spoken.
struct FinishedTapestry {
    let storyID: String
    let title: String
    let seed: UInt64
    let styleID: String
    let layout: Layout
    let cloth: Cloth
    let scenes: [WovenScene]
}

/// One sitting at the loom. It listens to the narration, weaves to match,
/// and looks after everything that happens around a story: pausing, phone
/// calls, the end, the slow dimming afterwards and the sleep timer.
@Observable
final class SessionModel {
    static let musicVolume: Float = 0.6
    static let picksPerSecondAfterStory = 2.0
    static let dimAfterStory = 0.6
    static let dimSeconds = 600.0
    /// One unhurried crossing of the cloth by the shuttle.
    static let shuttleSeconds = 2.2

    private(set) var phase: SessionPhase {
        didSet { if phase != oldValue { applyIdleTimer() } }
    }
    private(set) var viewState: ClothViewState
    /// The recording broke off part way. The loom carries on without it and nothing is saved.
    private(set) var voiceLost = false
    var touch = ClothTouchModel()
    var sleepSetting: SleepSetting {
        didSet { if sleepSetting != oldValue { restartSleepTimer() } }
    }
    var firelight: Bool {
        didSet {
            touch.firelight = firelight
            viewState.firelight = firelight
        }
    }

    let title: String
    let isStory: Bool
    var progress: Double { narration?.progress ?? 0 }
    var remaining: TimeInterval? { narration?.remaining }

    @ObservationIgnored private var weaver: Weaver
    @ObservationIgnored private let story: Story?
    @ObservationIgnored private let seed: UInt64
    @ObservationIgnored private let styleID: String
    @ObservationIgnored private let narration: NarrationPlayer?
    @ObservationIgnored private let music: MusicControlling
    @ObservationIgnored private let reduceMotion: Bool
    @ObservationIgnored private let setIdleTimerDisabled: (Bool) -> Void
    @ObservationIgnored private let onStoryFinished: (FinishedTapestry) -> Void

    @ObservationIgnored private var sleepTimer: SleepTimer
    @ObservationIgnored private var started = false
    @ObservationIgnored private var closed = false
    @ObservationIgnored private var lastNow: TimeInterval = 0
    @ObservationIgnored private var storyEnd: TimeInterval?
    @ObservationIgnored private var storyFinished = false
    @ObservationIgnored private var pausedByInterruption = false
    @ObservationIgnored private var pausedFrom = SessionPhase.telling
    @ObservationIgnored private var tickDebt = 0.0
    @ObservationIgnored private var heartbeat: Timer?

    // The pull in hand: one pick, laid by one pass of the shuttle.
    @ObservationIgnored private var passFrom = 0
    @ObservationIgnored private var passStart: TimeInterval?
    @ObservationIgnored private var passDuration = 0.5
    @ObservationIgnored private var restUntil: TimeInterval = 0
    @ObservationIgnored private var shuttleTime = 0.0

    init(kind: SessionKind, seed: UInt64, style: Style, layout: Layout, firelight: Bool, narration: NarrationPlayer?,
         music: MusicControlling, sleep: SleepSetting, reduceMotion: Bool,
         setIdleTimerDisabled: @escaping (Bool) -> Void = { _ in },
         onStoryFinished: @escaping (FinishedTapestry) -> Void) {
        switch kind {
        case .story(let story):
            self.story = story
            title = story.title
            isStory = true
            phase = .telling
        case .endlessLoom:
            story = nil
            title = "The endless loom"
            isStory = false
            phase = .afterStory
        }
        self.seed = seed
        styleID = style.id
        var weaver = Weaver(seed: seed, style: style, layout: layout, story: story)
        if story == nil { weaver.maxPicks = 3_000 }
        self.weaver = weaver
        self.narration = story == nil ? nil : narration
        self.music = music
        self.reduceMotion = reduceMotion
        self.setIdleTimerDisabled = setIdleTimerDisabled
        self.onStoryFinished = onStoryFinished
        sleepSetting = sleep
        sleepTimer = SleepTimer(setting: sleep)
        self.firelight = firelight
        viewState = ClothViewState(cloth: weaver.cloth, layout: layout, seed: seed, wovenPicks: 0, edgePick: 0, firelight: firelight)
        touch.firelight = firelight
    }

    // MARK: Running

    func start(now: TimeInterval) {
        guard !started else { return }
        started = true
        lastNow = now
        sleepTimer.start(now: now)
        music.volume = SessionModel.musicVolume
        music.mood = weaver.mood
        music.start()
        narration?.volume = 1
        narration?.play()
        applyIdleTimer()
        step(now: now)
    }

    /// Keeps the session moving when nothing is being drawn (the screen is
    /// locked): the story's end and the sleep timer still have to happen.
    func startHeartbeat(clock: @escaping () -> TimeInterval) {
        heartbeat?.invalidate()
        heartbeat = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.step(now: clock())
        }
    }

    /// Called every frame, and safe to call at any other time.
    func step(now: TimeInterval) {
        guard started, !closed else { return }
        let dt = max(now - lastNow, 0)
        lastNow = now

        if phase == .telling {
            if let index = narration?.currentWordIndex { weaver.advance(throughWord: index) }
            if narration?.hasFailed ?? false {
                loseVoice(now: now)
            } else if narration?.isFinished ?? true {
                finishStory(now: now)
            }
        }
        if phase == .afterStory {
            tickDebt += min(dt, 300) * SessionModel.picksPerSecondAfterStory
            while tickDebt >= 1 {
                weaver.tick()
                tickDebt -= 1
            }
        }

        let edge = viewState.edgePick
        pull(now: now, dt: dt)
        followEdge(dt: dt)
        touch.clothGrew(from: edge, to: viewState.edgePick, firstPick: oldestWholePick)
        touch.step(dt: min(dt, 0.25))

        if phase != .asleep {
            if music.mood != weaver.mood { music.mood = weaver.mood }
            music.ducked = narration?.isPlaying ?? false
        }

        var dim = 0.0
        if isStory, let storyEnd {
            dim = min((now - storyEnd) / SessionModel.dimSeconds, 1) * SessionModel.dimAfterStory
        }
        let fade = sleepTimer.fade(now: now)
        if phase == .asleep {
            dim = 1
        } else if fade > 0 {
            dim = max(dim, fade)
            music.volume = SessionModel.musicVolume * Float(1 - fade)
            narration?.volume = Float(1 - fade)
            if fade >= 1 { fallAsleep() }
        }

        var next = viewState
        next.cloth = weaver.cloth
        next.scenes = weaver.scenes
        next.lookBack = touch.lookBack
        next.glow = touch.shownGlow
        next.ripples = touch.ripples
        next.time = now
        next.dim = phase == .asleep ? 1 : dim
        next.firelight = firelight
        viewState = next
    }

    /// The voice cannot go on. Half a story is not a finished tapestry, so
    /// nothing is kept; the loom weaves on to its music as it does after a story.
    private func loseVoice(now: TimeInterval) {
        guard !storyFinished else { return }
        storyFinished = true
        voiceLost = true
        weaver.carryOnEndlessly()
        weaver.maxPicks = 3_000
        storyEnd = now
        sleepTimer.storyEnded(now: now)
        phase = .afterStory
    }

    private func finishStory(now: TimeInterval) {
        guard !storyFinished, let story else { return }
        storyFinished = true
        weaver.advance(throughWord: story.words.count - 1)
        onStoryFinished(FinishedTapestry(storyID: story.id, title: story.title, seed: seed, styleID: styleID,
                                         layout: weaver.layout, cloth: weaver.cloth, scenes: weaver.scenes))
        weaver.carryOnEndlessly()
        weaver.maxPicks = 3_000
        storyEnd = now
        sleepTimer.storyEnded(now: now)
        phase = .afterStory
    }

    /// How long one pass of the shuttle takes with `behind` picks waiting:
    /// half a second when the loom is keeping up, quicker the further speech
    /// has run ahead, so the cloth catches up smoothly rather than in a jump.
    static func passDuration(behind: Double) -> Double {
        min(0.5, 1 / (1.5 * max(behind, 1)))
    }

    /// The weaver's rhythm: one pick at a time, a pass of the shuttle and,
    /// when there is no hurry, a short rest.
    private func pull(now: TimeInterval, dt: TimeInterval) {
        let target = Double(weaver.cloth.endPick)
        var woven = viewState.wovenPicks
        if reduceMotion {
            woven = target
            passStart = nil
        } else if (dt > 2 && target - woven > 8) || target - woven > 400 {
            // The app was away. Do not replay what was missed.
            woven = target - 4
            passStart = nil
            restUntil = now
        } else {
            // Several quick passes can fall inside one frame.
            for _ in 0..<64 {
                if let start = passStart {
                    let finish = start + passDuration
                    if now < finish {
                        let t = (now - start) / passDuration
                        woven = Double(passFrom) + 1 - (1 - t) * (1 - t)
                        break
                    }
                    woven = Double(passFrom + 1)
                    passStart = nil
                    let rest = 0.1 + Double(hash2(passFrom, 0x4E57, seed: seed) % 201) / 1000
                    restUntil = finish + (target - woven > 1 ? 0 : rest)
                }
                guard now >= restUntil, woven < target else { break }
                passFrom = Int(woven.rounded(.down))
                woven = Double(passFrom)
                // Carry straight on from the last pass; after an idle spell, begin now.
                passStart = restUntil >= now - max(dt, 0.02) ? restUntil : now
                passDuration = SessionModel.passDuration(behind: target - woven)
            }
        }
        woven = min(max(woven, Double(weaver.cloth.firstPick)), target)
        viewState.wovenPicks = woven
    }

    /// Moves the view after the weaving, evenly, and the shuttle to and fro.
    private func followEdge(dt: TimeInterval) {
        let woven = viewState.wovenPicks
        let gap = woven - viewState.edgePick
        if reduceMotion || gap <= 0.01 || gap > 60 {
            viewState.edgePick = woven
        } else {
            let next = viewState.edgePick + gap * (1 - exp(-dt / 0.45))
            viewState.edgePick = max(next, woven - 24)
        }
        let weaving = !reduceMotion && Double(weaver.cloth.endPick) > woven
        let step = min(dt, 0.25)
        viewState.shuttlePresence += ((weaving ? 1 : 0) - viewState.shuttlePresence) * (1 - exp(-step / 0.5))
        shuttleTime += step * viewState.shuttlePresence
        viewState.shuttle = (1 - cos(.pi * shuttleTime / SessionModel.shuttleSeconds)) / 2
    }

    /// The oldest pick to look back to: where a whole tile of cloth is still held.
    private var oldestWholePick: Int {
        let n = TileCache.standardTilePicks
        return (weaver.cloth.firstPick + n - 1) / n * n
    }

    // MARK: Controls

    /// Pauses the story, or after the story the music and the loom.
    func pause() {
        pause(byInterruption: false)
    }

    private func pause(byInterruption: Bool) {
        guard phase == .telling || phase == .afterStory else { return }
        pausedFrom = phase
        pausedByInterruption = byInterruption
        if phase == .telling { narration?.pause() }
        music.stop(fadeOver: byInterruption ? 0.05 : 0.6)
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        pausedByInterruption = false
        music.start()
        if pausedFrom == .telling { narration?.play() }
        phase = pausedFrom
    }

    /// What a headset button or the lock screen's single button does.
    func togglePlayPause() {
        if phase == .paused { resume() } else { pause() }
    }

    /// True while there is a story to pause, go back in, or show progress for.
    var storyInProgress: Bool {
        isStory && !storyFinished && (phase == .telling || phase == .paused)
    }

    func backThirtySeconds() {
        guard phase == .telling || phase == .paused else { return }
        narration?.seek(by: -30)
    }

    func cycleSleep() {
        sleepSetting = sleepSetting.next
    }

    func close() {
        guard !closed else { return }
        closed = true
        heartbeat?.invalidate()
        heartbeat = nil
        narration?.stop()
        music.stop(fadeOver: 0.8)
        setIdleTimerDisabled(false)
    }

    // MARK: Interruptions

    func interruptionBegan() {
        pause(byInterruption: true)
    }

    func interruptionEnded(shouldResume: Bool) {
        if phase == .paused, pausedByInterruption, shouldResume { resume() }
    }

    // MARK: Touch

    /// Fingers on the cloth. Returns what a haptic might answer.
    func touches(_ points: [CGPoint], geometry: ClothGeometry) -> [TouchEvent] {
        touch.touchesChanged(points, geometry: geometry, scenes: weaver.scenes)
    }

    func drag(byPicks picks: Double) {
        touch.dragged(byPicks: picks, maxLookBack: touch.hiddenPicks(edge: viewState.edgePick) - Double(oldestWholePick))
    }

    /// Let go, at `velocity` picks a second.
    func release(velocity: Double = 0) {
        touch.released(velocity: velocity)
    }

    // MARK: Sleep

    private func restartSleepTimer() {
        sleepTimer = SleepTimer(setting: sleepSetting)
        sleepTimer.start(now: lastNow)
        if let storyEnd { sleepTimer.storyEnded(now: max(storyEnd, lastNow)) }
        if phase != .asleep {
            music.volume = SessionModel.musicVolume
            narration?.volume = 1
        }
    }

    private func fallAsleep() {
        narration?.pause()
        music.stop(fadeOver: 0.5)
        phase = .asleep
    }

    private func applyIdleTimer() {
        guard started, !closed else { return }
        setIdleTimerDisabled(phase == .telling || phase == .afterStory)
    }
}
