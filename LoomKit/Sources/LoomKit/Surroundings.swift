import Foundation

/// The kind of place a scene is in, as far as its own people and things tell.
public enum Place: String, CaseIterable, Sendable {
    /// `sea` is open water and `shore` its edge. `open` is where nothing in
    /// the scene says what kind of place it is.
    case sea, shore, hall, town, field, wild, heights, heavens, underworld, open
}

/// Something that may turn up in a scene the story did not put it in.
public struct Guest: Equatable, Sendable {
    public let actor: ActorSpec
    /// Where it belongs. Empty means anywhere at all.
    public let places: Set<Place>
    /// How often it is chosen, against the others. A rare one has 1.
    public let weight: Int
    /// Whether it may come into a scene whose mood is dark.
    public let inTheDark: Bool

    public init(_ name: String, _ pose: String? = nil, holds: String? = nil, in places: Set<Place> = [], weight: Int = 10, inTheDark: Bool = false) {
        actor = ActorSpec(name: name, pose: pose, holds: holds)
        self.places = places
        self.weight = max(weight, 0)
        self.inTheDark = inTheDark
    }

    func belongs(in place: Place, mood: Mood) -> Bool {
        (mood != .dark || inTheDark) && (places.isEmpty || places.contains(place))
    }
}

/// What a tradition's world holds besides its stories: the things that may
/// wander into a scene, the creature that keeps a night company, and small
/// scenes for the endless loom. Empty, a cloth has only what its story names.
public struct Surroundings: Sendable {
    /// What tells where a scene is, the most telling first: a ship means the
    /// sea even if there is a column beside it.
    public let signs: [(place: Place, names: Set<String>)]
    public let guests: [Guest]
    /// Of these the night takes one, and it turns up in some of the scenes.
    public let companions: [Guest]
    /// Small scenes with no story, for the endless loom.
    public let vignettes: [[ActorSpec]]
    /// What must stay out of a story, by the story's id: an owl would say
    /// something in a tale about Athena that nobody meant.
    public let keptOut: [String: Set<String>]

    public init(signs: [(place: Place, names: Set<String>)] = [], guests: [Guest] = [], companions: [Guest] = [],
                vignettes: [[ActorSpec]] = [], keptOut: [String: Set<String>] = [:]) {
        self.signs = signs
        self.guests = guests
        self.companions = companions
        self.vignettes = vignettes
        self.keptOut = keptOut
    }

    public static let none = Surroundings()

    /// A tradition with no world around its stories has no nights either: its
    /// cloths are woven as they were before there were any.
    public var isEmpty: Bool { guests.isEmpty && companions.isEmpty && vignettes.isEmpty }

    public func place(of scene: SceneSpec) -> Place {
        let names = Set(scene.actors.map(\.name))
        return signs.first { !$0.names.isDisjoint(with: names) }?.place ?? .open
    }

    /// Whether two things could be seen side by side: they have a place in
    /// common, or one of them, such as the moon, goes with everything.
    func couldMeet(_ a: String, _ b: String) -> Bool {
        guard let here = homes(of: a), let there = homes(of: b) else { return true }
        return !here.isDisjoint(with: there)
    }

    /// The place a thing tells of, or those a guest belongs in. Nil is anywhere.
    private func homes(of name: String) -> Set<Place>? {
        if let place = signs.first(where: { $0.names.contains(name) })?.place { return [place] }
        let places = (guests + companions).first { $0.actor.name == name }?.places ?? []
        return places.isEmpty ? nil : places
    }

    /// The creature that keeps this night company.
    public func companion(on night: Night, story: String?) -> Guest? {
        let away = story.flatMap { keptOut[$0] } ?? []
        let able = companions.filter { !away.contains($0.actor.name) }
        let total = able.reduce(0) { $0 + $1.weight }
        guard total > 0 else { return nil }
        var at = night.choice(0xC0, of: total)
        for guest in able {
            if at < guest.weight { return guest }
            at -= guest.weight
        }
        return nil
    }

    /// Who may join scene `k`, in the order they should be tried, and how many
    /// at most. The composer lets in only those there is room for.
    func callers(at scene: SceneSpec, index k: Int, mood: Mood, story: String?, night: Night) -> (callers: [ActorSpec], most: Int) {
        guard let seed = night.seed, !scene.actors.isEmpty, !(guests.isEmpty && companions.isEmpty) else { return ([], 0) }
        var rng = SeededRandom(seed: hash2(k, 0x6E57, seed: seed))
        let place = place(of: scene)
        var away = story.flatMap { keptOut[$0] } ?? []
        away.formUnion(scene.actors.map(\.name))

        var callers: [ActorSpec] = []
        let comes = rng.int(in: 0...4) < 2
        if comes, let friend = companion(on: night, story: story), friend.belongs(in: place, mood: mood), !away.contains(friend.actor.name) {
            callers.append(friend.actor)
            away.insert(friend.actor.name)
        }
        var pool = guests.filter { $0.weight > 0 && $0.belongs(in: place, mood: mood) && !away.contains($0.actor.name) }
        while !pool.isEmpty, callers.count < 6 {
            var at = rng.int(in: 0...(pool.reduce(0) { $0 + $1.weight } - 1))
            let i = pool.firstIndex { guest in
                if at < guest.weight { return true }
                at -= guest.weight
                return false
            }!
            let name = pool[i].actor.name
            callers.append(pool[i].actor)
            pool.removeAll { $0.actor.name == name }
        }
        let most: Int
        switch mood {
        case .calm: most = rng.int(in: 1...2)
        case .wonder: most = rng.int(in: 1...3)
        case .storm: most = rng.int(in: 0...1)
        case .dark: most = 1
        }
        return (callers, most)
    }
}
