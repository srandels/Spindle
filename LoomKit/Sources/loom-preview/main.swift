import Foundation
import LoomKit

// Developer tool: renders LoomKit drawings to a PPM picture so they can be
// judged without a device.
//   swift run --package-path LoomKit loom-preview figures out.ppm [--seed N] [--firelight] [--scale N]

func rgb(_ c: ThreadColor, firelight: Bool) -> (UInt8, UInt8, UInt8) {
    if firelight {
        switch c {
        case .clay: return (0x14, 0x0E, 0x0B)
        case .glaze: return (0x8A, 0x45, 0x20)
        case .slip: return (0x6E, 0x5F, 0x45)
        case .red: return (0x5A, 0x20, 0x18)
        }
    }
    switch c {
    case .clay: return (0xC2, 0x62, 0x2D)
    case .glaze: return (0x1B, 0x14, 0x10)
    case .slip: return (0xEA, 0xD9, 0xB5)
    case .red: return (0x7B, 0x2A, 0x22)
    }
}

func writePPM(_ panel: Panel, to path: String, scale: Int, firelight: Bool) throws {
    var data = Data("P6\n\(panel.width * scale) \(panel.height * scale)\n255\n".utf8)
    data.reserveCapacity(panel.width * panel.height * scale * scale * 3 + 32)
    for y in 0..<panel.height {
        var row = [UInt8]()
        row.reserveCapacity(panel.width * scale * 3)
        for x in 0..<panel.width {
            let (r, g, b) = rgb(panel[x, y], firelight: firelight)
            for _ in 0..<scale { row += [r, g, b] }
        }
        for _ in 0..<scale { data.append(contentsOf: row) }
    }
    try data.write(to: URL(fileURLWithPath: path))
}

let greek = GreekCast()

func figures(seed: UInt64) -> Panel {
    let cellW = 124, cellH = 132
    let roles = Role.allCases, poses = Pose.names
    var panel = Panel(width: cellW * poses.count, height: cellH * roles.count, fill: .clay)
    var rng = SeededRandom(seed: seed)
    let things: [Held?] = [nil] + Held.allCases.map { Optional($0) }
    for (r, role) in roles.enumerated() {
        for (c, name) in poses.enumerated() {
            let pose = Pose.named(name)!.jittered(by: 4, using: &rng)
            let held = things[(r * 3 + c * 2) % things.count]
            let drawing = Human.draw(role: role, pose: pose, holds: held, rng: &rng)
            panel.draw(drawing.transformed(scale: 1, mirrored: false, dx: Double(c * cellW + 52), dy: Double(r * cellH + 126)))
        }
    }
    return panel
}

func cast(seed: UInt64) -> Panel {
    let names = greek.entries.filter { $0.category != .figure }.map(\.name)
    let cellW = 232, cellH = 136, columns = 4
    let rows = (names.count + columns - 1) / columns
    var panel = Panel(width: cellW * columns, height: cellH * rows, fill: .clay)
    var rng = SeededRandom(seed: seed)
    for (i, name) in names.enumerated() {
        let variant: String? = name == "chariot" ? "driven" : nil
        guard let drawing = greek.drawThing(name, variant: variant, rng: &rng) else { continue }
        panel.draw(drawing.transformed(scale: 1, mirrored: false,
                                       dx: Double((i % columns) * cellW + cellW / 2), dy: Double((i / columns) * cellH + 130)))
    }
    return panel
}

func scene(_ spec: String, seed: UInt64, flow: Flow, mood: Mood) -> Panel {
    let ornaments = (try? MotifLibrary.bundled()) ?? (try! MotifLibrary(charts: [:]))
    guard let story = try? Story(id: "preview", markup: "title: Preview\n\n[[scene: \(spec)]] word", cast: greek), let first = story.scenes.first else {
        return Panel(width: 8, height: 8, fill: .red)
    }
    for warning in story.warnings { FileHandle.standardError.write(Data("warning: \(warning)\n".utf8)) }
    let columns = 3, rows = 2, gap = 10
    let cellH = Composer.height + Composer.overhangRows
    var sheet = Panel(width: columns * (Composer.width + gap) + gap, height: rows * (cellH + gap) + gap, fill: .glaze)
    for i in 0..<(columns * rows) {
        let c = Composer.compose(first, mood: mood, ornaments: ornaments, cast: greek, flow: flow, threadIn: 60,
                                 seed: seed &+ UInt64(i), mistake: i == 0)
        let ox = gap + (i % columns) * (Composer.width + gap), oy = gap + (i / columns) * (cellH + gap)
        for y in 0..<Composer.overhangRows { for x in 0..<Composer.width { sheet[ox + x, oy + y] = c.overhang[x, y] } }
        for y in 0..<Composer.height { for x in 0..<Composer.width { sheet[ox + x, oy + Composer.overhangRows + y] = c.panel[x, y] } }
    }
    return sheet
}

func storyCloth(_ id: String, layout: Layout, seed: UInt64) -> Panel? {
    guard let style = try? Style.greekBlackFigure() else { return nil }
    let woven: Weaver
    if id == "loom" {
        // The endless loom, with no story: its first six scenes.
        var loom = Weaver(seed: seed, style: style, cast: greek, calmCast: GreekCast.calm, layout: layout, story: nil)
        for _ in 0..<(6 * layout.picksPerScene) { loom.tick() }
        woven = loom
    } else {
        guard let story = try? Story.bundled(id: id) else { return nil }
        woven = Weaver.weave(story: story, seed: seed, style: style, cast: greek, calmCast: GreekCast.calm, layout: layout)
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
var flow = Flow.down, mood = Mood.calm
if let s = take("--flow"), let v = Flow(rawValue: s) { flow = v }
if let s = take("--mood"), let v = Mood(rawValue: s) { mood = v }
if let i = args.firstIndex(of: "--firelight") { firelight = true; args.remove(at: i) }

guard args.count >= 2 else {
    FileHandle.standardError.write(Data("usage: loom-preview figures|cast|story <id> [hanging|frieze]|scene \"<spec>\" <out.ppm> (or: words <id> <out.json>) [--flow down|right] [--mood calm|wonder|storm|dark] [--seed N] [--firelight] [--scale N]\n".utf8))
    exit(2)
}
// `words <id> <out.json>`: what a narrator reads, for the narration tools.
if args[0] == "words" {
    guard let story = try? Story.bundled(id: args[1]), args.count >= 3 else {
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
case "figures": panel = figures(seed: seed)
case "cast": panel = cast(seed: seed)
case "story" where args.count >= 3:
    let layout = args.count >= 4 ? (Layout(rawValue: args[2]) ?? .hanging) : .hanging
    guard let cloth = storyCloth(args[1], layout: layout, seed: seed) else {
        FileHandle.standardError.write(Data("no story called \(args[1])\n".utf8))
        exit(2)
    }
    panel = cloth
    args.removeSubrange(1..<(args.count - 1))
case "scene" where args.count >= 3:
    panel = scene(args[1], seed: seed, flow: flow, mood: mood)
    args.remove(at: 1)
default:
    FileHandle.standardError.write(Data("unknown picture: \(args[0])\n".utf8))
    exit(2)
}
do {
    try writePPM(panel, to: args[1], scale: scale, firelight: firelight)
} catch {
    FileHandle.standardError.write(Data("could not write \(args[1]): \(error)\n".utf8))
    exit(1)
}
