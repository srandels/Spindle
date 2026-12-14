import XCTest
import LoomKit
import Packs

/// The Greek pack as the app carries it.
let greek = try! Packs.pack(id: "greek")!

extension Palette {
    /// Nothing like the Greek one, by day or by firelight.
    static let odd = try! Palette(day: [0x0000FF, 0x00FF00, 0xFFFFFF, 0xFF00FF], firelight: [0x000011, 0x001100, 0x111111, 0x110011])
}

extension XCTestCase {
    /// A pack woven and cast like the Greek one, over a folder of its own with these story scripts in it.
    func pack(_ id: String, name: String = "Tales", palette: Palette? = nil, stories: [String: String]) throws -> Pack {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("pack-\(UUID().uuidString)", isDirectory: true)
        let scripts = folder.appendingPathComponent("Stories", isDirectory: true)
        try FileManager.default.createDirectory(at: scripts, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        for (name, text) in stories { try Data(text.utf8).write(to: scripts.appendingPathComponent("\(name).story")) }
        let g = greek.style
        let style = Style(id: "\(id)-cloth", palette: palette ?? g.palette, ornaments: g.ornaments, friezeBands: g.friezeBands,
                          registerBorder: g.registerBorder, selvedge: g.selvedge, meanders: [.calm: g.meander(for: .calm)],
                          rayTiles: [.calm: g.rays(for: .calm)])
        return Pack(id: id, name: name, summary: "For tests.", style: style, cast: greek.cast, calmCast: greek.calmCast, resources: folder)
    }

    func script(_ title: String, order: Int? = nil) -> String {
        "title: \(title)\nsource: After \(title)\n\(order.map { "order: \($0)\n" } ?? "")\n[[scene: owl | moon]] One two three. [[scene: ship]] Four five."
    }
}
