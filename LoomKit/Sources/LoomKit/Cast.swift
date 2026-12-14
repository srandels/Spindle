import Foundation

public enum CastCategory: Sendable { case figure, creature, setPiece, sky, ground }

/// One thing a story can ask the weaver to put in a scene.
public struct CastEntry: Sendable {
    public let name: String
    public let category: CastCategory
    /// Pose names this entry understands; empty when it has only one.
    public let poses: [String]
    public let canHold: Bool
}

/// Everything that can appear on the cloth, by the name a story script uses.
public enum Cast {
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

    public static let entries: [CastEntry] = {
        var all: [CastEntry] = []
        for role in Role.allCases {
            all.append(CastEntry(name: role.rawValue, category: .figure, poses: Pose.names, canHold: true))
        }
        for (name, _) in aliases {
            all.append(CastEntry(name: name, category: .figure, poses: Pose.names, canHold: true))
        }
        for name in creatures {
            all.append(CastEntry(name: name, category: .creature, poses: name == "chariot" ? ["driven"] : [], canHold: false))
        }
        for name in setPieces { all.append(CastEntry(name: name, category: .setPiece, poses: [], canHold: false)) }
        for name in grounds { all.append(CastEntry(name: name, category: .ground, poses: [], canHold: false)) }
        for name in skies { all.append(CastEntry(name: name, category: .sky, poses: [], canHold: false)) }
        return all
    }()

    private static let byName: [String: CastEntry] = Dictionary(uniqueKeysWithValues: entries.map { ($0.name, $0) })

    public static func entry(_ name: String) -> CastEntry? { byName[name] }

    /// The role a figure name is drawn as, or nil if the name is not a figure.
    public static func role(_ name: String) -> Role? {
        Role(rawValue: name) ?? aliases.first { $0.0 == name }?.1
    }

    /// Draws the named thing facing right with its `feet` anchor on its ground
    /// line. An unknown name gives nil; an unknown pose or held thing falls
    /// back to the default pose and an empty hand.
    public static func draw(_ name: String, pose: String?, holds: String?, rng: inout SeededRandom) -> Drawing? {
        if let role = role(name) {
            let p = pose.flatMap(Pose.named) ?? Pose.named("stand")!
            return Human.draw(role: role, pose: p, holds: holds.flatMap(Held.init(rawValue:)), rng: &rng)
        }
        switch name {
        case "bull": return Creatures.bull()
        case "horse": return Creatures.horse()
        case "chariot": return Creatures.chariot(driven: pose == "driven", rng: &rng)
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
