import Foundation

public enum CastCategory: Sendable { case figure, creature, setPiece, sky, ground }

/// One thing a story can ask the weaver to put in a scene.
public struct CastEntry: Sendable {
    public let name: String
    public let category: CastCategory
    /// Pose names this entry understands; empty when it has only one.
    public let poses: [String]
    public let canHold: Bool
    /// Where the composer puts it; differs from `category` for a bird, which is a creature staged in the sky.
    public let stagedAs: CastCategory
    /// Always placed behind the row of standing things (a mountain).
    public let alwaysBehind: Bool
    /// A sky thing that may face either way and sits lower than sun and stars (a bird).
    public let flits: Bool

    public init(name: String, category: CastCategory, poses: [String] = [], canHold: Bool = false,
                stagedAs: CastCategory? = nil, alwaysBehind: Bool = false, flits: Bool = false) {
        self.name = name
        self.category = category
        self.poses = poses
        self.canHold = canHold
        self.stagedAs = stagedAs ?? category
        self.alwaysBehind = alwaysBehind
        self.flits = flits
    }
}

/// Everything one tradition can put on the cloth, by the name a story script
/// uses, and how each is drawn. Stories, staging and weaving are handed one.
public protocol Cast: Sendable {
    var entries: [CastEntry] { get }
    /// Names of things a figure may hold.
    var heldNames: Set<String> { get }
    /// A pose by the name a story uses. The default gives the engine's eight (`Pose.named`).
    func pose(named name: String) -> Pose?
    /// A figure facing right, feet on y = 0. nil for a name that is not a figure.
    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing?
    /// Anything that is not a figure. `variant` is the pose word from the script, if any.
    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing?

    // What lets one night's cloth differ from another's. Each has a default
    // that changes nothing, so a cast may take up as many as it likes.

    /// The ways to stand in a named pose. The first is the pose itself.
    func forms(of pose: String) -> [Pose]
    /// The figure as it looks tonight. With the plain look it must be what
    /// `drawFigure` without a look draws.
    func drawFigure(_ name: String, pose: Pose, holds: String?, look: Look, rng: inout SeededRandom) -> Drawing?
    /// The thing as it looks tonight.
    func drawThing(_ name: String, variant: String?, look: Look, rng: inout SeededRandom) -> Drawing?
    /// What else there is in this tradition's world.
    var surroundings: Surroundings { get }
}

public extension Cast {
    func pose(named name: String) -> Pose? { Pose.named(name) }

    func forms(of pose: String) -> [Pose] { self.pose(named: pose).map { [$0] } ?? [] }

    func drawFigure(_ name: String, pose: Pose, holds: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        drawFigure(name, pose: pose, holds: holds, rng: &rng)
    }

    func drawThing(_ name: String, variant: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        drawThing(name, variant: variant, rng: &rng)
    }

    var surroundings: Surroundings { .none }

    func entry(_ name: String) -> CastEntry? { entries.first { $0.name == name } }

    func isFigure(_ name: String) -> Bool { entry(name)?.category == .figure }
}
