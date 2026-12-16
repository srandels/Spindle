import XCTest
import LoomKit
@testable import Spindle

final class GalleryPicturesTests: XCTestCase {
    /// Counts how often a picture is made.
    private final class Maker: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0
        var made: Int { lock.withLock { count } }
        var takes: TimeInterval = 0

        func make(_ key: GalleryPictures.Key) -> CGImage? {
            lock.withLock { count += 1 }
            if takes > 0 { Thread.sleep(forTimeInterval: takes) }
            let context = CGContext(data: nil, width: key.pixelWidth, height: 20, bitsPerComponent: 8, bytesPerRow: 0,
                                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            return context?.makeImage()
        }
    }

    private var folder = FileManager.default.temporaryDirectory
    private let maker = Maker()
    private let blank = Cloth(across: 240)

    override func setUp() {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("pictures-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() { try? FileManager.default.removeItem(at: folder) }

    private func store() -> GalleryPictures {
        let maker = maker
        return GalleryPictures(folder: folder) { _, key, _, _ in maker.make(key) }
    }

    private func key(_ id: UUID = UUID(), picks: Int = 384, width: Int = 30) -> GalleryPictures.Key {
        .init(id: id, layout: .hanging, picks: picks, pixelWidth: width)
    }

    private func ask(_ store: GalleryPictures, _ key: GalleryPictures.Key) async -> CGImage? {
        let blank = blank
        return await store.picture(for: key, seed: 1, palette: greek.style.palette) { blank }
    }

    private var files: [String] { ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).sorted() }

    func testAPictureIsMadeOnceAndThenRead() async {
        let key = key(), first = store()
        for _ in 0..<2 {
            let picture = await ask(first, key)
            XCTAssertEqual(picture?.width, 30)
        }
        let again = await ask(store(), key)
        XCTAssertEqual(again?.width, 30)
        XCTAssertEqual(again?.height, 20)
        XCTAssertEqual(maker.made, 1)
        XCTAssertEqual(files.count, 1)
    }

    func testAPictureIsMadeAgainWhenMoreIsWoven() async {
        let id = UUID(), store = store()
        _ = await ask(store, key(id, picks: 152))
        _ = await ask(store, key(id, picks: 384))
        XCTAssertEqual(maker.made, 2)
        XCTAssertEqual(files, ["\(id.uuidString)-hanging-384-30-v\(GalleryPictures.version).jpg"])
        // Turning the phone asks for another size, and each is worth keeping.
        _ = await ask(store, key(id, picks: 384, width: 40))
        XCTAssertEqual(files.count, 2)
    }

    func testAPictureNobodyWaitsForIsNotMade() async {
        maker.takes = 0.1
        let store = store()
        let tasks = (0..<20).map { _ in Task { await self.ask(store, self.key()) } }
        tasks.dropFirst().forEach { $0.cancel() }
        let first = await tasks[0].value
        XCTAssertNotNil(first)
        for task in tasks { _ = await task.value }
        XCTAssertLessThan(maker.made, 4)
        // Those that gave up leave the way clear for others.
        let after = await ask(store, key())
        XCTAssertNotNil(after)
    }

    func testAClearedFolderIsMadeAgain() async throws {
        let key = key()
        _ = await ask(store(), key)
        try FileManager.default.removeItem(at: folder)
        let picture = await ask(store(), key)
        XCTAssertNotNil(picture)
        XCTAssertEqual(maker.made, 2)
        XCTAssertEqual(files.count, 1)
    }

    func testForgettingRemovesTheFile() async {
        let gone = key(), kept = key(), store = store()
        _ = await ask(store, gone)
        _ = await ask(store, kept)
        await store.forget(gone.id)
        XCTAssertEqual(files.count, 1)
        XCTAssertTrue(files.first?.hasPrefix(kept.id.uuidString) == true)
        _ = await ask(store, gone)
        XCTAssertEqual(maker.made, 3, "not still held in memory")
    }

    func testAHalfWrittenFileIsMadeAgain() async throws {
        let key = key()
        _ = await ask(store(), key)
        let file = folder.appendingPathComponent(try XCTUnwrap(files.first))
        try Data(repeating: 7, count: 10).write(to: file)
        let picture = await ask(store(), key)
        XCTAssertEqual(picture?.width, 30)
        XCTAssertEqual(maker.made, 2)
    }

    func testHoldsNoMoreThanItsMemory() async throws {
        let store = store()
        XCTAssertEqual(store.held.totalCostLimit, 40 << 20)
        let picture = await ask(store, key())
        let image = try XCTUnwrap(picture)
        XCTAssertEqual(GalleryPictures.cost(image), image.bytesPerRow * image.height)
    }

    func testAClothThatCannotBeReadHasNoPicture() async {
        struct Unreadable: Error {}
        let picture = await store().picture(for: key(), seed: 1, palette: greek.style.palette) { throw Unreadable() }
        XCTAssertNil(picture)
        XCTAssertEqual(maker.made, 0)
        XCTAssertEqual(files, [])
    }

    /// As wide as the cell for a hanging; a frieze fills the cell's height.
    func testTheReliefFitsItsCell() throws {
        let story = try greek.story(id: "theseus")
        for (layout, picks, size) in [(LoomKit.Layout.hanging, 384, CGSize(width: 480, height: 768)), (.frieze, 445, CGSize(width: 1000, height: 400)),
                                      (.frieze, 200, CGSize(width: 449, height: 400))] {
            let cloth = Weaver.weave(story: story, seed: 3, pack: greek, layout: layout).cloth
            let wide = layout == .hanging ? 480 : 1000
            let image = try XCTUnwrap(GalleryPictures.relief(cloth, .init(id: UUID(), layout: layout, picks: picks, pixelWidth: wide), 3, greek.style.palette))
            XCTAssertEqual(CGFloat(image.width), size.width, accuracy: 1, "\(layout) \(picks)")
            XCTAssertEqual(CGFloat(image.height), size.height, accuracy: 1, "\(layout) \(picks)")
        }
    }
}
