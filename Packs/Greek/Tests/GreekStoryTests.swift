import LoomKit
import XCTest
@testable import GreekPack

/// What is particular to the Greek stories. The rules every story of every
/// tradition must keep are checked elsewhere.
final class GreekStoryTests: XCTestCase {
    private let pack = try! Greek.pack()

    private func firstTen(_ stories: [Story]) -> [String] { stories.map(\.id).filter(GreekPackTests.firstTen.contains) }

    /// The first ten have the same two narrators. Another story may have its own.
    func testTheFirstTenNameTheirNarrators() throws {
        for s in try GreekPackTests.firstTen.map(pack.story(id:)) {
            XCTAssertNotNil(s.narrators[0], "\(s.id) says who begins")
            XCTAssertTrue(Set(s.narrators.values).isSubset(of: ["man", "woman"]), s.id)
        }
        XCTAssertEqual(Set(try pack.story(id: "baucis").narrators.values), ["man", "woman"])
        XCTAssertEqual(Set(try pack.story(id: "echo").narrators.values), ["man", "woman"])
    }

    func testEveryStoryIsTagged() {
        for s in pack.stories() {
            XCTAssertTrue((1...3).contains(s.tones.count), "\(s.id): \(s.tones)")
            XCTAssertGreaterThanOrEqual(s.characters.count, 2, s.id)
            XCTAssertEqual(Set(s.characters).count, s.characters.count, s.id)
            for name in s.characters {
                XCTAssertTrue(s.narrationText.contains(name), "\(s.id) is tagged with \(name), who is never named in it")
            }
        }
    }

    func testStoriesCanBeFoundByToneAndByCharacter() {
        XCTAssertEqual(firstTen(pack.stories(featuring: "Theseus")), ["theseus", "theseus-stone"])
        XCTAssertEqual(firstTen(pack.stories(featuring: "persephone")), ["persephone", "psyche", "orpheus"])
        XCTAssertEqual(firstTen(pack.stories(featuring: "Orpheus")), ["orpheus", "orpheus-sirens"])
        XCTAssertEqual(firstTen(pack.stories(featuring: "Zeus")), ["persephone", "baucis", "psyche"])
        XCTAssertEqual(pack.stories(featuring: "nobody"), [])
        XCTAssertTrue(pack.stories(tone: .fun).contains { $0.id == "arion" })
        XCTAssertTrue(pack.stories(tone: .calm).contains { $0.id == "baucis" })
        for tone in Tone.allCases {
            XCTAssertFalse(pack.stories(tone: tone).isEmpty, "no story is \(tone.rawValue)")
        }
    }

    func testEveryCharacterIsListedOnceInOrderOfFirstAppearance() {
        let all = pack.characters()
        XCTAssertEqual(all.filter(["Theseus", "Aegeus"].contains), ["Theseus", "Aegeus"])
        XCTAssertEqual(Set(all).count, all.count)
        XCTAssertTrue(all.contains("Psyche"))
    }
}
