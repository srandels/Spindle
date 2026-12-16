import XCTest
import LoomKit
@testable import Spindle

final class TileCacheTests: XCTestCase {
    private let palette = greek.style.palette

    private func cloth(_ layout: Layout, picks: Int) -> Cloth {
        var cloth = Cloth(across: layout.across)
        for p in 0..<picks {
            cloth.append(pick: (0..<layout.across).map { ($0 + p) % 7 == 0 ? .glaze : .clay })
        }
        return cloth
    }

    func testRendersTileOfExpectedPixelSize() {
        let cache = TileCache()
        let hanging = cache.image(tile: 0, cloth: cloth(.hanging, picks: 64), layout: .hanging, seed: 1, palette: palette, threadSize: 3, scale: 2)
        XCTAssertEqual(hanging?.width, 240 * 6)
        XCTAssertEqual(hanging?.height, 64 * 6 + 1, "one pixel over, to hide the join with the next")
        let frieze = TileCache().image(tile: 0, cloth: cloth(.frieze, picks: 64), layout: .frieze, seed: 1, palette: palette, threadSize: 3, scale: 2)
        XCTAssertEqual(frieze?.width, 64 * 6 + 1)
        XCTAssertEqual(frieze?.height, 178 * 6)
    }

    func testCachesByIndex() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 128)
        let a = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        let b = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        XCTAssertEqual(cache.count, 1)
        XCTAssertNotNil(a)
        XCTAssertTrue(a === b)
    }

    func testEvictsBeyondLimit() {
        let cache = TileCache(limit: 4)
        let c = cloth(.hanging, picks: 640)
        for index in 0...9 { _ = cache.image(tile: index, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1) }
        XCTAssertEqual(cache.count, 4)
        let before = cache.count
        _ = cache.image(tile: 9, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1)
        XCTAssertEqual(cache.count, before)
        // The first tiles went; asking for one again makes it afresh and lets go of the furthest.
        _ = cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1)
        XCTAssertEqual(cache.count, 4)
    }

    func testInvalidateDropsLaterTiles() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 256)
        for index in 0...3 { _ = cache.image(tile: index, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1) }
        cache.invalidate(from: 130)
        XCTAssertEqual(cache.count, 2)
    }

    func testPartialTileReturnsNil() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 100)
        XCTAssertNotNil(cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1))
        XCTAssertNil(cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1))
        XCTAssertNil(cache.image(tile: -1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1))
        let part = cache.partialImage(tile: 1, endPick: 100, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        XCTAssertEqual(part?.height, 64 * 2 + 1, "the size of a whole tile, for the caller to clip")
    }

    /// The bytes of an image's first `rows` rows.
    private func pixels(_ image: CGImage?, rows: Int) -> Data {
        guard let image, let data = image.dataProvider?.data as Data? else { return Data() }
        return data.prefix(rows * image.bytesPerRow)
    }

    func testTileOnTheLoomIsAddedToAndThenKept() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 64)
        func part(_ end: Int) -> CGImage? {
            cache.partialImage(tile: 0, endPick: end, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        }
        let ten = part(10)
        XCTAssertTrue(ten === part(10), "nothing is drawn while no pick is added")
        let before = pixels(ten, rows: 18)
        let twenty = part(20)
        XCTAssertFalse(before.isEmpty)
        XCTAssertEqual(pixels(twenty, rows: 18), before, "cloth already woven does not change")
        XCTAssertEqual(pixels(ten, rows: 18), before)
        let whole = part(64)
        XCTAssertTrue(whole === cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1),
                      "the finished tile is the one from the loom, so nothing flickers as it is finished")
    }

    func testNeighboursAreMadeReadyInTheBackground() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 640)
        _ = cache.image(tile: 5, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1)
        cache.prepare(around: 5...5, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1, firelight: false, reach: 2)
        XCTAssertEqual(cache.count, 1, "not while the caller waits")
        let ready = expectation(for: NSPredicate { _, _ in cache.count == 5 }, evaluatedWith: nil)
        wait(for: [ready], timeout: 5)
    }

    // MARK: Relief, made in the background

    private func tile(_ index: Int, from cache: TileCache, _ cloth: Cloth, threadSize: CGFloat = 2) -> CGImage? {
        cache.image(tile: index, cloth: cloth, layout: .hanging, seed: 1, palette: palette, threadSize: threadSize, scale: 1)
    }

    private func ready(_ visible: ClosedRange<Int>, in cache: TileCache, _ cloth: Cloth, reach: Int = 4) {
        cache.prepare(around: visible, cloth: cloth, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1, firelight: false, reach: reach)
    }

    /// The size of one tile at two pixels a thread.
    private let tileBytes = 480 * 4 * 129

    private func waitUntil(_ what: String, _ isSo: @escaping () -> Bool) {
        wait(for: [expectation(for: NSPredicate { _, _ in isSo() }, evaluatedWith: nil)], timeout: 20)
        XCTAssertTrue(isSo(), what)
    }

    func testATileNotReadyIsShownFlatAtOnce() throws {
        let cache = TileCache(), c = cloth(.hanging, picks: 256)
        let arrived = expectation(description: "the relief")
        cache.onArrival = { arrived.fulfill() }
        let flat = try XCTUnwrap(tile(1, from: cache, c))
        XCTAssertFalse(cache.isRelief(tile: 1))
        XCTAssertFalse(cache.isReady(1...1))
        wait(for: [arrived], timeout: 20)
        XCTAssertTrue(cache.isRelief(tile: 1))
        XCTAssertTrue(cache.isReady(1...1))
        let relief = try XCTUnwrap(tile(1, from: cache, c))
        XCTAssertEqual(relief.width, flat.width)
        XCTAssertEqual(relief.height, flat.height)
        XCTAssertNotEqual(pixels(relief, rows: 20), pixels(flat, rows: 20))
    }

    func testHoldsNoMoreThanItsBudget() {
        let cache = TileCache(budget: 5 * tileBytes), c = cloth(.hanging, picks: 640)
        for index in 0...9 {
            XCTAssertNotNil(tile(index, from: cache, c))
            XCTAssertLessThanOrEqual(cache.bytes, 5 * tileBytes)
        }
        XCTAssertEqual(cache.count, 5)
        waitUntil("the ones held are made in relief") { (5...9).allSatisfy { cache.isRelief(tile: $0) } }
        XCTAssertEqual(cache.count, 5, "and no others come back")
    }

    func testWhatIsOnScreenIsNeverLetGo() {
        let cache = TileCache(budget: 3 * tileBytes), c = cloth(.hanging, picks: 640)
        ready(2...5, in: cache, c)
        for index in 2...5 { _ = tile(index, from: cache, c) }
        waitUntil("all are ready") { cache.isReady(2...5) }
        XCTAssertTrue((2...5).allSatisfy { cache.isRelief(tile: $0) })
        XCTAssertEqual(cache.count, 4)
    }

    func testReadyingNeighboursKeepsToTheBudget() {
        let cache = TileCache(budget: 6 * tileBytes), c = cloth(.hanging, picks: 1_280)
        for index in 8...9 { _ = tile(index, from: cache, c) }
        ready(8...9, in: cache, c)
        waitUntil("the neighbours there is room for") { (6...11).allSatisfy { cache.isRelief(tile: $0) } }
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertEqual(cache.count, 6)
    }

    func testLettingGoKeepsOnlyWhatIsOnScreen() {
        let cache = TileCache(), c = cloth(.hanging, picks: 640)
        for index in 0...9 { _ = tile(index, from: cache, c) }
        XCTAssertEqual(cache.count, 10)
        cache.letGo(except: 3...4)
        XCTAssertEqual(cache.count, 2)
        waitUntil("what stays is still made ready") { cache.isReady(3...4) }
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertEqual(cache.count, 2, "late tiles do not come back")
    }

    /// A session is drawn many times a second, and each time asks for the neighbours.
    func testWhatWasLetGoIsNotMadeAgainAtOnce() {
        let cache = TileCache(), c = cloth(.hanging, picks: 640)
        func draw(_ visible: ClosedRange<Int>) {
            for index in visible { _ = tile(index, from: cache, c) }
            cache.prepare(around: visible, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1, firelight: false, reach: 2)
        }
        draw(3...4)
        waitUntil("the neighbours") { cache.count == 6 }
        cache.letGo(except: 3...4)
        for _ in 0..<5 { draw(3...4); RunLoop.main.run(until: Date().addingTimeInterval(0.2)) }
        XCTAssertEqual(cache.count, 2)
        // Once the cloth moves on, what is beside it is wanted again.
        draw(4...5)
        waitUntil("the new neighbours") { (2...7).allSatisfy { cache.isRelief(tile: $0) } }
    }

    /// A fast flick outruns the relief. What it comes to must at least be there
    /// flat, or the screen waits while it is drawn.
    func testNeighboursAreThereFlatBeforeTheirReliefIsMade() {
        TileCache.queue.isSuspended = true
        defer { TileCache.queue.isSuspended = false }
        let cache = TileCache(), c = cloth(.hanging, picks: 640)
        _ = tile(3, from: cache, c)
        cache.prepare(around: 3...3, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1, firelight: false, reach: 2)
        waitUntil("two on either side") { cache.count == 5 }
        XCTAssertFalse((1...5).contains { cache.isRelief(tile: $0) })
        TileCache.queue.isSuspended = false
        waitUntil("then their relief") { (1...5).allSatisfy { cache.isRelief(tile: $0) } }
    }

    func testComingBackMakesTheNeighboursReadyAgain() {
        let cache = TileCache(), c = cloth(.hanging, picks: 640)
        func draw() {
            _ = tile(3, from: cache, c)
            cache.prepare(around: 3...3, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1, firelight: false, reach: 1)
        }
        draw()
        cache.letGo(except: 3...3)
        cache.comeBack()
        draw()
        waitUntil("the neighbours") { (2...4).allSatisfy { cache.isRelief(tile: $0) } }
    }

    func testLateTilesForAnOldLookAreIgnored() {
        let cache = TileCache(), c = cloth(.hanging, picks: 256)
        _ = tile(0, from: cache, c, threadSize: 3)
        XCTAssertEqual(tile(0, from: cache, c, threadSize: 2)?.width, 480)
        waitUntil("the new one") { cache.isRelief(tile: 0) }
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertEqual(tile(0, from: cache, c, threadSize: 2)?.width, 480)
        XCTAssertEqual(cache.count, 1)
    }

    private func part(_ end: Int, from cache: TileCache, _ cloth: Cloth) -> CGImage? {
        cache.partialImage(tile: 1, endPick: end, cloth: cloth, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
    }

    func testWovenPickByPickIsTheSameAsWovenAtOnce() throws {
        let cache = TileCache(), c = cloth(.hanging, picks: 200)
        let whole = try XCTUnwrap(Relief(layout: .hanging, seed: 1, palette: palette, firelight: false, pixelsPerThread: 2).image(picks: 64..<128, cloth: c))
        for end in 65...128 {
            let picture = part(end, from: cache, c)
            XCTAssertTrue(cache.isRelief(tile: 1), "to pick \(end)")
            XCTAssertEqual(pixels(picture, rows: (end - 64) * 2), pixels(whole, rows: (end - 64) * 2), "to pick \(end)")
        }
        let finished = tile(1, from: cache, c)
        XCTAssertTrue(cache.isRelief(tile: 1), "finished as it was begun, with nothing to draw again")
        XCTAssertEqual(pixels(finished, rows: 128), pixels(whole, rows: 128))
    }

    func testTakingUpAClothDoesNotDrawItAllAtOnce() throws {
        let cache = TileCache(), c = cloth(.hanging, picks: 200)
        let arrived = expectation(description: "the relief")
        cache.onArrival = { arrived.fulfill() }
        XCTAssertNotNil(part(124, from: cache, c))
        XCTAssertFalse(cache.isRelief(tile: 1))
        wait(for: [arrived], timeout: 20)
        let whole = try XCTUnwrap(Relief(layout: .hanging, seed: 1, palette: palette, firelight: false, pixelsPerThread: 2).image(picks: 64..<128, cloth: c))
        XCTAssertEqual(pixels(part(124, from: cache, c), rows: 120), pixels(whole, rows: 120))
        XCTAssertTrue(cache.isRelief(tile: 1))
        // And it is added to from there.
        XCTAssertEqual(pixels(part(126, from: cache, c), rows: 124), pixels(whole, rows: 124))
        XCTAssertTrue(cache.isRelief(tile: 1))
    }

    func testNothingNotYetWovenIsMadeReady() {
        let cache = TileCache(), c = cloth(.hanging, picks: 640)
        _ = tile(1, from: cache, c)
        cache.prepare(around: 1...1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1, firelight: false, reach: 3, woven: 200)
        waitUntil("those before") { (0...2).allSatisfy { cache.isRelief(tile: $0) } }
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertEqual(cache.count, 3)
    }

    func testFigureShapeHasOnlyItsOwnWovenThreads() {
        var c = Cloth(across: 240)
        for p in 0..<20 { c.append(pick: (0..<240).map { (10..<14).contains($0) && p >= 4 ? .glaze : .clay }) }
        let region = Region(name: "owl", x: 8, y: 2, width: 8, height: 10)
        let shape = TileCache().figure(RegionID(scene: 0, region: 0), region: region, cloth: c, layout: .hanging, palette: palette, woven: 8)
        let data = pixels(shape, rows: 10)
        func alpha(_ x: Int, _ y: Int) -> UInt8 { data[(y * 8 + x) * 4 + 3] }
        XCTAssertEqual(alpha(3, 3), 255, "a thread of the figure")
        XCTAssertEqual(alpha(0, 3), 0, "the clay beside it")
        XCTAssertEqual(alpha(3, 1), 0, "above the figure")
        XCTAssertEqual(alpha(3, 7), 0, "not woven yet")
    }

    func testChangingThreadSizeStartsAfresh() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 128)
        _ = cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1)
        _ = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1)
        let bigger = cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        XCTAssertEqual(cache.count, 1)
        XCTAssertEqual(bigger?.width, 480)
    }

    /// One cache can be asked for another tradition's cloth. It must not answer with the last one's colours.
    func testChangingPaletteStartsAfresh() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 128)
        func tile(_ palette: Palette) -> CGImage? {
            cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        }
        let greek = pixels(tile(palette), rows: 4)
        _ = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 2, scale: 1)
        let odd = pixels(tile(.odd), rows: 4)
        XCTAssertNotEqual(greek, odd)
        XCTAssertEqual(cache.count, 1, "nothing is kept in the old colours")
        XCTAssertEqual(pixels(tile(palette), rows: 4), greek)
    }

    func testClothIsDrawnInItsPalettesColours() throws {
        var c = Cloth(across: 240)
        c.append(pick: (0..<240).map { ThreadColor.allCases[$0 % 4] })
        for (firelight, want) in [(false, Palette.odd.day), (true, Palette.odd.firelight)] {
            let image = try XCTUnwrap(ClothImage.make(cloth: c, layout: .hanging, palette: .odd, firelight: firelight))
            let data = pixels(image, rows: 1)
            for (x, hex) in want.enumerated() {
                let got: [UInt8] = [data[x * 4], data[x * 4 + 1], data[x * 4 + 2]]
                let colour: [UInt8] = [UInt8((hex >> 16) & 0xFF), UInt8((hex >> 8) & 0xFF), UInt8(hex & 0xFF)]
                XCTAssertEqual(got, colour, "thread \(x)")
            }
        }
    }

    func testDroppedPicksGiveNoTile() {
        var c = cloth(.hanging, picks: 200)
        c.dropPicks(before: 70)
        XCTAssertNil(TileCache().image(tile: 0, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1))
        XCTAssertNotNil(TileCache().image(tile: 2, cloth: c, layout: .hanging, seed: 1, palette: palette, threadSize: 1, scale: 1))
    }

    func testWholeClothImage() {
        let image = ClothImage.make(cloth: cloth(.hanging, picks: 300), layout: .hanging, palette: palette)
        XCTAssertEqual(image?.width, 240)
        XCTAssertEqual(image?.height, 300)
        XCTAssertNil(ClothImage.make(cloth: Cloth(across: 240), layout: .hanging, palette: palette))
    }
}
