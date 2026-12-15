import LoomKit
import XCTest
@testable import JapanesePack

/// What one night decides for itself, and what it must leave alone.
final class JapaneseNightTests: XCTestCase {
    private let cast = JapaneseCast()

    private func dressed(_ name: String, night: UInt64?, pose: String = "stand") -> Drawing? {
        var rng = SeededRandom(seed: 5)
        let look = night.map { Night(seed: $0).look(for: name) } ?? .plain
        return cast.drawFigure(name, pose: Pose.named(pose)!, holds: nil, look: look, rng: &rng)
    }

    private func thing(_ name: String, _ state: String?, night: UInt64?) -> Drawing? {
        var rng = SeededRandom(seed: 5)
        return cast.drawThing(name, variant: state, look: night.map { Night(seed: $0).look(for: name) } ?? .plain, rng: &rng)
    }

    /// Twelve nights, and nobody has fewer than four outfits among them.
    func testEveryoneHasAWardrobe() {
        for who in Who.allCases {
            var seen: [Drawing] = []
            for night in 0..<12 {
                guard let d = dressed(who.rawValue, night: UInt64(night)) else { return XCTFail(who.rawValue) }
                if !seen.contains(d) { seen.append(d) }
            }
            XCTAssertGreaterThanOrEqual(seen.count, 4, "\(who.rawValue) has \(seen.count) outfits")
        }
    }

    /// What tells people apart is the same every night.
    func testWhoTheyAreNeverChanges() {
        func colours(_ d: Drawing) -> Set<ThreadColor> { Set(d.marks.map(\.color)) }
        for night in 0..<40 as Range<UInt64> {
            let look = { (who: Who) in Dress(who, look: Night(seed: night).look(for: who.rawValue)) }
            XCTAssertEqual(look(.momotaro).trunk, .red, "his red coat")
            XCTAssertEqual(look(.mother).cloth, .slip, "the grey coat she sees in the mirror")
            XCTAssertEqual(look(.sparrowLady).cloth, .slip, "the grey kimono")
            XCTAssertEqual(look(.seaPrincess).cloth, .slip, "the blue of the inside of a wave")
            XCTAssertEqual(look(.kaguya).cloth, .clay, "she is the light in the room")
            XCTAssertEqual(look(.princess).cloth, .red)
            XCTAssertEqual(look(.seaKing).cloth, .glaze)
            // Those who are also drawn riding wear the same colours there.
            for who in [Who.fisherman, .hunter, .oldMan, .kintaro] {
                let plain = Dress(who, look: .plain)
                XCTAssertEqual([look(who).cloth, look(who).trunk, look(who).sash], [plain.cloth, plain.trunk, plain.sash], who.rawValue)
            }
        }
    }

    func testThingsHaveLooksToo() {
        for (name, state) in [("pine", nil), ("farmhouse", nil), ("hall", nil), ("boat", nil), ("ship", nil), ("screen", nil), ("turtle", "stand"),
                              ("dog", "sit"), ("far-mountain", nil), ("loom", nil), ("sea-palace", nil), ("ox", "stand"), ("octopus", nil),
                              ("maple", nil), ("cherry-tree", "bloom"), ("sea", nil), ("jellyfish", "walk")] as [(String, String?)] {
            var seen: [Drawing] = []
            for night in 0..<16 {
                guard let d = thing(name, state, night: UInt64(night)) else { return XCTFail(name) }
                if !seen.contains(d) { seen.append(d) }
            }
            XCTAssertGreaterThanOrEqual(seen.count, 3, "\(name) has \(seen.count) looks")
        }
    }
}
