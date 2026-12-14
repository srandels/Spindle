import Foundation

/// One scene's share of the cloth, as a dressing is told of it: the scene
/// and the crossing that goes with it. On a hanging cloth the crossing is
/// the border above the scene; on a frieze it is the gap after it.
public struct Stretch: Equatable, Sendable {
    public let layout: Layout
    /// 0 for the first scene on the cloth.
    public let scene: Int
    public let mood: Mood
    /// The mood of the scene before. For the first scene, its own.
    public let previousMood: Mood
    /// The cloth's seed. A dressing has no other source of chance.
    public let seed: UInt64
    /// Beyond the story's last scene, or on a cloth with no story.
    public let afterStory: Bool
    /// This stretch's crossing comes straight after the story's last scene.
    public let closesStory: Bool
    /// Where the running thread enters the scene, and where it leaves.
    public let threadIn: Int
    public let threadOut: Int
    /// The id of the story on the cloth, so that a dressing can keep one
    /// season, or one weather, from its first scene to its last. Nil on a
    /// cloth with no story.
    public let story: String?
    /// Who and what is in the scene, by name, left to right as the script
    /// has them: a dressing can put water under a boat and stone under a gate.
    public let names: [String]

    public init(layout: Layout, scene: Int, mood: Mood, previousMood: Mood, seed: UInt64, afterStory: Bool,
                closesStory: Bool, threadIn: Int, threadOut: Int, story: String? = nil, names: [String] = []) {
        self.story = story
        self.names = names
        self.layout = layout
        self.scene = scene
        self.mood = mood
        self.previousMood = previousMood
        self.seed = seed
        self.afterStory = afterStory
        self.closesStory = closesStory
        self.threadIn = threadIn
        self.threadOut = threadOut
    }

    /// The size a crossing must have: 224 by 24 on a hanging cloth, 12 by
    /// 128 on a frieze, where x runs along the cloth.
    public static func crossingSize(_ layout: Layout) -> (width: Int, height: Int) {
        layout == .hanging
            ? (Composer.width, layout.picksPerScene - Composer.height)
            : (layout.picksPerScene - Composer.width, Composer.height)
    }
}

/// Which edge of the cloth. On a hanging cloth, leading is the left selvedge
/// and trailing the right. On a frieze, leading is the threads above the
/// field and trailing those below.
public enum EdgeSide: Sendable {
    case leading, trailing
}

/// A style's own drawing of everything on the cloth that is not a scene's
/// figures. The weaver asks once a scene; wherever the answer is nil, or the
/// wrong size, it weaves the style's bands and selvedge instead.
///
/// Every answer must follow from the stretch alone: the same stretch, the
/// same answer. That is what lets a cloth be turned, saved and taken up again.
public protocol Dressing: Sendable {
    /// The space between two scenes, `Stretch.crossingSize` threads. The
    /// running thread, and any head or spear that stands too tall, are woven
    /// over it.
    func crossing(_ stretch: Stretch) -> Panel?

    /// What lies behind the scene: 224 by 128, in the scene panel's own
    /// coordinates in either layout. It shows only through open ground, and
    /// everything drawn keeps a rim of bare ground.
    func backdrop(_ stretch: Stretch) -> Panel?

    /// The threads of one edge at pick `j` of the stretch (0 at its first
    /// pick), outer edge first, `count` of them: the 8 of a hanging cloth's
    /// selvedge, or the threads above or below a frieze's field.
    func edge(_ stretch: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]?
}

extension Dressing {
    public func crossing(_ stretch: Stretch) -> Panel? { nil }
    public func backdrop(_ stretch: Stretch) -> Panel? { nil }
    public func edge(_ stretch: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]? { nil }
}
