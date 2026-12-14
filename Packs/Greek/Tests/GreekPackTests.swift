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
    }

    /// The order Home has always shown them in.
    func testStoriesKeepTheirOrder() throws {
        XCTAssertEqual(try Greek.pack().stories().map(\.id),
                       ["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche", "orpheus", "orpheus-sirens"])
    }

    func testEveryStoryIsRecorded() throws {
        let pack = try Greek.pack()
        for id in pack.storyIDs() { XCTAssertNotNil(pack.recording(for: id), id) }
    }

    func testRegistry() throws {
        XCTAssertEqual(try Packs.all().map(\.id), ["greek"])
        XCTAssertEqual(try Packs.pack(styleID: "greek-black-figure")?.id, "greek")
        XCTAssertEqual(try Packs.pack(id: "greek")?.id, "greek")
        XCTAssertNil(try Packs.pack(id: "norse"))
        XCTAssertNil(try Packs.pack(styleID: "norse-tapestry"))
        XCTAssertEqual(try Packs.defaultPack().id, "greek")
    }
}
