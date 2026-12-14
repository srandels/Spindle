import Foundation
import LoomKit

struct NorseCast: Cast {
    /// What the endless loom draws: no figures.
    static let calm = ["ash-tree", "raven", "horse", "longship", "mountain", "moon", "stars"]

    static let creatures = ["boar", "horse"]
    static let birds = ["raven", "eagle", "falcon"]
    static let setPieces = ["hall", "forge", "apple-tree", "ash-tree", "longship", "mountain", "rock", "rainbow-bridge", "wall", "fire"]
    static let grounds = ["sea", "grass"]
    static let skies = ["sun", "moon", "stars"]
    static let behind: Set<String> = ["mountain", "rainbow-bridge"]

    let entries: [CastEntry] = {
        var all = Who.allCases.map { CastEntry(name: $0.rawValue, category: .figure, poses: Pose.names, canHold: true) }
        for name in creatures { all.append(CastEntry(name: name, category: .creature)) }
        for name in birds { all.append(CastEntry(name: name, category: .creature, stagedAs: .sky, flits: true)) }
        for name in setPieces { all.append(CastEntry(name: name, category: .setPiece, alwaysBehind: behind.contains(name))) }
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
        default: return nil
        }
    }
}
