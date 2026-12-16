import XCTest
import SwiftUI
import LoomKit
@testable import Spindle

/// What the shader does to a picture, read back from the screen.
@MainActor
final class ClothLightTests: XCTestCase {
    private struct Pixels {
        let width: Int, height: Int, bytes: [UInt8]
        func at(_ x: Int, _ y: Int) -> [Int] { (0..<3).map { Int(bytes[(y * width + x) * 4 + $0]) } }
        var brightest: Int { stride(from: 0, to: bytes.count, by: 4).map { Int(max(bytes[$0], bytes[$0 + 1], bytes[$0 + 2])) }.max() ?? 0 }
    }

    private let size = CGSize(width: 360, height: 600)

    private func shot<V: View>(_ view: V, after wait: TimeInterval = 0.15) throws -> Pixels { try shots(view, after: [wait])[0] }

    /// What is on screen after each of these waits, one following another.
    private func shots<V: View>(_ view: V, after waits: [TimeInterval]) throws -> [Pixels] {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        let host = UIHostingController(rootView: view.ignoresSafeArea())
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        window.layoutIfNeeded()
        return try waits.map { wait in
            RunLoop.main.run(until: Date().addingTimeInterval(wait))
            return try read(window)
        }
    }

    private func read(_ window: UIWindow) throws -> Pixels {
        let format = UIGraphicsImageRendererFormat()
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let cg = try XCTUnwrap(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        let context = try XCTUnwrap(CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                                              space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        context.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        return Pixels(width: cg.width, height: cg.height, bytes: bytes)
    }

    private func state(dim: Double = 0, woven: Double = 400) -> ClothViewState {
        var cloth = Cloth(across: Layout.hanging.across)
        for p in 0..<400 { cloth.append(pick: (0..<cloth.across).map { ($0 / 9 + p / 9) % 2 == 0 ? .glaze : .clay }) }
        return ClothViewState(cloth: cloth, layout: .hanging, seed: 5, palette: greek.style.palette, wovenPicks: woven, edgePick: woven,
                              dim: dim, showsGrowingEdge: woven < 400)
    }

    private func lit(_ colour: Color, life: ClothLife, woven: Double = 400) throws -> Pixels {
        let state = state(woven: woven)
        return try shot(colour.modifier(WeaveEffect(state: state, geometry: state.geometry(in: size), ripples: [], life: life)))
    }

    func testTheScreenIsBlackOnceAsleep() throws {
        XCTAssertGreaterThan(try shot(ClothView(state: state()), after: 1.2).brightest, 100, "there is something to see by day")
        XCTAssertEqual(try shot(ClothView(state: state(dim: 1)), after: 1.2).brightest, 0)
        XCTAssertEqual(try shot(ClothView(state: state(dim: 1, woven: 60)), after: 1.2).brightest, 0)
    }

    /// A cloth that opens waits in the dark until it can be shown as it will
    /// stay. One that has only been turned is there all along.
    func testATurnedClothIsNeverHidden() throws {
        func cloth(_ shot: Pixels) -> Int { stride(from: 0, to: shot.bytes.count, by: 4).filter { shot.bytes[$0] > 120 }.count }
        XCTAssertEqual(cloth(try shot(ClothView(state: state()), after: 0)), 0, "hidden as it opens")
        XCTAssertGreaterThan(cloth(try shot(ClothView(state: state(), opensHidden: false), after: 0)), Int(size.width * size.height) / 10)
    }

    func testLightRaisesNoPixelByMoreThanSixPercent() throws {
        for (colour, woven) in [(Color(hex: 0x1B1410), 400.0), (Color(hex: 0xC2622D), 400), (Color(hex: 0xE8D8BE), 400), (Color(hex: 0x120D0A), 60)] {
            let dark = try lit(colour, life: ClothLife(light: 0, swell: 0, phase: 0), woven: woven)
            let bright = try lit(colour, life: ClothLife(light: 1, swell: 0, phase: 0), woven: woven)
            let rises = zip(bright.bytes, dark.bytes).map { Int($0) - Int($1) }
            XCTAssertLessThanOrEqual(rises.max()!, 16)
            XCTAssertGreaterThanOrEqual(rises.max()!, 2, "but it can be seen")
            XCTAssertGreaterThanOrEqual(rises.min()!, 0, "and darkens nothing")
        }
    }

    func testLightComesBetweenTheThreads() throws {
        let ground = Color(hex: 0xC2622D)
        let dark = try lit(ground, life: ClothLife(light: 0, swell: 0, phase: 0))
        let bright = try lit(ground, life: ClothLife(light: 1, swell: 0, phase: 0))
        let y = dark.height / 2
        let rises = (dark.width / 3..<dark.width * 2 / 3).map { x in (y..<y + 12).map { bright.at(x, $0)[0] - dark.at(x, $0)[0] }.reduce(0, +) }
        XCTAssertGreaterThan(rises.max()!, rises.min()! * 2 + 4, "gaps are lit and the threads between them are not")
    }

    func testLightStaysOnTheThreadsAsTheClothIsDrawnAlong() throws {
        let scale = UIScreen.main.scale
        func frame(drawnBack pixels: Int) throws -> Pixels {
            var now = state()
            now.lookBack = Double(pixels) / Double(scale) / Double(now.geometry(in: size).threadSize)
            return try shot(Color(hex: 0x1B1410).modifier(WeaveEffect(state: now, geometry: now.geometry(in: size).aligned(to: scale), ripples: [],
                                                                     life: ClothLife(light: 1, swell: 0, phase: 0))))
        }
        let before = try frame(drawnBack: 0)
        for pixels in [1, 7] {
            let after = try frame(drawnBack: pixels)
            var most = 0
            for y in stride(from: 200, to: 1_000, by: 3) {
                for x in stride(from: 100, to: 900, by: 7) { most = max(most, abs(after.at(x, y + pixels)[0] - before.at(x, y)[0])) }
            }
            XCTAssertLessThanOrEqual(most, 2, "every gap is as bright wherever it lies on the screen")
        }
    }

    func testSwellNeverBaresTheEdge() throws {
        for step in 0..<8 {
            let seen = try lit(.white, life: ClothLife(light: 0, swell: 1.5, phase: Double(step) * .pi / 4))
            let edge = (0..<seen.width).flatMap { [seen.at($0, 0)[0], seen.at($0, seen.height - 1)[0]] }
                + (0..<seen.height).flatMap { [seen.at(0, $0)[0], seen.at(seen.width - 1, $0)[0]] }
            XCTAssertGreaterThan(edge.min()!, 235, "a dark sliver at phase \(step)")
        }
    }

    func testAFinishedTapestryMovesByItselfOnlyWhileTheAppIsOnScreen() throws {
        func twoMoments(_ phase: ScenePhase, keepsOwnTime: Bool = true) throws -> [Pixels] {
            try shots(ClothView(state: state(), keepsOwnTime: keepsOwnTime).environment(\.scenePhase, phase), after: [1.5, 2])
        }
        let seen = try twoMoments(.active)
        XCTAssertNotEqual(seen[0].bytes, seen[1].bytes)
        for phase in [ScenePhase.inactive, .background] {
            let away = try twoMoments(phase)
            XCTAssertEqual(away[0].bytes, away[1].bytes)
        }
        let given = try twoMoments(.active, keepsOwnTime: false)
        XCTAssertEqual(given[0].bytes, given[1].bytes, "elsewhere, time is only what the cloth is given")
    }

    func testSwellMovesTheCloth() throws {
        let view = state()
        func frame(_ phase: Double, swell: Double) throws -> Pixels {
            try shot(Canvas { context, size in
                for x in stride(from: 0, to: size.width, by: 8) { context.fill(Path(CGRect(x: x, y: 0, width: 4, height: size.height)), with: .color(.white)) }
            }.modifier(WeaveEffect(state: view, geometry: view.geometry(in: size), ripples: [], life: ClothLife(light: 0, swell: swell, phase: phase))))
        }
        XCTAssertNotEqual(try frame(1, swell: 1.2).bytes, try frame(4, swell: 1.2).bytes)
        XCTAssertEqual(try frame(1, swell: 0).bytes, try frame(4, swell: 0).bytes, "still is still")
    }
}
