import Foundation
import LoomKit

/// The cast of the Greek myths: everything that can appear on their cloth, by
/// the name a story script uses.
struct GreekCast: Cast {
    /// What the endless loom draws from.
    static let calm = ["dolphin", "bird", "owl", "deer", "ship", "tree", "olive", "waves", "stars", "moon"]

    init() {}

    /// Story names that are a role under another name.
    private static let aliases: [(String, Role)] = [
        ("theseus", .hero), ("ariadne", .maiden), ("minos", .king), ("aegeus", .king),
        ("persephone", .maiden), ("demeter", .queen), ("hades", .god), ("zeus", .god), ("arachne", .weaver),
        ("baucis", .crone), ("philemon", .elder), ("echo", .maiden), ("narcissus", .youth), ("hera", .queen),
        ("arion", .youth), ("periander", .king), ("aethra", .queen), ("pittheus", .elder),
        ("psyche", .maiden), ("aphrodite", .goddess),
        ("orpheus", .youth), ("eurydice", .maiden), ("charon", .elder), ("jason", .hero)
    ]

    private static let creatures = ["bull", "horse", "chariot", "owl", "spider", "dolphin", "bird", "snake", "cerberus", "deer", "fish", "goose",
                                    "hare", "fox", "hound", "goat", "sheep", "rooster", "crane", "tortoise", "frog", "lizard", "lion", "boar",
                                    "octopus", "leaping-fish", "crab", "swallow", "dove", "bats", "butterfly", "bees", "pegasus", "hippocamp"]
    /// Creatures of the air, staged in the sky.
    private static let aloft: Set<String> = ["bird", "swallow", "dove", "bats", "butterfly", "bees"]
    /// People with no part in any story.
    private static let folk = ["shepherd", "fisher", "water-carrier", "piper", "spinner", "potter", "child", "olive-picker"]
    private static let setPieces = ["ship", "labyrinth", "loom", "tapestry", "tree", "olive", "pomegranate-tree", "column",
                                    "temple", "throne", "gate", "rock", "mountain", "cave", "amphora", "altar", "tripod",
                                    "hut", "pool", "table", "twin-trees", "narcissus-flower",
                                    "krater", "water-jar", "storage-jars", "wool-basket", "brazier", "lampstand", "couch", "chest", "fountain", "well",
                                    "beehives", "plough", "fishing-net", "rowing-boat", "stele", "lyre-stand", "olive-basket", "sphinx",
                                    "cypress", "palm", "vine", "fig-tree", "oak", "lily"]
    private static let grounds = ["waves", "wheat-field", "flowers", "reeds", "asphodel", "shells", "grass"]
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
                                 stagedAs: aloft.contains(name) ? .sky : nil, flits: aloft.contains(name)))
        }
        for name in folk { all.append(CastEntry(name: name, category: .creature)) }
        for name in setPieces { all.append(CastEntry(name: name, category: .setPiece, alwaysBehind: name == "mountain")) }
        for name in grounds { all.append(CastEntry(name: name, category: .ground)) }
        for name in skies { all.append(CastEntry(name: name, category: .sky)) }
        return all
    }()

    var entries: [CastEntry] { GreekCast.all }

    let heldNames = Set(Held.allCases.map(\.rawValue))

    /// The role a figure name is drawn as, or nil if the name is not a figure.
    static func role(_ name: String) -> Role? {
        Role(rawValue: name) ?? aliases.first { $0.0 == name }?.1
    }

    /// An unknown held thing gives an empty hand.
    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        drawFigure(name, pose: pose, holds: holds, look: .plain, rng: &rng)
    }

    /// Dressed for the night. See `Wardrobe`.
    func drawFigure(_ name: String, pose: Pose, holds: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        guard let role = GreekCast.role(name) else { return nil }
        return Human.draw(role: role, pose: pose, holds: holds.flatMap(Held.init(rawValue:)), look: look, rng: &rng)
    }

    func forms(of pose: String) -> [Pose] { Pose.forms(of: pose) }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        drawThing(name, variant: variant, look: .plain, rng: &rng)
    }

    /// Faces right with its `feet` anchor on its ground line.
    func drawThing(_ name: String, variant: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "hare": return SmallLives.hare()
        case "fox": return SmallLives.fox()
        case "hound": return SmallLives.hound(look)
        case "goat": return SmallLives.goat(look)
        case "sheep": return SmallLives.sheep(look)
        case "rooster": return SmallLives.rooster()
        case "crane": return SmallLives.crane()
        case "tortoise": return SmallLives.tortoise()
        case "frog": return SmallLives.frog()
        case "lizard": return SmallLives.lizard()
        case "lion": return SmallLives.lion()
        case "boar": return SmallLives.boar()
        case "octopus": return SmallLives.octopus()
        case "leaping-fish": return SmallLives.leapingFish()
        case "crab": return SmallLives.crab()
        case "swallow": return SmallLives.swallow()
        case "dove": return SmallLives.dove()
        case "bats": return SmallLives.bats()
        case "butterfly": return SmallLives.butterfly(look)
        case "bees": return SmallLives.bees()
        case "pegasus": return SmallLives.pegasus()
        case "hippocamp": return SmallLives.hippocamp()
        case "sphinx": return SmallLives.sphinx()
        case "shepherd": return Folk.shepherd(look, rng: &rng)
        case "fisher": return Folk.fisher(look, rng: &rng)
        case "water-carrier": return Folk.waterCarrier(look, rng: &rng)
        case "piper": return Folk.piper(look, rng: &rng)
        case "spinner": return Folk.spinner(look, rng: &rng)
        case "potter": return Folk.potter(look, rng: &rng)
        case "child": return Folk.child(look, rng: &rng)
        case "olive-picker": return Folk.olivePicker(look, rng: &rng)
        case "krater": return Household.krater(look)
        case "water-jar": return Household.waterJar(look)
        case "storage-jars": return Household.storageJars()
        case "wool-basket": return Household.woolBasket()
        case "brazier": return Household.brazier()
        case "lampstand": return Household.lampstand()
        case "couch": return Household.couch(look)
        case "chest": return Household.chest(look)
        case "fountain": return Household.fountain()
        case "well": return Household.wellHead()
        case "beehives": return Household.beehives()
        case "plough": return Household.plough()
        case "fishing-net": return Household.fishingNet()
        case "rowing-boat": return Household.rowingBoat()
        case "stele": return Household.stele()
        case "lyre-stand": return Household.lyreOnPeg()
        case "olive-basket": return Household.oliveBasket()
        case "cypress": return Household.cypress(look)
        case "palm": return Household.palm()
        case "vine": return Household.vine(look)
        case "fig-tree": return Household.fig(rng: &rng)
        case "oak": return Household.oak(rng: &rng)
        case "lily": return Household.lily()
        case "asphodel": return Household.asphodel(rng: &rng)
        case "shells": return Household.shells(rng: &rng)
        case "grass": return Household.grass(rng: &rng)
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
        case "ship": return SetPieces.ship(look)
        case "labyrinth": return SetPieces.labyrinth()
        case "loom": return SetPieces.loom(woven: 0.3, picture: false)
        case "tapestry": return SetPieces.loom(woven: 0.86, picture: true)
        case "tree": return SetPieces.tree(rng: &rng)
        case "olive": return SetPieces.olive(rng: &rng)
        case "pomegranate-tree": return SetPieces.pomegranateTree(rng: &rng)
        case "column": return SetPieces.column()
        case "temple": return SetPieces.temple(look)
        case "throne": return SetPieces.throne()
        case "gate": return SetPieces.gate()
        case "rock": return SetPieces.rock()
        case "mountain": return SetPieces.mountain()
        case "cave": return SetPieces.cave()
        case "amphora": return SetPieces.amphora(look)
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
