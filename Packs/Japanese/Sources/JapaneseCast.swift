import Foundation
import LoomKit

struct JapaneseCast: Cast {
    /// What the endless loom draws, a cherry blossom storm: no figures.
    static let calm = ["pine", "pheasant", "far-mountain", "moon", "bamboo"]

    static let creatures: [(String, [String])] = [("dog", ["sit", "stride", "stand"]), ("monkey", ["sit", "stride", "reach"]),
                                                  ("ox", ["stand", "stride"]), ("pheasant", []), ("magpie", [])]
    static let birds: Set<String> = ["pheasant", "magpie"]
    static let setPieces = ["peach", "pine", "farmhouse", "washing-rock", "boat", "gate", "far-mountain", "loom", "bridge", "bamboo"]
    static let grounds = ["road", "river", "sea", "island", "star-river", "grass"]
    static let skies = ["moon", "stars"]

    let entries: [CastEntry] = {
        var all = Who.allCases.map { CastEntry(name: $0.rawValue, category: .figure, poses: Pose.names, canHold: true) }
        for (name, poses) in creatures {
            all.append(CastEntry(name: name, category: .creature, poses: poses, stagedAs: birds.contains(name) ? .sky : nil, flits: birds.contains(name)))
        }
        for name in setPieces { all.append(CastEntry(name: name, category: .setPiece, alwaysBehind: name == "far-mountain")) }
        for name in grounds { all.append(CastEntry(name: name, category: .ground)) }
        for name in skies { all.append(CastEntry(name: name, category: .sky)) }
        return all
    }()

    let heldNames = Set(Carried.allCases.map(\.rawValue))

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard let who = Who(rawValue: name) else { return nil }
        return Person.draw(who, pose: pose, holds: holds.flatMap(Carried.init(rawValue:)), rng: &rng)
    }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        switch name {
        case "dog": return Things.dog(variant)
        case "monkey": return Things.monkey(variant)
        case "pheasant": return Things.pheasant()
        case "peach": return Things.peach()
        case "pine": return Things.pine(rng: &rng)
        case "farmhouse": return Things.farmhouse()
        case "washing-rock": return Things.washingRock()
        case "boat": return Things.boat()
        case "gate": return Things.gate()
        case "far-mountain": return Things.farMountain()
        case "moon": return Things.moon()
        case "road": return Things.road(rng: &rng)
        case "river": return Things.river()
        case "sea": return Things.sea()
        case "island": return Things.island()
        case "ox": return Things.ox(variant)
        case "magpie": return Things.magpie()
        case "loom": return Things.loom()
        case "bridge": return Things.bridge()
        case "bamboo": return Things.bamboo(rng: &rng)
        case "star-river": return Things.starRiver(rng: &rng)
        case "grass": return Things.grass(rng: &rng)
        case "stars": return Things.stars()
        default: return nil
        }
    }
}
