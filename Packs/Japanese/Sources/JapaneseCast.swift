import Foundation
import LoomKit

struct JapaneseCast: Cast {
    /// What the endless loom draws, a cherry blossom storm: no figures.
    static let calm = ["pine", "pheasant", "far-mountain", "moon", "bamboo"]

    static let creatures: [(String, [String])] = [("dog", ["sit", "stride", "stand"]), ("monkey", ["sit", "stride", "reach"]),
                                                  ("ox", ["stand", "stride"]), ("pheasant", []), ("magpie", []),
                                                  ("white-dog", ["sit", "stride", "stand"]), ("bear", ["stand", "sit", "ridden"]), ("hare", []), ("deer", []),
                                                  ("sparrow", []), ("swallow", []), ("turtle", ["stand", "ridden"]),
                                                  ("jellyfish", ["walk", "ridden", "soft"]), ("octopus", []), ("bream", []),
                                                  ("wani", ["swim", "ridden"]), ("fishes", [])]
    static let birds: Set<String> = ["pheasant", "magpie", "fishes"]
    static let setPieces = ["peach", "pine", "farmhouse", "washing-rock", "boat", "gate", "far-mountain", "loom", "bridge", "bamboo",
                            "bamboo-grove", "shining-bamboo", "tiny-girl", "hall", "screen", "fire", "ship", "fishing-boat", "basket-boat",
                            "sea-palace", "coral", "well-tree", "smoke-box", "mirror-stand", "gold", "mortar", "small-box", "big-box",
                            "inn", "maple", "cherry-tree", "fallen-pine", "smoking-mountain", "moon-carriage"]
    /// Set pieces that come in more than one state.
    static let states: [String: [String]] = ["cherry-tree": ["bare", "bloom", "climbed"], "small-box": ["shut", "open"], "big-box": ["shut", "open"],
                                             "well-tree": ["alone", "climbed"], "fallen-pine": ["alone", "crossed"]]
    static let grounds = ["road", "river", "sea", "island", "star-river", "grass", "seabed", "snowfield"]
    static let skies = ["moon", "stars"]

    let entries: [CastEntry] = {
        var all = Who.allCases.map { CastEntry(name: $0.rawValue, category: .figure, poses: Pose.names, canHold: true) }
        for (name, poses) in creatures {
            all.append(CastEntry(name: name, category: .creature, poses: poses, stagedAs: birds.contains(name) ? .sky : nil, flits: birds.contains(name)))
        }
        for name in setPieces {
            all.append(CastEntry(name: name, category: .setPiece, poses: states[name] ?? [], alwaysBehind: name == "far-mountain" || name == "smoking-mountain"))
        }
        for name in grounds { all.append(CastEntry(name: name, category: .ground)) }
        for name in skies { all.append(CastEntry(name: name, category: .sky)) }
        return all
    }()

    let heldNames = Set(Carried.allCases.map(\.rawValue))

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard let who = Who(rawValue: name) else { return nil }
        return Person.draw(who, pose: pose, holds: holds.flatMap(Carried.init(rawValue:)), rng: &rng)
    }

    func drawFigure(_ name: String, pose: Pose, holds: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        guard let who = Who(rawValue: name) else { return nil }
        return Person.draw(who, pose: pose, holds: holds.flatMap(Carried.init(rawValue:)), look: look, rng: &rng)
    }

    func forms(of pose: String) -> [Pose] { Pose.forms(of: pose) }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        drawThing(name, variant: variant, look: .plain, rng: &rng)
    }

    func drawThing(_ name: String, variant: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "dog": return Things.dog(variant, look: look)
        case "monkey": return Things.monkey(variant)
        case "pheasant": return Things.pheasant(look)
        case "peach": return Things.peach(look)
        case "pine": return Things.pine(look: look, rng: &rng)
        case "farmhouse": return Things.farmhouse(look)
        case "washing-rock": return Things.washingRock()
        case "boat": return Things.boat(look: look)
        case "gate": return Things.gate()
        case "far-mountain": return Things.farMountain(look)
        case "moon": return Things.moon(look)
        case "road": return Things.road(rng: &rng)
        case "river": return Things.river(look)
        case "sea": return Things.sea(look)
        case "island": return Things.island()
        case "ox": return Things.ox(variant, look: look)
        case "magpie": return Things.magpie()
        case "loom": return Things.loom(look)
        case "bridge": return Things.bridge()
        case "bamboo": return Things.bamboo(look: look, rng: &rng)
        case "star-river": return Things.starRiver(rng: &rng)
        case "grass": return Things.grass(rng: &rng)
        case "stars": return Things.stars()
        case "white-dog": return Things.dog(variant, spots: false, look: look)
        case "bear": return Things.bear(variant)
        case "hare": return Things.hare(look)
        case "deer": return Things.deer()
        case "sparrow": return Things.sparrow()
        case "swallow": return Things.swallow()
        case "turtle": return Things.turtle(variant, look: look)
        case "jellyfish": return Things.jellyfish(variant, look: look)
        case "octopus": return Things.octopus(look)
        case "bream": return Things.bream()
        case "wani": return Things.wani(variant, look: look)
        case "fishes": return Things.fishes()
        case "bamboo-grove": return Things.bambooGrove(look: look, rng: &rng)
        case "shining-bamboo": return Things.shiningBamboo()
        case "tiny-girl": return Things.tinyGirlInBasket()
        case "hall": return Things.hall(look)
        case "screen": return Things.screen(look)
        case "fire": return Things.fire()
        case "ship": return Things.ship(look)
        case "fishing-boat": return Things.fishingBoat()
        case "basket-boat": return Things.basketBoat()
        case "sea-palace": return Things.seaPalace(look)
        case "coral": return Things.coral(look: look, rng: &rng)
        case "well-tree": return Things.wellTree(variant)
        case "smoke-box": return Things.smokeBox()
        case "mirror-stand": return Things.mirrorStand(look)
        case "gold": return Things.gold()
        case "mortar": return Things.mortar()
        case "small-box": return Things.smallBox(variant, look: look)
        case "big-box": return Things.bigBox(variant, look: look)
        case "inn": return Things.inn(look)
        case "maple": return Things.maple(look: look, rng: &rng)
        case "cherry-tree": return Things.cherryTree(variant, look: look)
        case "fallen-pine": return Things.fallenPine(variant)
        case "smoking-mountain": return Things.smokingMountain()
        case "moon-carriage": return Things.moonCarriage()
        case "seabed": return Things.seabed(rng: &rng)
        case "snowfield": return Things.snowfield(rng: &rng)
        default: return nil
        }
    }
}
