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
                                                  ("wani", ["swim", "ridden"]), ("fishes", []),
                                                  // About the place: no story asks for them by name.
                                                  ("crane", []), ("heron", []), ("crow", []), ("ducks", []), ("cat", ["sit", "walk", "sleep"]),
                                                  ("fox", ["stride", "sit"]), ("white-fox", ["stride", "sit"]), ("tanuki", []), ("frog", []), ("crab", []),
                                                  ("shrimp", []), ("seahorse", []), ("moon-hare", []), ("paper-crane", []),
                                                  ("cranes", []), ("geese", []), ("plovers", []), ("butterflies", []), ("dragonflies", []), ("fireflies", []), ("small-fry", [])]
    static let birds: Set<String> = ["pheasant", "magpie", "fishes", "cranes", "geese", "plovers", "butterflies", "dragonflies", "fireflies", "small-fry"]
    static let setPieces = ["peach", "pine", "farmhouse", "washing-rock", "boat", "gate", "far-mountain", "loom", "bridge", "bamboo",
                            "bamboo-grove", "shining-bamboo", "tiny-girl", "hall", "screen", "fire", "ship", "fishing-boat", "basket-boat",
                            "sea-palace", "coral", "well-tree", "smoke-box", "mirror-stand", "gold", "mortar", "small-box", "big-box",
                            "inn", "maple", "cherry-tree", "fallen-pine", "smoking-mountain", "moon-carriage",
                            "plum", "wisteria", "willow", "camellia", "chrysanthemums", "pampas", "irises", "lotus", "koi-pond",
                            "stone-lantern", "torii", "shrine", "hearth", "lamp", "flower-vase", "koto", "water-jar", "spinning-wheel",
                            "well", "persimmons", "sheaves", "waterwheel", "cloth-rack", "umbrella-drying", "snowman", "net-mender",
                            "fish-rack", "far-sails", "shells", "kelp"]
    /// Set pieces that come in more than one state.
    static let states: [String: [String]] = ["cherry-tree": ["bare", "bloom", "climbed"], "small-box": ["shut", "open"], "big-box": ["shut", "open"],
                                             "well-tree": ["alone", "climbed"], "fallen-pine": ["alone", "crossed"]]
    static let grounds = ["road", "river", "sea", "island", "star-river", "grass", "seabed", "snowfield",
                          "mats", "stepping-stones", "fallen-petals", "fallen-leaves", "paddy"]
    static let skies = ["moon", "stars", "kite"]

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
        case "crane": return Things.crane(look)
        case "heron": return Things.heron(look)
        case "crow": return Things.crow(look)
        case "ducks": return Things.ducks(look)
        case "cat": return Things.cat(variant, look)
        case "fox": return Things.fox(variant, look)
        case "white-fox": return Things.fox(variant, white: true, look)
        case "tanuki": return Things.tanuki(look)
        case "frog": return Things.frog(look)
        case "crab": return Things.crab(look)
        case "small-fry": return Things.smallFry(look)
        case "shrimp": return Things.shrimp()
        case "seahorse": return Things.seahorse(look)
        case "moon-hare": return Things.moonHare()
        case "paper-crane": return Things.paperCrane(look)
        case "cranes": return Things.cranes(look)
        case "geese": return Things.geese(look)
        case "plovers": return Things.plovers(look)
        case "butterflies": return Things.butterflies(look)
        case "dragonflies": return Things.dragonflies(look)
        case "fireflies": return Things.fireflies(look)
        case "plum": return Things.plum(look)
        case "wisteria": return Things.wisteria(look)
        case "willow": return Things.willow(look: look, rng: &rng)
        case "camellia": return Things.camellia(look)
        case "chrysanthemums": return Things.chrysanthemums(look)
        case "pampas": return Things.pampas(look: look, rng: &rng)
        case "irises": return Things.irises(look)
        case "lotus": return Things.lotus(look)
        case "koi-pond": return Things.koiPond(look)
        case "stone-lantern": return Things.stoneLantern(look)
        case "torii": return Things.torii(look)
        case "shrine": return Things.shrine(look)
        case "hearth": return Things.hearth(look)
        case "lamp": return Things.lamp(look)
        case "flower-vase": return Things.flowerVase(look)
        case "koto": return Things.koto(look)
        case "water-jar": return Things.waterJar(look)
        case "spinning-wheel": return Things.spinningWheel(look)
        case "well": return Things.well(look)
        case "persimmons": return Things.persimmons(look)
        case "sheaves": return Things.sheaves(look)
        case "waterwheel": return Things.waterwheel(look)
        case "cloth-rack": return Things.clothRack(look)
        case "umbrella-drying": return Things.umbrella(look)
        case "snowman": return Things.snowman(look)
        case "net-mender": return Things.netMender(look)
        case "fish-rack": return Things.fishRack(look)
        case "far-sails": return Things.farSails(look)
        case "shells": return Things.shells(look)
        case "kelp": return Things.kelp(look: look, rng: &rng)
        case "mats": return Things.mats()
        case "stepping-stones": return Things.steppingStones(rng: &rng)
        case "fallen-petals": return Things.fallen(leaves: false, rng: &rng)
        case "fallen-leaves": return Things.fallen(leaves: true, rng: &rng)
        case "paddy": return Things.paddy(rng: &rng)
        case "kite": return Things.kite(look)
        default: return nil
        }
    }
}
