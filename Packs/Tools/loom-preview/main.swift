import Foundation
import LoomKit
import Packs

// Developer tool: renders a pack's cast, scenes and stories to a picture so
// they can be judged without a device.
//   swift run --package-path Packs loom-preview story theseus hanging out.ppm [--pack greek] [--seed N] [--firelight] [--scale N]

func writePPM(_ panel: Panel, to path: String, palette: Palette, scale: Int, firelight: Bool) throws {
    var data = Data("P6\n\(panel.width * scale) \(panel.height * scale)\n255\n".utf8)
    data.reserveCapacity(panel.width * panel.height * scale * scale * 3 + 32)
    for y in 0..<panel.height {
        var row = [UInt8]()
        row.reserveCapacity(panel.width * scale * 3)
        for x in 0..<panel.width {
            let hex = palette.hex(panel[x, y], firelight: firelight)
            for _ in 0..<scale { row += [UInt8(hex >> 16 & 0xFF), UInt8(hex >> 8 & 0xFF), UInt8(hex & 0xFF)] }
        }
        for _ in 0..<scale { data.append(contentsOf: row) }
    }
    try data.write(to: URL(fileURLWithPath: path))
}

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
var flow = Flow.down, mood = Mood.calm
if let s = take("--flow"), let v = Flow(rawValue: s) { flow = v }
if let s = take("--mood"), let v = Mood(rawValue: s) { mood = v }
if let i = args.firstIndex(of: "--firelight") { firelight = true; args.remove(at: i) }

guard args.count >= 2 else {
    FileHandle.standardError.write(Data("usage: loom-preview [--pack <id>] figures|cast|story <id> [hanging|frieze]|scene \"<spec>\" <out.ppm> (or: words <id> <out.json>) [--flow down|right] [--mood calm|wonder|storm|dark] [--seed N] [--firelight] [--scale N]\n".utf8))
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
default:
    FileHandle.standardError.write(Data("unknown picture: \(args[0])\n".utf8))
    exit(2)
}
do {
    try writePPM(panel, to: args[1], palette: pack.style.palette, scale: scale, firelight: firelight)
} catch {
    FileHandle.standardError.write(Data("could not write \(args[1]): \(error)\n".utf8))
    exit(1)
}
