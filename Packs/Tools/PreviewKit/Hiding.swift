import LoomKit

/// Finds a hidden detail in a cloth, by weaving the same cloth without it.
public enum Hiding {
    public struct Found {
        public let story: String?
        /// The scenes it is in, one for each of its charts, and how each
        /// looks, with the border before it or the gap after it.
        public let scenes: [Int]
        public let pictures: [Panel]
    }

    /// Looks in the endless loom, and then in one story after another. Nil if
    /// it finds room in none of them, or not for every chart it has.
    public static func find(_ detail: Detail, in pack: Pack, layout: Layout, seed: UInt64) -> Found? {
        let stories = pack.stories()
        let turn = stories.isEmpty ? 0 : Int(seed % UInt64(stories.count))
        for story in [nil] + (stories[turn...] + stories[..<turn]).map(Optional.some) {
            func weave(_ details: [Detail]) -> Weaver {
                var weaver = Weaver(seed: seed, pack: pack, layout: layout, story: story, details: details)
                for _ in 0..<((story?.scenes.count ?? 16) * layout.picksPerScene) { weaver.tick() }
                return weaver
            }
            let plain = weave([]), with = weave([detail.everyNight()]), per = layout.picksPerScene
            let scenes = (0..<(with.cloth.endPick / per)).filter { k in
                (k * per..<(k + 1) * per).contains { p in (0..<layout.across).contains { plain.cloth.color(pick: p, at: $0) != with.cloth.color(pick: p, at: $0) } }
            }
            guard scenes.count == detail.charts.count else { continue }
            let pictures = scenes.map { scene -> Panel in
                var picture = layout == .hanging ? Panel(width: layout.across, height: per, fill: .clay) : Panel(width: per, height: layout.across, fill: .clay)
                for p in 0..<per {
                    for a in 0..<layout.across {
                        let thread = with.cloth.color(pick: scene * per + p, at: a)
                        if layout == .hanging { picture[a, p] = thread } else { picture[p, a] = thread }
                    }
                }
                return picture
            }
            return Found(story: story?.id, scenes: scenes, pictures: pictures)
        }
        return nil
    }
}
