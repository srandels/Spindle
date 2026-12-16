import Foundation

/// A scene as it lies in the cloth.
public struct WovenScene: Equatable, Codable, Sendable {
    public let index: Int
    /// Including its border (hanging) or gap (frieze).
    public let picks: Range<Int>
    public let firstWord: Int
    public let wordCount: Int
    /// In cloth coordinates as the cloth is looked at: for a hanging cloth x
    /// is the thread across and y the pick; for a frieze x is the pick and y
    /// the thread across.
    public let regions: [Region]

    public init(index: Int, picks: Range<Int>, firstWord: Int, wordCount: Int, regions: [Region]) {
        self.index = index
        self.picks = picks
        self.firstWord = firstWord
        self.wordCount = wordCount
        self.regions = regions
    }
}

/// Weaves a cloth pick by pick: a story's scenes in step with its words, or
/// an endless cloth of its own invention. The same seed, style, cast,
/// layout and story always give the same cloth.
public struct Weaver: Sendable {
    public let layout: Layout
    public private(set) var cloth: Cloth
    /// Scenes begun so far (and still held, when `maxPicks` is set).
    public private(set) var scenes: [WovenScene] = []
    public private(set) var mood: Mood = .calm
    /// When set, only this many picks are kept; older cloth is let go.
    public var maxPicks: Int?

    private let seed: UInt64
    private let style: Style
    private let cast: any Cast
    /// The names the endless loom draws from. With none it weaves only ornament.
    private let calmCast: [String]
    private let story: Story?
    private var current: ComposedScene?
    private var currentIndex = -1
    /// What the style's dressing asked for in the current stretch.
    private var stretch: Stretch?
    private var crossing: Panel?
    private var previousMood: Mood = .calm
    private var threadIn: Int
    private var threadCarry: Int
    private var moodHolds = 0
    private var endless = false
    private var moodRandom: SeededRandom
    private let night: Night
    /// The endless loom's small scenes still to come, in tonight's order.
    private var vignettes: [[ActorSpec]] = []
    private var vignetteRounds = 0
    private let details: [Detail]
    private var hidden: [HiddenDetail]
    private var patch: BorderPatch?

    public init(seed: UInt64, style: Style, cast: any Cast, calmCast: [String], layout: Layout, story: Story?, details: [Detail] = []) {
        self.seed = seed
        self.style = style
        self.cast = cast
        self.calmCast = calmCast
        self.layout = layout
        self.story = story
        cloth = Cloth(across: layout.across)
        var first = SeededRandom(seed: hash2(0, 0x7EAD, seed: seed))
        threadIn = layout == .hanging ? 16 + 2 * first.int(in: 0...95) : 8 + 2 * first.int(in: 0...53)
        threadCarry = threadIn
        moodRandom = SeededRandom(seed: hash2(0, 0x300D, seed: seed))
        self.details = details
        hidden = Detail.tonight(of: details, seed: seed, story: story).map { HiddenDetail($0, seed: seed, scenes: story?.scenes.count ?? 12) }
        night = cast.surroundings.isEmpty ? .plain : Night(seed: seed)
    }

    /// The scene that carries the one kept mistake.
    public var mistakeScene: Int {
        let count = story?.scenes.count ?? 12
        return Int(hash2(0, 0x15EE, seed: seed) % UInt64(max(count, 1)))
    }

    private var totalPicks: Int? { story.map { $0.scenes.count * layout.picksPerScene } }

    /// How much cloth should exist once word `index` has been spoken. A scene
    /// is finished exactly as its last word is.
    public func targetPick(throughWord index: Int) -> Int {
        guard let story, index >= 0 else { return 0 }
        let per = layout.picksPerScene
        for (k, scene) in story.scenes.enumerated() where index < scene.firstWord + scene.wordCount {
            return k * per + per * (index - scene.firstWord + 1) / max(scene.wordCount, 1)
        }
        return story.scenes.count * per
    }

    /// Weaves up to where word `index` calls for. Never unweaves.
    public mutating func advance(throughWord index: Int) {
        let target = targetPick(throughWord: index)
        while cloth.endPick < target { weavePick() }
    }

    /// Weaves one pick. For a story this stops at the story's end.
    public mutating func tick() {
        if let totalPicks, !endless, cloth.endPick >= totalPicks { return }
        weavePick()
    }

    /// After a story's last scene, `tick()` goes on weaving as the endless
    /// loom does, on the same cloth and with the same thread.
    public mutating func carryOnEndlessly() {
        endless = true
    }

    /// The same tapestry laid the other way: the same story, figures and seed,
    /// woven just as far. A hanging becomes a frieze, or a frieze a hanging.
    public func turned(to other: Layout) -> Weaver {
        guard other != layout else { return self }
        var turned = Weaver(seed: seed, style: style, cast: cast, calmCast: calmCast, layout: other, story: story, details: details)
        turned.maxPicks = maxPicks.map { $0 * other.picksPerScene / layout.picksPerScene }
        turned.endless = endless
        turned.catchUp(with: self)
        return turned
    }

    /// Weaves on until this cloth is as far along as `other`, scene for scene.
    public mutating func catchUp(with other: Weaver) {
        let target = other.cloth.endPick * layout.picksPerScene / other.layout.picksPerScene
        while cloth.endPick < target { weavePick() }
    }

    /// Takes up a cloth begun at another sitting, to weave on from where it
    /// stops. The threads already woven stay exactly as they were saved, even
    /// if the figures have been redrawn since. False if it does not belong here.
    public mutating func takeUp(_ saved: Cloth, scenes savedScenes: [WovenScene]) -> Bool {
        guard cloth.endPick == 0, saved.across == layout.across, saved.firstPick == 0,
              saved.endPick <= totalPicks ?? Int.max else { return false }
        while cloth.endPick < saved.endPick { weavePick() }
        cloth = saved
        if savedScenes.count == scenes.count { scenes = savedScenes }
        return true
    }

    public static func weave(story: Story, seed: UInt64, style: Style, cast: any Cast, calmCast: [String], layout: Layout,
                             details: [Detail] = []) -> Weaver {
        var weaver = Weaver(seed: seed, style: style, cast: cast, calmCast: calmCast, layout: layout, story: story, details: details)
        weaver.advance(throughWord: story.words.count - 1)
        return weaver
    }

    // MARK: Scenes

    private func mood(forStoryScene k: Int, in story: Story) -> Mood {
        let first = story.scenes[k].firstWord
        var best: (Int, Mood)?
        for (word, mood) in story.moods where word <= first {
            if best == nil || word > best!.0 { best = (word, mood) }
        }
        return best?.1 ?? .calm
    }

    /// Each small scene comes once before any comes again.
    private mutating func nextVignette() -> [ActorSpec] {
        if vignettes.isEmpty {
            vignettes = cast.surroundings.vignettes
            var r = SeededRandom(seed: hash2(vignetteRounds, 0x716F, seed: seed))
            for i in stride(from: vignettes.count - 1, to: 0, by: -1) { vignettes.swapAt(i, r.int(in: 0...i)) }
            vignetteRounds += 1
        }
        return vignettes.removeLast()
    }

    private mutating func begin(scene k: Int) {
        let spec: SceneSpec
        if let story, k < story.scenes.count {
            spec = story.scenes[k]
            mood = mood(forStoryScene: k, in: story)
        } else {
            var r = SeededRandom(seed: hash2(k, 0xE0D, seed: seed))
            var actors: [ActorSpec] = []
            // With small scenes to weave, about half the registers are one.
            let wantsVignette = !cast.surroundings.vignettes.isEmpty && hash2(k, 0x716E, seed: seed) % 100 < 55
            if wantsVignette {
                actors = nextVignette()
            } else if r.int(in: 0...2) == 2, !calmCast.isEmpty {
                let count = r.int(in: 1...2)
                for _ in 0..<count {
                    let name = calmCast[r.int(in: 0...(calmCast.count - 1))]
                    if !actors.contains(where: { $0.name == name }),
                       actors.allSatisfy({ cast.surroundings.couldMeet($0.name, name) }) { actors.append(ActorSpec(name: name)) }
                }
            }
            spec = SceneSpec(actors: actors, firstWord: 0, wordCount: 0)
            if moodHolds == 0 {
                mood = Mood.allCases[moodRandom.int(in: 0...(Mood.allCases.count - 1))]
                if k == 0 || (moodHolds == 0 && story != nil && scenes.count <= (story?.scenes.count ?? 0)) { mood = .calm }
                moodHolds = moodRandom.int(in: 4...9)
            }
            moodHolds -= 1
        }
        threadIn = threadCarry
        let visit = cast.surroundings.callers(at: spec, index: k, mood: mood, without: story?.without ?? [], night: night)
        // Past its end, a story still keeps out what it kept out. Its own
        // scenes are left as they have always been woven.
        let keptOut = k >= (story?.scenes.count ?? 0) ? story?.without ?? [] : []
        let ornaments = keptOut.isEmpty ? style.ornaments : style.ornaments.without(keptOut)
        var composed = Composer.compose(spec, mood: mood, ornaments: ornaments, cast: cast, flow: layout.flow,
                                        threadIn: threadIn, seed: hash2(k, 0x5CE0, seed: seed), mistake: k == mistakeScene,
                                        marks: style.scattersVaseMarks, night: night, callers: visit.callers, mostGuests: visit.most)
        threadCarry = composed.threadOut
        hide(in: &composed, scene: k, place: cast.surroundings.place(of: spec))
        stretch = nil
        crossing = nil
        if let dressing = style.dressing {
            let count = story?.scenes.count
            let closes = count.map { layout == .hanging ? k == $0 : k == $0 - 1 } ?? false
            let here = Stretch(layout: layout, scene: k, mood: mood, previousMood: k == 0 ? mood : previousMood, seed: seed,
                               afterStory: count.map { k >= $0 } ?? true, closesStory: closes,
                               threadIn: threadIn, threadOut: composed.threadOut,
                               story: story?.id, names: spec.actors.map(\.name))
            stretch = here
            let size = Stretch.crossingSize(layout)
            if let panel = dressing.crossing(here), panel.width == size.width, panel.height == size.height { crossing = panel }
            if let backdrop = dressing.backdrop(here) {
                composed = ComposedScene(panel: composed.panel.underlaid(with: backdrop, rim: 2), overhang: composed.overhang,
                                         regions: composed.regions, threadOut: composed.threadOut)
            }
        }
        previousMood = mood
        current = composed
        currentIndex = k
        let per = layout.picksPerScene
        let start = k * per
        let regions = composed.regions.map { r -> Region in
            switch layout {
            case .hanging: return Region(name: r.name, x: r.x + style.selvedge.count, y: start + borderPicks + r.y, width: r.width, height: r.height)
            case .frieze: return Region(name: r.name, x: start + r.x, y: fieldStart + r.y, width: r.width, height: r.height)
            }
        }
        scenes.append(WovenScene(index: k, picks: start..<(start + per), firstWord: spec.firstWord, wordCount: spec.wordCount, regions: regions))
    }

    /// Slips in whatever comes tonight, once the scene is otherwise done.
    private mutating func hide(in composed: inout ComposedScene, scene k: Int, place: Place) {
        patch = nil
        guard !hidden.isEmpty else { return }
        var panel = composed.panel
        let overhang = composed.overhang, threadIn = threadIn, threadOut = composed.threadOut, border = borderPicks
        let size = Stretch.crossingSize(layout), hanging = layout == .hanging
        for i in hidden.indices {
            hidden[i].join(&panel, scene: k, place: place, mood: mood)
            guard patch == nil else { continue }
            patch = hidden[i].border(width: size.width, height: size.height, scene: k, place: place, mood: mood) { xs, ys in
                guard hanging else { return !ys.contains(threadOut) }
                guard !xs.contains(threadIn) else { return false }
                // Clear of any head or spear that stands up into the border.
                let rows = (ys.lowerBound - border + Composer.overhangRows)..<(ys.upperBound - border + Composer.overhangRows)
                return !rows.contains { y in y >= 0 && xs.contains { overhang[$0, y] != .clay } }
            }
        }
        composed = ComposedScene(panel: panel, overhang: overhang, regions: composed.regions, threadOut: threadOut)
    }

    private var borderPicks: Int { style.registerBorder.reduce(0) { $0 + $1.count } }
    private var fieldStart: Int { style.friezeBands.prefix { $0.kind != .field }.reduce(0) { $0 + $1.count } }

    // MARK: Picks

    private mutating func weavePick() {
        let p = cloth.endPick
        let per = layout.picksPerScene
        let k = p / per, j = p % per
        if k != currentIndex { begin(scene: k) }
        guard let scene = current else { return }
        let pick = layout == .hanging ? hangingPick(j, scene) : friezePick(p, j, scene)
        cloth.append(pick: pick)
        if let maxPicks, cloth.endPick - cloth.firstPick > maxPicks {
            cloth.dropPicks(before: cloth.endPick - maxPicks)
            scenes.removeAll { $0.picks.upperBound <= cloth.firstPick }
        }
    }

    private func hangingPick(_ j: Int, _ scene: ComposedScene) -> [ThreadColor] {
        let W = Composer.width
        var field = [ThreadColor](repeating: .clay, count: W)
        let border = borderPicks
        if j < border {
            var at = 0
            if let crossing {
                for x in 0..<W { field[x] = crossing[x, j] }
            }
            for band in style.registerBorder where crossing == nil {
                if j < at + band.count {
                    switch band.kind {
                    case .solid(let colour):
                        field = [ThreadColor](repeating: colour, count: W)
                    case .meander:
                        let tile = style.meander(for: mood)
                        for x in 0..<W where tile.isSet(x: x % tile.width, y: (j - at) % tile.height) { field[x] = .glaze }
                    case .rays:
                        let tile = style.rays(for: mood)
                        for x in 0..<W where tile.isSet(x: x % tile.width, y: (j - at) % tile.height) { field[x] = .glaze }
                    case .field:
                        break
                    }
                    break
                }
                at += band.count
            }
            if let patch { for x in 0..<W { if let thread = patch[x, j] { field[x] = thread } } }
            // The thread runs on through the border.
            if threadIn >= 0, threadIn < W { field[threadIn] = .slip }
            // A head or spear that stands too tall breaks into the border.
            let rise = border - j
            if rise <= Composer.overhangRows {
                let row = Composer.overhangRows - rise
                for x in 0..<W where scene.overhang[x, row] != .clay { field[x] = scene.overhang[x, row] }
            }
        } else {
            let y = j - border
            for x in 0..<W { field[x] = scene.panel[x, y] }
        }
        let left = edge(.leading, at: j, count: style.selvedge.count) ?? style.selvedge
        let right = edge(.trailing, at: j, count: style.selvedge.count) ?? style.selvedge
        return left + field + right.reversed()
    }

    /// The dressing's threads for one edge, if it gives the right number.
    private func edge(_ side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? {
        guard let stretch, let threads = style.dressing?.edge(stretch, side: side, at: j, count: count), threads.count == count else { return nil }
        return threads
    }

    private func friezePick(_ p: Int, _ j: Int, _ scene: ComposedScene) -> [ThreadColor] {
        var pick: [ThreadColor] = []
        pick.reserveCapacity(layout.across)
        let above = fieldStart
        let below = layout.across - above - Composer.height
        let top = edge(.leading, at: j, count: above), bottom = edge(.trailing, at: j, count: below)
        if let top { pick += top }
        var pastField = false
        for band in style.friezeBands {
            if band.kind != .field, (pastField ? bottom : top) != nil { continue }
            switch band.kind {
            case .solid(let colour):
                pick += [ThreadColor](repeating: colour, count: band.count)
            case .meander:
                let tile = style.meander(for: mood)
                for r in 0..<band.count { pick.append(tile.isSet(x: p % tile.width, y: r % tile.height) ? .glaze : .clay) }
            case .rays:
                let tile = style.rays(for: mood)
                for r in 0..<band.count { pick.append(tile.isSet(x: p % tile.width, y: r % tile.height) ? .glaze : .clay) }
            case .field:
                pastField = true
                if j < Composer.width {
                    for y in 0..<band.count { pick.append(scene.panel[j, y]) }
                } else {
                    // The gap between scenes, plain ground unless the style
                    // draws something there, with the thread running on.
                    let x = j - Composer.width
                    var gap = (0..<band.count).map { patch?[x, $0] ?? crossing?[x, $0] ?? .clay }
                    if scene.threadOut >= 0, scene.threadOut < band.count { gap[scene.threadOut] = .slip }
                    pick += gap
                }
                if let bottom { pick += bottom.reversed() }
            }
        }
        return pick
    }
}

/// How far a thread sits from true, so the weave is never a perfect grid.
/// Each value is between −0.18 and 0.18 of a thread.
public func threadOffset(pick: Int, at index: Int, seed: UInt64) -> (along: Float, across: Float) {
    let h = hash2(pick, index, seed: seed ^ 0x0FF5E7)
    let a = Float(h & 0xFFFF) / 65535, b = Float((h >> 16) & 0xFFFF) / 65535
    return ((a - 0.5) * 0.36, (b - 0.5) * 0.36)
}
