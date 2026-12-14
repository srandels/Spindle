import Foundation

public enum StoryError: Error, Equatable {
    /// The script has no `title:` line.
    case missingTitle
    /// The script has nothing to narrate.
    case noWords
    /// No bundled story has that id.
    case missingResources
}

/// What a story feels like, for finding one to suit a night. Not shown yet.
public enum Tone: String, CaseIterable, Sendable {
    case calm, fun, dramatic, tender, bittersweet, wondrous
}

/// A retelling: the words to be spoken, and the scenes to weave as they are.
///
/// A script starts with `title:` and optional `source:`, `narrator:`,
/// `tones:`, `characters:` and `order:` lines, a blank line, then prose. Marks in
/// double square brackets shape the weaving and are never spoken:
/// `[[scene: theseus stride sword | labyrinth]]` and `[[mood:storm]]`.
public struct Story: Equatable, Sendable {
    public let id: String
    public let title: String
    public let source: String
    public let words: [String]
    /// The prose alone, paragraphs separated by a blank line.
    public let narrationText: String
    /// Contiguous, covering every word.
    public let scenes: [SceneSpec]
    /// By the index of the first word the mood applies to.
    public let moods: [Int: Mood]
    /// How the narrator should speak, by the index of the word the direction
    /// comes before: `[[voice: softly]]`. Never shown and never woven.
    public let voiceDirections: [Int: [String]]
    /// Who speaks, by the index of the first word they say: `narrator: man`
    /// in the header for the one who begins, `[[narrator: woman]]` for each
    /// change. Only the recording tools read it; the weaving does not.
    public let narrators: [Int: String]
    /// One to three, from the header's `tones: calm, tender`.
    public let tones: [Tone]
    /// Who the story is about, by the name it gives them, from the header's
    /// `characters: Theseus, Ariadne`. The most important first.
    public let characters: [String]
    /// Where the story comes among its tradition's, from the header's
    /// `order: 3`. Those without one come last.
    public let order: Int?

    /// Whether the story is tagged with this character, whatever the letters' case.
    public func features(_ name: String) -> Bool {
        let wanted = name.trimmingCharacters(in: .whitespaces).lowercased()
        return characters.contains { $0.lowercased() == wanted }
    }

    /// The prose with each direction in single square brackets before its
    /// word, as a voice that understands such tags wants it.
    public var directedText: String {
        var out = ""
        var index = 0
        for (p, paragraph) in narrationText.components(separatedBy: "\n\n").enumerated() {
            if p > 0 { out += "\n\n" }
            for (w, word) in paragraph.split(separator: " ").enumerated() {
                if w > 0 { out += " " }
                for direction in voiceDirections[index] ?? [] { out += "[\(direction)] " }
                out += word
                index += 1
            }
        }
        return out
    }
    /// Problems in the script that were worked around.
    public let warnings: [String]

    public static let bundledIDs = ["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche",
                                    "orpheus", "orpheus-sirens"]

    /// The bundled stories with this tone, in their usual order.
    public static func bundledIDs(tone: Tone) throws -> [String] {
        try bundledIDs.filter { try bundled(id: $0).tones.contains(tone) }
    }

    /// The bundled stories this character is in, in their usual order.
    public static func bundledIDs(featuring name: String) throws -> [String] {
        try bundledIDs.filter { try bundled(id: $0).features(name) }
    }

    /// Everyone the bundled stories are tagged with, once each, in order of first appearance.
    public static func bundledCharacters() throws -> [String] {
        var all: [String] = []
        for id in bundledIDs {
            for name in try bundled(id: id).characters where !all.contains(where: { $0.lowercased() == name.lowercased() }) {
                all.append(name)
            }
        }
        return all
    }

    public static func bundled(id: String) throws -> Story {
        guard let folder = LoomResources.url(for: "Stories") else { throw StoryError.missingResources }
        let file = folder.appendingPathComponent("\(id).story")
        guard let markup = try? String(contentsOf: file, encoding: .utf8) else { throw StoryError.missingResources }
        return try Story(id: id, markup: markup, cast: GreekCast())
    }

    /// The word before the colon in a line shaped like a header line
    /// (`orders: 3`), or nil for anything else: prose, or a mark.
    private static func headerWord(_ line: String) -> String? {
        guard let colon = line.firstIndex(of: ":") else { return nil }
        let word = line[..<colon].trimmingCharacters(in: .whitespaces)
        let shaped = !word.isEmpty && word.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
        return shaped ? word : nil
    }

    public init(id: String, markup: String, cast: any Cast) throws {
        var lines = markup.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        var title: String?
        var source = ""
        var firstNarrator: String?
        var tones: [Tone] = []
        var characters: [String] = []
        var order: Int?
        var headerWarnings: [String] = []
        func list(_ text: Substring) -> [String] {
            text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        // Header: lines up to the first blank one.
        while let line = lines.first {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { lines.removeFirst(); break }
            if trimmed.hasPrefix("title:") {
                title = String(trimmed.dropFirst(6)).trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("source:") {
                source = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("narrator:") {
                firstNarrator = String(trimmed.dropFirst(9)).trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("tones:") {
                for name in list(trimmed.dropFirst(6)) {
                    if let tone = Tone(rawValue: name.lowercased()) {
                        if !tones.contains(tone) { tones.append(tone) }
                    } else {
                        headerWarnings.append("Unknown tone \"\(name)\"")
                    }
                }
            } else if trimmed.hasPrefix("characters:") {
                for name in list(trimmed.dropFirst(11)) where !characters.contains(name) { characters.append(name) }
            } else if trimmed.hasPrefix("order:") {
                let value = trimmed.dropFirst(6).trimmingCharacters(in: .whitespaces)
                order = Int(value)
                if order == nil { headerWarnings.append("Unreadable order \"\(value)\"") }
            } else if Story.headerWord(trimmed) != nil {
                // A mistyped line must be reported, never read aloud.
                headerWarnings.append("Unknown header line \"\(trimmed)\"")
            } else {
                break
            }
            lines.removeFirst()
        }
        guard let title, !title.isEmpty else { throw StoryError.missingTitle }

        var words: [String] = []
        var paragraphs: [[String]] = [[]]
        var warnings: [String] = headerWarnings
        var moods: [Int: Mood] = [:]
        var pendingMood: Mood?
        var voiceDirections: [Int: [String]] = [:]
        var narrators: [Int: String] = [:]
        if let firstNarrator, !firstNarrator.isEmpty, firstNarrator.allSatisfy(\.isLetter) { narrators[0] = firstNarrator }
        var scenes: [SceneSpec] = []
        var openActors: [ActorSpec] = []
        var openStart = 0
        var openIsMark = false

        func closeScene() {
            let count = words.count - openStart
            if count > 0 {
                scenes.append(SceneSpec(actors: openActors, firstWord: openStart, wordCount: count))
            } else if openIsMark {
                warnings.append("A scene mark with no words after it was dropped (\(openActors.map(\.name).joined(separator: ", ")))")
            }
        }

        func take(_ text: Substring) {
            for word in text.split(whereSeparator: { $0 == " " || $0 == "\t" }) {
                if let mood = pendingMood {
                    moods[words.count] = mood
                    pendingMood = nil
                }
                words.append(String(word))
                paragraphs[paragraphs.count - 1].append(String(word))
            }
        }

        func mark(_ raw: Substring) {
            let body = raw.trimmingCharacters(in: .whitespaces)
            guard let colon = body.firstIndex(of: ":") else {
                warnings.append("Unreadable mark [[\(body)]]")
                return
            }
            let kind = body[..<colon].trimmingCharacters(in: .whitespaces)
            let value = body[body.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            switch kind {
            case "mood":
                if let mood = Mood(rawValue: value) { pendingMood = mood } else { warnings.append("Unknown mood \"\(value)\"") }
            case "voice":
                let allowed = value.allSatisfy { $0.isLetter || $0 == " " }
                if value.isEmpty || !allowed {
                    warnings.append("Unreadable voice direction \"\(value)\"")
                } else {
                    voiceDirections[words.count, default: []].append(value)
                }
            case "narrator":
                if value.isEmpty || !value.allSatisfy(\.isLetter) {
                    warnings.append("Unreadable narrator \"\(value)\"")
                } else {
                    narrators[words.count] = value
                }
            case "scene":
                var actors: [ActorSpec] = []
                for part in value.split(separator: "|") {
                    let bits = part.split(separator: " ").map(String.init)
                    guard let name = bits.first else { continue }
                    guard let entry = cast.entry(name) else {
                        warnings.append("Nobody called \"\(name)\" is in the cast")
                        continue
                    }
                    var pose: String?
                    var holds: String?
                    if bits.count > 1 {
                        if entry.poses.contains(bits[1]) { pose = bits[1] } else { warnings.append("\(name) has no pose \"\(bits[1])\"") }
                    }
                    if bits.count > 2 {
                        if entry.canHold, cast.heldNames.contains(bits[2]) { holds = bits[2] } else { warnings.append("\(name) cannot hold \"\(bits[2])\"") }
                    }
                    actors.append(ActorSpec(name: name, pose: pose, holds: holds))
                }
                closeScene()
                openActors = actors
                openStart = words.count
                openIsMark = true
            default:
                warnings.append("Unknown mark [[\(body)]]")
            }
        }

        for line in lines {
            if line.trimmingCharacters(in: .whitespaces).isEmpty {
                if !paragraphs[paragraphs.count - 1].isEmpty { paragraphs.append([]) }
                continue
            }
            var rest = Substring(line)
            while let open = rest.range(of: "[[") {
                take(rest[..<open.lowerBound])
                let after = rest[open.upperBound...]
                if let close = after.range(of: "]]") {
                    mark(after[..<close.lowerBound])
                    rest = after[close.upperBound...]
                } else {
                    warnings.append("A mark was never closed: [[\(after)")
                    rest = ""
                }
            }
            take(rest)
        }
        closeScene()
        guard !words.isEmpty else { throw StoryError.noWords }

        self.id = id
        self.title = title
        self.source = source
        self.words = words
        self.narrationText = paragraphs.filter { !$0.isEmpty }.map { $0.joined(separator: " ") }.joined(separator: "\n\n")
        self.scenes = scenes
        self.moods = moods
        self.voiceDirections = voiceDirections.filter { $0.key < words.count }
        self.narrators = narrators.filter { $0.key < words.count }
        self.tones = tones
        self.characters = characters
        self.order = order
        self.warnings = warnings
    }
}
