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

/// One visual tradition: its borders, edges and ornaments. Adding a tradition
/// means adding a `Style`, a cast and stories; the weaver does not change.
public struct Style: Sendable {
    public let id: String
    /// Charts used as ornaments in empty ground.
    public let ornaments: MotifLibrary
    /// The frieze from top to bottom: 178 threads, of which 128 are field.
    public let friezeBands: [Band]
    /// The 24 picks woven between the registers of a hanging cloth.
    public let registerBorder: [Band]
    /// The 8 threads at each side of a hanging cloth, outer edge first.
    public let selvedge: [ThreadColor]

    let meanders: [Mood: Motif]
    let rayTiles: [Mood: Motif]

    /// 14 tall.
    public func meander(for mood: Mood) -> Motif { meanders[mood] ?? meanders[.calm]! }

    /// 12 tall.
    public func rays(for mood: Mood) -> Motif { rayTiles[mood] ?? rayTiles[.calm]! }
}
