import XCTest
import LoomKit
@testable import Spindle

final class TileCacheTests: XCTestCase {
    private func cloth(_ layout: Layout, picks: Int) -> Cloth {
        var cloth = Cloth(across: layout.across)
        for p in 0..<picks {
            cloth.append(pick: (0..<layout.across).map { ($0 + p) % 7 == 0 ? .glaze : .clay })
        }
        return cloth
    }

    func testRendersTileOfExpectedPixelSize() {
        let cache = TileCache()
        let hanging = cache.image(tile: 0, cloth: cloth(.hanging, picks: 64), layout: .hanging, seed: 1, threadSize: 3, scale: 2)
        XCTAssertEqual(hanging?.width, 240 * 6)
        XCTAssertEqual(hanging?.height, 64 * 6)
        let frieze = TileCache().image(tile: 0, cloth: cloth(.frieze, picks: 64), layout: .frieze, seed: 1, threadSize: 3, scale: 2)
        XCTAssertEqual(frieze?.width, 64 * 6)
        XCTAssertEqual(frieze?.height, 178 * 6)
    }

    func testCachesByIndex() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 128)
        let a = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, threadSize: 2, scale: 1)
        let b = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, threadSize: 2, scale: 1)
        XCTAssertEqual(cache.count, 1)
        XCTAssertNotNil(a)
        XCTAssertTrue(a === b)
    }

    func testEvictsBeyondLimit() {
        let cache = TileCache(limit: 4)
        let c = cloth(.hanging, picks: 640)
        for index in 0...9 { _ = cache.image(tile: index, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1) }
        XCTAssertEqual(cache.count, 4)
        let before = cache.count
        _ = cache.image(tile: 9, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1)
        XCTAssertEqual(cache.count, before)
        // The first tiles went; asking for one again makes it afresh and lets go of the furthest.
        _ = cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1)
        XCTAssertEqual(cache.count, 4)
    }

    func testInvalidateDropsLaterTiles() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 256)
        for index in 0...3 { _ = cache.image(tile: index, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1) }
        cache.invalidate(from: 130)
        XCTAssertEqual(cache.count, 2)
    }

    func testPartialTileReturnsNil() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 100)
        XCTAssertNotNil(cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1))
        XCTAssertNil(cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1))
        XCTAssertNil(cache.image(tile: -1, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1))
        let part = cache.partialImage(tile: 1, endPick: 100, cloth: c, layout: .hanging, seed: 1, threadSize: 2, scale: 1)
        XCTAssertEqual(part?.height, 36 * 2)
    }

    func testChangingThreadSizeStartsAfresh() {
        let cache = TileCache()
        let c = cloth(.hanging, picks: 128)
        _ = cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1)
        _ = cache.image(tile: 1, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1)
        let bigger = cache.image(tile: 0, cloth: c, layout: .hanging, seed: 1, threadSize: 2, scale: 1)
        XCTAssertEqual(cache.count, 1)
        XCTAssertEqual(bigger?.width, 480)
    }

    func testDroppedPicksGiveNoTile() {
        var c = cloth(.hanging, picks: 200)
        c.dropPicks(before: 70)
        XCTAssertNil(TileCache().image(tile: 0, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1))
        XCTAssertNotNil(TileCache().image(tile: 2, cloth: c, layout: .hanging, seed: 1, threadSize: 1, scale: 1))
    }

    func testWholeClothImage() {
        let image = ClothImage.make(cloth: cloth(.hanging, picks: 300), layout: .hanging)
        XCTAssertEqual(image?.width, 240)
        XCTAssertEqual(image?.height, 300)
        XCTAssertNil(ClothImage.make(cloth: Cloth(across: 240), layout: .hanging))
    }
}
