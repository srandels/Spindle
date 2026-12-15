import Foundation
import LoomKit

extension Style {
    /// No bands and no selvedge pattern: the tattoo's background is drawn by
    /// its dressing, and stops short of the cloth's edge in bare ground.
    static func japaneseIrezumi() throws -> Style {
        guard let folder = Japanese.folder else { throw MotifError.missingResources }
        // Charts the loom asks for although no band here uses them.
        let wind = (0..<14).map { y in String((0..<14).map { x in (y + x / 7) % 7 < 3 ? "#" : "." }) }.joined(separator: "\n")
        let posts = [String](repeating: "###.", count: 12).joined(separator: "\n")
        return Style(
            id: "japanese-irezumi",
            // Ground, figure, light, accent: paper, sumi, blue-grey, vermilion.
            palette: try Palette(day: [0xE8D8BE, 0x16181D, 0x5F6E7E, 0xC5382B],
                                 firelight: [0x100E0D, 0x9AA0A8, 0x3E4651, 0x7E2A20]),
            ornaments: try MotifLibrary(folder: folder.appendingPathComponent("Motifs", isDirectory: true)),
            friezeBands: [Band(25, .solid(.clay)), Band(128, .field), Band(25, .solid(.clay))],
            registerBorder: [Band(24, .solid(.clay))],
            selvedge: [ThreadColor](repeating: .clay, count: 8),
            meanders: [.calm: try Motif(name: "wind", chart: wind)],
            rayTiles: [.calm: try Motif(name: "posts", chart: posts)],
            scattersVaseMarks: false,
            dressing: Irezumi(seasons: Irezumi.storySeasons)
        )
    }
}

extension Irezumi {
    /// The season each story is told in. A story not named here is told in
    /// spring, as the endless loom is.
    static let storySeasons: [String: Season] = [
        "momotaro": .blossom, "urashima": .blossom, "withered-trees": .blossom,
        "tanabata": .stars, "kaguya": .stars, "jellyfish": .stars,
        "kintaro": .maple, "fish-hook": .maple,
        "sparrow": .snow, "mirror": .snow,
    ]
}
