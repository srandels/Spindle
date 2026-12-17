import LoomKit
import Packs
import XCTest
@testable import GreekPack

final class GreekPackTests: XCTestCase {
    func testGreekPack() throws {
        let pack = try Greek.pack()
        XCTAssertEqual(pack.id, "greek")
        XCTAssertEqual(pack.name, "Greek myths")
        XCTAssertEqual(pack.style.id, "greek-black-figure")
        XCTAssertEqual(pack.calmCast, ["dolphin", "bird", "owl", "deer", "ship", "tree", "olive", "waves", "stars", "moon"])
        XCTAssertEqual(pack.tuning, .dorian, "the music it has always had")
    }

    /// The stories Spindle began with, in the order Home has always shown
    /// them. A story added since needs no line here.
    static let firstTen = ["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche", "orpheus", "orpheus-sirens"]

    /// Others may come among them or after.
    func testTheFirstTenKeepTheirOrder() throws {
        XCTAssertEqual(try Greek.pack().stories().map(\.id).filter(Self.firstTen.contains), Self.firstTen)
    }

    /// Any other story may do without.
    func testTheFirstTenAreRecorded() throws {
        let pack = try Greek.pack()
        for id in Self.firstTen { XCTAssertNotNil(pack.recording(for: id), id) }
    }

    /// Spiders are Arachne's: none turns up, small or large, beside the two old trees.
    func testBaucisKeepsSpidersOut() throws {
        let story = try Greek.pack().story(id: "baucis")
        XCTAssertTrue(story.without.contains("spider"))
        XCTAssertTrue(story.without.contains("spider-on-a-line"))
    }

    /// Other traditions may stand beside it, or before it.
    func testRegistry() throws {
        XCTAssertEqual(try Packs.pack(styleID: "greek-black-figure")?.id, "greek")
        XCTAssertEqual(try Packs.pack(id: "greek")?.id, "greek")
        XCTAssertNil(try Packs.pack(id: "no-such-pack"))
        XCTAssertNil(try Packs.pack(styleID: "no-such-style"))
        XCTAssertEqual(try Packs.defaultPack().id, try Packs.all().first?.id)
    }
}
