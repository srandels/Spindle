import Foundation
import LoomKit

struct HomeEntry: Identifiable {
    let id: String
    let title: String
    let caption: String
    /// Where the story comes from; empty for the loom.
    let source: String
    let kind: SessionKind
    /// The first three registers as the loom would weave them, for the row's picture.
    let preview: ClothViewState
}

enum HomeModel {
    static let previewSeed: UInt64 = 0x7ED
    static let loomID = "loom"
    static let wordsPerMinute = 130.0

    static func caption(wordCount: Int) -> String {
        Spoken.minutes(max(Int((Double(wordCount) / wordsPerMinute).rounded()), 1))
    }

    static func entries(style: Style) throws -> [HomeEntry] {
        var entries: [HomeEntry] = []
        for id in Story.bundledIDs {
            let story = try Story.bundled(id: id)
            var weaver = Weaver(seed: previewSeed, style: style, layout: .hanging, story: story)
            if story.scenes.count >= 3 {
                let third = story.scenes[2]
                weaver.advance(throughWord: third.firstWord + third.wordCount - 1)
            } else {
                weaver.advance(throughWord: story.words.count - 1)
            }
            entries.append(HomeEntry(id: id, title: story.title, caption: caption(wordCount: story.words.count),
                                     source: story.source, kind: .story(story), preview: preview(weaver)))
        }
        var loom = Weaver(seed: previewSeed, style: style, layout: .hanging, story: nil)
        for _ in 0..<(3 * Layout.hanging.picksPerScene) { loom.tick() }
        entries.append(HomeEntry(id: loomID, title: "The endless loom", caption: "Music, no story", source: "",
                                 kind: .endlessLoom, preview: preview(loom)))
        return entries
    }

    private static func preview(_ weaver: Weaver) -> ClothViewState {
        let end = Double(weaver.cloth.endPick)
        return ClothViewState(cloth: weaver.cloth, scenes: weaver.scenes, layout: weaver.layout, seed: previewSeed,
                              wovenPicks: end, edgePick: end, showsGrowingEdge: false)
    }
}
