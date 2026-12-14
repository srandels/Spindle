import LoomKit
import XCTest
@testable import GreekPack

final class BundledStoriesTests: XCTestCase {
    private func each(_ body: (Story) throws -> Void) throws {
        let pack = try Greek.pack()
        for id in pack.storyIDs() { try body(try pack.story(id: id)) }
    }

    /// Stories come in three lengths: about four minutes, about eight, and about fifteen.
    private enum Length { case short, standard, long }
    private func length(_ story: Story) -> Length {
        story.words.count < 900 ? .short : story.words.count > 2_000 ? .long : .standard
    }

    func testThereAreStoriesOfEveryLength() throws {
        var counts: [Length: Int] = [:]
        try each { counts[length($0), default: 0] += 1 }
        XCTAssertEqual(counts[.short], 3)
        XCTAssertEqual(counts[.standard], 6)
        XCTAssertEqual(counts[.long], 1)
    }

    func testTitlesAndSources() throws {
        XCTAssertEqual(try Greek.pack().stories().map(\.title),
                       ["Theseus and the thread", "Persephone and the seasons", "Arachne and Athena",
                        "Baucis and Philemon", "Echo and Narcissus",
                        "Theseus and the stone", "Arion and the dolphin", "Psyche and Eros",
                        "Orpheus and Eurydice", "Orpheus and the Sirens"])
        try each { XCTAssertFalse($0.source.isEmpty, $0.id) }
    }

    func testParsesWithoutWarnings() throws {
        try each { XCTAssertEqual($0.warnings, [], $0.id) }
    }

    func testWordCountInRange() throws {
        try each { story in
            let range = [Length.short: 500...700, .standard: 1_200...1_500, .long: 2_400...2_800][length(story)]!
            XCTAssertTrue(range.contains(story.words.count), "\(story.id): \(story.words.count) words")
        }
    }

    func testSceneCount() throws {
        try each { story in
            let range = [Length.short: 5...8, .standard: 13...17, .long: 26...31][length(story)]!
            XCTAssertTrue(range.contains(story.scenes.count), "\(story.id): \(story.scenes.count) scenes")
        }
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
                for actor in scene.actors { XCTAssertNotNil(GreekCast().entry(actor.name), "\(story.id): \(actor.name)") }
            }
        }
    }

    func testMostScenesHaveFigures() throws {
        try each { story in
            let without = story.scenes.filter { scene in !scene.actors.contains { GreekCast().isFigure($0.name) } }.count
            XCTAssertLessThanOrEqual(without, 3, "\(story.id): \(without) scenes have nobody in them")
        }
    }

    func testMoodCueCount() throws {
        try each { story in
            let range = [Length.short: 2...4, .standard: 3...6, .long: 5...9][length(story)]!
            XCTAssertTrue(range.contains(story.moods.count), "\(story.id): \(story.moods.count) moods")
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
            let two = Set(story.narrators.values).count > 1
            let range = [Length.short: 6...16, .standard: 12...(two ? 45 : 30), .long: 30...60][length(story)]!
            XCTAssertTrue(range.contains(count), "\(story.id): \(count) directions")
            XCTAssertNotNil(story.voiceDirections[0], "\(story.id) should say how to begin")
            XCTAssertFalse(story.narrationText.contains("["), story.id)
            XCTAssertTrue(story.directedText.hasPrefix("["), story.id)
        }
    }

    func testWeavesWholeStory() throws {
        let style = try Style.greekBlackFigure()
        try each { story in
            for layout in [Layout.hanging, .frieze] {
                let weaver = Weaver.weave(story: story, seed: 3, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout)
                XCTAssertEqual(weaver.cloth.endPick, story.scenes.count * layout.picksPerScene)
                XCTAssertEqual(weaver.scenes.count, story.scenes.count)
                XCTAssertGreaterThanOrEqual(weaver.scenes.filter { !$0.regions.isEmpty }.count, story.scenes.count - 1)
            }
        }
    }
}
