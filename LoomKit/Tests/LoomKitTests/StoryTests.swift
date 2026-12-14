import XCTest
@testable import LoomKit

final class StoryTests: XCTestCase {
    private func story(_ body: String, header: String = "title: A test\nsource: After nobody\n\n") throws -> Story {
        try Story(id: "test", markup: header + body, cast: TestCast())
    }

    func testParsesHeaderWordsAndText() throws {
        let s = try story("[[scene: hill]]\nOnce there was a ship.\n\nIt sailed away.")
        XCTAssertEqual(s.id, "test")
        XCTAssertEqual(s.title, "A test")
        XCTAssertEqual(s.source, "After nobody")
        XCTAssertEqual(s.words, ["Once", "there", "was", "a", "ship.", "It", "sailed", "away."])
        XCTAssertEqual(s.narrationText, "Once there was a ship.\n\nIt sailed away.")
        XCTAssertTrue(s.warnings.isEmpty)
        let bare = try Story(id: "x", markup: "title: Bare\n\nOne two.", cast: TestCast())
        XCTAssertEqual(bare.source, "")
    }

    func testSceneSpansToNextScene() throws {
        let s = try story("[[scene: hill]] one two three [[scene: hare]] four five [[scene: comet]] six")
        XCTAssertEqual(s.scenes.map(\.firstWord), [0, 3, 5])
        XCTAssertEqual(s.scenes.map(\.wordCount), [3, 2, 1])
        XCTAssertEqual(s.scenes.reduce(0) { $0 + $1.wordCount }, s.words.count)
    }

    func testActorParsing() throws {
        let s = try story("[[scene: walker stride stick | wall |  shepherd grapple ]] words here")
        XCTAssertEqual(s.scenes[0].actors, [
            ActorSpec(name: "walker", pose: "stride", holds: "stick"),
            ActorSpec(name: "wall", pose: nil, holds: nil),
            ActorSpec(name: "shepherd", pose: "grapple", holds: nil),
        ])
    }

    func testLeadingWordsBecomeOrnamentScene() throws {
        let s = try story("Before anything. [[scene: hill]] Then a ship.")
        XCTAssertEqual(s.scenes.count, 2)
        XCTAssertTrue(s.scenes[0].actors.isEmpty)
        XCTAssertEqual(s.scenes[0].wordCount, 2)
        XCTAssertEqual(s.scenes[1].firstWord, 2)
    }

    func testMoodByWord() throws {
        let s = try story("[[mood:calm]] one two [[mood: storm]] three [[mood:dark]]")
        XCTAssertEqual(s.moods, [0: .calm, 2: .storm])
        XCTAssertFalse(s.narrationText.contains("mood"))
    }

    func testEmptySceneDroppedWithWarning() throws {
        let s = try story("[[scene: hill]] [[scene: hare]] one two [[scene: comet]]")
        XCTAssertEqual(s.scenes.count, 1)
        XCTAssertEqual(s.scenes[0].actors.map(\.name), ["hare"])
        XCTAssertEqual(s.scenes[0].wordCount, 2)
        XCTAssertEqual(s.warnings.count, 2)
    }

    func testUnknownActorSkippedWithWarning() throws {
        let s = try story("[[scene: walker stand | kraken | hill]] one two")
        XCTAssertEqual(s.scenes[0].actors.map(\.name), ["walker", "hill"])
        XCTAssertEqual(s.warnings.count, 1)
        XCTAssertTrue(s.warnings[0].contains("kraken"))
    }

    func testUnknownPoseOrHeldThingWarnsButKeepsActor() throws {
        let s = try story("[[scene: walker cartwheel anvil]] one two")
        XCTAssertEqual(s.scenes[0].actors, [ActorSpec(name: "walker", pose: nil, holds: nil)])
        XCTAssertEqual(s.warnings.count, 2)
    }

    func testAllActorsUnknownBecomesOrnamentScene() throws {
        let s = try story("[[scene: kraken | hydra]] one two")
        XCTAssertEqual(s.scenes.count, 1)
        XCTAssertTrue(s.scenes[0].actors.isEmpty)
        XCTAssertEqual(s.warnings.count, 2)
    }

    func testMalformedMarksAreSkippedWithWarning() throws {
        let s = try story("one [[scene]] two [[mood:angry]] three [[bogus:x]] four\nfive [[scene: hill\nsix")
        XCTAssertEqual(s.words, ["one", "two", "three", "four", "five", "six"])
        XCTAssertEqual(s.warnings.count, 4)
        XCTAssertFalse(s.narrationText.contains("["))
        XCTAssertFalse(s.narrationText.contains("hill"))
        XCTAssertEqual(s.scenes.count, 1)
        XCTAssertEqual(s.scenes[0].wordCount, 6)
        XCTAssertTrue(s.moods.isEmpty)
    }

    func testMissingTitleThrows() {
        XCTAssertThrowsError(try Story(id: "x", markup: "source: Someone\n\nWords here.", cast: TestCast())) {
            XCTAssertEqual($0 as? StoryError, .missingTitle)
        }
    }

    func testNoWordsThrows() {
        XCTAssertThrowsError(try Story(id: "x", markup: "title: Empty\n\n[[scene: hill]]\n", cast: TestCast())) {
            XCTAssertEqual($0 as? StoryError, .noWords)
        }
    }

    func testVoiceDirectionsAreKeptApartFromTheWords() throws {
        let s = try story("[[scene: hill]] One two. [[voice: softly]] Three [[voice: long pause]] [[voice: whispers]] four.\n\nFive six.")
        XCTAssertEqual(s.words, ["One", "two.", "Three", "four.", "Five", "six."])
        XCTAssertEqual(s.narrationText, "One two. Three four.\n\nFive six.")
        XCTAssertEqual(s.voiceDirections, [2: ["softly"], 3: ["long pause", "whispers"]])
        XCTAssertEqual(s.directedText, "One two. [softly] Three [long pause] [whispers] four.\n\nFive six.")
        XCTAssertEqual(s.warnings, [])
        XCTAssertEqual(s.scenes.map(\.wordCount), [6])
    }

    func testBadVoiceDirectionIsSkippedWithAWarning() throws {
        let s = try story("[[scene: hill]] One [[voice: so]ft]] two [[voice:]] three [[voice: softly]]")
        XCTAssertEqual(s.words.first, "One")
        XCTAssertEqual(s.voiceDirections, [:], "a direction with no word after it is dropped")
        XCTAssertFalse(s.warnings.isEmpty)
    }

    func testStoryWithoutDirectionsReadsTheSameBothWays() throws {
        let s = try story("[[scene: hill]] One two.\n\nThree.")
        XCTAssertEqual(s.directedText, s.narrationText)
    }

    func testNarratorHeaderAndMarks() throws {
        let s = try Story(id: "x", markup: "title: T\nnarrator: man\n\n[[scene: walker]] One two three. [[narrator: woman]] Four five. [[narrator: man]] Six.", cast: TestCast())
        XCTAssertEqual(s.narrators, [0: "man", 3: "woman", 5: "man"])
        XCTAssertEqual(s.words.count, 6)
        XCTAssertEqual(s.warnings, [])
    }

    func testNoNarratorMeansNone() throws {
        let s = try Story(id: "x", markup: "title: T\n\n[[scene: walker]] One two.", cast: TestCast())
        XCTAssertEqual(s.narrators, [:])
    }

    func testUnreadableNarratorWarns() throws {
        let s = try Story(id: "x", markup: "title: T\n\n[[scene: walker]] One [[narrator: m4n!]] two. [[narrator: woman]]", cast: TestCast())
        XCTAssertEqual(s.narrators, [:], "a bad name is ignored, and one with no words after it is dropped")
        XCTAssertEqual(s.warnings.count, 1)
    }

    // MARK: Tags

    func testHeaderTagsAreRead() throws {
        let s = try Story(id: "x", markup: "title: T\ntones: calm, tender\ncharacters: Theseus, Aegeus\n\n[[scene: walker]] One two.", cast: TestCast())
        XCTAssertEqual(s.tones, [.calm, .tender])
        XCTAssertEqual(s.characters, ["Theseus", "Aegeus"])
        XCTAssertEqual(s.warnings, [])
        XCTAssertEqual(s.words, ["One", "two."], "tags are never spoken")
    }

    func testAStoryWithoutTagsHasNone() throws {
        let s = try Story(id: "x", markup: "title: T\n\n[[scene: walker]] One two.", cast: TestCast())
        XCTAssertEqual(s.tones, [])
        XCTAssertEqual(s.characters, [])
    }

    func testAnUnknownToneIsLeftOutWithAWarning() throws {
        let s = try Story(id: "x", markup: "title: T\ntones: calm, shouty, calm\n\n[[scene: walker]] One two.", cast: TestCast())
        XCTAssertEqual(s.tones, [.calm], "unknown ones dropped, repeats kept once")
        XCTAssertEqual(s.warnings, ["Unknown tone \"shouty\""])
    }

    func testFeaturingIgnoresCase() throws {
        let s = try Story(id: "x", markup: "title: T\ncharacters: Theseus, King Minos\n\n[[scene: walker]] One two.", cast: TestCast())
        XCTAssertTrue(s.features("theseus"))
        XCTAssertTrue(s.features(" King minos "))
        XCTAssertFalse(s.features("Minos"), "a whole name, not a part of one")
        XCTAssertFalse(s.features("Ariadne"))
    }

    // MARK: The header

    func testUnknownHeaderLineWarnsAndIsNotSpoken() throws {
        let story = try Story(id: "t", markup: "title: T\norders: 3\n\n[[scene: walker]] One two three.", cast: TestCast())
        XCTAssertEqual(story.words, ["One", "two", "three."])
        XCTAssertEqual(story.warnings, ["Unknown header line \"orders: 3\""])
    }

    func testHeaderLinesAfterAnUnknownOneAreStillRead() throws {
        let story = try Story(id: "t", markup: "title: T\ntone : calm\nsource: After Ovid\n\nOne.", cast: TestCast())
        XCTAssertEqual(story.source, "After Ovid")
        XCTAssertEqual(story.words, ["One."])
        XCTAssertEqual(story.warnings, ["Unknown header line \"tone : calm\""])
    }

    func testProseAndMarksStillEndTheHeader() throws {
        let prose = try Story(id: "t", markup: "title: T\nThen he said: go.", cast: TestCast())
        XCTAssertEqual(prose.words, ["Then", "he", "said:", "go."])
        XCTAssertEqual(prose.warnings, [])
        let mark = try Story(id: "t", markup: "title: T\n[[scene: hill]] One.", cast: TestCast())
        XCTAssertEqual(mark.scenes.map { $0.actors.map(\.name) }, [["hill"]])
        XCTAssertEqual(mark.warnings, [])
    }

    func testOrderHeader() throws {
        XCTAssertEqual(try Story(id: "t", markup: "title: T\norder: 3\n\nOne.", cast: TestCast()).order, 3)
        XCTAssertNil(try Story(id: "t", markup: "title: T\n\nOne.", cast: TestCast()).order)
        let bad = try Story(id: "t", markup: "title: T\norder: soon\n\nOne.", cast: TestCast())
        XCTAssertNil(bad.order)
        XCTAssertEqual(bad.warnings, ["Unreadable order \"soon\""])
    }

    // MARK: The cast

    func testStoryUsesTheCastItIsGiven() throws {
        struct OneBird: Cast {
            let entries = [CastEntry(name: "crane", category: .creature)]
            let heldNames: Set<String> = []
            func drawFigure(_ n: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? { nil }
            func drawThing(_ n: String, variant: String?, rng: inout SeededRandom) -> Drawing? { nil }
        }
        let story = try Story(id: "t", markup: "title: T\n\n[[scene: crane | theseus]] One.", cast: OneBird())
        XCTAssertEqual(story.scenes[0].actors.map(\.name), ["crane"])
        XCTAssertEqual(story.warnings, ["Nobody called \"theseus\" is in the cast"])
    }

    func testPosesAndHeldThingsAreTheCasts() throws {
        let story = try Story(id: "t", markup: "title: T\n\n[[scene: walker bow stick | walker stand sword]] One.", cast: TestCast())
        XCTAssertEqual(story.scenes[0].actors, [ActorSpec(name: "walker", pose: "bow", holds: "stick"),
                                                ActorSpec(name: "walker", pose: "stand")])
        XCTAssertEqual(story.warnings, ["walker cannot hold \"sword\""])
    }
}
