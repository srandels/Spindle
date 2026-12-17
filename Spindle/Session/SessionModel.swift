import Foundation
import CoreGraphics
import Observation
import enum SwiftUI.ScenePhase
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

    private static let chosenKey = "lightChosen", chosenAtKey = "lightChosenAt"

    /// Whether it is dark now: as somebody last chose by hand, if the light
    /// has not changed by itself since, or else by the hour. So the sun,
    /// pressed at night, stays until morning, and the next evening is dark.
    static func now(_ date: Date = Date(), calendar: Calendar = .current, store: UserDefaults = .standard) -> Bool {
        let usual = isDefault(hour: calendar.component(.hour, from: date))
        guard let at = store.object(forKey: chosenAtKey) as? Date, at <= date else { return usual }
        let changes = [7, 19].compactMap { calendar.nextDate(after: at, matching: DateComponents(hour: $0, minute: 0, second: 0), matchingPolicy: .nextTime) }
        guard let next = changes.min(), date < next else { return usual }
        return store.bool(forKey: chosenKey)
    }

    static func choose(_ firelight: Bool, at date: Date = Date(), store: UserDefaults = .standard) {
        store.set(firelight, forKey: chosenKey)
        store.set(date, forKey: chosenAtKey)
    }
}

/// A cloth as it stands, a story's or the endless loom's: what is kept for the Gallery.
struct WovenTapestry {
    /// What stands for the story of a cloth from the endless loom. It is kept on
    /// people's devices, so it never changes; a story's id can have no space in it.
    static let loomID = "endless loom"

    let storyID: String
    let title: String
    let seed: UInt64
    let styleID: String
    let layout: Layout
    let cloth: Cloth
    let scenes: [WovenScene]
    /// False while there is more of the story to tell.
    var isFinished = true
    /// Seconds into the telling, to take it up again from.
    var position: TimeInterval = 0
    /// The same from the first time it is kept to the last.
    var id = UUID()
}

/// An unfinished tapestry back on the loom. Making one weaves the cloth over
/// again out of sight, so do it away from the main thread.
struct Resumption: Sendable {
    let id: UUID
    let seed: UInt64
    let position: TimeInterval
    let weaver: Weaver

    /// Nil if the cloth cannot be woven on from.
    init?(_ tapestry: WovenTapestry, story: Story, pack: Pack) {
        var weaver = Weaver(seed: tapestry.seed, pack: pack, layout: tapestry.layout, story: story)
        guard !tapestry.isFinished, weaver.takeUp(tapestry.cloth, scenes: tapestry.scenes) else { return nil }
        id = tapestry.id
        seed = tapestry.seed
        position = tapestry.position
        self.weaver = weaver
    }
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
    /// A story taken up again starts a little before where it was left.
    static let resumeLead = 5.0
    /// How much of what is woven after a story is kept with it, and how much
    /// of the endless loom: about an hour.
    static let keptAfterStory = 7_200

    private(set) var phase: SessionPhase {
        didSet { if phase != oldValue { applyIdleTimer() } }
    }
    private(set) var viewState: ClothViewState
    /// The recording broke off part way. The loom carries on without it; what was told is kept, unfinished.
    private(set) var voiceLost = false
    /// Whether the cloth has been hung the other way since the session began.
    private(set) var hasTurned = false
    var touch = ClothTouchModel()
    var sleepSetting: SleepSetting {
        didSet { if sleepSetting != oldValue { restartSleepTimer() } }
    }
    var firelight: Bool {
        didSet {
            viewState.firelight = firelight
        }
    }

    let title: String
    let isStory: Bool
    var progress: Double { narration?.progress ?? 0 }
    var remaining: TimeInterval? { narration?.remaining }

    @ObservationIgnored private var weaver: Weaver
    /// A second loom at the same cloth, always a little further on. It weaves each pick once, as the first does.
    @ObservationIgnored private var scout: Weaver
    @ObservationIgnored private let story: Story?
    @ObservationIgnored private let seed: UInt64
    @ObservationIgnored private let styleID: String
    @ObservationIgnored private let narration: NarrationPlayer?
    @ObservationIgnored private let music: MusicControlling
    @ObservationIgnored private let reduceMotion: Bool
    @ObservationIgnored private let setIdleTimerDisabled: (Bool) -> Void
    @ObservationIgnored private let onSave: (WovenTapestry) -> Void

    // Keeping the cloth.
    @ObservationIgnored private let id: UUID
    @ObservationIgnored private let resumed: Bool
    @ObservationIgnored private var position: TimeInterval
    /// False once there is nothing more to add to what has been kept.
    @ObservationIgnored private var keeping: Bool
    @ObservationIgnored private var lastSave: TimeInterval = 0
    /// Left for another app, or locked, since it was last at the front.
    @ObservationIgnored private var wasAway = false

    // Laying the cloth the other way.
    @ObservationIgnored private var wantedLayout: Layout
    @ObservationIgnored private var turning = false

    @ObservationIgnored private var sleepTimer: SleepTimer
    @ObservationIgnored private var started = false
    @ObservationIgnored private var closed = false
    @ObservationIgnored private var lastNow: TimeInterval = 0
    @ObservationIgnored private var storyEnd: TimeInterval?
    @ObservationIgnored private var storyFinished = false
    @ObservationIgnored private var pausedByInterruption = false
    @ObservationIgnored private var pausedByRoute = false
    @ObservationIgnored private var pausedFrom = SessionPhase.telling
    @ObservationIgnored private var tickDebt = 0.0
    @ObservationIgnored private var heartbeat: Timer?

    // The pull in hand: one pick, laid by one pass of the shuttle.
    @ObservationIgnored private var passFrom = 0
    @ObservationIgnored private var passStart: TimeInterval?
    @ObservationIgnored private var passDuration = 0.5
    @ObservationIgnored private var restUntil: TimeInterval = 0
    @ObservationIgnored private var shuttleTime = 0.0

    init(kind: SessionKind, seed: UInt64, pack: Pack, layout: Layout, firelight: Bool, narration: NarrationPlayer?,
         music: MusicControlling, sleep: SleepSetting, reduceMotion: Bool, resuming: Resumption? = nil,
         setIdleTimerDisabled: @escaping (Bool) -> Void = { _ in },
         onSave: @escaping (WovenTapestry) -> Void) {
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
        let seed = resuming?.seed ?? seed
        self.seed = seed
        styleID = pack.style.id
        var weaver = resuming?.weaver ?? Weaver(seed: seed, pack: pack, layout: layout, story: story)
        if story == nil { weaver.maxPicks = SessionModel.mostPicks(story: nil, layout: layout) }
        id = resuming?.id ?? UUID()
        resumed = resuming != nil
        position = resuming?.position ?? 0
        keeping = true
        wantedLayout = weaver.layout
        self.weaver = weaver
        scout = SessionModel.scout(for: weaver)
        self.narration = story == nil ? nil : narration
        self.music = music
        self.reduceMotion = reduceMotion
        self.setIdleTimerDisabled = setIdleTimerDisabled
        self.onSave = onSave
        sleepSetting = sleep
        sleepTimer = SleepTimer(setting: sleep)
        self.firelight = firelight
        let woven = Double(weaver.cloth.endPick)
        viewState = ClothViewState(cloth: weaver.cloth, scenes: weaver.scenes, layout: weaver.layout, seed: seed, palette: pack.style.palette,
                                   wovenPicks: woven, edgePick: woven, firelight: firelight)
        viewState.ahead = lookAhead()
    }

    /// The cloth as it will be `Relief.reach` picks from now. Past a story's
    /// end that is what the loom goes on to weave afterwards.
    private func lookAhead() -> Cloth {
        scout.maxPicks = weaver.maxPicks.map { $0 + Relief.reach }
        while scout.cloth.endPick < weaver.cloth.endPick + Relief.reach { scout.tick() }
        return scout.cloth
    }

    private static func scout(for weaver: Weaver) -> Weaver {
        var scout = weaver
        scout.carryOnEndlessly()
        return scout
    }

    // MARK: Running

    func start(now: TimeInterval) {
        guard !started else { return }
        started = true
        lastNow = now
        lastSave = now
        sleepTimer.start(now: now)
        music.volume = SessionModel.musicVolume
        music.mood = weaver.mood
        music.start()
        narration?.volume = 1
        if position > SessionModel.resumeLead { narration?.seek(by: position - SessionModel.resumeLead) }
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
            } else if let narration {
                position = narration.position
            }
        }
        if phase == .afterStory {
            tickDebt += min(dt, 300) * SessionModel.picksPerSecondAfterStory
            while tickDebt >= 1 {
                // Keep it all before the loom starts to let the beginning go.
                if keeping, let most = weaver.maxPicks, weaver.cloth.endPick >= most {
                    save()
                    keeping = false
                }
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

        if screenHidden, now - lastSave >= 60 { save() }

        var next = viewState
        if next.cloth.endPick != weaver.cloth.endPick { next.ahead = lookAhead() }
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

    // MARK: Keeping

    /// True while the app is off the screen. A story may be playing on, locked,
    /// so the cloth is kept now and once a minute until the app comes back.
    var screenHidden = false {
        didSet { if screenHidden, !oldValue { save() } }
    }

    /// The app came to the front or left it. True when somebody has come back
    /// to it after the sleep timer ran out: there is only a black screen to
    /// see here. A screen that never left the front stays black.
    func scene(_ phase: ScenePhase, now: TimeInterval) -> Bool {
        screenHidden = phase != .active
        if phase == .background { wasAway = true }
        guard phase == .active, wasAway else { return false }
        wasAway = false
        // Nothing may have kept time while the app was away.
        step(now: now)
        return self.phase == .asleep
    }

    /// Puts the cloth in the Gallery as it stands now. One only just begun
    /// is not kept: it has to have finished a scene. The endless loom has no
    /// end to wait for, so its cloth is whole whenever it is left.
    func save() {
        lastSave = lastNow
        guard started, keeping, weaver.cloth.firstPick == 0,
              storyFinished || resumed || weaver.cloth.endPick >= weaver.layout.picksPerScene else { return }
        onSave(WovenTapestry(storyID: story?.id ?? WovenTapestry.loomID, title: title, seed: seed, styleID: styleID, layout: weaver.layout,
                             cloth: weaver.cloth, scenes: weaver.scenes, isFinished: story == nil || storyFinished, position: position, id: id))
    }

    /// The most cloth to hold at once. After a story that is the whole story
    /// and about an hour more, and of the endless loom an hour; past that the
    /// oldest cloth is let go.
    private static func mostPicks(story: Story?, layout: Layout) -> Int {
        let hanging = (story?.scenes.count ?? 0) * Layout.hanging.picksPerScene + keptAfterStory
        return hanging * layout.picksPerScene / Layout.hanging.picksPerScene
    }

    // MARK: Turning

    /// The screen has been turned. The same tapestry is laid the other way:
    /// the same story and figures, woven just as far.
    func turn(to layout: Layout) {
        wantedLayout = layout
        guard !turning, !closed, layout != weaver.layout else { return }
        turning = true
        let now = weaver
        Task { @MainActor [weak self] in
            let turned = await Task.detached(priority: .userInitiated) { now.turned(to: layout) }.value
            self?.take(turned)
        }
    }

    /// Puts a turned cloth on the loom, first weaving whatever was woven while it was made.
    func take(_ turned: Weaver) {
        turning = false
        guard !closed else { return }
        guard turned.layout == wantedLayout else { return turn(to: wantedLayout) }
        guard turned.layout != weaver.layout else { return }
        var next = turned
        if storyFinished {
            next.carryOnEndlessly()
            next.maxPicks = SessionModel.mostPicks(story: story, layout: next.layout)
        }
        next.catchUp(with: weaver)
        let scale = Double(next.layout.picksPerScene) / Double(weaver.layout.picksPerScene)
        let end = Double(next.cloth.endPick)
        hasTurned = true
        weaver = next
        passStart = nil
        touch.turned(scale: scale)
        var state = viewState
        state.layout = next.layout
        state.cloth = next.cloth
        scout = SessionModel.scout(for: next)
        state.ahead = lookAhead()
        state.scenes = next.scenes
        state.wovenPicks = min((state.wovenPicks * scale).rounded(.down), end)
        state.edgePick = min(max(state.edgePick * scale, state.wovenPicks - 24), state.wovenPicks)
        state.lookBack = touch.lookBack
        state.glow = [:]
        state.ripples = []
        viewState = state
    }

    // MARK: The end

    /// The voice cannot go on. What was told is kept, to be taken up another
    /// time; the loom weaves on to its music as it does after a story.
    private func loseVoice(now: TimeInterval) {
        guard !storyFinished else { return }
        save()
        keeping = false
        storyFinished = true
        voiceLost = true
        weaver.carryOnEndlessly()
        weaver.maxPicks = SessionModel.mostPicks(story: story, layout: weaver.layout)
        storyEnd = now
        sleepTimer.storyEnded(now: now)
        phase = .afterStory
    }

    private func finishStory(now: TimeInterval) {
        guard !storyFinished, let story else { return }
        storyFinished = true
        weaver.advance(throughWord: story.words.count - 1)
        save()
        weaver.carryOnEndlessly()
        weaver.maxPicks = SessionModel.mostPicks(story: story, layout: weaver.layout)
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
        viewState.shuttleGoesOut = Int(shuttleTime / SessionModel.shuttleSeconds) % 2 == 0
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
        pausedByRoute = false
        if phase == .telling { narration?.pause() }
        music.stop(fadeOver: byInterruption ? 0.05 : 0.6)
        phase = .paused
        save()
    }

    func resume() {
        guard phase == .paused else { return }
        pausedByInterruption = false
        pausedByRoute = false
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
        save()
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

    /// Headphones were taken off: wait, rather than speak up in a quiet room.
    func routeLost() {
        guard phase == .telling || phase == .afterStory else { return }
        pause()
        pausedByRoute = true
    }

    /// Headphones were put on. The story never stops for that, and if taking
    /// them off is what stopped it, it goes on.
    func routeGained() {
        if phase == .paused, pausedByRoute {
            resume()
        } else if phase == .telling, let narration, !narration.isPlaying, !narration.isFinished {
            narration.play()
        }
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
        save()
    }

    private func applyIdleTimer() {
        guard started, !closed else { return }
        setIdleTimerDisabled(phase == .telling || phase == .afterStory)
    }
}
