/// One horizontal band of the frieze.
public struct Band: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// Every thread the same colour.
        case solid(ThreadColor)
        /// A repeating border pattern in glaze on the given ground. The tile
        /// here is the calm one; the weaver swaps in the mood's variant.
        case tile(Motif, on: ThreadColor)
        /// The open band where motifs and the wandering thread go.
        case field
    }

    public let firstRow: Int
    public let rowCount: Int
    public let kind: Kind

    public init(firstRow: Int, rowCount: Int, kind: Kind) {
        self.firstRow = firstRow
        self.rowCount = rowCount
        self.kind = kind
    }
}

/// One visual tradition: how the frieze is laid out, which borders and
/// motifs it has, and how mood changes the weave.
///
/// Adding a tradition means adding a `Style` and stories. The weaver and the
/// renderer do not change.
public struct Style: Sendable {
    public let id: String
    /// Top to bottom, covering rows 0..<130 exactly once.
    public let bands: [Band]
    public let fieldRows: Range<Int>
    /// Motifs stand with their last row on `groundRow - 1`.
    public let groundRow: Int
    public let motifs: MotifLibrary
    /// One motif in this many is woven in the accent colour.
    public let accentEvery: Int

    let borders: [Mood: (top: Motif, bottom: Motif)]
    let densities: [Mood: Double]

    public init(
        id: String, bands: [Band], groundRow: Int, motifs: MotifLibrary, accentEvery: Int,
        borders: [Mood: (top: Motif, bottom: Motif)], densities: [Mood: Double]
    ) {
        self.id = id
        self.bands = bands
        self.groundRow = groundRow
        self.motifs = motifs
        self.accentEvery = accentEvery
        self.borders = borders
        self.densities = densities
        if let field = bands.first(where: { $0.kind == .field }) {
            fieldRows = field.firstRow..<(field.firstRow + field.rowCount)
        } else {
            fieldRows = 0..<0
        }
    }

    public func borderVariants(for mood: Mood) -> (top: Motif, bottom: Motif) {
        // Every style defines calm; other moods fall back to it.
        borders[mood] ?? borders[.calm]!
    }

    /// Filler rosettes per 100 columns.
    public func density(for mood: Mood) -> Double {
        densities[mood] ?? 1
    }
}
