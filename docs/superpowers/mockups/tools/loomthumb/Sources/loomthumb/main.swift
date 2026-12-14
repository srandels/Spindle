import Foundation
import LoomKit

// Renders what HomeModel.entries shows for "The endless loom": a storyless
// weaver, seed 0x7ED, ticked through three registers. Scale 1, daylight, P6 PPM.
// usage: loomthumb <out.ppm> [seed] [picks]
let args = CommandLine.arguments
let seed = args.count > 2 ? UInt64(args[2]) ?? 0x7ED : 0x7ED
let picks = args.count > 3 ? Int(args[3]) ?? 456 : 3 * Layout.hanging.picksPerScene
let style = try! Style.greekBlackFigure()
var loom = Weaver(seed: seed, style: style, layout: .hanging, story: nil)
for _ in 0..<picks { loom.tick() }
let cloth = loom.cloth
func rgb(_ c: ThreadColor) -> [UInt8] {
    switch c {
    case .clay: return [0xC2, 0x62, 0x2D]
    case .glaze: return [0x1B, 0x14, 0x10]
    case .slip: return [0xEA, 0xD9, 0xB5]
    case .red: return [0x7B, 0x2A, 0x22]
    }
}
var data = Data("P6\n\(cloth.across) \(cloth.endPick - cloth.firstPick)\n255\n".utf8)
for p in cloth.firstPick..<cloth.endPick { for a in 0..<cloth.across { data.append(contentsOf: rgb(cloth.color(pick: p, at: a))) } }
try! data.write(to: URL(fileURLWithPath: args[1]))
print("picks \(cloth.firstPick)..<\(cloth.endPick), scenes \(loom.scenes.count)")
