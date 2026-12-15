import LoomKit
import Packs
import PreviewKit
import XCTest

/// What every tradition must supply, and how its drawings must behave.
final class PackRules: XCTestCase {
    /// A hidden detail is one file that nobody else's work depends on, so it
    /// is checked for all that a file alone can get wrong.
    func testHiddenDetailsCanBeReadAndFound() throws {
        for pack in try Packs.all() {
            var details: [Detail] = []
            for id in pack.detailIDs() {
                let what = "\(pack.id)/\(id).detail"
                XCTAssertTrue(Pack.isWellFormedID(id), "\(what): name it with lowercase letters, digits and hyphens")
                XCTAssertNil(pack.cast.entry(id), "\(what): the cast has something of that name")
                do { details.append(try pack.detail(id: id)) } catch { XCTFail("\(what): \(error)") }
            }
            for detail in details {
                let what = "\(pack.id)/\(detail.id).detail"
                let most = detail.spot == .border ? (10, 14) : (48, 40)
                for chart in detail.charts {
                    XCTAssertTrue(chart.width <= most.0 && chart.height <= most.1, "\(what): a chart is \(chart.width) by \(chart.height), and at most \(most.0) by \(most.1) fits")
                }
                for id in detail.keptOutOf { XCTAssertTrue(pack.storyIDs().contains(id), "\(what): no story \(id)") }
            }
            let found = sideBySide(details.count) { Hiding.find(details[$0], in: pack, layout: .hanging, seed: 1) != nil }
            for (detail, found) in zip(details, found) where !found {
                XCTFail("\(pack.id)/\(detail.id).detail: no cloth has room for it. Make it smaller, or name more places")
            }
        }
    }

    func testPackIdentity() throws {
        let packs = try Packs.all()
        XCTAssertFalse(packs.isEmpty)
        XCTAssertEqual(Set(packs.map(\.id)).count, packs.count, "two packs have the same id")
        XCTAssertEqual(Set(packs.map(\.style.id)).count, packs.count, "two packs have the same style id")
        for pack in packs {
            XCTAssertTrue(Pack.isWellFormedID(pack.id), pack.id)
            XCTAssertTrue(Pack.isWellFormedID(pack.style.id), "\(pack.id): style id \(pack.style.id)")
            XCTAssertFalse(pack.name.isEmpty, pack.id)
            XCTAssertFalse(pack.summary.isEmpty, pack.id)
        }
    }

    func testAtLeastTwoStories() throws {
        for pack in try Packs.all() { XCTAssertGreaterThanOrEqual(pack.stories().count, 2, pack.id) }
    }

    func testBandsAddUp() throws {
        for pack in try Packs.all() {
            let style = pack.style
            XCTAssertEqual(style.friezeBands.reduce(0) { $0 + $1.count }, 178, "\(pack.id): threads across the frieze")
            XCTAssertEqual(style.friezeBands.filter { $0.kind == .field }.map(\.count), [128], "\(pack.id): one field of 128 in the frieze")
            XCTAssertEqual(style.registerBorder.reduce(0) { $0 + $1.count }, 24, "\(pack.id): picks in the register border")
            XCTAssertFalse(style.registerBorder.contains { $0.kind == .field }, "\(pack.id): no field in the register border")
            XCTAssertEqual(style.selvedge.count, 8, "\(pack.id): threads in the selvedge")
        }
    }

    /// A style that draws its own crossings, edges and backdrops must give
    /// them at the cloth's sizes, and the same each time it is asked: a cloth
    /// is woven again whenever it is turned or taken up.
    func testDressingFits() throws {
        for pack in try Packs.all() {
            guard let dressing = pack.style.dressing else { continue }
            let last = max(try pack.stories().map { $0.scenes.count }.max() ?? 1, 1)
            for layout in [Layout.hanging, .frieze] {
                let size = Stretch.crossingSize(layout)
                let above = pack.style.friezeBands.prefix { $0.kind != .field }.reduce(0) { $0 + $1.count }
                let counts = layout == .hanging ? (8, 8) : (above, 178 - 128 - above)
                for mood in Mood.allCases {
                    for (scene, after, closes) in [(0, false, false), (1, false, false), (last, true, true), (last + 3, true, false)] {
                        let stretch = Stretch(layout: layout, scene: scene, mood: mood, previousMood: .calm, seed: 11, afterStory: after,
                                              closesStory: closes, threadIn: 40, threadOut: 60)
                        let what = "\(pack.id), \(layout), \(mood), scene \(scene)"
                        let crossing = dressing.crossing(stretch)
                        if let crossing {
                            XCTAssertEqual([crossing.width, crossing.height], [size.width, size.height], "the crossing: \(what)")
                        }
                        XCTAssertEqual(crossing, dressing.crossing(stretch), "the crossing, asked twice: \(what)")
                        let backdrop = dressing.backdrop(stretch)
                        if let backdrop {
                            XCTAssertEqual([backdrop.width, backdrop.height], [224, 128], "the backdrop: \(what)")
                        }
                        XCTAssertEqual(backdrop, dressing.backdrop(stretch), "the backdrop, asked twice: \(what)")
                        for j in stride(from: 0, to: layout.picksPerScene, by: 7) {
                            for (side, count) in [(EdgeSide.leading, counts.0), (.trailing, counts.1)] {
                                let edge = dressing.edge(stretch, side: side, at: j, count: count)
                                if let edge { XCTAssertEqual(edge.count, count, "the edge at pick \(j): \(what)") }
                                XCTAssertEqual(edge, dressing.edge(stretch, side: side, at: j, count: count), "the edge, asked twice: \(what)")
                            }
                        }
                    }
                }
            }
        }
    }

    /// Firelight is for a dark room with the eyes nearly shut, so it may be dimmer than day.
    func testPaletteReads() throws {
        for pack in try Packs.all() {
            let palette = pack.style.palette
            XCTAssertGreaterThanOrEqual(palette.contrast(.glaze, .clay, firelight: false), 3, "\(pack.id): figures against the ground by day")
            XCTAssertGreaterThanOrEqual(palette.contrast(.glaze, .clay, firelight: true), 2.5, "\(pack.id): figures against the ground by firelight")
        }
    }

    /// The music plays under a voice at bedtime: low, unhurried and soft.
    func testTuningIsPlayable() throws {
        for pack in try Packs.all() {
            let tuning = pack.tuning
            XCTAssertTrue((60...300).contains(tuning.tonic), "\(pack.id): tonic \(tuning.tonic)")
            XCTAssertTrue((5...7).contains(tuning.ratios.count), "\(pack.id): \(tuning.ratios.count) notes to the octave")
            XCTAssertEqual(tuning.ratios.first, 1, "\(pack.id): the scale starts on its tonic")
            XCTAssertTrue(zip(tuning.ratios, tuning.ratios.dropFirst()).allSatisfy { $0 < $1 }, "\(pack.id): the scale rises")
            XCTAssertTrue(tuning.ratios.allSatisfy { $0 < 2 }, "\(pack.id): the scale stays inside one octave")
            XCTAssertTrue((0.5...2.5).contains(tuning.pace), "\(pack.id): pace \(tuning.pace)")
            XCTAssertTrue((0.5...2.5).contains(tuning.ring), "\(pack.id): ring \(tuning.ring)")
            XCTAssertTrue((0...2).contains(tuning.drone), "\(pack.id): drone \(tuning.drone)")
            XCTAssertTrue((0.2...0.8).contains(tuning.brightness), "\(pack.id): brightness \(tuning.brightness)")
        }
    }

    /// Each entry unposed and in every pose it claims, and a figure that can hold
    /// things holding every one of them in every pose.
    private func everyWay(of entry: CastEntry, in cast: any Cast) -> [ActorSpec] {
        let things = [nil] + (entry.canHold ? cast.heldNames.sorted().map(Optional.some) : [])
        return ([nil] + entry.poses.map(Optional.some)).flatMap { pose in
            things.map { ActorSpec(name: entry.name, pose: pose, holds: $0) }
        }
    }

    func testEveryCastEntryDraws() throws {
        for pack in try Packs.all() {
            for actor in pack.cast.entries.flatMap({ everyWay(of: $0, in: pack.cast) }) {
                if let problem = problemDrawing(actor, pack.cast) { XCTFail("\(pack.id): \(label(actor)): \(problem)") }
            }
        }
    }

    /// Staging takes far longer than drawing, so things held are staged in one
    /// pose only, and a figure that goes by several names is staged once.
    func testEveryCastEntryIsStagedWhole() throws {
        for pack in try Packs.all() {
            var seen: [Drawing] = []
            let entries = pack.cast.entries.filter { entry in
                var rng = SeededRandom(seed: 5)
                guard let stand = pack.cast.pose(named: "stand"),
                      let drawing = pack.cast.drawFigure(entry.name, pose: stand, holds: nil, rng: &rng) else { return true }
                if seen.contains(drawing) { return false }
                seen.append(drawing)
                return true
            }
            let actors = entries.flatMap { everyWay(of: $0, in: pack.cast) }.filter { $0.pose == nil || $0.holds == nil }
            let problems = sideBySide(actors.count) { self.problemStaging(actors[$0], pack) }
            for (actor, problem) in zip(actors, problems) {
                if let problem { XCTFail("\(pack.id): \(label(actor)): \(problem)") }
            }
        }
    }

    private func label(_ actor: ActorSpec) -> String {
        [actor.name, actor.pose, actor.holds.map { "holding \($0)" }].compactMap { $0 }.joined(separator: " ")
    }

    /// The composer scales down what is too tall, and trims whatever else
    /// leaves the panel, so a drawing that loses its edges only shows here.
    private func problemDrawing(_ actor: ActorSpec, _ cast: any Cast) -> String? {
        var rng = SeededRandom(seed: 5)
        let drawing: Drawing?
        if cast.isFigure(actor.name) {
            guard let pose = cast.pose(named: actor.pose ?? "stand") else { return "the cast has no such pose" }
            drawing = cast.drawFigure(actor.name, pose: pose, holds: actor.holds, rng: &rng)
        } else {
            drawing = cast.drawThing(actor.name, variant: actor.pose, rng: &rng)
        }
        guard let bounds = drawing?.bounds else { return "nothing is drawn" }
        let scale = min(1, Double(Composer.groundY - 2) / max(-bounds.minY, 1))
        let width = (bounds.maxX - bounds.minX) * scale, sunk = bounds.maxY * scale
        if width > Double(Composer.width) { return "\(Int(width)) threads wide, and a panel is \(Composer.width)" }
        // Sky things hang from the top; everything else stands on y = 0, though what a hand holds may dangle.
        if actor.holds == nil, cast.entry(actor.name)?.stagedAs != .sky, sunk > Double(Composer.height - Composer.groundY) {
            return "it reaches \(Int(sunk)) threads below its ground line, off the panel"
        }
        return nil
    }

    private func problemStaging(_ actor: ActorSpec, _ pack: Pack) -> String? {
        let scene = Composer.compose(SceneSpec(actors: [actor], firstWord: 0, wordCount: 1), mood: .calm, ornaments: pack.style.ornaments,
                                     cast: pack.cast, flow: .right, threadIn: 40, seed: 5, mistake: false)
        guard scene.regions.count == 1, let r = scene.regions.first else { return "\(scene.regions.count) regions, not one" }
        let inside = r.x >= 0 && r.y >= 0 && r.x + r.width <= Composer.width && r.y + r.height <= Composer.height
        return inside ? nil : "it leaves the panel: \(r)"
    }

    func testCalmCastIsInTheCast() throws {
        for pack in try Packs.all() {
            for name in pack.calmCast {
                XCTAssertNotNil(pack.cast.entry(name), "\(pack.id): \(name) is not in the cast")
                XCTAssertFalse(pack.cast.isFigure(name), "\(pack.id): \(name) is a figure, and the endless loom has none")
            }
        }
    }

    /// A tradition may leave its surroundings empty. What it does name must be
    /// in its cast, posed as the cast allows, and fit to share a scene.
    func testSurroundingsAreInTheCast() throws {
        for pack in try Packs.all() {
            let world = pack.cast.surroundings
            func check(_ actor: ActorSpec, _ what: String) {
                guard let entry = pack.cast.entry(actor.name) else { return XCTFail("\(pack.id): \(what) \(actor.name) is not in the cast") }
                if let pose = actor.pose { XCTAssertTrue(entry.poses.contains(pose), "\(pack.id): \(what) \(actor.name) has no pose \(pose)") }
                if let holds = actor.holds { XCTAssertTrue(entry.canHold && pack.cast.heldNames.contains(holds), "\(pack.id): \(what) \(actor.name) cannot hold \(holds)") }
            }
            for guest in world.guests + world.companions {
                check(guest.actor, "guest")
                XCTAssertFalse(pack.cast.entry(guest.actor.name)?.alwaysBehind ?? false, "\(pack.id): \(guest.actor.name) stands behind everything, so it cannot be a guest")
            }
            for companion in world.companions { XCTAssertFalse(pack.cast.isFigure(companion.actor.name), "\(pack.id): a companion is a creature or a thing") }
            for (_, names) in world.signs { for name in names { XCTAssertNotNil(pack.cast.entry(name), "\(pack.id): sign \(name) is not in the cast") } }
            let details = Set(pack.detailIDs())
            for story in pack.stories() {
                for name in story.without where !details.contains(name) {
                    XCTAssertNotNil(pack.cast.entry(name), "\(pack.id)/\(story.id): \(name), in `without:`, is neither in the cast nor a hidden detail")
                }
            }
            for scene in world.vignettes {
                for actor in scene { check(actor, "small scene") }
                let staged = Composer.compose(SceneSpec(actors: scene, firstWord: 0, wordCount: 1), mood: .calm, ornaments: pack.style.ornaments,
                                              cast: pack.cast, flow: .down, threadIn: 40, seed: 5, mistake: false)
                XCTAssertEqual(staged.regions.map(\.name), scene.map(\.name), "\(pack.id): a small scene is too full")
            }
        }
    }

    /// However someone is dressed and however they stand, they fit the panel,
    /// and the plain look is what the cast has always drawn.
    func testEveryLookFits() throws {
        for pack in try Packs.all() {
            for entry in pack.cast.entries {
                for (n, pose) in (entry.poses.isEmpty ? [nil] : entry.poses.map(Optional.some)).enumerated() {
                    func draw(_ look: Look, _ stance: Pose?) -> Drawing? {
                        var rng = SeededRandom(seed: 5)
                        if let stance { return pack.cast.drawFigure(entry.name, pose: stance, holds: nil, look: look, rng: &rng) }
                        return pack.cast.drawThing(entry.name, variant: pose, look: look, rng: &rng)
                    }
                    let figure = entry.category == .figure
                    let forms: [Pose?] = figure ? pack.cast.forms(of: pose ?? "stand") : [nil]
                    XCTAssertFalse(forms.isEmpty, "\(pack.id): \(entry.name) \(pose ?? "")")
                    if figure { XCTAssertEqual(forms.first!, pack.cast.pose(named: pose ?? "stand"), "\(pack.id): the first form of \(pose ?? "stand") is the pose itself") }
                    var rng = SeededRandom(seed: 5)
                    let before = figure ? pack.cast.drawFigure(entry.name, pose: forms[0]!, holds: nil, rng: &rng) : pack.cast.drawThing(entry.name, variant: pose, rng: &rng)
                    XCTAssertEqual(draw(.plain, forms[0]), before, "\(pack.id): \(entry.name) looks different on the plain night")
                    for night in 0..<8 {
                        guard let b = draw(Night(seed: UInt64(night * 31 + n)).look(for: entry.name), forms[night % forms.count])?.bounds else {
                            XCTFail("\(pack.id): \(entry.name) is not drawn on night \(night)")
                            continue
                        }
                        let scale = min(1, Double(Composer.groundY - 2) / max(-b.minY, 1))
                        XCTAssertLessThanOrEqual((b.maxX - b.minX) * scale, Double(Composer.width), "\(pack.id): \(entry.name) \(pose ?? "") is too wide")
                        if entry.stagedAs != .sky { XCTAssertLessThanOrEqual(b.maxY * scale, 8, "\(pack.id): \(entry.name) \(pose ?? "") sinks off the panel") }
                    }
                }
            }
        }
    }

    /// Where a tradition has a world around its stories, two nights of one
    /// story are not the same company in the same places.
    func testNightsDiffer() throws {
        for pack in try Packs.all() where !pack.cast.surroundings.guests.isEmpty {
            let story = try XCTUnwrap(pack.stories().first, pack.id)
            let nights = sideBySide(10) { n in
                Weaver.weave(story: story, seed: UInt64(n + 1), pack: pack, layout: .hanging).scenes.map { $0.regions.map(\.name).sorted() }
            }
            for a in 0..<nights.count { for b in 0..<a { XCTAssertNotEqual(nights[a], nights[b], "\(pack.id): nights \(a) and \(b) have the same company") } }
        }
    }

    /// On no night does a story lose someone or something it names.
    func testWhatAStoryNamesIsOnItsCloth() throws {
        for pack in try Packs.all() where !pack.cast.surroundings.isEmpty {
            let scenes = try pack.stories().flatMap { story in story.scenes.enumerated().map { (story.id, $0.offset, $0.element) } }
            let nights: [UInt64] = [1, 7, 42, 2026]
            let lost = sideBySide(scenes.count * nights.count) { n -> String? in
                let (id, index, scene) = scenes[n / nights.count], seed = nights[n % nights.count]
                var missing = scene.actors.map(\.name)
                for region in Composer.compose(scene, mood: .calm, ornaments: pack.style.ornaments, cast: pack.cast, flow: .down, threadIn: 40,
                                               seed: seed &* 31 &+ UInt64(index), mistake: false, night: Night(seed: seed)).regions {
                    if let found = missing.firstIndex(of: region.name) { missing.remove(at: found) }
                }
                return missing.isEmpty ? nil : "\(pack.id), \(id), scene \(index), night \(seed): \(missing.joined(separator: ", "))"
            }
            XCTAssertEqual(lost.compactMap { $0 }, [], pack.id)
        }
    }

    func testWeavingIsRepeatable() throws {
        for pack in try Packs.all() {
            let story = try XCTUnwrap(pack.stories().first, pack.id)
            let woven = sideBySide(2) { _ in Weaver.weave(story: story, seed: 9, pack: pack, layout: .hanging).cloth }
            XCTAssertEqual(woven[0], woven[1], pack.id)
        }
    }
}
