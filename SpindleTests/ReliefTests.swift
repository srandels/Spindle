import XCTest
import LoomKit
import Packs
@testable import Spindle

/// A picture's pixels, its first row first.
struct Pixels {
    let width: Int, height: Int
    private(set) var bytes: [UInt8]

    init(_ image: CGImage?) throws {
        let image = try XCTUnwrap(image)
        let data = try XCTUnwrap(image.dataProvider?.data as Data?)
        width = image.width
        height = image.height
        bytes = []
        bytes.reserveCapacity(width * height * 4)
        for y in 0..<height { bytes += data[(y * image.bytesPerRow)..<(y * image.bytesPerRow + width * 4)] }
    }

    func at(_ x: Int, _ y: Int) -> [Int] { (0..<3).map { Int(bytes[(y * width + x) * 4 + $0]) } }
    func rows(_ range: Range<Int>) -> ArraySlice<UInt8> { bytes[(range.lowerBound * width * 4)..<(range.upperBound * width * 4)] }
    func brightness(_ x: Int, _ y: Int) -> Int { at(x, y).reduce(0, +) }
}

final class ReliefTests: XCTestCase {
    private let palette = greek.style.palette

    private func relief(_ layout: Layout = .hanging, seed: UInt64 = 7, palette: Palette? = nil, firelight: Bool = false, pixels: CGFloat = 5) -> Relief {
        Relief(layout: layout, seed: seed, palette: palette ?? self.palette, firelight: firelight, pixelsPerThread: pixels)
    }

    private func theseus(_ layout: Layout = .hanging) throws -> Cloth {
        Weaver.weave(story: try greek.story(id: "theseus"), seed: 7, pack: greek, layout: layout).cloth
    }

    /// The thread colour this pixel is, in more or less light: clay in shadow is still clay, though it is nearer to red.
    private func nearest(_ pixel: [Int], palette: Palette? = nil, firelight: Bool = false) -> ThreadColor {
        let seen = SIMD3<Float>(Float(pixel[0]), Float(pixel[1]), Float(pixel[2])) / 255
        func far(_ thread: ThreadColor) -> Float {
            let colour = linear((palette ?? self.palette).hex(thread, firelight: firelight))
            return stride(from: Float(0.35), through: 1.6, by: 0.05).map { light in
                let lit = colour * light, d = SIMD3(powf(lit.x, 1 / 2.2), powf(lit.y, 1 / 2.2), powf(lit.z, 1 / 2.2)) - seen
                return (d * d).sum()
            }.min()!
        }
        return ThreadColor.allCases.map { ($0, far($0)) }.min { $0.1 < $1.1 }!.0
    }

    private func assertAlike(_ a: ArraySlice<UInt8>, _ b: ArraySlice<UInt8>, within most: Int, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        let far = zip(a, b).filter { abs(Int($0) - Int($1)) > most }.count
        XCTAssertEqual(far, 0, "bytes that differ by more than \(most), of \(a.count)", file: file, line: line)
    }

    func testTheSameStretchIsTheSameWhereverItIsCut() throws {
        let cloth = try theseus()
        let long = try Pixels(relief().image(picks: 0..<128, cloth: cloth)), short = try Pixels(relief().image(picks: 40..<104, cloth: cloth))
        XCTAssertEqual(short.height, 320)
        assertAlike(long.rows(200..<520), short.rows(0..<320), within: 3)
    }

    func testDrawnInPartsIsDrawnWhole() throws {
        let cloth = try theseus(), relief = relief(pixels: 5.025)
        let whole = try Pixels(relief.image(picks: 64..<128, cloth: cloth))
        let context = try XCTUnwrap(CGContext(data: nil, width: whole.width, height: whole.height, bitsPerComponent: 8, bytesPerRow: 0,
                                              space: XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        for y in stride(from: 0, to: whole.height, by: 37) {
            relief.draw(.init(x: 0, y: y, width: whole.width, height: min(37, whole.height - y)), start: 64, cloth: cloth, into: context)
        }
        XCTAssertTrue(try Pixels(context.makeImage()).bytes == whole.bytes)
    }

    func testASeedIsAlwaysTheSameClothAndAnotherIsNot() throws {
        let cloth = try theseus()
        func picture(_ seed: UInt64) throws -> [UInt8] { try Pixels(relief(seed: seed).image(picks: 0..<32, cloth: cloth)).bytes }
        XCTAssertTrue(try picture(7) == picture(7))
        XCTAssertFalse(try picture(7) == picture(8))
    }

    func testEveryThreadKeepsItsColour() throws {
        let cloth = try theseus()
        let picture = try Pixels(relief().image(picks: 0..<128, cloth: cloth))
        XCTAssertGreaterThanOrEqual(keptColours(picture, cloth, .hanging, picks: 128), 0.97)
    }

    func testAGapOneThreadWideStaysOpen() throws {
        var cloth = Cloth(across: 240)
        for _ in 0..<64 { cloth.append(pick: (0..<240).map { $0 == 100 ? .clay : .glaze }) }
        let picture = try Pixels(relief().image(picks: 0..<64, cloth: cloth))
        for pick in 0..<64 { XCTAssertEqual(nearest(picture.at(502, pick * 5 + 2)), .clay, "pick \(pick)") }
    }

    func testDrawsBesideClothThatWasLetGo() throws {
        var cloth = try theseus()
        cloth.dropPicks(before: 64)
        XCTAssertNotNil(relief().image(picks: 64..<128, cloth: cloth))
        XCTAssertNil(relief().image(picks: 0..<64, cloth: cloth))
    }

    func testScratchStaysSmall() {
        XCTAssertLessThanOrEqual(relief(pixels: 5.025).scratchBytes(width: 1206), 16 << 20)
        XCTAssertLessThanOrEqual(relief(pixels: 11.5).scratchBytes(width: 2752), 16 << 20)
        XCTAssertLessThanOrEqual(relief(pixels: 2).scratchBytes(width: 498), 16 << 20)
    }

    // MARK: The frieze, and firelight

    private func keptColours(_ picture: Pixels, _ cloth: Cloth, _ layout: Layout, picks: Int, firelight: Bool = false) -> Double {
        var kept = 0
        for pick in 0..<picks {
            for at in 0..<cloth.across {
                let x = layout == .hanging ? at : pick, y = layout == .hanging ? pick : at
                if nearest(picture.at(x * 5 + 2, y * 5 + 2), firelight: firelight) == cloth.color(pick: pick, at: at) { kept += 1 }
            }
        }
        return Double(kept) / Double(picks * cloth.across)
    }

    func testAFriezeIsDrawnPickByColumn() throws {
        let cloth = try theseus(.frieze)
        let picture = try Pixels(relief(.frieze).image(picks: 0..<64, cloth: cloth))
        XCTAssertEqual(picture.width, 320)
        XCTAssertEqual(picture.height, 890)
        XCTAssertGreaterThanOrEqual(keptColours(picture, cloth, .frieze, picks: 64), 0.97)
    }

    func testFriezeStretchIsTheSameWhereverItIsCut() throws {
        let cloth = try theseus(.frieze)
        let long = try Pixels(relief(.frieze).image(picks: 0..<128, cloth: cloth)), short = try Pixels(relief(.frieze).image(picks: 40..<104, cloth: cloth))
        for y in 0..<long.height {
            let a = (y * long.width + 200) * 4, b = y * short.width * 4
            assertAlike(long.bytes[a..<(a + 320 * 4)], short.bytes[b..<(b + 320 * 4)], within: 3)
        }
    }

    /// A block of glaze, 40 threads each way, alone on the ground.
    private func block(_ layout: Layout) throws -> Pixels {
        var cloth = Cloth(across: layout.across)
        for pick in 0..<100 { cloth.append(pick: (0..<layout.across).map { (30..<70).contains(pick) && (30..<70).contains($0) ? .glaze : .clay }) }
        return try Pixels(relief(layout).image(picks: 0..<100, cloth: cloth))
    }

    func testFloatsLieAlongThePick() throws {
        for layout in [Layout.hanging, .frieze] {
            let picture = try block(layout)
            var down = 0, across = 0
            for y in 200..<300 {
                for x in 200..<300 {
                    down += abs(picture.brightness(x, y + 1) - picture.brightness(x, y))
                    across += abs(picture.brightness(x + 1, y) - picture.brightness(x, y))
                }
            }
            XCTAssertEqual(down > across, layout == .hanging, "\(layout): \(down) down, \(across) across")
        }
    }

    func testLightComesFromTheUpperLeftEitherWay() throws {
        for layout in [Layout.hanging, .frieze] {
            let picture = try block(layout)
            func ground(_ xs: Range<Int>, _ ys: Range<Int>) -> Int { ys.flatMap { y in xs.map { picture.brightness($0, y) } }.reduce(0, +) / (xs.count * ys.count) }
            XCTAssertLessThan(ground(352..<357, 170..<330) + 15, ground(143..<148, 170..<330), "\(layout), right against left")
            XCTAssertLessThan(ground(170..<330, 352..<357) + 15, ground(170..<330, 143..<148), "\(layout), below against above")
        }
    }

    func testFirelightUsesItsOwnColours() throws {
        let cloth = try theseus()
        let picture = try Pixels(relief(firelight: true).image(picks: 0..<64, cloth: cloth))
        XCTAssertGreaterThanOrEqual(keptColours(picture, cloth, .hanging, picks: 64, firelight: true), 0.97)
    }

    /// For looking at: the pictures are kept with the test's result.
    func testPicturesToLookAt() throws {
        for pack in try Packs.all() {
            let story = try XCTUnwrap(pack.stories().first)
            for (layout, firelight) in [(Layout.hanging, false), (.frieze, false), (.hanging, true)] {
                let cloth = Weaver.weave(story: story, seed: 7, pack: pack, layout: layout).cloth
                let relief = relief(layout, palette: pack.style.palette, firelight: firelight)
                let picture = XCTAttachment(image: UIImage(cgImage: try XCTUnwrap(relief.image(picks: 152..<400, cloth: cloth))))
                picture.name = "relief-\(pack.id)-\(layout)\(firelight ? "-firelight" : "")"
                picture.lifetime = XCTAttachment.Lifetime.keepAlways
                add(picture)
            }
        }
    }
}
