import LoomKit
import XCTest
@testable import NorsePack

final class NorsePackTests: XCTestCase {
    /// Both are kept in people's saved tapestries, so neither may change.
    func testIdsNeverChange() throws {
        let pack = try Norse.pack()
        XCTAssertEqual(pack.id, "norse")
        XCTAssertEqual(pack.style.id, "norse-serpent")
    }

    /// Three dyes on undyed linen, by day and by firelight.
    func testThePaletteIsLinenWoadWeldAndMadder() throws {
        let style = try Norse.pack().style
        XCTAssertEqual(style.palette.day.count, 4)
        XCTAssertEqual(style.palette.firelight.count, 4)
        XCTAssertNotEqual(style.palette.day, style.palette.firelight)
    }

    /// Everyone in the cast can be told from everyone else, standing still.
    func testNoTwoOfTheCastLookAlike() throws {
        let cast = NorseCast()
        var seen: [String: [Drawing.Mark]] = [:]
        for who in Who.allCases {
            var rng = SeededRandom(seed: 3)
            let marks = try XCTUnwrap(cast.drawFigure(who.rawValue, pose: Pose.named("stand")!, holds: nil, rng: &rng), who.rawValue).marks
            for (other, theirs) in seen { XCTAssertNotEqual(marks, theirs, "\(who.rawValue) and \(other)") }
            seen[who.rawValue] = marks
        }
    }

    /// Sif without her hair wears a kerchief: no gold falls behind her.
    func testSifShornHasNoGoldHair() {
        var a = SeededRandom(seed: 1), b = SeededRandom(seed: 1)
        let sif = Folk.draw(.sif, pose: Pose.named("stand")!, holds: nil, rng: &a)
        let shorn = Folk.draw(.sifShorn, pose: Pose.named("stand")!, holds: nil, rng: &b)
        func gold(_ d: Drawing) -> Int { d.marks.filter { $0.color == .slip }.count }
        XCTAssertGreaterThan(gold(sif), gold(shorn))
    }

    /// A name the cast does not know draws nothing.
    func testAnUnknownNameDrawsNothing() {
        var rng = SeededRandom(seed: 1)
        XCTAssertNil(NorseCast().drawFigure("nobody", pose: Pose.named("stand")!, holds: nil, rng: &rng))
        XCTAssertNil(NorseCast().drawThing("nothing", variant: nil, rng: &rng))
    }
}
