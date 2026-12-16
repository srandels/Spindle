import XCTest
import SwiftUI
import LoomKit
@testable import Spindle

/// How long raised thread takes to draw, and how much memory a cloth takes to
/// look through, on a real phone. Run by hand, in Release:
///
///     xcodebuild test -configuration Release ENABLE_TESTABILITY=YES -only-testing:SpindleTests/ReliefTimingTests ...
///
/// The numbers are printed in lines that begin with TIMING.
@MainActor
final class ReliefTimingTests: XCTestCase {
    override func setUpWithError() throws {
        #if targetEnvironment(simulator)
        throw XCTSkip("a simulator's speed says nothing about a phone's")
        #endif
    }

    private func woven(_ layout: LoomKit.Layout) throws -> Cloth {
        Weaver.weave(story: try greek.story(id: "theseus"), seed: 7, pack: greek, layout: layout).cloth
    }

    /// The view with the phone held the way this layout is hung.
    private func size(_ layout: LoomKit.Layout) -> CGSize {
        let screen = UIScreen.main.bounds.size, short = min(screen.width, screen.height), long = max(screen.width, screen.height)
        return layout == .hanging ? CGSize(width: short, height: long) : CGSize(width: long, height: short)
    }

    private func median(_ work: (Int) -> Void) -> Double {
        (0..<20).map { i in
            let start = CACurrentMediaTime()
            work(i)
            return (CACurrentMediaTime() - start) * 1000
        }.sorted()[10]
    }

    func testDrawing() throws {
        for layout in [LoomKit.Layout.hanging, .frieze] {
            let cloth = try woven(layout)
            let thread = ClothGeometry(layout: layout, viewSize: size(layout), edgePick: 500, lookBack: 0).threadSize * UIScreen.main.scale
            let relief = Relief(layout: layout, seed: 7, palette: greek.style.palette, firelight: false, pixelsPerThread: thread)
            let tile = median { i in _ = relief.image(picks: (i * 64)..<(i * 64 + 64), cloth: cloth) }
            let pick = median { i in _ = relief.image(picks: (200 + i)..<(201 + i), cloth: cloth) }
            let four = median { i in _ = relief.image(picks: (200 + i * 4)..<(204 + i * 4), cloth: cloth) }
            print(String(format: "TIMING %@, %.2f pixels a thread: a tile %.1f ms, one pick %.1f ms, four picks %.1f ms", layout.rawValue, thread, tile, pick, four))
        }
    }

    func testGivingAPicture() throws {
        let cloth = try woven(.hanging), start = CACurrentMediaTime()
        let image = try XCTUnwrap(ClothPicture.make(cloth: cloth, layout: .hanging, seed: 7, palette: greek.style.palette, firelight: false))
        let drawn = CACurrentMediaTime(), data = try XCTUnwrap(ClothImage.jpeg(image, quality: 0.9)), end = CACurrentMediaTime()
        print(String(format: "TIMING a picture to give, %d by %d: drawn in %.1f s, packed in %.1f s, %.1f MB",
                     image.width, image.height, drawn - start, end - drawn, Double(data.count) / 1_000_000))
    }
}
