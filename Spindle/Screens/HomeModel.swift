import Foundation
import LoomKit

struct HomeEntry: Identifiable {
    /// "<pack>/<story>", or `HomeModel.loomID`: two packs may each have a story of the same name.
    let id: String
    let pack: Pack
    let title: String
    let caption: String
    /// The line under the caption: where the story comes from. Empty for the loom.
    let source: String
    let kind: SessionKind
    /// The first three registers as the loom would weave them, for the row's picture.
    let preview: ClothViewState

    /// The story's own id, which is what a kept cloth remembers; nil for the loom.
    var storyID: String? {
        if case .story(let story) = kind { return story.id }
        return nil
    }
}

enum HomeModel {
    /// Chosen by eye: at this seed every story's first three scenes, and the loom's, sit clear of each other.
    /// See them with `loom-preview story <id|loom> hanging out.png --seed 42`.
    static let previewSeed: UInt64 = 42
    static let loadFailureMessage = "The stories could not be opened. Close Spindle and open it again."
    static let sessionFailureMessage = "The loom could not be set up. Go back and try again."
    static let voiceLostMessage = "The voice has stopped. The loom weaves on."
    static let loomID = "loom"
    static let wordsPerMinute = 180.0

    static func caption(wordCount: Int) -> String {
        Spoken.minutes(max(Int((Double(wordCount) / wordsPerMinute).rounded()), 1))
    }

    /// Every story of every pack, in the packs' order, and then the loom, which
    /// is the first pack's. A story that cannot be read is left out.
    static func entries(packs: [Pack]) -> [HomeEntry] {
        guard let first = packs.first else { return [] }
        var entries: [HomeEntry] = []
        for pack in packs {
            for story in pack.stories() {
                var weaver = Weaver(seed: previewSeed, pack: pack, layout: .hanging, story: story)
                if story.scenes.count >= 3 {
                    let third = story.scenes[2]
                    weaver.advance(throughWord: third.firstWord + third.wordCount - 1)
                } else {
                    weaver.advance(throughWord: story.words.count - 1)
                }
                entries.append(HomeEntry(id: "\(pack.id)/\(story.id)", pack: pack, title: story.title, caption: caption(wordCount: story.words.count),
                                         source: sourceLine(packName: pack.name, source: story.source, packCount: packs.count),
                                         kind: .story(story), preview: preview(weaver, pack)))
            }
        }
        var loom = Weaver(seed: previewSeed, pack: first, layout: .hanging, story: nil)
        for _ in 0..<(3 * Layout.hanging.picksPerScene) { loom.tick() }
        entries.append(HomeEntry(id: loomID, pack: first, title: "The endless loom", caption: "Music, no story", source: "",
                                 kind: .endlessLoom, preview: preview(loom, first)))
        return entries
    }

    /// The tradition is named only when there is more than one to tell apart.
    static func sourceLine(packName: String, source: String, packCount: Int) -> String {
        guard packCount > 1 else { return source }
        return source.isEmpty ? packName : "\(packName) · \(source)"
    }

    /// True when there is no story to tell, whether or not there is a loom.
    static func storiesAreMissing(from entries: [HomeEntry]) -> Bool {
        entries.allSatisfy { $0.storyID == nil }
    }

    /// The story a kept cloth is of. Cloths are kept under the story's own id
    /// and the style's. Nil if this build has no such story in that style.
    static func entry(forStory storyID: String, styleID: String, in entries: [HomeEntry]) -> HomeEntry? {
        entries.first { $0.storyID == storyID && $0.pack.style.id == styleID }
    }

    /// The story put forward on this day (`Tonight.day`), and all the rest with
    /// the loom, in their usual order.
    static func tonight(from entries: [HomeEntry], day: Int) -> (tonight: HomeEntry?, others: [HomeEntry]) {
        let chosen = Tonight.pick(from: entries.filter { $0.storyID != nil }.map(\.id), day: day)
        return (entries.first { $0.id == chosen }, entries.filter { $0.id != chosen })
    }

    /// The first unfinished cloth whose story is still in the app.
    static func toCarryOn(from newestFirst: [SavedTapestry], in entries: [HomeEntry]) -> (entry: HomeEntry, saved: SavedTapestry)? {
        for saved in newestFirst where !saved.isFinished {
            if let entry = entry(forStory: saved.storyID, styleID: saved.styleID, in: entries) { return (entry, saved) }
        }
        return nil
    }

    private static func preview(_ weaver: Weaver, _ pack: Pack) -> ClothViewState {
        let end = Double(weaver.cloth.endPick)
        return ClothViewState(cloth: weaver.cloth, scenes: weaver.scenes, layout: weaver.layout, seed: previewSeed, palette: pack.style.palette,
                              wovenPicks: end, edgePick: end, showsGrowingEdge: false)
    }
}
