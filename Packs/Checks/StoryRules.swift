import Dispatch
import LoomKit
import Packs
import XCTest

/// What every story of every tradition must keep to. Nothing here names a
/// story, so adding one never means editing this file.
final class StoryRules: XCTestCase {
    /// Stories come in three lengths: about four minutes, about eight, and about fifteen.
    private enum Length { case short, standard, long }

    private func length(_ story: Story) -> Length {
        story.words.count < 900 ? .short : story.words.count > 2_000 ? .long : .standard
    }

    /// Every story that can be read. `testEveryStoryParses` answers for the rest.
    private func each(_ body: (Pack, Story, _ label: String) throws -> Void) throws {
        for pack in try Packs.all() {
            for story in pack.stories() { try body(pack, story, "\(pack.id)/\(story.id)") }
        }
    }

    func testStoryIDsAreWellFormed() throws {
        for pack in try Packs.all() {
            for id in pack.storyIDs() {
                XCTAssertTrue(Pack.isWellFormedID(id), "\(pack.id)/\(id).story: use only lowercase letters, digits and hyphens")
            }
        }
    }

    func testEveryStoryParses() throws {
        for pack in try Packs.all() {
            for id in pack.storyIDs() {
                do {
                    let story = try pack.story(id: id)
                    XCTAssertEqual(story.warnings, [], "\(pack.id)/\(id)")
                    XCTAssertFalse(story.source.isEmpty, "\(pack.id)/\(id) has no source: line")
                } catch {
                    XCTFail("\(pack.id)/\(id) cannot be read: \(error)")
                }
            }
        }
    }

    func testWordCount() throws {
        try each { _, story, label in
            let range = [Length.short: 500...700, .standard: 1_200...1_500, .long: 2_400...2_800][length(story)]!
            XCTAssertTrue(range.contains(story.words.count), "\(label): \(story.words.count) words, not \(range)")
        }
    }

    func testSceneCount() throws {
        try each { _, story, label in
            let range = [Length.short: 5...8, .standard: 13...17, .long: 26...31][length(story)]!
            XCTAssertTrue(range.contains(story.scenes.count), "\(label): \(story.scenes.count) scenes, not \(range)")
        }
    }

    func testSceneLengths() throws {
        try each { _, story, label in
            for (i, scene) in story.scenes.enumerated() {
                XCTAssertTrue((40...150).contains(scene.wordCount), "\(label) scene \(i + 1): \(scene.wordCount) words, not 40...150")
            }
        }
    }

    func testActors() throws {
        try each { pack, story, label in
            for (i, scene) in story.scenes.enumerated() {
                XCTAssertFalse(scene.actors.isEmpty, "\(label) scene \(i + 1) is empty")
                for actor in scene.actors { XCTAssertNotNil(pack.cast.entry(actor.name), "\(label): \(actor.name) is not in the cast") }
            }
            let without = story.scenes.filter { scene in !scene.actors.contains { pack.cast.isFigure($0.name) } }.count
            XCTAssertLessThanOrEqual(without, 3, "\(label): \(without) scenes have nobody in them")
        }
    }

    func testMoods() throws {
        try each { _, story, label in
            let range = [Length.short: 2...4, .standard: 3...6, .long: 5...9][length(story)]!
            XCTAssertTrue(range.contains(story.moods.count), "\(label): \(story.moods.count) moods, not \(range)")
            XCTAssertEqual(story.moods.max { $0.key < $1.key }?.value, .calm, "\(label) must end calm")
        }
    }

    func testVoiceDirections() throws {
        try each { _, story, label in
            let count = story.voiceDirections.values.reduce(0) { $0 + $1.count }
            // A story for two voices needs one each time the voice changes.
            let two = Set(story.narrators.values).count > 1
            let range = [Length.short: 6...16, .standard: 12...(two ? 45 : 30), .long: 30...60][length(story)]!
            XCTAssertTrue(range.contains(count), "\(label): \(count) voice directions, not \(range)")
            XCTAssertNotNil(story.voiceDirections[0], "\(label) should say how to begin")
        }
    }

    func testProseIsPlainForTheVoice() throws {
        try each { _, story, label in
            XCTAssertFalse(story.narrationText.contains { $0 == "[" || $0 == "]" }, "\(label) has a square bracket in its prose")
            let odd = Set(story.narrationText.unicodeScalars.filter { !$0.isASCII }.map(String.init)).sorted()
            XCTAssertEqual(odd, [], "\(label) has characters a voice may stumble on")
        }
    }

    func testWeavesWhole() throws {
        var jobs: [(pack: Pack, story: Story, layout: Layout, label: String)] = []
        try each { pack, story, label in
            for layout in [Layout.hanging, .frieze] { jobs.append((pack, story, layout, "\(label) \(layout.rawValue)")) }
        }
        let woven = sideBySide(jobs.count) { i -> (end: Int, scenes: Int, bare: Int) in
            let w = Weaver.weave(story: jobs[i].story, seed: 3, pack: jobs[i].pack, layout: jobs[i].layout)
            return (w.cloth.endPick, w.scenes.count, w.scenes.filter(\.regions.isEmpty).count)
        }
        for (job, w) in zip(jobs, woven) {
            XCTAssertEqual(w.end, job.story.scenes.count * job.layout.picksPerScene, job.label)
            XCTAssertEqual(w.scenes, job.story.scenes.count, job.label)
            XCTAssertLessThanOrEqual(w.bare, 1, "\(job.label): \(w.bare) scenes show nothing")
        }
    }
}

/// Runs independent pieces of work at once: one at a time, weaving takes
/// minutes in a debug build.
func sideBySide<Result>(_ count: Int, _ work: (Int) -> Result) -> [Result] {
    var results = [Result?](repeating: nil, count: count)
    results.withUnsafeMutableBufferPointer { slots in
        let slots = slots
        DispatchQueue.concurrentPerform(iterations: count) { slots[$0] = work($0) }
    }
    return results.map { $0! }
}
