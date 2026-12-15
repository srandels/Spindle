import Foundation

/// What one night's cloth has decided for itself, and keeps from its first
/// scene to its last. Everything follows from the cloth's seed.
public struct Night: Equatable, Sendable {
    /// Nil on the plain night, on which every choice is the first.
    let seed: UInt64?

    public init(seed: UInt64) { self.seed = seed }
    private init() { seed = nil }

    /// Everything as it was first drawn: for pictures of the cast, and tests.
    public static let plain = Night()

    /// How someone is dressed tonight. `nth` tells apart two people a scene
    /// calls by one name: the second maiden is not the first one's twin.
    public func look(for name: String, nth: Int = 0) -> Look {
        guard let seed else { return .plain }
        return Look(seed: hash2(nth, 0x100C, seed: seed ^ Night.code(name)))
    }

    /// One of `count` choices for the whole cloth. Give each question its own `slot`.
    public func choice(_ slot: Int, of count: Int) -> Int {
        guard let seed, count > 1 else { return 0 }
        return Int(hash2(slot, 0xC401CE, seed: seed) % UInt64(count))
    }

    /// The name as a number. Not `hashValue`, which differs from run to run.
    private static func code(_ name: String) -> UInt64 {
        name.utf8.reduce(0xCBF2_9CE4_8422_2325) { ($0 ^ UInt64($1)) &* 0x0000_0100_0000_01B3 }
    }
}

/// One person's or thing's appearance for a night. A cast asks it questions
/// while drawing: which of these three hems, which of these four hats. The
/// first choice is always how the thing was first drawn.
public struct Look: Equatable, Sendable {
    let seed: UInt64?

    init(seed: UInt64?) { self.seed = seed }

    public static let plain = Look(seed: nil)

    /// One of `count` choices. Give each question its own `slot`, and the
    /// answer is the same in every scene of the night.
    public func choice(_ slot: Int, of count: Int) -> Int {
        guard let seed, count > 1 else { return 0 }
        return Int(hash2(slot, 0x1007, seed: seed) % UInt64(count))
    }
}

/// A small figure made from the seed, for a style to set into its first
/// border: the mark of whoever wove this cloth. Its halves mirror each other
/// every way, so it can never turn out to be a sign with a direction, such as
/// a hooked cross.
public enum WeaversMark {
    public static let size = 15

    public static func motif(seed: UInt64) -> Motif {
        let half = size / 2
        // Grown outward from the middle, one wedge of eight, so it holds together.
        var wedge = [[Bool]](repeating: [Bool](repeating: false, count: half + 1), count: half + 1)
        func lit(_ a: Int, _ b: Int) -> Bool {
            let (x, y) = (max(abs(a), abs(b)), min(abs(a), abs(b)))
            return x <= half && wedge[x][y]
        }
        var rng = SeededRandom(seed: hash2(0, 0x3A4C, seed: seed))
        wedge[0][0] = rng.int(in: 0...1) == 0
        for x in 1...half {
            for y in 0...x {
                let joined = lit(x - 1, y) || lit(x, y - 1) || lit(x - 1, y - 1)
                wedge[x][y] = rng.int(in: 0...9) < (joined ? 5 : 2)
            }
            // No ring is left empty but the last, or the mark would end there.
            if x < half, !(0...x).contains(where: { wedge[x][$0] }) { wedge[x][rng.int(in: 0...x)] = true }
        }
        let rows = (-half...half).map { y in String((-half...half).map { x in lit(x, y) ? "#" : "." }) }
        return try! Motif(name: "weavers-mark", chart: rows.joined(separator: "\n"))
    }
}
