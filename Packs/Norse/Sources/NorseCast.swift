import Foundation
import LoomKit

struct NorseCast: Cast {
    /// What the endless loom draws: no figures.
    static let calm = ["ash-tree", "raven", "horse", "longship", "mountain", "moon", "stars"]

    static let creatures = ["boar", "horse", "mare", "sleipnir", "foal", "goat", "goat-cart", "ox", "wolf-cub", "wolf", "wolf-bound", "cat",
                            "midgard-serpent", "snake", "swan", "sleeping-giant", "fishing-boat"]
    static let birds = ["raven", "eagle", "falcon", "gull"]
    static let setPieces = ["hall", "forge", "apple-tree", "ash-tree", "longship", "mountain", "rock", "rainbow-bridge", "wall", "fire",
                            "half-wall", "castle", "glove", "oak", "pine", "trough", "feast-table", "well", "vats", "cliff", "curtain", "stone-sledge"]
    static let grounds = ["sea", "grass", "snow", "hay"]
    static let skies = ["sun", "moon", "stars"]
    /// Things drawn more than one way, and the words a story uses for each.
    static let variants = ["goat-cart": ["driven", "bridal"], "cat": ["lifted"], "fishing-boat": ["rowed", "hauling"], "midgard-serpent": ["asleep"], "well": ["eye"]]
    static let behind: Set<String> = ["mountain", "rainbow-bridge"]

    let entries: [CastEntry] = {
        var all = Who.allCases.map { CastEntry(name: $0.rawValue, category: .figure, poses: Pose.names, canHold: true) }
        for name in creatures { all.append(CastEntry(name: name, category: .creature, poses: variants[name] ?? [])) }
        for name in birds { all.append(CastEntry(name: name, category: .creature, stagedAs: .sky, flits: true)) }
        for name in setPieces { all.append(CastEntry(name: name, category: .setPiece, poses: variants[name] ?? [], alwaysBehind: behind.contains(name))) }
        for name in grounds { all.append(CastEntry(name: name, category: .ground)) }
        for name in skies { all.append(CastEntry(name: name, category: .sky)) }
        return all
    }()

    let heldNames = Set(Carried.allCases.map(\.rawValue))

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard let who = Who(rawValue: name) else { return nil }
        return Folk.draw(who, pose: pose, holds: holds.flatMap(Carried.init(rawValue:)), rng: &rng)
    }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "raven": return Things.raven()
        case "eagle": return Things.eagle()
        case "falcon": return Things.falcon()
        case "boar": return Things.boar()
        case "horse": return Things.horse()
        case "hall": return Things.hall()
        case "forge": return Things.forge()
        case "apple-tree": return Things.tree(apples: true, rng: &rng)
        case "ash-tree": return Things.tree(apples: false, rng: &rng)
        case "longship": return Things.longship()
        case "mountain": return Things.mountain()
        case "rock": return Things.rock()
        case "rainbow-bridge": return Things.rainbowBridge()
        case "wall": return Things.wall()
        case "fire": return Things.fire()
        case "sea": return Things.sea()
        case "grass": return Things.grass(rng: &rng)
        case "sun": return Things.sun()
        case "moon": return Things.moon()
        case "stars": return Things.stars()
        case "gull": return Things.gull()
        case "mare": return Things.mare()
        case "sleipnir": return Things.sleipnir()
        case "foal": return Things.foal()
        case "goat": return Things.goat()
        case "goat-cart": return Things.goatCart(variant, rng: &rng)
        case "ox": return Things.ox()
        case "wolf-cub": return Things.wolfCub()
        case "wolf": return Things.wolf()
        case "wolf-bound": return Things.wolfBound()
        case "cat": return Things.cat(lifted: variant == "lifted")
        case "midgard-serpent": return variant == "asleep" ? Things.serpentAsleep() : Things.midgardSerpent()
        case "snake": return Things.snake()
        case "swan": return Things.swan()
        case "sleeping-giant": return Things.sleepingGiant()
        case "fishing-boat": return Things.fishingBoat(variant, rng: &rng)
        case "half-wall": return Things.halfWall()
        case "castle": return Things.castle()
        case "glove": return Things.glove()
        case "oak": return Things.oak(rng: &rng)
        case "pine": return Things.pine()
        case "trough": return Things.trough()
        case "feast-table": return Things.feastTable()
        case "well": return Things.well(eye: variant == "eye")
        case "vats": return Things.vats()
        case "cliff": return Things.cliff()
        case "curtain": return Things.curtain()
        case "stone-sledge": return Things.stoneSledge()
        case "snow": return Things.snow(rng: &rng)
        case "hay": return Things.hay(rng: &rng)
        default: return nil
        }
    }
}
