import Foundation
import LoomKit

struct NorseCast: Cast {
    /// What the endless loom draws: no figures.
    static let calm = ["ash-tree", "raven", "horse", "longship", "mountain", "moon", "stars",
                       "elk", "bear", "owl", "whale", "turf-house", "storehouse", "birch", "rowan", "picture-stone", "geese"]

    static let creatures = ["boar", "horse", "mare", "sleipnir", "foal", "goat", "goat-cart", "ox", "wolf-cub", "wolf", "wolf-bound", "cat",
                            "midgard-serpent", "snake", "swan", "sleeping-giant", "fishing-boat"] + neighbours
    /// The wild and the tame that no story names.
    static let neighbours = ["hare", "hedgehog", "mouse", "squirrel", "otter", "fox", "bear", "elk", "reindeer", "white-reindeer", "owl", "ptarmigan", "crane",
                             "sheep", "cow", "hen", "dog", "seal", "salmon", "whale", "puffin"]
    static let birds = ["raven", "eagle", "falcon", "gull", "swallow", "geese"]
    static let setPieces = ["hall", "forge", "apple-tree", "ash-tree", "longship", "mountain", "rock", "rainbow-bridge", "wall", "fire",
                            "half-wall", "castle", "glove", "oak", "pine", "trough", "feast-table", "well", "vats", "cliff", "curtain", "stone-sledge"] + yard
    /// What stands about a farm, a shore and a wood.
    static let yard = ["turf-house", "storehouse", "fish-rack", "beehive", "loom", "cauldron", "barrels", "churn", "chest", "lamp", "ingots", "woodpile", "fence", "sledge", "skis",
                       "picture-stone", "birch", "rowan", "ferns", "mushrooms", "reeds"]
    static let grounds = ["sea", "grass", "snow", "hay"]
    static let skies = ["sun", "moon", "stars", "cloud", "northern-lights", "sparks", "hanging-lamp", "herbs", "roots", "tool-rack"]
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

    /// All of the engine's, until one is found that does not suit a garment here.
    func forms(of pose: String) -> [Pose] { Pose.forms(of: pose) }

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        drawFigure(name, pose: pose, holds: holds, look: .plain, rng: &rng)
    }

    func drawFigure(_ name: String, pose: Pose, holds: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        guard let who = Who(rawValue: name) else { return nil }
        return Folk.draw(who, pose: pose, holds: holds.flatMap(Carried.init(rawValue:)), tonight: look, rng: &rng)
    }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        drawThing(name, variant: variant, look: .plain, rng: &rng)
    }

    func drawThing(_ name: String, variant: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "raven": return Things.raven()
        case "eagle": return Things.eagle()
        case "falcon": return Things.falcon()
        case "boar": return Things.boar()
        case "horse": return Things.horse(look)
        case "hall": return Things.hall(look)
        case "forge": return Things.forge(look)
        case "apple-tree": return Things.tree(apples: true, look, rng: &rng)
        case "ash-tree": return Things.tree(apples: false, rng: &rng)
        case "longship": return Things.longship(look)
        case "mountain": return Things.mountain(look)
        case "rock": return Things.rock(look)
        case "rainbow-bridge": return Things.rainbowBridge()
        case "wall": return Things.wall()
        case "fire": return Things.fire(look)
        case "sea": return Things.sea(look)
        case "grass": return Things.grass(look, rng: &rng)
        case "sun": return Things.sun(look)
        case "moon": return Things.moon()
        case "stars": return Things.stars(look)
        case "gull": return Things.gull()
        case "mare": return Things.mare()
        case "sleipnir": return Things.sleipnir()
        case "foal": return Things.foal()
        case "goat": return Things.goat(look)
        case "goat-cart": return Things.goatCart(variant, look, rng: &rng)
        case "ox": return Things.ox()
        case "wolf-cub": return Things.wolfCub()
        case "wolf": return Things.wolf()
        case "wolf-bound": return Things.wolfBound()
        case "cat": return Things.cat(lifted: variant == "lifted")
        case "midgard-serpent": return variant == "asleep" ? Things.serpentAsleep(look) : Things.midgardSerpent(look)
        case "snake": return Things.snake()
        case "swan": return Things.swan()
        case "sleeping-giant": return Things.sleepingGiant()
        case "fishing-boat": return Things.fishingBoat(variant, look, rng: &rng)
        case "half-wall": return Things.halfWall()
        case "castle": return Things.castle()
        case "glove": return Things.glove()
        case "oak": return Things.oak(look, rng: &rng)
        case "pine": return Things.pine(look)
        case "trough": return Things.trough()
        case "feast-table": return Things.feastTable(look)
        case "well": return Things.well(eye: variant == "eye")
        case "vats": return Things.vats(look)
        case "cliff": return Things.cliff()
        case "curtain": return Things.curtain(look)
        case "stone-sledge": return Things.stoneSledge()
        case "snow": return Things.snow(rng: &rng)
        case "hay": return Things.hay(rng: &rng)
        case "white-reindeer": return Things.reindeer(look, white: true)
        case "hare": return Things.hare(look)
        case "mouse": return Things.mouse(look)
        case "hedgehog": return Things.hedgehog(look)
        case "squirrel": return Things.squirrel(look)
        case "otter": return Things.otter(look)
        case "fox": return Things.fox(look)
        case "bear": return Things.bear(look)
        case "elk": return Things.elk(look)
        case "reindeer": return Things.reindeer(look)
        case "owl": return Things.owl(look)
        case "ptarmigan": return Things.ptarmigan(look)
        case "crane": return Things.crane(look)
        case "sheep": return Things.sheep(look)
        case "cow": return Things.cow(look)
        case "hen": return Things.hen(look)
        case "dog": return Things.dog(look)
        case "seal": return Things.seal(look)
        case "salmon": return Things.salmon(look)
        case "whale": return Things.whale(look)
        case "puffin": return Things.puffin(look)
        case "swallow": return Things.swallow(look)
        case "geese": return Things.geese(look)
        case "cloud": return Things.cloud(look)
        case "northern-lights": return Things.northernLights(look)
        case "turf-house": return Things.turfHouse(look)
        case "storehouse": return Things.storehouse(look)
        case "fish-rack": return Things.fishRack(look)
        case "beehive": return Things.beehive(look)
        case "loom": return Things.loom(look)
        case "cauldron": return Things.cauldron(look)
        case "barrels": return Things.barrels(look)
        case "churn": return Things.churn(look)
        case "sparks": return Things.sparks(look)
        case "hanging-lamp": return Things.hangingLamp(look)
        case "roots": return Things.roots(look)
        case "tool-rack": return Things.toolRack(look)
        case "herbs": return Things.herbs(look)
        case "lamp": return Things.lamp(look)
        case "ingots": return Things.ingots(look)
        case "chest": return Things.chest(look)
        case "woodpile": return Things.woodpile(look)
        case "fence": return Things.fence(look)
        case "sledge": return Things.sledge(look)
        case "skis": return Things.skis(look)
        case "picture-stone": return Things.pictureStone(look)
        case "birch": return Things.birch(look)
        case "rowan": return Things.rowan(look)
        case "ferns": return Things.ferns(look)
        case "mushrooms": return Things.mushrooms(look)
        case "reeds": return Things.reeds(look)
        default: return nil
        }
    }
}
