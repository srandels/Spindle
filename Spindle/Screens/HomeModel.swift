import Foundation
import LoomKit

struct HomeEntry: Identifiable {
    /// "<pack>/<story>", or `HomeModel.loomID(_:isFirst:)`: two packs may each have a story of the same name.
    let id: String
    let pack: Pack
    let title: String
    let caption: String
    /// The line under the caption: where the story comes from. Empty for a loom.
    let source: String
    let kind: SessionKind

    /// The story's own id, which is what a kept cloth remembers; nil for a loom.
    var storyID: String? {
        if case .story(let story) = kind { return story.id }
        return nil
    }
}

/// One tradition's stories, in their order, and then its endless loom.
struct HomeGroup: Identifiable {
    let pack: Pack
    let entries: [HomeEntry]
    var id: String { pack.id }
}

enum HomeModel {
    static let loadFailureMessage = "The stories could not be opened. Close Spindle and open it again."
    static let sessionFailureMessage = "The loom could not be set up. Go back and try again."
    static let voiceLostMessage = "The voice has stopped. The loom weaves on."
    static let loomID = "loom"
    static let wordsPerMinute = 180.0

    static func caption(wordCount: Int) -> String {
        Spoken.minutes(max(Int((Double(wordCount) / wordsPerMinute).rounded()), 1))
    }

    /// Every pack in turn: its stories, and then its own endless loom. A story
    /// that cannot be read is left out. Nothing is woven here: see `HomePreviews`.
    static func entries(packs: [Pack]) -> [HomeEntry] {
        packs.enumerated().flatMap { place, pack in
            pack.stories().map { story in
                HomeEntry(id: "\(pack.id)/\(story.id)", pack: pack, title: story.title, caption: caption(wordCount: story.words.count),
                          source: story.source, kind: .story(story))
            } + [HomeEntry(id: loomID(pack, isFirst: place == 0), pack: pack, title: "The endless loom", caption: "Music, no story", source: "",
                           kind: .endlessLoom)]
        }
    }

    /// The first pack's loom keeps the name it had when it was the only one.
    private static func loomID(_ pack: Pack, isFirst: Bool) -> String {
        isFirst ? loomID : "\(pack.id)/\(loomID)"
    }

    /// The entries under their traditions, in the packs' order. `filter` is a pack's id, or "" for all of them.
    static func groups(from entries: [HomeEntry], packs: [Pack], filter: String) -> [HomeGroup] {
        let chosen = self.filter(remembered: filter, packs: packs)
        return packs.filter { chosen.isEmpty || $0.id == chosen }.compactMap { pack in
            let own = entries.filter { $0.pack.id == pack.id }
            return own.isEmpty ? nil : HomeGroup(pack: pack, entries: own)
        }
    }

    /// The choice the device remembers, or "" (all) if that tradition is no longer in the app.
    static func filter(remembered: String, packs: [Pack]) -> String {
        packs.contains { $0.id == remembered } ? remembered : ""
    }

    /// A tradition's name in the filter: "Greek" for "Greek myths". A name that ends otherwise is given whole.
    static func filterName(_ packName: String) -> String {
        for ending in [" myths", " tales", " stories", " legends"] where packName.hasSuffix(ending) {
            return String(packName.dropLast(ending.count))
        }
        return packName
    }

    /// For tonight's story, which stands apart from its tradition's group. The
    /// tradition is named only when there is more than one to tell apart.
    static func sourceLine(packName: String, source: String, packCount: Int) -> String {
        guard packCount > 1 else { return source }
        return source.isEmpty ? packName : "\(packName) · \(source)"
    }

    /// True when there is no story to tell, whether or not there are looms.
    static func storiesAreMissing(from entries: [HomeEntry]) -> Bool {
        entries.allSatisfy { $0.storyID == nil }
    }

    /// The story a kept cloth is of. Cloths are kept under the story's own id
    /// and the style's. Nil if this build has no such story in that style.
    static func entry(forStory storyID: String, styleID: String, in entries: [HomeEntry]) -> HomeEntry? {
        entries.first { $0.storyID == storyID && $0.pack.style.id == styleID }
    }

    /// The story put forward on this day (`Tonight.day`), and all the rest with
    /// the looms, in their usual order.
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
}
