import XCTest
import enum SwiftUI.ScenePhase
import LoomKit
import Packs
@testable import Spindle

final class FakeNarration: NarrationPlayer {
    var currentWordIndex: Int?
    var isPlaying = false
    var isFinished = false
    var hasFailed = false
    var progress = 0.0
    var remaining: TimeInterval? = 100
    var volume: Float = 1
    var playCalls = 0, pauseCalls = 0, stopCalls = 0
    var seeks: [TimeInterval] = []
    var position: TimeInterval = 0
    func play() { playCalls += 1; isPlaying = true }
    func pause() { pauseCalls += 1; isPlaying = false }
    func stop() { stopCalls += 1; isPlaying = false }
    func seek(by seconds: TimeInterval) { seeks.append(seconds) }
}

final class FakeMusic: MusicControlling {
    var mood: Mood = .calm
    var ducked = false
    var volume: Float = 0
    var running = false
    var starts = 0, stops = 0
    func start() { starts += 1; running = true }
    func stop(fadeOver seconds: TimeInterval) { stops += 1; running = false }
}

final class SessionModelTests: XCTestCase {
    // Four scenes of 8, 4, 5 and 3 words: 20 words, 608 picks hanging.
    private let story = try! Story(id: "t", markup: """
        title: Short

        [[scene: theseus stand | ship]]
        one two three four five six seven eight
        [[scene: ariadne reach thread | theseus stand]]
        nine ten eleven twelve
        [[scene: theseus grapple | minotaur grapple]]
        thirteen fourteen fifteen sixteen seventeen
        [[scene: owl | moon]]
        eighteen nineteen twenty
        """, cast: greek.cast)

    private var saves: [WovenTapestry] = []
    private var finished: [WovenTapestry] { saves.filter(\.isFinished) }
    private var idle: [Bool] = []

    override func setUp() {
        saves = []
        idle = []
    }

    private func make(loom: Bool = false, seed: UInt64 = 11, sleep: SleepSetting = .off, reduceMotion: Bool = false,
                      firelight: Bool = false, resuming: Resumption? = nil) -> (SessionModel, FakeNarration, FakeMusic) {
        let narration = FakeNarration()
        let music = FakeMusic()
        let model = SessionModel(kind: loom ? .endlessLoom : .story(story), seed: seed, pack: greek, layout: .hanging,
                                 firelight: firelight, narration: loom ? nil : narration, music: music, sleep: sleep,
                                 reduceMotion: reduceMotion, resuming: resuming,
                                 setIdleTimerDisabled: { [weak self] in self?.idle.append($0) },
                                 onSave: { [weak self] in self?.saves.append($0) })
        return (model, narration, music)
    }

    /// Steps from `from` to `to` in steps of `by`, returning the last time stepped.
    @discardableResult
    private func run(_ model: SessionModel, from: Double, to: Double, by: Double = 0.05) -> Double {
        var now = from
        while now < to {
            now += by
            model.step(now: now)
        }
        return now
    }

    func testStartPlaysNarrationAndMusic() {
        let (model, narration, music) = make()
        model.start(now: 0)
        XCTAssertEqual(narration.playCalls, 1)
        XCTAssertEqual(music.starts, 1)
        XCTAssertEqual(model.phase, .telling)
        model.step(now: 0.1)
        XCTAssertTrue(music.ducked, "music sits under the voice")
        XCTAssertEqual(model.viewState.cloth.endPick, 0, "nothing is woven before the first word")
    }

    func testWeaveFollowsWordIndex() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 3
        run(model, from: 0, to: 60)
        // Four of the first scene's eight words: half of its 152 picks.
        XCTAssertEqual(model.viewState.cloth.endPick, 76)
        XCTAssertEqual(model.viewState.wovenPicks, 76, accuracy: 0.0001)
        XCTAssertEqual(model.viewState.edgePick, model.viewState.wovenPicks)
        XCTAssertFalse(model.viewState.scenes.isEmpty)
    }

    func testWovenPicksNeverRunAheadOfTheClothOrGoBack() {
        let (model, narration, _) = make()
        model.start(now: 0)
        var last = 0.0
        var now = 0.0
        for index in 0..<20 {
            narration.currentWordIndex = index
            for _ in 0..<40 {
                now += 1.0 / 60
                model.step(now: now)
                XCTAssertLessThanOrEqual(model.viewState.wovenPicks, Double(model.viewState.cloth.endPick))
                XCTAssertGreaterThanOrEqual(model.viewState.wovenPicks, last)
                last = model.viewState.wovenPicks
            }
        }
    }

    func testPauseStopsWeaving() {
        let (model, narration, music) = make()
        model.start(now: 0)
        narration.currentWordIndex = 3
        let now = run(model, from: 0, to: 30)
        model.pause()
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(narration.isPlaying)
        XCTAssertFalse(music.running)
        let end = model.viewState.cloth.endPick
        let later = run(model, from: now, to: now + 30)
        XCTAssertEqual(model.viewState.cloth.endPick, end)
        model.resume()
        XCTAssertEqual(model.phase, .telling)
        XCTAssertTrue(narration.isPlaying)
        XCTAssertTrue(music.running)
        narration.currentWordIndex = 7
        run(model, from: later, to: later + 60)
        XCTAssertEqual(model.viewState.cloth.endPick, 152)
    }

    func testTouchDoesNotAffectNarrationOrWeave() {
        let (touched, narrationA, _) = make()
        let (twin, narrationB, _) = make()
        touched.start(now: 0)
        twin.start(now: 0)
        var now = 0.0
        for index in 0..<12 {
            narrationA.currentWordIndex = index
            narrationB.currentWordIndex = index
            for frame in 0..<30 {
                now += 1.0 / 30
                let geometry = touched.viewState.geometry(in: CGSize(width: 390, height: 844))
                _ = touched.touches([CGPoint(x: 40 + frame * 9, y: 300 + index * 20)], geometry: geometry)
                touched.drag(byPicks: frame % 2 == 0 ? 6 : -2)
                if frame == 29 {
                    _ = touched.touches([], geometry: geometry)
                    touched.release()
                }
                touched.step(now: now)
                twin.step(now: now)
            }
        }
        XCTAssertEqual(touched.viewState.cloth, twin.viewState.cloth)
        XCTAssertEqual(touched.viewState.wovenPicks, twin.viewState.wovenPicks)
        XCTAssertEqual(narrationA.pauseCalls, 0)
        XCTAssertEqual(narrationA.playCalls, 1)
        XCTAssertEqual(narrationA.seeks, [])
        XCTAssertEqual(touched.phase, .telling)
    }

    func testStoryEndCallsFinishedOnceAndEntersAfterStory() {
        let (model, narration, music) = make()
        model.start(now: 0)
        narration.currentWordIndex = 19
        narration.isFinished = true
        narration.isPlaying = false
        run(model, from: 0, to: 2)
        XCTAssertEqual(finished.count, 1)
        XCTAssertEqual(model.phase, .afterStory)
        XCTAssertEqual(finished[0].cloth.endPick, 608)
        XCTAssertEqual(finished[0].cloth.firstPick, 0)
        XCTAssertEqual(finished[0].scenes.count, 4)
        XCTAssertEqual(finished[0].storyID, "t")
        XCTAssertEqual(finished[0].title, "Short")
        XCTAssertEqual(finished[0].seed, 11)
        XCTAssertEqual(finished[0].layout, .hanging)
        XCTAssertFalse(music.ducked)
        XCTAssertTrue(music.running)
    }

    func testALostVoiceLeavesTheLoomWeavingAndSavesNothing() {
        let (model, narration, music) = make()
        model.start(now: 0)
        narration.currentWordIndex = 6
        run(model, from: 0, to: 1)
        XCTAssertFalse(model.voiceLost)
        narration.hasFailed = true
        narration.isFinished = true
        narration.isPlaying = false
        let woven = model.viewState.cloth.endPick
        run(model, from: 1, to: 6)
        XCTAssertTrue(model.voiceLost)
        XCTAssertEqual(model.phase, .afterStory)
        XCTAssertEqual(finished.count, 0, "half a story is not a finished tapestry")
        XCTAssertTrue(music.running)
        XCTAssertGreaterThan(model.viewState.cloth.endPick, woven, "the loom goes on")
        XCTAssertFalse(model.storyInProgress)
    }

    func testFinishedClothMatchesAFreshWeaving() {
        let (model, narration, _) = make()
        model.start(now: 0)
        var now = 0.0
        for index in 0..<20 {
            narration.currentWordIndex = index
            now = run(model, from: now, to: now + 0.4)
        }
        narration.isFinished = true
        model.step(now: now + 0.1)
        XCTAssertEqual(finished.first?.cloth, Weaver.weave(story: story, seed: 11, pack: greek, layout: .hanging).cloth)
    }

    func testAfterStoryKeepsWeavingAndDims() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 19
        narration.isFinished = true
        model.step(now: 1)
        XCTAssertEqual(model.viewState.dim, 0, accuracy: 0.001)
        run(model, from: 1, to: 301, by: 1)
        XCTAssertEqual(model.viewState.dim, 0.3, accuracy: 0.02)
        XCTAssertGreaterThan(model.viewState.cloth.endPick, 608 + 500)
        XCTAssertEqual(finished.count, 1)
        XCTAssertEqual(finished[0].cloth.endPick, 608, "the saved cloth is the story's, not what came after")
        run(model, from: 301, to: 1500, by: 5)
        XCTAssertEqual(model.viewState.dim, 0.6, accuracy: 0.001)
    }

    func testEndlessLoomNeverCallsFinished() {
        let (model, _, music) = make(loom: true)
        model.start(now: 0)
        XCTAssertEqual(model.phase, .afterStory)
        run(model, from: 0, to: 60, by: 0.1)
        XCTAssertTrue(saves.isEmpty)
        XCTAssertEqual(Double(model.viewState.cloth.endPick), 120, accuracy: 3)
        XCTAssertEqual(model.viewState.dim, 0)
        XCTAssertFalse(music.ducked)
        XCTAssertEqual(model.title, "The endless loom")
    }

    func testInterruptionPausesAndResumes() {
        let (model, narration, music) = make()
        model.start(now: 0)
        narration.currentWordIndex = 2
        model.step(now: 1)
        model.interruptionBegan()
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(narration.isPlaying)
        model.interruptionEnded(shouldResume: true)
        XCTAssertEqual(model.phase, .telling)
        XCTAssertTrue(narration.isPlaying)
        XCTAssertTrue(music.running)
    }

    func testInterruptionWithoutResumeStaysPaused() {
        let (model, narration, _) = make()
        model.start(now: 0)
        model.interruptionBegan()
        model.interruptionEnded(shouldResume: false)
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(narration.isPlaying)
        model.resume()
        XCTAssertEqual(model.phase, .telling)
    }

    func testInterruptionDoesNotResumeAUserPause() {
        let (model, narration, _) = make()
        model.start(now: 0)
        model.pause()
        model.interruptionBegan()
        model.interruptionEnded(shouldResume: true)
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(narration.isPlaying)
    }

    func testInterruptionAfterStoryRestartsMusic() {
        let (model, _, music) = make(loom: true)
        model.start(now: 0)
        model.interruptionBegan()
        XCTAssertFalse(music.running)
        model.interruptionEnded(shouldResume: true)
        XCTAssertTrue(music.running)
        XCTAssertEqual(model.phase, .afterStory)
    }

    func testAnUnfinishedStoryIsKeptAndCanBeCarriedOnWith() throws {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 9
        narration.position = 42
        run(model, from: 0, to: 30)
        model.close()
        let kept = try XCTUnwrap(saves.last)
        XCTAssertFalse(kept.isFinished)
        XCTAssertEqual(kept.position, 42)
        XCTAssertEqual(kept.cloth.endPick, 228)

        let again = try XCTUnwrap(Resumption(kept, story: story, pack: greek))
        let (second, voice, _) = make(seed: 999, resuming: again)
        XCTAssertEqual(second.viewState.cloth, kept.cloth, "the cloth is there at once")
        XCTAssertEqual(second.viewState.wovenPicks, 228)
        second.start(now: 100)
        XCTAssertEqual(voice.seeks, [42 - SessionModel.resumeLead])
        voice.currentWordIndex = 19
        voice.isFinished = true
        voice.isPlaying = false
        run(second, from: 100, to: 101)
        let whole = try XCTUnwrap(finished.first)
        XCTAssertEqual(whole.id, kept.id, "it is the same tapestry")
        XCTAssertEqual(whole.cloth, Weaver.weave(story: story, seed: 11, pack: greek, layout: .hanging).cloth)
        XCTAssertNil(Resumption(whole, story: story, pack: greek), "a finished story has nothing to carry on with")
    }

    func testAStoryBarelyBegunIsNotKept() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 2
        run(model, from: 0, to: 5)
        model.close()
        XCTAssertTrue(saves.isEmpty)
    }

    func testTheEndlessLoomIsKeptWhenLeft() throws {
        let (model, _, _) = make(loom: true)
        model.start(now: 0)
        run(model, from: 0, to: 120, by: 0.1)
        model.close()
        let kept = try XCTUnwrap(saves.last)
        XCTAssertEqual(saves.count, 1)
        XCTAssertEqual(kept.title, "The endless loom")
        XCTAssertEqual(kept.storyID, WovenTapestry.loomID)
        XCTAssertTrue(kept.isFinished, "there is no story to carry on with")
        XCTAssertEqual(kept.cloth.firstPick, 0)
        XCTAssertEqual(kept.cloth, model.viewState.cloth)
        XCTAssertFalse(kept.scenes.isEmpty)
    }

    /// A glance at the loom leaves nothing behind.
    func testALoomBarelyBegunIsNotKept() {
        let (model, _, _) = make(loom: true)
        model.start(now: 0)
        run(model, from: 0, to: 60, by: 0.1)
        model.close()
        XCTAssertTrue(saves.isEmpty)
    }

    /// The cloth kept is the first hour, from the border with the weaver's
    /// mark in it; after that the loom weaves on and lets its oldest cloth go.
    func testALongNightOnTheEndlessLoomKeepsItsFirstHour() throws {
        let (model, _, _) = make(loom: true)
        model.start(now: 0)
        run(model, from: 0, to: 5_000, by: 20)
        model.close()
        let kept = try XCTUnwrap(saves.last)
        XCTAssertEqual(Set(saves.map(\.id)).count, 1)
        XCTAssertEqual(kept.cloth.firstPick, 0)
        XCTAssertEqual(kept.cloth.endPick, SessionModel.keptAfterStory)
        XCTAssertGreaterThan(model.viewState.cloth.endPick, kept.cloth.endPick)
    }

    /// No story can ever be called this, so the loom's cloth is never taken for one.
    func testTheLoomsIDIsNoStorysID() throws {
        for pack in try Packs.all() { XCTAssertFalse(pack.storyIDs().contains(WovenTapestry.loomID)) }
        XCTAssertTrue(WovenTapestry.loomID.contains(" "))
    }

    func testWhatIsWovenAfterTheStoryIsKeptToo() throws {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 19
        narration.isFinished = true
        model.step(now: 1)
        run(model, from: 1, to: 101, by: 1)
        model.close()
        XCTAssertEqual(saves.count, 2)
        XCTAssertEqual(saves[0].id, saves[1].id)
        XCTAssertEqual(Double(saves[1].cloth.endPick), 608 + 200, accuracy: 3)
        XCTAssertEqual(saves[1].cloth.firstPick, 0)
    }

    func testANightOnTheLoomKeepsTheWholeStoryAndAnHourMore() throws {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 19
        narration.isFinished = true
        model.step(now: 1)
        run(model, from: 1, to: 8_000, by: 20)
        model.close()
        let last = try XCTUnwrap(saves.last)
        XCTAssertEqual(last.cloth.firstPick, 0)
        XCTAssertEqual(last.cloth.endPick, 608 + SessionModel.keptAfterStory)
    }

    func testWithTheScreenLockedTheClothIsKeptEveryMinute() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 9
        let now = run(model, from: 0, to: 30)
        XCTAssertTrue(saves.isEmpty)
        model.screenHidden = true
        XCTAssertEqual(saves.count, 1)
        run(model, from: now, to: now + 185, by: 1)
        XCTAssertEqual(saves.count, 4)
    }

    func testTurningMidStoryCarriesOnInTheOtherShape() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 9
        var now = run(model, from: 0, to: 30)
        let turned = Weaver.weave(story: story, seed: 11, pack: greek, layout: .frieze)
        model.turn(to: .frieze)
        let done = expectation(description: "turned")
        func wait() {
            if model.viewState.layout == .frieze { return done.fulfill() }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) { wait() }
        }
        wait()
        waitForExpectations(timeout: 10)
        XCTAssertEqual(model.viewState.cloth.endPick, 228 * 236 / 152)
        XCTAssertEqual(model.viewState.wovenPicks, 354, accuracy: 1)
        XCTAssertEqual(narration.pauseCalls, 0)
        XCTAssertEqual(narration.seeks, [])
        narration.currentWordIndex = 19
        narration.isFinished = true
        now = run(model, from: now, to: now + 2)
        XCTAssertEqual(finished.first?.cloth, turned.cloth)
        XCTAssertEqual(finished.first?.layout, .frieze)
    }

    func testHeadphonesOffWaitsAndOnAgainCarriesOn() {
        let (model, narration, _) = make()
        model.start(now: 0)
        model.routeGained()
        XCTAssertEqual(model.phase, .telling, "putting headphones on never stops the story")
        XCTAssertEqual(narration.playCalls, 1)
        model.routeLost()
        XCTAssertEqual(model.phase, .paused)
        model.routeGained()
        XCTAssertEqual(model.phase, .telling)
        XCTAssertTrue(narration.isPlaying)
        model.pause()
        model.routeGained()
        XCTAssertEqual(model.phase, .paused, "a pause the listener chose is left alone")
        model.resume()
        narration.isPlaying = false
        model.routeGained()
        XCTAssertTrue(narration.isPlaying, "a voice the change of route silenced is started again")
    }

    func testPauseAfterTheStoryStopsMusicAndLoomAndResumes() {
        let (model, _, music) = make(loom: true)
        model.start(now: 0)
        let now = run(model, from: 0, to: 10, by: 0.1)
        model.pause()
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(music.running)
        let end = model.viewState.cloth.endPick
        let later = run(model, from: now, to: now + 20, by: 0.1)
        XCTAssertEqual(model.viewState.cloth.endPick, end, "the loom waits while paused")
        model.resume()
        XCTAssertEqual(model.phase, .afterStory)
        XCTAssertTrue(music.running)
        run(model, from: later, to: later + 10, by: 0.1)
        XCTAssertGreaterThan(model.viewState.cloth.endPick, end)
    }

    func testTogglePlayPause() {
        let (model, narration, _) = make()
        model.start(now: 0)
        model.togglePlayPause()
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(narration.isPlaying)
        model.togglePlayPause()
        XCTAssertEqual(model.phase, .telling)
        XCTAssertTrue(narration.isPlaying)
    }

    func testInterruptionAfterStoryWithoutResumeLeavesAWayBack() {
        let (model, _, music) = make(loom: true)
        model.start(now: 0)
        model.interruptionBegan()
        model.interruptionEnded(shouldResume: false)
        XCTAssertEqual(model.phase, .paused)
        XCTAssertFalse(model.storyInProgress)
        model.togglePlayPause()
        XCTAssertEqual(model.phase, .afterStory)
        XCTAssertTrue(music.running)
    }

    func testStoryInProgress() {
        let (model, narration, _) = make()
        model.start(now: 0)
        XCTAssertTrue(model.storyInProgress)
        model.pause()
        XCTAssertTrue(model.storyInProgress)
        model.resume()
        narration.isFinished = true
        model.step(now: 1)
        XCTAssertFalse(model.storyInProgress)
        model.pause()
        XCTAssertFalse(model.storyInProgress, "after the story there is nothing to go back in")
    }

    /// A frieze needs about seven picks a second at a speaking pace. The loom
    /// must keep up smoothly: no lurching, and never the jump meant for a
    /// return from the background.
    func testFriezeKeepsPaceWithSpeechWithoutJumping() throws {
        let long = try greek.story(id: "arachne")
        let narration = FakeNarration()
        let model = SessionModel(kind: .story(long), seed: 4, pack: greek, layout: .frieze, firelight: false,
                                 narration: narration, music: FakeMusic(), sleep: .off, reduceMotion: false,
                                 onSave: { _ in })
        model.start(now: 0)
        var now = 0.0
        var last = 0.0
        var worstStep = 0.0
        var worstLag = 0.0
        for frame in 0..<(60 * 90) {
            now = Double(frame + 1) / 60
            narration.currentWordIndex = Int(now * 2.7)
            model.step(now: now)
            let woven = model.viewState.wovenPicks
            worstStep = max(worstStep, woven - last)
            worstLag = max(worstLag, Double(model.viewState.cloth.endPick) - woven)
            last = woven
        }
        XCTAssertLessThanOrEqual(worstStep, 2, "the cloth lurched \(worstStep) picks in one frame")
        XCTAssertLessThan(worstLag, 14, "the cloth fell \(worstLag) picks behind the voice")
        XCTAssertGreaterThan(last, 500)
    }

    /// The shuttle and the view keep an even pace while picks are laid quickly.
    func testWeavingLooksCalmAtTheSpeedOfSpeech() throws {
        let long = try greek.story(id: "theseus")
        let narration = FakeNarration()
        let model = SessionModel(kind: .story(long), seed: 4, pack: greek, layout: .hanging, firelight: false,
                                 narration: narration, music: FakeMusic(), sleep: .off, reduceMotion: false,
                                 onSave: { _ in })
        model.start(now: 0)
        var shuttle = 0.0, edge = 0.0, quickest = 0.0, turns = 0, direction = 1.0
        for frame in 1...(60 * 60) {
            let now = Double(frame) / 60
            narration.currentWordIndex = Int(now * 2.7)
            model.step(now: now)
            let state = model.viewState
            let moved = state.shuttle - shuttle
            quickest = max(quickest, abs(moved))
            if abs(moved) > 0.001 { XCTAssertEqual(state.shuttleGoesOut, moved > 0) }
            if moved * direction < 0 { turns += 1; direction = -direction }
            XCTAssertGreaterThanOrEqual(state.edgePick, edge)
            XCTAssertLessThanOrEqual(state.wovenPicks - state.edgePick, 24.001)
            shuttle = state.shuttle
            edge = state.edgePick
        }
        XCTAssertLessThan(quickest, 0.015, "no faster than about a second and a half from side to side")
        XCTAssertLessThanOrEqual(turns, 28)
        XCTAssertGreaterThan(turns, 15)
    }

    func testLookingBackWhileWeavingHoldsThePlace() throws {
        let long = try greek.story(id: "theseus")
        let narration = FakeNarration()
        let model = SessionModel(kind: .story(long), seed: 4, pack: greek, layout: .hanging, firelight: false,
                                 narration: narration, music: FakeMusic(), sleep: .off, reduceMotion: false,
                                 onSave: { _ in })
        let size = CGSize(width: 390, height: 844)
        model.start(now: 0)
        var now = 0.0
        func go(_ seconds: Double) {
            for _ in 0..<Int(seconds * 60) {
                now += 1.0 / 60
                narration.currentWordIndex = Int(now * 2.7)
                model.step(now: now)
            }
        }
        go(80)
        _ = model.touches([CGPoint(x: 100, y: 300)], geometry: model.viewState.geometry(in: size))
        model.drag(byPicks: 120)
        go(0.1)
        let place = model.viewState.geometry(in: size).pick(atPosition: 100)
        let woven = model.viewState.wovenPicks
        go(5)
        XCTAssertGreaterThan(model.viewState.wovenPicks, woven + 10, "the loom did not stop")
        XCTAssertEqual(model.viewState.geometry(in: size).pick(atPosition: 100), place, accuracy: 0.01)
        _ = model.touches([], geometry: model.viewState.geometry(in: size))
        model.release()
        go(8)
        XCTAssertEqual(model.viewState.lookBack, 0)
    }

    func testPassDurationShortensAsTheLoomFallsBehind() {
        XCTAssertEqual(SessionModel.passDuration(behind: 0), 0.5)
        XCTAssertEqual(SessionModel.passDuration(behind: 1), 0.5)
        XCTAssertLessThan(SessionModel.passDuration(behind: 5), 0.15)
        XCTAssertGreaterThan(SessionModel.passDuration(behind: 5), SessionModel.passDuration(behind: 10))
    }

    func testLargeJumpCatchesUpAtOnce() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 1
        let now = run(model, from: 0, to: 20)
        XCTAssertEqual(model.viewState.cloth.endPick, 38)
        narration.currentWordIndex = 19
        model.step(now: now + 600)
        XCTAssertEqual(model.viewState.cloth.endPick, 608)
        XCTAssertGreaterThanOrEqual(model.viewState.wovenPicks, 604)
        XCTAssertLessThanOrEqual(model.viewState.wovenPicks, 608)
    }

    func testReduceMotionJumpsWholePicks() {
        let (model, narration, _) = make(reduceMotion: true)
        model.start(now: 0)
        var now = 0.0
        for index in 0..<10 {
            narration.currentWordIndex = index
            for _ in 0..<20 {
                now += 1.0 / 60
                model.step(now: now)
                let woven = model.viewState.wovenPicks
                XCTAssertEqual(woven, woven.rounded())
            }
        }
        XCTAssertEqual(model.viewState.wovenPicks, Double(model.viewState.cloth.endPick))
    }

    func testBackThirtyDoesNotUnweave() {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 14
        let now = run(model, from: 0, to: 120)
        let end = model.viewState.cloth.endPick
        let woven = model.viewState.wovenPicks
        XCTAssertEqual(woven, Double(end), accuracy: 0.0001)
        model.backThirtySeconds()
        XCTAssertEqual(narration.seeks, [-30])
        narration.currentWordIndex = 2
        run(model, from: now, to: now + 10)
        XCTAssertEqual(model.viewState.cloth.endPick, end)
        XCTAssertEqual(model.viewState.wovenPicks, woven, accuracy: 0.0001)
        XCTAssertEqual(model.phase, .telling)
    }

    func testFirelightDefaultByHour() {
        for hour in [19, 20, 23, 0, 3, 6] { XCTAssertTrue(Firelight.isDefault(hour: hour), "\(hour)") }
        for hour in [7, 8, 12, 15, 18] { XCTAssertFalse(Firelight.isDefault(hour: hour), "\(hour)") }
    }

    /// The sun, once pressed, stays until morning; the next evening is dark again.
    func testLightChosenByHandLastsUntilTheLightNextChanges() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        func at(_ day: Int, _ hour: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))! }
        let store = try XCTUnwrap(UserDefaults(suiteName: "light-\(UUID().uuidString)"))
        func dark(_ day: Int, _ hour: Int) -> Bool { Firelight.now(at(day, hour), calendar: calendar, store: store) }

        XCTAssertTrue(dark(13, 21), "by the hour until somebody chooses")
        XCTAssertFalse(dark(13, 12))

        Firelight.choose(false, at: at(13, 21), store: store)
        for (day, hour) in [(13, 21), (13, 23), (14, 2), (14, 6), (14, 7), (14, 18)] { XCTAssertFalse(dark(day, hour), "\(day) at \(hour)") }
        for (day, hour) in [(14, 19), (14, 23), (15, 3)] { XCTAssertTrue(dark(day, hour), "\(day) at \(hour)") }

        Firelight.choose(true, at: at(14, 22), store: store)
        XCTAssertTrue(dark(14, 23), "a second press takes the first one back")
        XCTAssertFalse(dark(15, 8))

        Firelight.choose(true, at: at(15, 12), store: store)
        XCTAssertTrue(dark(15, 15))
        XCTAssertFalse(dark(16, 12))
        XCTAssertFalse(dark(14, 12), "a clock put back does not bring a choice from the future")
    }

    func testFirelightToggleReachesViewState() {
        let (model, _, _) = make(firelight: true)
        XCTAssertTrue(model.viewState.firelight)
        model.firelight = false
        XCTAssertFalse(model.viewState.firelight)
        model.start(now: 0)
        model.firelight = true
        model.step(now: 0.1)
        XCTAssertTrue(model.viewState.firelight)
    }

    func testTouchIsAnsweredByFirelightToo() {
        let (model, narration, _) = make(firelight: true)
        model.start(now: 0)
        narration.currentWordIndex = 7
        run(model, from: 0, to: 30)
        let geometry = model.viewState.geometry(in: CGSize(width: 240, height: 600))
        let figure = model.viewState.scenes[0].regions[0]
        let events = model.touches([CGPoint(x: figure.x + figure.width / 2, y: figure.y + figure.height / 2)], geometry: geometry)
        XCTAssertFalse(events.isEmpty)
        model.step(now: 31)
        XCTAssertEqual(model.viewState.ripples.count, 1)
        XCTAssertFalse(model.viewState.glow.isEmpty)
    }

    func testSleepFadeDimsAndQuietens() {
        let (model, _, music) = make(loom: true, sleep: .minutes15)
        model.start(now: 0)
        run(model, from: 0, to: 15 * 60 + 30, by: 2)
        XCTAssertEqual(model.viewState.dim, 0.5, accuracy: 0.05)
        XCTAssertEqual(music.volume, SessionModel.musicVolume * 0.5, accuracy: 0.05)
        XCTAssertEqual(model.phase, .afterStory)
    }

    func testModelGoesAsleepAndStopsMusic() {
        let (model, _, music) = make(loom: true, sleep: .minutes15)
        model.start(now: 0)
        run(model, from: 0, to: 16 * 60 + 2, by: 2)
        XCTAssertEqual(model.phase, .asleep)
        XCTAssertFalse(music.running)
        XCTAssertEqual(model.viewState.dim, 1)
        let end = model.viewState.cloth.endPick
        run(model, from: 16 * 60 + 2, to: 17 * 60, by: 2)
        XCTAssertEqual(model.viewState.cloth.endPick, end, "the loom rests too")
    }

    /// Coming back to the app after the timer has run out leads to the first
    /// page. A phone left lying, or only glanced away from, stays black.
    func testComingBackAfterTheTimerLeavesTheBlackScreen() {
        let (model, _, _) = make(loom: true, sleep: .minutes15)
        model.start(now: 0)
        run(model, from: 0, to: 60, by: 2)
        XCTAssertFalse(model.scene(.background, now: 61))
        XCTAssertFalse(model.scene(.active, now: 62), "still weaving")
        run(model, from: 62, to: 16 * 60 + 2, by: 2)
        XCTAssertEqual(model.phase, .asleep)
        XCTAssertFalse(model.scene(.inactive, now: 970))
        XCTAssertFalse(model.scene(.active, now: 971), "never left the app")
        XCTAssertFalse(model.scene(.inactive, now: 972))
        XCTAssertFalse(model.scene(.background, now: 973))
        XCTAssertFalse(model.scene(.inactive, now: 974))
        XCTAssertTrue(model.scene(.active, now: 975))
    }

    /// The timer can run out while nothing is there to notice it.
    func testComingBackCountsTheTimeAway() {
        let (model, _, _) = make(loom: true, sleep: .minutes15)
        model.start(now: 0)
        _ = model.scene(.background, now: 10)
        XCTAssertTrue(model.screenHidden)
        XCTAssertTrue(model.scene(.active, now: 20 * 60))
    }

    func testSleepMidStoryQuietensAndPausesTheVoice() {
        let (model, narration, _) = make(sleep: .minutes15)
        model.start(now: 0)
        narration.currentWordIndex = 5
        run(model, from: 0, to: 15 * 60 + 30, by: 2)
        XCTAssertEqual(narration.volume, 0.5, accuracy: 0.05)
        run(model, from: 15 * 60 + 30, to: 16 * 60 + 2, by: 2)
        XCTAssertEqual(model.phase, .asleep)
        XCTAssertFalse(narration.isPlaying)
        XCTAssertEqual(finished.count, 0)
    }

    func testEndOfStorySleepsAMinuteAfterTheStory() {
        let (model, narration, _) = make(sleep: .endOfStory)
        model.start(now: 0)
        run(model, from: 0, to: 40 * 60, by: 10)
        XCTAssertEqual(model.phase, .telling)
        narration.currentWordIndex = 19
        narration.isFinished = true
        run(model, from: 40 * 60, to: 40 * 60 + 50, by: 1)
        XCTAssertEqual(model.phase, .afterStory)
        run(model, from: 40 * 60 + 50, to: 41 * 60 + 15, by: 1)
        XCTAssertEqual(model.phase, .asleep)
    }

    func testChangingSleepSettingRestartsTheTimer() {
        let (model, _, music) = make(loom: true, sleep: .minutes15)
        model.start(now: 0)
        run(model, from: 0, to: 15 * 60 + 30, by: 2)
        model.sleepSetting = .off
        model.step(now: 15 * 60 + 32)
        XCTAssertEqual(model.viewState.dim, 0)
        XCTAssertEqual(music.volume, SessionModel.musicVolume)
        model.cycleSleep()
        XCTAssertEqual(model.sleepSetting, .minutes15)
    }

    func testIdleTimerDisabledWhileTellingAndRestoredWhenAsleep() {
        let (model, _, _) = make(sleep: .minutes15)
        XCTAssertEqual(idle, [])
        model.start(now: 0)
        XCTAssertEqual(idle.last, true)
        model.pause()
        XCTAssertEqual(idle.last, false)
        model.resume()
        XCTAssertEqual(idle.last, true)
        run(model, from: 0, to: 16 * 60 + 2, by: 2)
        XCTAssertEqual(model.phase, .asleep)
        XCTAssertEqual(idle.last, false)
    }

    func testCloseStopsEverything() {
        let (model, narration, music) = make()
        model.start(now: 0)
        model.close()
        XCTAssertEqual(narration.stopCalls, 1)
        XCTAssertFalse(music.running)
        XCTAssertEqual(idle.last, false)
        narration.isFinished = true
        model.step(now: 5)
        XCTAssertEqual(finished.count, 0, "closing early saves nothing")
    }

    // MARK: Looking ahead, for drawing only

    private func assertSame(_ a: Cloth, _ b: Cloth, picks: Range<Int>, file: StaticString = #filePath, line: UInt = #line) {
        for pick in picks {
            for at in 0..<a.across where a.color(pick: pick, at: at) != b.color(pick: pick, at: at) {
                return XCTFail("pick \(pick) differs at \(at)", file: file, line: line)
            }
        }
    }

    func testLooksAheadWithoutWeavingAhead() throws {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 12
        let now = run(model, from: 0, to: 90)
        let state = model.viewState, ahead = try XCTUnwrap(state.ahead)
        XCTAssertGreaterThan(state.cloth.endPick, 300)
        XCTAssertEqual(ahead.endPick, state.cloth.endPick + Relief.reach)
        assertSame(ahead, state.cloth, picks: 0..<state.cloth.endPick)
        model.save()
        XCTAssertEqual(try XCTUnwrap(saves.last).cloth, state.cloth, "what is only looked at is not kept")
        narration.currentWordIndex = 13
        run(model, from: now, to: now + 10)
        assertSame(ahead, model.viewState.cloth, picks: 0..<ahead.endPick)
    }

    func testLooksPastTheEndOfTheStory() throws {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 19
        let now = run(model, from: 0, to: 120)
        XCTAssertEqual(model.viewState.cloth.endPick, 608)
        let ahead = try XCTUnwrap(model.viewState.ahead)
        XCTAssertEqual(ahead.endPick, 608 + Relief.reach)
        narration.isFinished = true
        run(model, from: now, to: now + 120, by: 0.25)
        XCTAssertGreaterThanOrEqual(model.viewState.cloth.endPick, ahead.endPick)
        assertSame(ahead, model.viewState.cloth, picks: 0..<ahead.endPick)
    }

    func testTurningLooksAheadTheNewWay() throws {
        let (model, narration, _) = make()
        model.start(now: 0)
        narration.currentWordIndex = 3
        run(model, from: 0, to: 60)
        var turned = Weaver(seed: 11, pack: greek, layout: .hanging, story: story)
        turned.advance(throughWord: 3)
        XCTAssertFalse(model.hasTurned)
        model.turn(to: .frieze)
        model.take(turned.turned(to: .frieze))
        XCTAssertTrue(model.hasTurned)
        XCTAssertEqual(model.viewState.layout, .frieze)
        let ahead = try XCTUnwrap(model.viewState.ahead)
        XCTAssertEqual(ahead.across, model.viewState.cloth.across)
        XCTAssertEqual(ahead.endPick, model.viewState.cloth.endPick + Relief.reach)
    }

    func testAClothTakenUpAgainLooksAheadBeforeItStarts() {
        let (model, _, _) = make(loom: true)
        XCTAssertEqual(model.viewState.ahead?.endPick, Relief.reach)
    }
}
