import Foundation
import LoomKit
import Packs
import PreviewKit

// Developer tool: renders a pack's cast, scenes and stories to a picture so
// they can be judged without a device.
//   swift run --package-path Packs loom-preview story theseus hanging out.png [--pack greek] [--seed N] [--firelight] [--scale N]

/// The figures that look different from one another: many names in a cast are
/// one drawing under another name, and the first stands for them all.
func distinctFigures(_ pack: Pack) -> [CastEntry] {
    var seen: [Drawing] = []
    return pack.cast.entries.filter { entry in
        var rng = SeededRandom(seed: 1)
        guard entry.category == .figure, let stand = pack.cast.pose(named: "stand"),
              let drawing = pack.cast.drawFigure(entry.name, pose: stand, holds: nil, rng: &rng), !seen.contains(drawing) else { return false }
        seen.append(drawing)
        return true
    }
}

/// Every figure in every pose, holding one thing or another.
func figures(_ pack: Pack, seed: UInt64) -> Panel {
    let cellW = 124, cellH = 132
    let entries = distinctFigures(pack)
    let columns = entries.map(\.poses.count).max() ?? 1
    var panel = Panel(width: cellW * max(columns, 1), height: cellH * max(entries.count, 1), fill: .clay)
    var rng = SeededRandom(seed: seed)
    let things: [String?] = [nil] + pack.cast.heldNames.sorted().map(Optional.some)
    for (r, entry) in entries.enumerated() {
        for (c, name) in entry.poses.enumerated() {
            guard let pose = pack.cast.pose(named: name)?.jittered(by: 4, using: &rng) else { continue }
            let held = entry.canHold ? things[(r * 3 + c * 2) % things.count] : nil
            guard let drawing = pack.cast.drawFigure(entry.name, pose: pose, holds: held, rng: &rng) else { continue }
            panel.draw(drawing.transformed(scale: 1, mirrored: false, dx: Double(c * cellW + 52), dy: Double(r * cellH + 126)))
        }
    }
    return panel
}

/// The whole cast: each figure standing, then everything else.
func cast(_ pack: Pack, seed: UInt64) -> Panel {
    var rng = SeededRandom(seed: seed)
    let people = distinctFigures(pack).compactMap { entry in
        pack.cast.pose(named: "stand").flatMap { pack.cast.drawFigure(entry.name, pose: $0, holds: nil, rng: &rng) }
    }
    let things = pack.cast.entries.filter { $0.category != .figure }.compactMap {
        pack.cast.drawThing($0.name, variant: $0.poses.first, rng: &rng)
    }
    let cellW = 232, cellH = 136, columns = 4
    let drawings = people + things
    var panel = Panel(width: cellW * columns, height: cellH * max((drawings.count + columns - 1) / columns, 1), fill: .clay)
    for (i, drawing) in drawings.enumerated() {
        panel.draw(drawing.transformed(scale: 1, mirrored: false,
                                       dx: Double((i % columns) * cellW + cellW / 2), dy: Double((i / columns) * cellH + 130)))
    }
    return panel
}

func scene(_ spec: String, pack: Pack, seed: UInt64, flow: Flow, mood: Mood) -> Panel {
    guard let story = try? Story(id: "preview", markup: "title: Preview\n\n[[scene: \(spec)]] word", cast: pack.cast), let first = story.scenes.first else {
        return Panel(width: 8, height: 8, fill: .red)
    }
    for warning in story.warnings { FileHandle.standardError.write(Data("warning: \(warning)\n".utf8)) }
    let columns = 3, rows = 2, gap = 10
    let cellH = Composer.height + Composer.overhangRows
    var sheet = Panel(width: columns * (Composer.width + gap) + gap, height: rows * (cellH + gap) + gap, fill: .glaze)
    for i in 0..<(columns * rows) {
        let c = Composer.compose(first, mood: mood, ornaments: pack.style.ornaments, cast: pack.cast, flow: flow, threadIn: 60,
                                 seed: seed &+ UInt64(i), mistake: i == 0)
        let ox = gap + (i % columns) * (Composer.width + gap), oy = gap + (i / columns) * (cellH + gap)
        for y in 0..<Composer.overhangRows { for x in 0..<Composer.width { sheet[ox + x, oy + y] = c.overhang[x, y] } }
        for y in 0..<Composer.height { for x in 0..<Composer.width { sheet[ox + x, oy + Composer.overhangRows + y] = c.panel[x, y] } }
    }
    return sheet
}

/// The first scenes of one story on six nights, side by side: what tells one
/// person's cloth from another's.
func nights(_ id: String, pack: Pack, from first: Int, count: Int, seed: UInt64) -> Panel? {
    let layout = Layout.hanging, per = layout.picksPerScene, gap = 12, nights = 6
    let story = id == "loom" ? nil : try? pack.story(id: id)
    guard id == "loom" || story != nil else { return nil }
    var sheet = Panel(width: nights * (layout.across + gap) + gap, height: count * per + gap * 2, fill: .glaze)
    for n in 0..<nights {
        var weaver = Weaver(seed: seed &+ UInt64(n) &* 7919, pack: pack, layout: layout, story: story)
        while weaver.cloth.endPick < (first + count) * per {
            let before = weaver.cloth.endPick
            weaver.tick()
            if weaver.cloth.endPick == before { break }
        }
        for p in 0..<max(0, min(count * per, weaver.cloth.endPick - first * per)) {
            for a in 0..<layout.across { sheet[gap + n * (layout.across + gap) + a, gap + p] = weaver.cloth.color(pick: first * per + p, at: a) }
        }
    }
    return sheet
}

/// One member of the cast on the plain night and eleven others, in each form of a pose.
func looks(_ name: String, pose: String, holds: String?, pack: Pack, seed: UInt64) -> Panel? {
    guard let entry = pack.cast.entry(name) else { return nil }
    let figure = entry.category == .figure
    let cellW = figure ? 110 : 232, cellH = 136, columns = figure ? 12 : 4
    let forms: [Pose?] = figure ? pack.cast.forms(of: pose) : [nil]
    guard !forms.isEmpty else { return nil }
    let rows = figure ? forms.count : 3
    var panel = Panel(width: cellW * columns, height: cellH * rows, fill: .clay)
    for i in 0..<(rows * columns) {
        let n = figure ? i % columns : i
        let look = n == 0 ? Look.plain : Night(seed: seed &+ UInt64(n)).look(for: name)
        var rng = SeededRandom(seed: seed)
        let drawing = forms[figure ? i / columns : 0].map { pack.cast.drawFigure(name, pose: $0, holds: holds, look: look, rng: &rng) }
            ?? pack.cast.drawThing(name, variant: entry.poses.contains(pose) ? pose : entry.poses.first, look: look, rng: &rng)
        guard let drawing else { continue }
        panel.draw(drawing.transformed(scale: 1, mirrored: false, dx: Double((i % columns) * cellW + cellW / 2), dy: Double((i / columns) * cellH + 126)))
    }
    return panel
}

/// Hidden details as they come out in the cloth: one of them on six nights, or
/// each of them on one. Only the scenes it is in are shown.
func hidden(_ id: String, pack: Pack, layout: Layout, seed: UInt64) throws -> Panel? {
    let all = try pack.detailIDs().map { try pack.detail(id: $0) }
    let jobs = id == "all" ? all.map { ($0, seed) } : all.filter { $0.id == id }.flatMap { d in (0..<6 as Range<UInt64>).map { (d, seed &+ $0) } }
    guard !jobs.isEmpty else { return nil }
    var found = [Hiding.Found?](repeating: nil, count: jobs.count)
    found.withUnsafeMutableBufferPointer { slots in
        let slots = slots
        DispatchQueue.concurrentPerform(iterations: jobs.count) { slots[$0] = Hiding.find(jobs[$0].0, in: pack, layout: layout, seed: jobs[$0].1) }
    }
    var pictures: [Panel] = []
    for (i, found) in found.enumerated() {
        // A tale has a picture for each of its charts.
        for (n, picture) in (found?.pictures ?? []).enumerated() {
            pictures.append(picture)
            print("\(pictures.count). \(jobs[i].0.id)\(jobs[i].0.charts.count > 1 ? ", \(n + 1)" : "")")
        }
        if found == nil { print("-. \(jobs[i].0.id) found no room for itself") }
    }
    let columns = 3, gap = 10, w = layout == .hanging ? layout.across : layout.picksPerScene, h = layout == .hanging ? layout.picksPerScene : layout.across
    var sheet = Panel(width: columns * (w + gap) + gap, height: ((pictures.count + columns - 1) / columns) * (h + gap) + gap, fill: .glaze)
    for (i, picture) in pictures.enumerated() {
        for y in 0..<h { for x in 0..<w { sheet[gap + (i % columns) * (w + gap) + x, gap + (i / columns) * (h + gap) + y] = picture[x, y] } }
    }
    return sheet
}

func storyCloth(_ id: String, pack: Pack, layout: Layout, seed: UInt64) -> Panel? {
    let woven: Weaver
    if id == "loom" {
        // The endless loom, with no story: its first six scenes.
        var loom = Weaver(seed: seed, pack: pack, layout: layout, story: nil)
        for _ in 0..<(6 * layout.picksPerScene) { loom.tick() }
        woven = loom
    } else {
        guard let story = try? pack.story(id: id) else { return nil }
        woven = Weaver.weave(story: story, seed: seed, pack: pack, layout: layout)
    }
    let picks = woven.cloth.endPick
    var panel = layout == .hanging ? Panel(width: layout.across, height: picks, fill: .clay)
                                   : Panel(width: picks, height: layout.across, fill: .clay)
    for p in 0..<picks {
        for a in 0..<layout.across {
            if layout == .hanging { panel[a, p] = woven.cloth.color(pick: p, at: a) } else { panel[p, a] = woven.cloth.color(pick: p, at: a) }
        }
    }
    return panel
}

var args = Array(CommandLine.arguments.dropFirst())
var seed: UInt64 = 1, scale = 4, firelight = false
func take(_ flag: String) -> String? {
    guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
    let value = args[i + 1]
    args.removeSubrange(i...(i + 1))
    return value
}
if let s = take("--seed"), let v = UInt64(s) { seed = v }
if let s = take("--scale"), let v = Int(s), v > 0 { scale = v }
let packID = take("--pack")
let fromScene = take("--from").flatMap { Int($0) } ?? 0, sceneCount = take("--scenes").flatMap { Int($0) } ?? 6
let poseName = take("--pose") ?? "stand", heldName = take("--holds")
var flow = Flow.down, mood = Mood.calm
if let s = take("--flow"), let v = Flow(rawValue: s) { flow = v }
if let s = take("--mood"), let v = Mood(rawValue: s) { mood = v }
if let i = args.firstIndex(of: "--firelight") { firelight = true; args.remove(at: i) }

guard args.count >= 2 || args == ["names"] else {
    FileHandle.standardError.write(Data("usage: loom-preview [--pack <id>] names (or) figures|cast|story <id> [hanging|frieze]|nights <id> [--from N] [--scenes N]|looks <name> [--pose P] [--holds H]|hidden <id|all> [hanging|frieze]|scene \"<spec>\" <out.png|out.ppm> (or: words <id> <out.json>) [--flow down|right] [--mood calm|wonder|storm|dark] [--seed N] [--firelight] [--scale N]\n".utf8))
    exit(2)
}
let pack: Pack
do {
    guard let found = try packID.map(Packs.pack(id:)) ?? Packs.defaultPack() else {
        let known = try Packs.all().map(\.id).joined(separator: ", ")
        FileHandle.standardError.write(Data("no pack called \(packID ?? ""); there is \(known)\n".utf8))
        exit(2)
    }
    pack = found
} catch {
    FileHandle.standardError.write(Data("the packs could not be opened: \(error)\n".utf8))
    exit(1)
}
// `names`: everything a story of this tradition may name.
if args[0] == "names" {
    let entries = pack.cast.entries
    func list(_ title: String, _ names: [String]) { print("\(title):\n  \(names.joined(separator: " "))\n") }
    list("People", entries.filter { $0.category == .figure }.map(\.name))
    list("Poses, for people", pack.cast.entries.filter { $0.category == .figure }.flatMap(\.poses).reduce(into: []) { if !$0.contains($1) { $0.append($1) } })
    list("Things to hold, for people", pack.cast.heldNames.sorted())
    list("Creatures", entries.filter { $0.category == .creature }.map(\.name))
    list("Things that stand", entries.filter { $0.category == .setPiece }.map(\.name))
    list("Ground", entries.filter { $0.category == .ground }.map(\.name))
    list("Sky", entries.filter { $0.category == .sky }.map(\.name))
    let posed = entries.filter { $0.category != .figure && !$0.poses.isEmpty }
    if !posed.isEmpty { list("Creatures and things with poses of their own", posed.map { "\($0.name) (\($0.poses.joined(separator: ", ")))" }) }
    exit(0)
}
// `words <id> <out.json>`: what a narrator reads, for the narration tools.
if args[0] == "words" {
    guard let story = try? pack.story(id: args[1]), args.count >= 3 else {
        FileHandle.standardError.write(Data("usage: loom-preview words <id> <out.json>\n".utf8))
        exit(2)
    }
    let scenes = story.scenes.map { ["firstWord": $0.firstWord, "wordCount": $0.wordCount] }
    var directions: [String: [String]] = [:]
    for (index, list) in story.voiceDirections { directions[String(index)] = list }
    var narrators: [String: String] = [:]
    for (index, name) in story.narrators { narrators[String(index)] = name }
    let object: [String: Any] = ["id": story.id, "title": story.title, "text": story.narrationText, "directedText": story.directedText, "words": story.words, "scenes": scenes, "voiceDirections": directions, "narrators": narrators, "tones": story.tones.map(\.rawValue), "characters": story.characters]
    let data = try! JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
    try! data.write(to: URL(fileURLWithPath: args[2]))
    print("\(story.words.count) words, \(story.narrationText.count) characters, \(story.scenes.count) scenes")
    exit(0)
}
let panel: Panel
switch args[0] {
case "figures": panel = figures(pack, seed: seed)
case "cast": panel = cast(pack, seed: seed)
case "story" where args.count >= 3:
    let layout = args.count >= 4 ? (Layout(rawValue: args[2]) ?? .hanging) : .hanging
    guard let cloth = storyCloth(args[1], pack: pack, layout: layout, seed: seed) else {
        FileHandle.standardError.write(Data("no story called \(args[1])\n".utf8))
        exit(2)
    }
    panel = cloth
    args.removeSubrange(1..<(args.count - 1))
case "scene" where args.count >= 3:
    panel = scene(args[1], pack: pack, seed: seed, flow: flow, mood: mood)
    args.remove(at: 1)
case "nights" where args.count >= 3:
    guard let sheet = nights(args[1], pack: pack, from: max(0, fromScene), count: max(1, sceneCount), seed: seed) else {
        FileHandle.standardError.write(Data("no story called \(args[1])\n".utf8))
        exit(2)
    }
    panel = sheet
    args.remove(at: 1)
case "hidden" where args.count >= 3:
    do {
        guard let sheet = try hidden(args[1], pack: pack, layout: args.count >= 4 ? (Layout(rawValue: args[2]) ?? .hanging) : .hanging, seed: seed) else {
            FileHandle.standardError.write(Data("no hidden detail called \(args[1])\n".utf8))
            exit(2)
        }
        panel = sheet
        args.removeSubrange(1..<(args.count - 1))
    } catch {
        FileHandle.standardError.write(Data("a hidden detail cannot be read: \(error)\n".utf8))
        exit(1)
    }
case "looks" where args.count >= 3:
    guard let sheet = looks(args[1], pose: poseName, holds: heldName, pack: pack, seed: seed) else {
        FileHandle.standardError.write(Data("nobody called \(args[1]), or no such pose\n".utf8))
        exit(2)
    }
    panel = sheet
    args.remove(at: 1)
default:
    FileHandle.standardError.write(Data("unknown picture: \(args[0])\n".utf8))
    exit(2)
}
do {
    try PanelPicture(panel, palette: pack.style.palette, firelight: firelight, scale: scale).write(to: URL(fileURLWithPath: args[1]))
} catch {
    FileHandle.standardError.write(Data("could not write \(args[1]): \(error)\n".utf8))
    exit(1)
}
