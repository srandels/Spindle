import XCTest
@testable import LoomKit

final class TurningTests: XCTestCase {
    /// Seventeen scenes of forty words, as long as a story of the ordinary length.
    private func longStory() throws -> Story {
        let staged = ["walker stride stick | wall", "hare | lark", "shepherd reach yarn | walker stand", "hill | hare | comet"]
        let scenes = (0..<17).map { "[[scene: \(staged[$0 % staged.count])]] " + (0..<40).map { "w\($0)" }.joined(separator: " ") }
        return try Story(id: "long", markup: "title: Long\n\n" + scenes.joined(separator: "\n"), cast: TestCast())
    }

    func testATurnedClothIsTheSameStoryWovenAsFar() throws {
        let story = try longStory()
        var hanging = Weaver(seed: 9, layout: .hanging, story: story)
        hanging.advance(throughWord: 300)
        let frieze = hanging.turned(to: .frieze)
        XCTAssertEqual(frieze.layout, .frieze)
        XCTAssertEqual(frieze.cloth.endPick, hanging.cloth.endPick * 236 / 152)
        XCTAssertEqual(frieze.scenes.map(\.index), hanging.scenes.map(\.index))
        XCTAssertEqual(frieze.scenes.map { Set($0.regions.map(\.name)) }, hanging.scenes.map { Set($0.regions.map(\.name)) })
    }

    func testTurningAndCarryingOnGivesTheClothOfAStraightWeaving() throws {
        let story = try longStory()
        var weaver = Weaver(seed: 9, layout: .hanging, story: story)
        weaver.advance(throughWord: 300)
        var turned = weaver.turned(to: .frieze)
        turned.advance(throughWord: story.words.count - 1)
        XCTAssertEqual(turned.cloth, Weaver.weave(story: story, seed: 9, layout: .frieze).cloth)
    }

    func testTurningAfterTheStoryKeepsWeaving() throws {
        var weaver = Weaver.weave(story: try longStory(), seed: 4, layout: .frieze)
        weaver.carryOnEndlessly()
        for _ in 0..<500 { weaver.tick() }
        var turned = weaver.turned(to: .hanging)
        XCTAssertGreaterThan(turned.cloth.endPick, 17 * 152)
        let end = turned.cloth.endPick
        turned.tick()
        XCTAssertEqual(turned.cloth.endPick, end + 1)
    }

    func testTakingUpASavedClothWeavesOnFromIt() throws {
        let story = try longStory()
        var first = Weaver(seed: 21, layout: .hanging, story: story)
        first.advance(throughWord: 200)
        var second = Weaver(seed: 21, layout: .hanging, story: story)
        XCTAssertTrue(second.takeUp(first.cloth, scenes: first.scenes))
        XCTAssertEqual(second.cloth, first.cloth)
        second.advance(throughWord: 100)
        XCTAssertEqual(second.cloth, first.cloth, "going back in the story never unweaves")
        second.advance(throughWord: story.words.count - 1)
        XCTAssertEqual(second.cloth, Weaver.weave(story: story, seed: 21, layout: .hanging).cloth)
    }

    func testSavedThreadsAreKeptEvenWhenTheFiguresHaveChanged() throws {
        let story = try longStory()
        var old = Cloth(across: 240)
        for _ in 0..<200 { old.append(pick: [ThreadColor](repeating: .slip, count: 240)) }
        var weaver = Weaver(seed: 21, layout: .hanging, story: story)
        XCTAssertTrue(weaver.takeUp(old, scenes: []))
        weaver.tick()
        XCTAssertEqual(weaver.cloth.color(pick: 150, at: 100), .slip)
        XCTAssertEqual(weaver.cloth.endPick, 201)
    }

    func testAClothOfAnotherShapeIsRefused() throws {
        var weaver = Weaver(seed: 1, layout: .hanging, story: try longStory())
        XCTAssertFalse(weaver.takeUp(Cloth(across: 178), scenes: []))
        XCTAssertEqual(weaver.cloth.endPick, 0)
    }

    /// Nobody can listen for this: over an hour of notes in every mood, no
    /// phrase of sixteen comes round again.
    func testAnHourOfMusicNeverLoopsInAnyMood() {
        for mood in Mood.allCases {
            var generator = MelodyGenerator(seed: 77)
            generator.mood = mood
            var seconds = 0.0
            var pitches: [Int] = []
            while seconds < 3_600 {
                let note = generator.next()
                seconds += note.gapBefore
                pitches.append(Int((note.frequency * 100).rounded()))
            }
            var seen = Set<[Int]>()
            for start in 0...(pitches.count - 16) {
                XCTAssertTrue(seen.insert(Array(pitches[start..<(start + 16)])).inserted, "\(mood): phrase at \(start) repeats")
            }
        }
    }
}
