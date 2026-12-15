import Foundation
import LoomKit

extension Style {
    /// No bands: the serpent is drawn by the style's dressing, edge to edge.
    static func norseSerpent() throws -> Style {
        guard let folder = Norse.folder else { throw MotifError.missingResources }
        // Charts the loom asks for although no band here uses them: the
        // slanting cord and the row of lozenges that edge the old weavings.
        let cord = (0..<14).map { y in String((0..<8).map { x in (x + y) % 8 < 3 ? "#" : "." }) }.joined(separator: "\n")
        let lozenges = (0..<12).map { y in String((0..<12).map { x in abs(x - 6) + abs(y - 6) == 5 ? "#" : "." }) }.joined(separator: "\n")
        return Style(
            id: "norse-serpent",
            // Ground, figure, light, accent: undyed linen, woad, weld, madder.
            palette: try Palette(day: [0xDDD0B4, 0x243B5A, 0xC4962C, 0xA63A2A],
                                 firelight: [0x12100E, 0x7386A3, 0x8C6C28, 0x7A2C20]),
            ornaments: try MotifLibrary(folder: folder.appendingPathComponent("Motifs", isDirectory: true)),
            friezeBands: [Band(25, .solid(.clay)), Band(128, .field), Band(25, .solid(.clay))],
            registerBorder: [Band(24, .solid(.clay))],
            selvedge: [ThreadColor](repeating: .clay, count: 8),
            meanders: [.calm: try Motif(name: "cord", chart: cord)],
            rayTiles: [.calm: try Motif(name: "lozenges", chart: lozenges)],
            scattersVaseMarks: false,
            dressing: Serpent()
        )
    }
}
