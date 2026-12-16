import Foundation
import LoomKit

extension Style {
    /// Attic black-figure pottery, rendered as weaving: glaze figures on a
    /// clay ground, framed by the key pattern and a band of rays.
    static func greekBlackFigure() throws -> Style {
        guard let folder = Greek.folder else { throw MotifError.missingResources }
        let meander = try Motif(name: "meander", chart: doubled(meanderChart))
        let meanderMirrored = try Motif(name: "meander-mirrored", chart: doubled(meanderChart.map { String($0.reversed()) }))
        let rays = try Motif(name: "rays", chart: rayChart(width: 6))
        let raysWide = try Motif(name: "rays-wide", chart: rayChart(width: 12))
        return Style(
            id: "greek-black-figure",
            // Clay, glaze, slip and added red. By firelight it is red-figure:
            // the ground goes dark and the figures glow.
            palette: try Palette(day: [0xC2622D, 0x1B1410, 0xEAD9B5, 0x7B2A22],
                                 firelight: [0x140E0B, 0x8A4520, 0x6E5F45, 0x5A2018]),
            ornaments: try MotifLibrary(folder: folder.appendingPathComponent("Motifs", isDirectory: true)),
            friezeBands: [
                Band(3, .solid(.glaze)), Band(1, .solid(.clay)), Band(14, .meander), Band(1, .solid(.clay)),
                Band(2, .solid(.glaze)), Band(1, .solid(.red)),
                Band(128, .field),
                Band(1, .solid(.red)), Band(2, .solid(.glaze)), Band(3, .solid(.clay)), Band(12, .rays),
                Band(2, .solid(.clay)), Band(1, .solid(.slip)), Band(1, .solid(.clay)), Band(6, .solid(.glaze)),
            ],
            registerBorder: [
                Band(2, .solid(.glaze)), Band(1, .solid(.red)), Band(1, .solid(.clay)), Band(14, .meander),
                Band(1, .solid(.clay)), Band(1, .solid(.red)), Band(2, .solid(.glaze)), Band(2, .solid(.clay)),
            ],
            selvedge: [.glaze, .glaze, .glaze, .clay, .red, .clay, .clay, .clay],
            meanders: [.calm: meander, .wonder: meander, .storm: meanderMirrored, .dark: meanderMirrored],
            rayTiles: [.calm: rays, .wonder: rays, .storm: raysWide, .dark: raysWide],
            // Each night has its own borders. The bands above stand in for
            // them where the dressing has nothing to say.
            dressing: GreekBorders()
        )
    }
}

/// One repeat of the Greek key, 8 crossings wide and 7 tall.
private let meanderChart = [
    "#######.",
    "#.....#.",
    "#.###.#.",
    "#.#.#.#.",
    "#.#...#.",
    "#.#####.",
    "#.......",
]

/// Each crossing becomes a 2 by 2 block.
private func doubled(_ rows: [String]) -> String {
    rows.flatMap { row -> [String] in
        let wide = String(row.flatMap { [$0, $0] })
        return [wide, wide]
    }.joined(separator: "\n")
}

/// A stepped triangle, 12 rows tall, pointing up: six steps of two rows each,
/// growing to the full width.
private func rayChart(width: Int) -> String {
    var rows = [String]()
    for step in 1...6 {
        let filled = width * step / 6
        let left = (width - filled) / 2
        let row = String(repeating: ".", count: left)
            + String(repeating: "#", count: filled)
            + String(repeating: ".", count: width - filled - left)
        rows.append(row)
        rows.append(row)
    }
    return rows.joined(separator: "\n")
}
