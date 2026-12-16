import XCTest
import SwiftData
import LoomKit
import Packs
@testable import Spindle

final class GivenClothTests: XCTestCase {
    private let day = Date(timeIntervalSince1970: 1_796_731_200) // noon on 8 December 2026, in London

    private func saved(_ layout: Layout = .hanging, palette: Palette = greek.style.palette) throws -> SavedTapestry {
        let story = try Story(id: "t", markup: "title: Short\n\n[[scene: theseus stand | ship]]\none two three\n[[scene: owl | moon]]\nfour five\n", cast: greek.cast)
        let weaver = Weaver.weave(story: story, seed: 0xFFFF_FFFF_FFFF_FFF1, pack: greek, layout: layout)
        return SavedTapestry(WovenTapestry(storyID: story.id, title: story.title, seed: 0xFFFF_FFFF_FFFF_FFF1, styleID: "greek-black-figure",
                                           layout: layout, cloth: weaver.cloth, scenes: weaver.scenes), palette: palette, date: day)
    }

    func testAClothGivenIsTheClothReceived() throws {
        for layout in [Layout.hanging, .frieze] {
            let mine = try saved(layout)
            let given = try XCTUnwrap(GivenCloth(mine, palette: .odd))
            let received = try GivenCloth(file: given.file())
            XCTAssertEqual(received, given)
            XCTAssertEqual(received.cloth, try mine.cloth())
            XCTAssertEqual(received.seed, mine.clothSeed)
            XCTAssertEqual(received.palette, .odd)
            XCTAssertEqual(received.layout, layout)
            XCTAssertEqual(received.title, "Short")
            XCTAssertEqual(received.woven, DateComponents(year: 2026, month: 12, day: 8))
        }
    }

    /// What was promised about the file: these things and no others.
    func testTheFileSaysNothingElse() throws {
        let file = try XCTUnwrap(GivenCloth(try saved(), palette: greek.style.palette)).file()
        let fields = try XCTUnwrap(JSONSerialization.jsonObject(with: file) as? [String: Any])
        XCTAssertEqual(Set(fields.keys), ["format", "title", "story", "style", "woven", "seed", "layout", "day", "firelight", "threads"])
        XCTAssertEqual(fields["woven"] as? String, "2026-12-08")
    }

    func testAWholeStoryIsSmall() throws {
        let story = try greek.story(id: "theseus")
        let weaver = Weaver.weave(story: story, seed: 42, pack: greek, layout: .hanging)
        let whole = SavedTapestry(WovenTapestry(storyID: story.id, title: story.title, seed: 42, styleID: greek.style.id, layout: .hanging,
                                                cloth: weaver.cloth, scenes: weaver.scenes), palette: greek.style.palette, date: day)
        XCTAssertLessThan(try XCTUnwrap(GivenCloth(whole, palette: greek.style.palette)).file().count, 100_000)
    }

    /// A file can come from anybody.
    func testAFileThatIsNotAClothIsTurnedAway() throws {
        let good = try XCTUnwrap(GivenCloth(try saved(), palette: greek.style.palette)).file()
        func changed(_ change: (inout [String: Any]) -> Void) throws -> Data {
            var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: good) as? [String: Any])
            change(&fields)
            return try JSONSerialization.data(withJSONObject: fields)
        }
        XCTAssertNoThrow(try GivenCloth(file: changed { _ in }))
        let narrow = try XCTUnwrap(GivenCloth.squeeze(Cloth(across: 10).encoded())).base64EncodedString()
        let bomb = try XCTUnwrap(GivenCloth.squeeze(Data(count: 40_000_000))).base64EncodedString()
        let bad: [(String, Data)] = [
            ("nothing", Data()), ("not JSON", Data([1, 2, 3])), ("half of it", good.prefix(good.count / 2)),
            ("a later format", try changed { $0["format"] = 2 }),
            ("no seed", try changed { $0["seed"] = nil }), ("a seed that is no number", try changed { $0["seed"] = "xyz" }),
            ("hung sideways", try changed { $0["layout"] = "sideways" }),
            ("the wrong way", try changed { $0["layout"] = "frieze" }),
            ("too few colours", try changed { $0["day"] = ["FFFFFF"] }), ("no colours", try changed { $0["firelight"] = ["a", "b", "c", "d"] }),
            ("no day", try changed { $0["woven"] = "yesterday" }), ("a day there is not", try changed { $0["woven"] = "2026-13-40" }),
            ("threads that are not", try changed { $0["threads"] = "!!" }), ("too narrow and empty", try changed { $0["threads"] = narrow }),
            ("a bomb", try changed { $0["threads"] = bomb }), ("too big", Data(count: GivenCloth.largestFile + 1)),
        ]
        for (what, file) in bad { XCTAssertThrowsError(try GivenCloth(file: file), what) }
    }

    func testATitleFromAStrangerIsOneShortLine() throws {
        let mine = try saved()
        mine.title = "One\ntwo\u{202E} " + String(repeating: "x", count: 500)
        let title = try GivenCloth(file: try XCTUnwrap(GivenCloth(mine, palette: greek.style.palette)).file()).title
        XCTAssertTrue(title.hasPrefix("One two"))
        XCTAssertLessThanOrEqual(title.count, 80)
        XCTAssertNil(title.rangeOfCharacter(from: .newlines))
        XCTAssertFalse(title.unicodeScalars.contains("\u{202E}"))
    }

    func testAGiftIsKeptOnceAndSaysSo() throws {
        let container = try ModelContainer(for: SavedTapestry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let given = try GivenCloth(file: try XCTUnwrap(GivenCloth(try saved(), palette: .odd)).file())
        XCTAssertNil(given.alreadyKept(in: context))
        let now = day.addingTimeInterval(5 * 86_400)
        context.insert(SavedTapestry(gift: given, now: now))
        try context.save()
        let kept = try XCTUnwrap(given.alreadyKept(in: context))
        XCTAssertEqual(kept.date, now, "newest first, by when it came")
        XCTAssertEqual(try kept.cloth(), given.cloth)
        XCTAssertTrue(kept.isFinished)
        XCTAssertNotNil(ClothImage.image(fromThumbnail: kept.thumbnail))
        // Passed on, it is still dated by the night it was woven.
        XCTAssertEqual(GivenCloth(kept, palette: .odd)?.woven, given.woven)
        XCTAssertEqual(GalleryCaption.text(for: kept, now: now, calendar: Calendar(identifier: .gregorian)), "A gift, woven 8 December")
        XCTAssertEqual(GalleryCaption.text(for: kept, now: day.addingTimeInterval(90 * 86_400), calendar: Calendar(identifier: .gregorian)),
                       "A gift, woven 8 December 2026")
        XCTAssertEqual(GalleryCaption.text(for: try saved(), now: day, calendar: Calendar(identifier: .gregorian)), "Today")
    }

    /// A gift from a tradition this app does not have keeps its own colours.
    func testAGiftBringsItsColours() throws {
        let mine = try saved()
        mine.styleID = "gone"
        let gift = SavedTapestry(gift: try XCTUnwrap(GivenCloth(mine, palette: .odd)), now: day)
        XCTAssertEqual(GalleryPalette.palette(for: gift, packs: [greek]), .odd)
        gift.styleID = greek.style.id
        XCTAssertEqual(GalleryPalette.palette(for: gift, packs: [greek]), greek.style.palette)
        XCTAssertEqual(GalleryPalette.palette(for: mine, packs: [greek]), greek.style.palette, "kept here, so the first pack's")
    }

    func testAnUnfinishedClothIsNotGiven() throws {
        let mine = try saved()
        mine.isFinished = false
        XCTAssertNil(GivenCloth(mine, palette: greek.style.palette))
    }

    // MARK: The picture

    func testThePictureIsCutBetweenScenesAndHungSideBySide() {
        // Seventeen scenes make three lengths; nothing is left out and nothing repeated.
        let plan = ClothPicture.plan(picks: 17 * 152, layout: .hanging)
        XCTAssertEqual(plan.lengths, [0..<6 * 152, 6 * 152..<12 * 152, 12 * 152..<17 * 152])
        for layout in [Layout.hanging, .frieze] {
            for scenes in [1, 2, 5, 13, 24, 160] {
                let picks = scenes * layout.picksPerScene - 3
                let plan = ClothPicture.plan(picks: picks, layout: layout)
                XCTAssertEqual(plan.lengths.first?.lowerBound, 0)
                XCTAssertEqual(plan.lengths.last?.upperBound, picks)
                for (a, b) in zip(plan.lengths, plan.lengths.dropFirst()) {
                    XCTAssertEqual(a.upperBound, b.lowerBound)
                    XCTAssertEqual(a.upperBound % layout.picksPerScene, 0)
                }
                XCTAssertLessThanOrEqual(max(plan.width, plan.height) * plan.scale, 4096, "\(layout) \(scenes)")
                XCTAssertGreaterThanOrEqual(plan.scale, 1)
            }
        }
    }

    /// Raised thread is shaded and leans a little, so a thread is known by
    /// which of the palette's colours it is nearest to, in whatever light.
    func testThePictureIsTheClothThreadForThread() throws {
        for layout in [Layout.hanging, .frieze] {
            let cloth = try saved(layout).cloth()
            let image = try XCTUnwrap(ClothPicture.make(cloth: cloth, layout: layout, seed: 5, palette: .odd, firelight: false))
            let plan = ClothPicture.plan(picks: cloth.endPick - cloth.firstPick, layout: layout)
            XCTAssertEqual(image.width, plan.width * plan.scale)
            XCTAssertEqual(image.height, plan.height * plan.scale)
            let bytes = try pixels(image)
            for (i, length) in plan.lengths.enumerated() {
                let o = plan.origin(i), half = plan.scale / 2
                var right = 0, all = 0
                for pick in stride(from: 1, to: length.count - 1, by: 3) {
                    for at in stride(from: 1, to: layout.across - 1, by: 3) {
                        // Only where a thread has its own colour all round it: an edge may lean either way.
                        let p = cloth.firstPick + length.lowerBound + pick, own = cloth.color(pick: p, at: at)
                        guard (-1...1).allSatisfy({ a in (-1...1).allSatisfy { b in cloth.color(pick: p + a, at: at + b) == own } }) else { continue }
                        let x = (o.x + (layout == .hanging ? at : pick)) * plan.scale + half, y = (o.y + (layout == .hanging ? pick : at)) * plan.scale + half
                        let k = (y * image.width + x) * 4
                        all += 1
                        if nearest([bytes[k], bytes[k + 1], bytes[k + 2]]) == own { right += 1 }
                    }
                }
                XCTAssertGreaterThan(all, 1000)
                XCTAssertGreaterThan(Double(right) / Double(all), 0.97, "\(layout) length \(i)")
            }
            // The space between and around the lengths is bare.
            XCTAssertEqual(Array(bytes[0..<3]), [0x12, 0x0D, 0x0A])
        }
    }

    private func nearest(_ pixel: [UInt8]) -> ThreadColor? {
        func miss(_ thread: ThreadColor) -> Double {
            let hex = Palette.odd.hex(thread), c = [16, 8, 0].map { Double((hex >> $0) & 0xFF) }
            return stride(from: 0.2, through: 1.4, by: 0.1).map { light in
                zip(c, pixel).reduce(0) { $0 + pow(min($1.0 * light, 255) - Double($1.1), 2) }
            }.min() ?? .infinity
        }
        return ThreadColor.allCases.min { miss($0) < miss($1) }
    }

    func testTheSamePictureEachTimeAndAnotherForAnotherSeed() throws {
        let cloth = try saved().cloth()
        func make(_ seed: UInt64) throws -> [UInt8] {
            try pixels(try XCTUnwrap(ClothPicture.make(cloth: cloth, layout: .hanging, seed: seed, palette: .odd, firelight: false)))
        }
        let first = try make(5)
        XCTAssertTrue(first == (try make(5)))
        XCTAssertFalse(first == (try make(6)))
    }

    func testAGivenPictureIsAJPEGOfReasonableSize() throws {
        for pack in try Packs.all() {
            let story = try XCTUnwrap(try pack.stories().max { $0.scenes.count < $1.scenes.count })
            let cloth = Weaver.weave(story: story, seed: 7, pack: pack, layout: .hanging).cloth
            let kept = SavedTapestry(WovenTapestry(storyID: story.id, title: story.title, seed: 7, styleID: pack.style.id, layout: .hanging,
                                                   cloth: cloth, scenes: []), palette: pack.style.palette, date: day)
            let given = try XCTUnwrap(GivenCloth(kept, palette: pack.style.palette))
            let data = try GivenPicture(given: given, firelight: false).data()
            XCTAssertEqual(Array(data.prefix(2)), [0xFF, 0xD8])
            XCTAssertLessThan(data.count, 12_000_000, story.title)
            let shown = XCTAttachment(data: data, uniformTypeIdentifier: "public.jpeg")
            shown.name = pack.id
            shown.lifetime = .keepAlways
            add(shown)
        }
    }

    private func pixels(_ image: CGImage) throws -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                              space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return bytes
    }
}
