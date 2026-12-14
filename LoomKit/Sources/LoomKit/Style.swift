import Foundation

/// A stripe of the cloth's fixed decoration.
public struct Band: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// Every thread the same colour.
        case solid(ThreadColor)
        /// The key pattern, in glaze on clay. The mood chooses the variant.
        case meander
        /// The band of rays, in glaze on clay.
        case rays
        /// Where the scenes go.
        case field
    }

    public let count: Int
    public let kind: Kind

    public init(_ count: Int, _ kind: Kind) {
        self.count = count
        self.kind = kind
    }
}

/// One visual tradition: its colours, borders, edges and ornaments. Adding a tradition
/// means adding a `Style`, a cast and stories; the weaver does not change.
public struct Style: Sendable {
    public let id: String
    public let palette: Palette
    /// Charts used as ornaments in empty ground.
    public let ornaments: MotifLibrary
    /// The frieze from top to bottom: 178 threads, of which 128 are field.
    public let friezeBands: [Band]
    /// The 24 picks woven between the registers of a hanging cloth.
    public let registerBorder: [Band]
    /// The 8 threads at each side of a hanging cloth, outer edge first.
    public let selvedge: [ThreadColor]
    /// Whether the small marks of the Greek vase painters (rosettes, crosses,
    /// diamonds, zigzags) are scattered in empty ground. The style's own
    /// ornament charts are scattered either way.
    public let scattersVaseMarks: Bool
    /// The style's own drawing of crossings, edges and the ground behind
    /// figures. With none, the bands and selvedge above are all there is.
    public let dressing: (any Dressing)?

    let meanders: [Mood: Motif]
    let rayTiles: [Mood: Motif]

    /// `meanders` (14 tall) and `rayTiles` (12 tall) each need a `.calm`
    /// chart, which stands in for any mood without its own.
    public init(id: String, palette: Palette, ornaments: MotifLibrary, friezeBands: [Band], registerBorder: [Band],
                selvedge: [ThreadColor], meanders: [Mood: Motif], rayTiles: [Mood: Motif],
                scattersVaseMarks: Bool = true, dressing: (any Dressing)? = nil) {
        self.id = id
        self.palette = palette
        self.ornaments = ornaments
        self.friezeBands = friezeBands
        self.registerBorder = registerBorder
        self.selvedge = selvedge
        self.meanders = meanders
        self.rayTiles = rayTiles
        self.scattersVaseMarks = scattersVaseMarks
        self.dressing = dressing
    }

    /// 14 tall.
    public func meander(for mood: Mood) -> Motif { meanders[mood] ?? meanders[.calm]! }

    /// 12 tall.
    public func rays(for mood: Mood) -> Motif { rayTiles[mood] ?? rayTiles[.calm]! }
}
