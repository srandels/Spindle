import Foundation

/// The cast of the Greek myths: everything that can appear on their cloth, by
/// the name a story script uses.
public struct GreekCast: Cast {
    /// What the endless loom draws from.
    public static let calm = ["dolphin", "bird", "owl", "deer", "ship", "tree", "olive", "waves", "stars", "moon"]

    public init() {}

    /// Story names that are a role under another name.
    private static let aliases: [(String, Role)] = [
        ("theseus", .hero), ("ariadne", .maiden), ("minos", .king), ("aegeus", .king),
        ("persephone", .maiden), ("demeter", .queen), ("hades", .god), ("zeus", .god), ("arachne", .weaver),
        ("baucis", .crone), ("philemon", .elder), ("echo", .maiden), ("narcissus", .youth), ("hera", .queen),
        ("arion", .youth), ("periander", .king), ("aethra", .queen), ("pittheus", .elder),
        ("psyche", .maiden), ("aphrodite", .goddess),
        ("orpheus", .youth), ("eurydice", .maiden), ("charon", .elder), ("jason", .hero)
    ]

    private static let creatures = ["bull", "horse", "chariot", "owl", "spider", "dolphin", "bird", "snake", "cerberus", "deer", "fish", "goose"]
    private static let setPieces = ["ship", "labyrinth", "loom", "tapestry", "tree", "olive", "pomegranate-tree", "column",
                                    "temple", "throne", "gate", "rock", "mountain", "cave", "amphora", "altar", "tripod",
                                    "hut", "pool", "table", "twin-trees", "narcissus-flower"]
    private static let grounds = ["waves", "wheat-field", "flowers", "reeds"]
    private static let skies = ["sun", "moon", "stars", "clouds"]

    private static let all: [CastEntry] = {
        var all: [CastEntry] = []
        for role in Role.allCases {
            all.append(CastEntry(name: role.rawValue, category: .figure, poses: Pose.names, canHold: true))
        }
        for (name, _) in aliases {
            all.append(CastEntry(name: name, category: .figure, poses: Pose.names, canHold: true))
        }
        for name in creatures {
            // A bird is a creature, but it is staged in the sky.
            all.append(CastEntry(name: name, category: .creature, poses: name == "chariot" ? ["driven"] : [],
                                 stagedAs: name == "bird" ? .sky : nil, flits: name == "bird"))
        }
        for name in setPieces { all.append(CastEntry(name: name, category: .setPiece, alwaysBehind: name == "mountain")) }
        for name in grounds { all.append(CastEntry(name: name, category: .ground)) }
        for name in skies { all.append(CastEntry(name: name, category: .sky)) }
        return all
    }()

    public var entries: [CastEntry] { GreekCast.all }

    public let heldNames = Set(Held.allCases.map(\.rawValue))

    /// The role a figure name is drawn as, or nil if the name is not a figure.
    public static func role(_ name: String) -> Role? {
        Role(rawValue: name) ?? aliases.first { $0.0 == name }?.1
    }

    /// An unknown held thing gives an empty hand.
    public func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard let role = GreekCast.role(name) else { return nil }
        return Human.draw(role: role, pose: pose, holds: holds.flatMap(Held.init(rawValue:)), rng: &rng)
    }

    /// Faces right with its `feet` anchor on its ground line.
    public func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "bull": return Creatures.bull()
        case "horse": return Creatures.horse()
        case "chariot": return Creatures.chariot(driven: variant == "driven", rng: &rng)
        case "owl": return Creatures.owl()
        case "spider": return Creatures.spider()
        case "dolphin": return Creatures.dolphin()
        case "bird": return Creatures.bird()
        case "snake": return Creatures.snake()
        case "cerberus": return Creatures.cerberus()
        case "deer": return Creatures.deer()
        case "fish": return Creatures.fish()
        case "goose": return Creatures.goose()
        case "ship": return SetPieces.ship()
        case "labyrinth": return SetPieces.labyrinth()
        case "loom": return SetPieces.loom(woven: 0.3, picture: false)
        case "tapestry": return SetPieces.loom(woven: 0.86, picture: true)
        case "tree": return SetPieces.tree(rng: &rng)
        case "olive": return SetPieces.olive(rng: &rng)
        case "pomegranate-tree": return SetPieces.pomegranateTree(rng: &rng)
        case "column": return SetPieces.column()
        case "temple": return SetPieces.temple()
        case "throne": return SetPieces.throne()
        case "gate": return SetPieces.gate()
        case "rock": return SetPieces.rock()
        case "mountain": return SetPieces.mountain()
        case "cave": return SetPieces.cave()
        case "amphora": return SetPieces.amphora()
        case "altar": return SetPieces.altar()
        case "tripod": return SetPieces.tripod()
        case "hut": return SetPieces.hut()
        case "pool": return SetPieces.pool()
        case "table": return SetPieces.table()
        case "twin-trees": return SetPieces.twinTrees(rng: &rng)
        case "narcissus-flower": return SetPieces.narcissusFlower()
        case "waves": return SetPieces.waves()
        case "wheat-field": return SetPieces.wheatField(rng: &rng)
        case "flowers": return SetPieces.flowers(rng: &rng)
        case "reeds": return SetPieces.reeds(rng: &rng)
        case "sun": return SetPieces.sun()
        case "moon": return SetPieces.moon()
        case "stars": return SetPieces.stars(rng: &rng)
        case "clouds": return SetPieces.clouds()
        default: return nil
        }
    }
}
