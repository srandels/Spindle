import Foundation

/// One storytelling tradition: its look, its music, its cast, its stories and
/// their recordings. LoomKit knows what a pack is, and no pack by name.
public struct Pack: Sendable {
    /// Lowercase letters, digits and hyphens: `greek`.
    public let id: String
    /// As people see it: "Greek myths".
    public let name: String
    public let summary: String
    public let style: Style
    public let cast: any Cast
    /// The names the endless loom draws from.
    public let calmCast: [String]
    /// The folder that holds `Stories/` and, if any, `Details/` and `Narration/`.
    public let resources: URL
    /// How the music under its stories sounds.
    public let tuning: Tuning

    public init(id: String, name: String, summary: String, style: Style, cast: any Cast, calmCast: [String], resources: URL,
                tuning: Tuning = .dorian) {
        self.id = id
        self.name = name
        self.summary = summary
        self.style = style
        self.cast = cast
        self.calmCast = calmCast
        self.resources = resources
        self.tuning = tuning
    }

    private var storiesFolder: URL { resources.appendingPathComponent("Stories", isDirectory: true) }

    /// The names of the `.story` files in `Stories/`, without the ending,
    /// sorted. Whatever else is in the folder is ignored.
    public func storyIDs() -> [String] {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: storiesFolder.path)) ?? []
        return files.filter { $0.hasSuffix(".story") && !$0.hasPrefix(".") }.map { String($0.dropLast(".story".count)) }.sorted()
    }

    /// Throws `StoryError.missingResources` if there is no such story, and
    /// whatever is wrong with the script if there is.
    public func story(id: String) throws -> Story {
        let file = storiesFolder.appendingPathComponent("\(id).story")
        // Asked of the list, so that an id is only ever a file name, letter for letter.
        guard storyIDs().contains(id), let markup = try? String(contentsOf: file, encoding: .utf8) else { throw StoryError.missingResources }
        return try Story(id: id, markup: markup, cast: cast)
    }

    /// Every story that can be read, by its `order`, those without one last,
    /// and then by title. A broken one is left out and hides no other.
    public func stories() -> [Story] {
        storyIDs().compactMap { try? story(id: $0) }.sorted {
            ($0.order ?? Int.max, $0.title, $0.id) < ($1.order ?? Int.max, $1.title, $1.id)
        }
    }

    /// The stories with this tone, in their usual order.
    public func stories(tone: Tone) -> [Story] {
        stories().filter { $0.tones.contains(tone) }
    }

    /// The stories this character is in, whatever the letters' case, in their usual order.
    public func stories(featuring name: String) -> [Story] {
        stories().filter { $0.features(name) }
    }

    /// Everyone the stories are tagged with, once each, in order of first appearance.
    public func characters() -> [String] {
        var all: [String] = []
        for name in stories().flatMap(\.characters) where !all.contains(where: { $0.lowercased() == name.lowercased() }) {
            all.append(name)
        }
        return all
    }

    private var detailsFolder: URL { resources.appendingPathComponent("Details", isDirectory: true) }

    /// The names of the `.detail` files in `Details/`, without the ending, sorted.
    public func detailIDs() -> [String] {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: detailsFolder.path)) ?? []
        return files.filter { $0.hasSuffix(".detail") && !$0.hasPrefix(".") }.map { String($0.dropLast(".detail".count)) }.sorted()
    }

    /// Throws whatever is wrong with the file.
    public func detail(id: String) throws -> Detail {
        try Detail(id: id, text: String(contentsOf: detailsFolder.appendingPathComponent("\(id).detail"), encoding: .utf8))
    }

    /// Every hidden detail that can be read. A broken one is left out.
    public func details() -> [Detail] { detailIDs().compactMap { try? detail(id: $0) } }

    /// The story's recording, if `Narration/` has both its audio and its timings.
    public func recording(for id: String) -> Recording? {
        let folder = resources.appendingPathComponent("Narration", isDirectory: true)
        func present(_ name: String) -> URL? {
            let file = folder.appendingPathComponent(name)
            return FileManager.default.fileExists(atPath: file.path) ? file : nil
        }
        guard let audio = present("\(id).m4a"), let timings = present("\(id).timings.json") else { return nil }
        return Recording(audio: audio, timings: timings, credits: present("\(id).credits.json"))
    }

    /// Whether this can be the id of a pack or a story: lowercase letters a to
    /// z, digits and hyphens, and not empty.
    public static func isWellFormedID(_ id: String) -> Bool {
        !id.isEmpty && id.utf8.allSatisfy { (97...122).contains($0) || (48...57).contains($0) || $0 == 45 }
    }
}

/// The files of one recorded story.
public struct Recording: Equatable, Sendable {
    /// `<id>.m4a`
    public let audio: URL
    /// `<id>.timings.json`, as `WordTimings` reads it.
    public let timings: URL
    /// `<id>.credits.json`: who speaks, and under what licence.
    public let credits: URL?
}

public extension Weaver {
    /// Weaves in the pack's own style, with its own cast and, unless told of
    /// others, its own hidden details.
    init(seed: UInt64, pack: Pack, layout: Layout, story: Story?, details: [Detail]? = nil) {
        self.init(seed: seed, style: pack.style, cast: pack.cast, calmCast: pack.calmCast, layout: layout, story: story,
                  details: details ?? pack.details())
    }

    static func weave(story: Story, seed: UInt64, pack: Pack, layout: Layout, details: [Detail]? = nil) -> Weaver {
        weave(story: story, seed: seed, style: pack.style, cast: pack.cast, calmCast: pack.calmCast, layout: layout,
              details: details ?? pack.details())
    }
}
