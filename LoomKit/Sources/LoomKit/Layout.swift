import Foundation

/// How the cloth is laid out. A hanging cloth is woven downward in stacked
/// registers, as on a warp-weighted loom; a frieze runs sideways like the
/// band round a vase.
public enum Layout: String, Codable, Sendable {
    case hanging, frieze

    /// Threads across the cloth: its fixed dimension.
    public var across: Int { self == .hanging ? 240 : 178 }

    /// Picks one scene takes, with its border (hanging) or gap (frieze).
    public var picksPerScene: Int { self == .hanging ? 152 : 236 }

    public var flow: Flow { self == .hanging ? .down : .right }
}
