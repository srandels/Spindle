import XCTest
import LoomKit
import Packs
@testable import Spindle

/// The pictures of a given tapestry that the Quick Look extensions show.
final class GiftPicturesTests: XCTestCase {
    private func theseus(_ layout: Layout) throws -> URL {
        let story = try greek.story(id: "theseus")
        let weaver = Weaver.weave(story: story, seed: 42, pack: greek, layout: layout)
        let saved = SavedTapestry(WovenTapestry(storyID: story.id, title: story.title, seed: 42, styleID: greek.style.id, layout: layout,
                                                cloth: weaver.cloth, scenes: weaver.scenes), palette: greek.style.palette, date: Date())
        let given = try XCTUnwrap(GivenCloth(saved, palette: greek.style.palette))
        return try GivenCloth.write(given.file(), named: "\(given.fileName) \(layout.rawValue)", as: "tapestry")
    }

    func testAGivenFileHasBothPictures() throws {
        for layout in [Layout.hanging, .frieze] {
            let url = try theseus(layout)
            let given = try GiftPictures.read(url)
            XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), "reading leaves the file where it was")

            let small = try XCTUnwrap(GiftPictures.thumbnail(of: given))
            XCTAssertEqual(layout == .hanging ? small.width : small.height, layout.across)
            XCTAssertEqual(layout == .hanging ? small.height : small.width, GiftPictures.picksInThumbnail)

            let large = try XCTUnwrap(GiftPictures.preview(of: given))
            XCTAssertLessThanOrEqual(max(large.width, large.height), GiftPictures.longestInPreview)
            XCTAssertGreaterThan(max(large.width, large.height), GiftPictures.longestInPreview / 2)
        }
    }

    /// An extension that runs out of memory shows nothing. The largest cloth a
    /// file may hold still makes a picture of a few tens of megabytes.
    func testTheLargestClothStillFits() {
        for layout in [Layout.hanging, .frieze] {
            let picks = GivenCloth.largestCloth / layout.across
            let plan = ClothPicture.plan(picks: picks, layout: layout, longest: GiftPictures.longestInPreview)
            let bytes = plan.width * plan.scale * plan.height * plan.scale * 4
            XCTAssertLessThan(bytes, 40_000_000, "\(layout)")
        }
    }

    func testANonsenseFileIsTurnedAway() throws {
        let url = try GivenCloth.write(Data("not a cloth".utf8), named: "Nonsense", as: "tapestry")
        XCTAssertThrowsError(try GiftPictures.read(url))
    }

    func testAPictureFitsItsBox() {
        XCTAssertEqual(GiftPictures.fit(CGSize(width: 240, height: 480), in: CGSize(width: 100, height: 100)),
                       CGRect(x: 25, y: 0, width: 50, height: 100))
        XCTAssertEqual(GiftPictures.fit(.zero, in: CGSize(width: 100, height: 100)), .zero)
    }
}
