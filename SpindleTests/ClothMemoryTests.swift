import XCTest
import SwiftUI
import LoomKit
@testable import Spindle

/// The most memory the app takes while a long cloth is drawn from end to end.
/// On a real phone only; see `ReliefTimingTests`. It uses nothing that older
/// versions of the app do not have, so that they can be measured with it too.
@MainActor
final class ClothMemoryTests: XCTestCase {
    @Observable final class Place {
        var lookBack: Double
        init(_ lookBack: Double) { self.lookBack = lookBack }
    }

    struct Scrolled: View {
        let cloth: Cloth
        let place: Place
        var body: some View {
            let end = Double(cloth.endPick)
            ClothView(state: ClothViewState(cloth: cloth, layout: .hanging, seed: 7, palette: greek.style.palette, wovenPicks: end, edgePick: end,
                                            lookBack: place.lookBack, showsGrowingEdge: false))
        }
    }

    private var footprint: Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count) }
        }
        return result == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : 0
    }

    func testScrolling() throws {
        #if targetEnvironment(simulator)
        throw XCTSkip("a simulator's memory says nothing about a phone's")
        #endif
        let cloth = Weaver.weave(story: try greek.story(id: "theseus"), seed: 7, pack: greek, layout: .hanging).cloth
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let place = Place(Double(cloth.endPick) - 500), window = UIWindow(windowScene: scene)
        RunLoop.main.run(until: Date().addingTimeInterval(1))
        let before = footprint
        window.rootViewController = UIHostingController(rootView: Scrolled(cloth: cloth, place: place).ignoresSafeArea())
        window.isHidden = false
        defer { window.isHidden = true }
        var most = 0.0, slowest = 0.0, slow = 0, frames = 0, last = CACurrentMediaTime()
        while place.lookBack > 0 {
            place.lookBack = max(place.lookBack - 6, 0)
            RunLoop.main.run(until: Date().addingTimeInterval(1.0 / 120))
            let now = CACurrentMediaTime()
            slowest = max(slowest, now - last)
            if now - last > 1.0 / 30 { slow += 1 }
            last = now
            frames += 1
            most = max(most, footprint)
        }
        print(String(format: "TIMING scrolling %d picks: %.0f MB before, %.0f MB at most; %d of %d frames over 33 ms, the slowest %.0f ms",
                     cloth.endPick, before, most, slow, frames, slowest * 1000))
    }
}
