import XCTest
import LoomKit
import Packs
@testable import Spindle

final class HomePreviewsTests: XCTestCase {
    func testAPictureIsThreeHangingRegistersInThePacksColours() throws {
        let packs = [try pack("one", stories: ["a": long]), try pack("two", palette: .odd, stories: ["a": long])]
        for entry in HomeModel.entries(packs: packs) {
            let picture = HomePreviews.weave(entry)
            XCTAssertEqual(picture.cloth.endPick, 3 * LoomKit.Layout.hanging.picksPerScene, entry.id)
            XCTAssertEqual(picture.layout, LoomKit.Layout.hanging)
            XCTAssertEqual(picture.palette, entry.pack.style.palette)
            XCTAssertFalse(picture.showsGrowingEdge)
        }
    }

    func testPicturesAreTheSameEachTime() throws {
        for entry in HomeModel.entries(packs: try Packs.all()) {
            XCTAssertEqual(HomePreviews.weave(entry).cloth, HomePreviews.weave(entry).cloth, entry.id)
        }
    }

    func testEachTraditionsLoomIsItsOwn() throws {
        let cloths = HomeModel.entries(packs: try Packs.all()).filter { $0.storyID == nil }.map { HomePreviews.weave($0).cloth }
        for (i, cloth) in cloths.enumerated() {
            XCTAssertFalse(cloths[..<i].contains(cloth))
        }
    }

    /// The strip under a tradition's name is the crossing between two scenes, as the loom weaves it.
    func testAStripIsThePacksOwnCrossing() throws {
        for pack in try Packs.all() {
            let strip = HomePreviews.weaveStrip(pack)
            XCTAssertEqual(strip.cloth.endPick - strip.cloth.firstPick, Stretch.crossingSize(.hanging).height, pack.id)
            XCTAssertEqual(strip.palette, pack.style.palette)
        }
    }

    @MainActor
    func testAPictureIsWovenOnce() async throws {
        let entries = HomeModel.entries(packs: [try pack("one", stories: ["a": long]), try pack("two", stories: ["a": long])])
        let woven = Count()
        let previews = HomePreviews { entry in
            woven.add(entry.id)
            return HomePreviews.weave(entry)
        }
        XCTAssertNil(previews.picture(for: entries[0]))
        // Two rows may ask at the same moment, and one may ask again when it comes back.
        async let first: Void = previews.prepare(entries[0])
        async let second: Void = previews.prepare(entries[0])
        _ = await (first, second)
        XCTAssertNotNil(previews.picture(for: entries[0]))
        await previews.prepare(entries[0])
        XCTAssertEqual(woven.ids, [entries[0].id])
        XCTAssertNil(previews.picture(for: entries[2]), "only what has been asked for")
        await previews.prepare(entries[2])
        XCTAssertEqual(woven.ids, [entries[0].id, entries[2].id])
    }

    private var long: String {
        "title: Long\n\n[[scene: owl | moon]] One two. [[scene: ship]] Three four. [[scene: deer]] Five. [[scene: tree]] Six seven."
    }
}

private final class Count: @unchecked Sendable {
    private let lock = NSLock()
    private var all: [String] = []
    var ids: [String] { lock.withLock { all } }
    func add(_ id: String) { lock.withLock { all.append(id) } }
}
