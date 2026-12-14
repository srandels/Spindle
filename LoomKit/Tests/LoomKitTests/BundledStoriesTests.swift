import XCTest
@testable import LoomKit

final class BundledStoriesTests: XCTestCase {
    private func each(_ body: (Story) throws -> Void) throws {
        for id in Story.bundledIDs { try body(try Story.bundled(id: id)) }
    }

    func testTitlesAndSources() throws {
        XCTAssertEqual(try Story.bundledIDs.map { try Story.bundled(id: $0).title },
                       ["Theseus and the thread", "Persephone and the seasons", "Arachne and Athena",
                        "Baucis and Philemon", "Echo and Narcissus"])
        try each { XCTAssertFalse($0.source.isEmpty, $0.id) }
    }

    func testParsesWithoutWarnings() throws {
        try each { XCTAssertEqual($0.warnings, [], $0.id) }
    }

    func testWordCountInRange() throws {
        try each { XCTAssertTrue((1_200...1_500).contains($0.words.count), "\($0.id): \($0.words.count) words") }
    }

    func testSceneCount() throws {
        try each { XCTAssertTrue((13...17).contains($0.scenes.count), "\($0.id): \($0.scenes.count) scenes") }
    }

    func testSceneLengths() throws {
        try each { story in
            for (i, scene) in story.scenes.enumerated() {
                XCTAssertTrue((40...150).contains(scene.wordCount), "\(story.id) scene \(i): \(scene.wordCount) words")
            }
        }
    }

    func testEverySceneActorIsInCast() throws {
        try each { story in
            for scene in story.scenes {
                XCTAssertFalse(scene.actors.isEmpty, story.id)
                for actor in scene.actors { XCTAssertNotNil(Cast.entry(actor.name), "\(story.id): \(actor.name)") }
            }
        }
    }

    func testMostScenesHaveFigures() throws {
        try each { story in
            let without = story.scenes.filter { scene in !scene.actors.contains { Cast.role($0.name) != nil } }.count
            XCTAssertLessThanOrEqual(without, 3, "\(story.id): \(without) scenes have nobody in them")
        }
    }

    func testMoodCueCount() throws {
        try each { story in
            XCTAssertTrue((3...6).contains(story.moods.count), "\(story.id): \(story.moods.count) moods")
            let last = story.moods.max { $0.key < $1.key }?.value
            XCTAssertEqual(last, .calm, story.id)
        }
    }

    func testProseIsPlainForTheVoice() throws {
        try each { story in
            XCTAssertFalse(story.narrationText.contains("[["), story.id)
            XCTAssertFalse(story.narrationText.contains("]]"), story.id)
            XCTAssertTrue(story.narrationText.unicodeScalars.allSatisfy { $0.isASCII }, "\(story.id) has characters a voice may stumble on")
        }
    }

    func testNarratorDirections() throws {
        try each { story in
            let count = story.voiceDirections.values.reduce(0) { $0 + $1.count }
            // A story for two voices needs one each time the voice changes.
            let most = Set(story.narrators.values).count > 1 ? 45 : 30
            XCTAssertTrue((12...most).contains(count), "\(story.id): \(count) directions")
            XCTAssertNotNil(story.voiceDirections[0], "\(story.id) should say how to begin")
            XCTAssertFalse(story.narrationText.contains("["), story.id)
            XCTAssertTrue(story.directedText.hasPrefix("["), story.id)
        }
    }

    func testWeavesWholeStory() throws {
        let style = try Style.greekBlackFigure()
        try each { story in
            for layout in [Layout.hanging, .frieze] {
                let weaver = Weaver.weave(story: story, seed: 3, style: style, layout: layout)
                XCTAssertEqual(weaver.cloth.endPick, story.scenes.count * layout.picksPerScene)
                XCTAssertEqual(weaver.scenes.count, story.scenes.count)
                XCTAssertGreaterThanOrEqual(weaver.scenes.filter { !$0.regions.isEmpty }.count, story.scenes.count - 1)
            }
        }
    }
}
