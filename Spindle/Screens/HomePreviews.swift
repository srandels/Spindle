import CoreGraphics
import Foundation
import LoomKit
import Observation

/// Home's small pictures. Each is woven when its row is first seen, away from
/// the main thread, and then kept for as long as the app is open.
@MainActor
@Observable
final class HomePreviews {
    /// Chosen by eye: at this seed every story's first three scenes, and the looms', sit clear of each other.
    /// See them with `loom-preview story <id|loom> hanging out.png --seed 42`.
    nonisolated static let seed: UInt64 = 42
    nonisolated static let registers = 3
    /// Width over height of a row's picture, known before it is woven so that the row can keep its place.
    nonisolated static let aspect = CGFloat(Layout.hanging.across) / CGFloat(registers * Layout.hanging.picksPerScene)
    /// The same for the strip under a tradition's name.
    nonisolated static let stripAspect = CGFloat(Layout.hanging.across) / CGFloat(Stretch.crossingSize(.hanging).height)

    private var pictures: [String: CGImage] = [:]
    private var strips: [String: CGImage] = [:]
    @ObservationIgnored private var weaving: [String: Task<CGImage?, Never>] = [:]
    @ObservationIgnored private let weave: @Sendable (HomeEntry) -> ClothViewState

    nonisolated init(weave: @escaping @Sendable (HomeEntry) -> ClothViewState = { HomePreviews.weave($0) }) {
        self.weave = weave
    }

    /// Nil until it has been woven.
    func picture(for entry: HomeEntry) -> CGImage? { pictures[entry.id] }

    func strip(for pack: Pack) -> CGImage? { strips[pack.id] }

    /// Returns once the entry has its picture. Asking again weaves nothing.
    func prepare(_ entry: HomeEntry) async {
        guard pictures[entry.id] == nil else { return }
        let weave = weave
        pictures[entry.id] = await once("picture \(entry.id)") { weave(entry) }
    }

    func prepareStrip(for pack: Pack) async {
        guard strips[pack.id] == nil else { return }
        strips[pack.id] = await once("strip \(pack.id)") { HomePreviews.weaveStrip(pack) }
    }

    /// Whoever asks while something is on the loom waits for that one.
    private func once(_ key: String, _ weave: @escaping @Sendable () -> ClothViewState) async -> CGImage? {
        if let begun = weaving[key] { return await begun.value }
        let task = Task.detached(priority: .userInitiated) {
            let state = weave()
            return ClothImage.make(cloth: state.cloth, layout: state.layout, palette: state.palette)
        }
        weaving[key] = task
        let image = await task.value
        weaving[key] = nil
        return image
    }

    /// The first three registers as the loom would weave them.
    nonisolated static func weave(_ entry: HomeEntry) -> ClothViewState {
        var story: Story?
        if case .story(let told) = entry.kind { story = told }
        var weaver = Weaver(seed: seed, pack: entry.pack, layout: .hanging, story: story)
        // A story with fewer scenes stops at its end.
        for _ in 0..<(registers * Layout.hanging.picksPerScene) { weaver.tick() }
        return still(weaver.cloth, scenes: weaver.scenes, pack: entry.pack)
    }

    /// The crossing between the first two scenes of the pack's endless loom, and nothing else.
    nonisolated static func weaveStrip(_ pack: Pack) -> ClothViewState {
        var weaver = Weaver(seed: seed, pack: pack, layout: .hanging, story: nil)
        let start = Layout.hanging.picksPerScene
        for _ in 0..<(start + Stretch.crossingSize(.hanging).height) { weaver.tick() }
        var cloth = weaver.cloth
        cloth.dropPicks(before: start)
        return still(cloth, scenes: [], pack: pack)
    }

    nonisolated private static func still(_ cloth: Cloth, scenes: [WovenScene], pack: Pack) -> ClothViewState {
        let end = Double(cloth.endPick)
        return ClothViewState(cloth: cloth, scenes: scenes, layout: .hanging, seed: seed, palette: pack.style.palette,
                              wovenPicks: end, edgePick: end, showsGrowingEdge: false)
    }
}
