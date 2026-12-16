import XCTest
@testable import LoomKit

/// The test cast with a world around it: guests, a companion, looks and forms.
private struct LivedInCast: Cast {
    let plain = TestCast()
    var entries: [CastEntry] { plain.entries + [CastEntry(name: "cat", category: .creature)] }
    var heldNames: Set<String> { plain.heldNames }
    func pose(named name: String) -> Pose? { plain.pose(named: name) }
    func forms(of pose: String) -> [Pose] {
        guard let first = plain.pose(named: pose) else { return [] }
        var other = first
        other.headTilt += 15
        return [first, other]
    }
    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        plain.drawFigure(name, pose: pose, holds: holds, rng: &rng)
    }
    func drawFigure(_ name: String, pose: Pose, holds: String?, look: Look, rng: inout SeededRandom) -> Drawing? {
        var d = drawFigure(name, pose: pose, holds: holds, rng: &rng)
        // A belt in one of two colours, where the body already is.
        if look.choice(0, of: 2) == 1 { d?.add(.ellipse(center: Point(0, -52), rx: 3, ry: 2, rotation: 0), .red) }
        return d
    }
    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        plain.drawThing(name == "cat" ? "hare" : name, variant: variant, rng: &rng)
    }
    let surroundings = Surroundings(
        signs: [(.field, ["wall"]), (.hall, ["hill"])],
        guests: [Guest("hare", in: [.field]), Guest("lark"), Guest("grass", in: [.field]), Guest("shepherd", "sit", in: [.hall])],
        companions: [Guest("cat"), Guest("comet", weight: 1)],
        vignettes: [[ActorSpec(name: "hare")], [ActorSpec(name: "shepherd", pose: "sit"), ActorSpec(name: "wall")], [ActorSpec(name: "lark"), ActorSpec(name: "hill")]])
}

final class NightTests: XCTestCase {
    private let cast = LivedInCast()
    private func story(_ scenes: [String], id: String = "t") -> Story {
        try! Story(id: id, markup: "title: T\nwithout: comet\n\n" + scenes.map { "[[scene: \($0)]] one two three" }.joined(separator: "\n"), cast: cast)
    }
    private func weave(_ story: Story, seed: UInt64, layout: Layout = .hanging) -> Weaver {
        Weaver.weave(story: story, seed: seed, style: .test, cast: cast, calmCast: TestCast.calm, layout: layout)
    }
    private func names(_ w: Weaver) -> [[String]] { w.scenes.map { $0.regions.map(\.name) } }

    func testALookIsKeptAllNightAndDiffersBetweenNights() {
        XCTAssertEqual(Night(seed: 4).look(for: "walker"), Night(seed: 4).look(for: "walker"))
        XCTAssertNotEqual(Night(seed: 4).look(for: "walker"), Night(seed: 4).look(for: "shepherd"))
        XCTAssertNotEqual(Night(seed: 4).look(for: "walker"), Night(seed: 4).look(for: "walker", nth: 1))
        let choices = Set((0..<60).map { Night(seed: UInt64($0)).look(for: "walker").choice(0, of: 4) })
        XCTAssertEqual(choices, [0, 1, 2, 3])
    }

    /// The ready-made ways to stand in a pose: the first is the pose itself,
    /// the others differ, and each still does what the pose is for.
    func testEveryPoseHasFormsThatKeepItsMeaning() {
        for name in Pose.names {
            let forms = Pose.forms(of: name)
            XCTAssertEqual(forms.first, Pose.named(name), name)
            XCTAssertGreaterThan(forms.count, 1, name)
            for (i, form) in forms.enumerated() {
                XCTAssertFalse(forms[..<i].contains(form), "\(name): form \(i) is another's twin")
                let body = Skeleton(pose: form, build: Build()), plain = Skeleton(pose: forms[0], build: Build())
                XCTAssertEqual(body.isSeated, plain.isSeated, "\(name), form \(i)")
                let hand = body.frontHand, usual = plain.frontHand
                XCTAssertLessThan(hypot(hand.x - usual.x, hand.y - usual.y), 30, "\(name), form \(i): what it holds would be elsewhere")
            }
        }
        XCTAssertEqual(Pose.forms(of: "no such pose"), [])
    }

    func testThePlainNightTakesEveryFirstChoice() {
        for slot in 0..<20 {
            XCTAssertEqual(Night.plain.choice(slot, of: 5), 0)
            XCTAssertEqual(Night.plain.look(for: "walker").choice(slot, of: 5), 0)
        }
    }

    /// The people of the story come first: a guest takes only room left over.
    func testGuestsNeverShrinkOrCoverAnyone() {
        let specs = ["walker stand | wall", "walker reach | shepherd reach | wall", "walker sit | shepherd stand | walker stand | wall", "walker stride stick | hill"]
        var came = 0
        for spec in specs {
            let scene = story([spec]).scenes[0]
            for seed in 0..<14 as Range<UInt64> {
                func compose(_ callers: [ActorSpec]) -> ComposedScene {
                    Composer.compose(scene, mood: .calm, ornaments: Style.test.ornaments, cast: cast, flow: .down, threadIn: 40, seed: seed,
                                     mistake: false, night: Night(seed: seed), callers: callers, mostGuests: 2)
                }
                let alone = compose([]).regions
                let all = compose([ActorSpec(name: "cat"), ActorSpec(name: "hare"), ActorSpec(name: "lark"), ActorSpec(name: "grass")]).regions
                let named = Array(all.prefix(alone.count)), guests = all.dropFirst(alone.count)
                came += guests.count
                XCTAssertLessThanOrEqual(guests.count, 2)
                XCTAssertEqual(named.map(\.name), alone.map(\.name))
                for (a, b) in zip(named, alone) {
                    XCTAssertEqual(Double(a.width), Double(b.width), accuracy: 1.01, "\(spec) seed \(seed)")
                    XCTAssertEqual(a.height, b.height, "\(spec) seed \(seed)")
                }
                for guest in guests where guest.name != "grass" {
                    for person in named where person.name != "hill" {
                        let across = min(guest.x + guest.width, person.x + person.width) - max(guest.x, person.x)
                        let down = min(guest.y + guest.height, person.y + person.height) - max(guest.y, person.y)
                        XCTAssertFalse(across > 1 && down > 1, "\(guest.name) covers \(person.name): \(spec) seed \(seed)")
                    }
                }
            }
        }
        XCTAssertGreaterThan(came, 35)
    }

    func testGuestsKeepToTheirPlaceAndOutOfStoriesTheyDoNotSuit() {
        let field = story([String](repeating: "walker stand | wall", count: 8))
        let hall = story([String](repeating: "walker stand | hill", count: 8))
        for seed in 1...8 as ClosedRange<UInt64> {
            let inField = names(weave(field, seed: seed)).flatMap { $0.dropFirst(2) }, inHall = names(weave(hall, seed: seed)).flatMap { $0.dropFirst(2) }
            XCTAssertFalse(inField.contains("shepherd"))
            XCTAssertFalse(inHall.contains("hare") || inHall.contains("grass"))
            XCTAssertFalse((inField + inHall).contains("comet"), "kept out of this story")
        }
    }

    func testACrowdShrinksBeforeAnythingIsLeftOut() {
        let scene = story(["walker stride | shepherd stride | walker reach | shepherd stand | wall"]).scenes[0]
        for seed in 0..<20 as Range<UInt64> {
            let names = Composer.compose(scene, mood: .calm, ornaments: Style.test.ornaments, cast: cast, flow: .down, threadIn: 40, seed: seed,
                                         mistake: false, night: Night(seed: seed)).regions.map(\.name)
            XCTAssertTrue(names.contains("wall"), "seed \(seed)")
        }
    }

    /// A lark the story names flies where it can be seen, if there is anywhere.
    func testWhatTheStoryPutsInTheSkyIsNotHidden() {
        let scene = story(["walker stand | lark | wall"]).scenes[0]
        for seed in 0..<20 as Range<UInt64> {
            let regions = Composer.compose(scene, mood: .calm, ornaments: Style.test.ornaments, cast: cast, flow: .down, threadIn: 40, seed: seed,
                                           mistake: false, night: Night(seed: seed)).regions
            let lark = regions.first { $0.name == "lark" }!, walker = regions.first { $0.name == "walker" }!
            let across = min(lark.x + lark.width, walker.x + walker.width) - max(lark.x, walker.x)
            let down = min(lark.y + lark.height, walker.y + walker.height) - max(lark.y, walker.y)
            XCTAssertFalse(across > 1 && down > 1, "seed \(seed)")
        }
    }

    func testATraditionWithNoWorldHasNoNights() {
        let tale = story(["walker stand | wall", "shepherd reach | walker reach"])
        let scene = tale.scenes[0]
        let plain = Composer.compose(scene, mood: .calm, ornaments: Style.test.ornaments, cast: TestCast(), flow: .down, threadIn: 40, seed: 3, mistake: false)
        XCTAssertEqual(plain, Composer.compose(scene, mood: .calm, ornaments: Style.test.ornaments, cast: TestCast(), flow: .down, threadIn: 40, seed: 3,
                                               mistake: false, night: .plain, callers: [], mostGuests: 0))
        XCTAssertTrue(TestCast().surroundings.isEmpty)
    }

    func testNobodyComesUnaskedIntoTheDark() {
        let dark = try! Story(id: "t", markup: "title: T\n\n[[mood:dark]] " + (0..<8).map { _ in "[[scene: walker stand | wall]] one two" }.joined(separator: "\n"), cast: cast)
        for seed in 1...5 as ClosedRange<UInt64> { for scene in names(weave(dark, seed: seed)) { XCTAssertEqual(scene.count, 2) } }
    }

    func testTheCompanionIsOneAndKeepsComingBack() {
        let long = story([String](repeating: "walker stand | wall", count: 14))
        let visits = (1...8 as ClosedRange<UInt64>).map { seed in names(weave(long, seed: seed)).filter { $0.contains("cat") }.count }
        XCTAssertGreaterThan(visits.reduce(0, +) / 8, 2)
        XCTAssertLessThan(visits.max()!, 12)
    }

    func testARareCompanionIsRareButComes() {
        let kinds = (0..<600 as Range<UInt64>).map { cast.surroundings.companion(on: Night(seed: $0))!.actor.name }
        let rare = kinds.filter { $0 == "comet" }.count
        XCTAssertGreaterThan(rare, 10)
        XCTAssertLessThan(rare, 120)
    }

    /// A cloth is turned on its side, saved, and taken up again.
    func testTheSameNightComesOutTheSameEveryTime() {
        let tale = story(["walker stand | wall", "shepherd reach | walker reach", "walker sit | hill"])
        for seed in 1...3 as ClosedRange<UInt64> {
            let hanging = weave(tale, seed: seed), again = weave(tale, seed: seed)
            XCTAssertEqual(hanging.cloth, again.cloth)
            XCTAssertEqual(hanging.turned(to: .frieze).cloth, weave(tale, seed: seed, layout: .frieze).cloth)
        }
    }

    /// What a story keeps out stays out of the cloth woven after its end as well.
    func testOrnamentKeptOutOfAStoryIsNotWovenAfterIt() throws {
        let square = try XCTUnwrap(Style.test.ornaments["square"])
        func shows(_ picks: [[ThreadColor]], x: Int, y: Int) -> Bool {
            for dy in 0..<square.height {
                for dx in 0..<square.width {
                    let glaze = picks[y + dy][x + dx] == .glaze
                    if glaze != square.isSet(x: dx, y: dy) { return false }
                }
            }
            return true
        }
        func woven(_ header: String, seed: UInt64) throws -> (told: [[ThreadColor]], after: Bool) {
            let tale = try Story(id: "t", markup: "title: T\n\(header)\n[[scene: walker stand]] one two three", cast: cast)
            var w = weave(tale, seed: seed)
            let end = w.cloth.endPick, across = w.cloth.across
            w.carryOnEndlessly()
            while w.scenes.count < 12 { w.tick() }
            let picks = (0..<w.cloth.endPick).map { p in (0..<across).map { w.cloth.color(pick: p, at: $0) } }
            var after = false
            for y in end...(picks.count - square.height) where !after {
                for x in 0...(across - square.width) where shows(picks, x: x, y: y) { after = true }
            }
            return (Array(picks[..<end]), after)
        }
        var cameAnyway = 0
        for seed in 1...2 as ClosedRange<UInt64> {
            let usual = try woven("", seed: seed), kept = try woven("without: square\n", seed: seed)
            if usual.after { cameAnyway += 1 }
            XCTAssertFalse(kept.after, "seed \(seed)")
            XCTAssertEqual(kept.told, usual.told, "the story itself is woven as it was, seed \(seed)")
        }
        XCTAssertGreaterThan(cameAnyway, 0, "it does come where nothing keeps it out")
    }

    func testTheLoomShowsEverySmallSceneBeforeAnyComesAgain() {
        var loom = Weaver(seed: 8, style: .test, cast: cast, calmCast: TestCast.calm, layout: .hanging, story: nil)
        while loom.scenes.count < 40 { loom.tick() }
        let tall = names(loom).filter { !$0.isEmpty }
        for wanted in [["shepherd", "wall"], ["lark", "hill"]] { XCTAssertTrue(tall.contains { Array($0.prefix(2)) == wanted }, "\(wanted)") }
        XCTAssertTrue(names(loom).contains([]), "registers of ornament still come between")
    }

    /// What the loom puts side by side could be seen side by side.
    func testTheLoomKeepsPlacesApart() {
        for seed in 1...3 as ClosedRange<UInt64> {
            var loom = Weaver(seed: seed, style: .test, cast: cast, calmCast: ["wall", "hill"], layout: .hanging, story: nil)
            while loom.scenes.count < 40 { loom.tick() }
            let mixed = names(loom).filter { $0.contains("wall") && $0.contains("hill") }
            XCTAssertEqual(mixed, [], "seed \(seed)")
        }
    }

    func testTheWeaversMarkIsMirroredEveryWayAndOnesOwn() {
        var seen: [Motif] = []
        for seed in 0..<400 as Range<UInt64> {
            let m = WeaversMark.motif(seed: seed), n = WeaversMark.size
            XCTAssertEqual(m.width, n)
            XCTAssertEqual(m.height, n)
            var lit = 0
            for y in 0..<n { for x in 0..<n {
                if m.isSet(x: x, y: y) { lit += 1 }
                XCTAssertEqual(m.isSet(x: x, y: y), m.isSet(x: n - 1 - x, y: y))
                XCTAssertEqual(m.isSet(x: x, y: y), m.isSet(x: y, y: x))
            } }
            XCTAssertGreaterThan(lit, 20)
            XCTAssertFalse(seen.contains(m), "seed \(seed) has another's mark")
            seen.append(m)
        }
    }
}
