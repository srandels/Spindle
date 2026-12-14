public extension Style {
    /// Attic black-figure pottery, rendered as weaving: glaze silhouettes on
    /// a clay ground between a meander border and a border of rays.
    static func greekBlackFigure() throws -> Style {
        let meander = try Motif(name: "meander", chart: doubled(meanderChart))
        let meanderMirrored = try Motif(name: "meander-mirrored", chart: doubled(meanderChart.map { String($0.reversed()) }))
        let rays = try Motif(name: "rays", chart: rayChart(width: 6))
        let raysWide = try Motif(name: "rays-wide", chart: rayChart(width: 12))

        var bands = [Band]()
        func add(_ rows: Int, _ kind: Band.Kind) {
            let first = bands.last.map { $0.firstRow + $0.rowCount } ?? 0
            bands.append(Band(firstRow: first, rowCount: rows, kind: kind))
        }
        add(3, .solid(.glaze))          // rim
        add(1, .solid(.clay))
        add(14, .tile(meander, on: .clay))
        add(1, .solid(.clay))
        add(2, .solid(.glaze))
        add(1, .solid(.red))
        add(80, .field)                 // rows 22..<102
        add(1, .solid(.red))
        add(2, .solid(.glaze))
        add(3, .solid(.clay))
        add(12, .tile(rays, on: .clay))
        add(2, .solid(.clay))
        add(1, .solid(.slip))
        add(1, .solid(.clay))
        add(6, .solid(.glaze))          // foot

        return Style(
            id: "greek-black-figure",
            bands: bands,
            groundRow: 102,
            motifs: try MotifLibrary.bundled(),
            accentEvery: 4,
            borders: [
                .calm: (meander, rays),
                .wonder: (meander, rays),
                .storm: (meanderMirrored, raysWide),
                .dark: (meanderMirrored, raysWide),
            ],
            densities: [.calm: 1.4, .wonder: 2.0, .storm: 3.0, .dark: 0.8]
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
