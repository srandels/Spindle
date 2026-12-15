import XCTest
@testable import LoomKit

final class DetailTests: XCTestCase {
    private let cast = TestCast()
    private let bird = """
        rarity: rare
        where: thread
        about: A bird asleep on the thread.
        by: Someone

        .oo+
        ###.
        .#..
        """

    private func story(_ scenes: Int, header: String = "", id: String = "t", of spec: String = "hare") -> Story {
        try! Story(id: id, markup: "title: T\n\(header)\n" + String(repeating: "[[scene: \(spec)]] one two three\n", count: scenes), cast: cast)
    }
    private func detail(_ place: String, _ charts: [String] = ["##\n#+"], extra: String = "", id: String = "thing") throws -> Detail {
        try Detail(id: id, text: "rarity: rare\nwhere: \(place)\nabout: A thing.\nby: Me\n\(extra)\n" + charts.joined(separator: "\n\n"))
    }
    private func weave(_ story: Story, seed: UInt64 = 3, layout: Layout = .hanging, details: [Detail] = []) -> Weaver {
        Weaver.weave(story: story, seed: seed, style: .test, cast: cast, calmCast: TestCast.calm, layout: layout, details: details)
    }
    private func changed(_ a: Weaver, _ b: Weaver) -> [(pick: Int, at: Int, now: ThreadColor)] {
        (0..<a.cloth.endPick).flatMap { p in
            (0..<a.layout.across).compactMap { x in
                a.cloth.color(pick: p, at: x) == b.cloth.color(pick: p, at: x) ? nil : (p, x, b.cloth.color(pick: p, at: x))
            }
        }
    }

    func testReadsAFile() throws {
        let d = try Detail(id: "bird", text: bird)
        XCTAssertEqual(d.rarity, .rare)
        XCTAssertEqual(d.spot, .thread)
        XCTAssertEqual(d.about, "A bird asleep on the thread.")
        XCTAssertEqual(d.by, "Someone")
        XCTAssertEqual(d.charts.count, 1)
        XCTAssertEqual([d.charts[0].width, d.charts[0].height], [4, 3])
        XCTAssertEqual(d.charts[0][1, 0], .slip)
        XCTAssertEqual(d.charts[0][3, 0], .red)
        XCTAssertEqual(d.charts[0][0, 1], .glaze)
        XCTAssertNil(d.charts[0][0, 0])
    }

    func testReadsWhereItBelongsAndATaleOfSeveralCharts() throws {
        let d = try detail("ground", ["#", "##", "###"], extra: "places: sea, field\nnot-in: echo, t\ndark: yes\n")
        XCTAssertEqual(d.charts.map(\.width), [1, 2, 3])
        XCTAssertEqual(d.places, [.sea, .field])
        XCTAssertEqual(d.keptOutOf, ["echo", "t"])
        XCTAssertTrue(d.inTheDark)
    }

    func testSaysWhatIsWrongWithAFile() {
        func problem(_ text: String) -> DetailError? {
            do { _ = try Detail(id: "x", text: text); return nil } catch { return error as? DetailError }
        }
        XCTAssertEqual(problem(bird.replacingOccurrences(of: "rarity: rare\n", with: "")), .missing("rarity"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: "about: A bird asleep on the thread.\n", with: "")), .missing("about"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: "by: Someone\n", with: "")), .missing("by"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: ": rare", with: ": often")), .unreadable("rarity: often"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: ": thread", with: ": moon")), .unreadable("where: moon"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: "by:", with: "places: nowhere\nby:")), .unreadable("places: nowhere"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: "by:", with: "colour: blue\nby:")), .unreadable("colour: blue"))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: ".oo+", with: ".oo")), .badChart(1))
        XCTAssertEqual(problem(bird.replacingOccurrences(of: ".oo+", with: ".xo+")), .badChart(1))
        XCTAssertEqual(problem("rarity: rare\nwhere: air\nabout: A.\nby: B\n\n"), .missing("chart"))
    }

    func testEachComesAboutAsOftenAsItSays() throws {
        for rarity in Rarity.allCases {
            let d = try Detail(id: "thing", text: "rarity: \(rarity.rawValue)\nwhere: air\nabout: A.\nby: B\n\n#")
            let nights = rarity.oneIn * 200
            let came = (0..<nights).filter { !Detail.tonight(of: [d], seed: UInt64($0), story: nil).isEmpty }.count
            XCTAssertEqual(Double(came), 200, accuracy: 60, rarity.rawValue)
        }
    }

    /// What makes it safe for anybody to add one: no other night changes.
    func testAddingOneLeavesEveryOtherNightAlone() throws {
        let old = try (0..<5).map { try detail("air", id: "old-\($0)") }, new = try detail("air", id: "new")
        for seed in 0..<3_000 as Range<UInt64> {
            let before = Detail.tonight(of: old, seed: seed, story: nil).map(\.id)
            let after = Detail.tonight(of: [new] + old, seed: seed, story: nil).map(\.id)
            if !after.contains("new") { XCTAssertEqual(before, after) }
        }
    }

    func testNoNightHasMoreThanTwoAndTheRarestComeFirst() throws {
        let many = try (0..<9).map { try detail("air", id: "d\($0)").everyNight() }
        XCTAssertEqual(Detail.tonight(of: many, seed: 1, story: nil).count, 2)
        let rarest = try Detail(id: "z", text: "rarity: once-in-a-lifetime\nwhere: air\nabout: A.\nby: B\n\n#").everyNight()
        XCTAssertEqual(Detail.tonight(of: many + [rarest], seed: 1, story: nil).first?.id, "z")
    }

    func testItIsWovenOnceOntoOpenGroundAndHidesNothing() throws {
        for layout in [Layout.hanging, .frieze] {
            let plains = (1...3).map { weave(story(4), seed: $0, layout: layout) }
            for place in ["air", "ground", "thread", "under-thread", "border"] {
                let d = try detail(place).everyNight()
                var came = 0
                for (n, plain) in plains.enumerated() {
                    let seed = UInt64(n + 1), with = weave(story(4), seed: seed, layout: layout, details: [d])
                    let threads = changed(plain, with)
                    XCTAssertEqual(plain.scenes, with.scenes, "\(place): nobody is moved or named for it")
                    if threads.isEmpty { continue }
                    came += 1
                    if place != "border" {
                        XCTAssertEqual(threads.count, 4, "\(place), \(layout), \(seed)")
                        XCTAssertTrue(threads.allSatisfy { plain.cloth.color(pick: $0.pick, at: $0.at) == .clay }, "\(place), \(layout), \(seed)")
                    }
                }
                XCTAssertGreaterThan(came, 1, "\(place), \(layout)")
            }
        }
    }

    func testOneSitsOnTheThreadAndAnotherHangsFromIt() throws {
        for (place, side) in [("thread", 1), ("under-thread", -1)] {
            let d = try detail(place, ["###\n###"]).everyNight()
            let plain = weave(story(6)), with = weave(story(6), details: [d])
            let threads = changed(plain, with)
            XCTAssertEqual(threads.count, 6, place)
            let picks = threads.map(\.pick)
            let row = side == 1 ? (picks.max() ?? 0) + 1 : (picks.min() ?? 0) - 1
            for thread in threads { XCTAssertEqual(with.cloth.color(pick: row, at: thread.at), .slip, place) }
        }
    }

    func testATaleIsToldInOrderOneChartToAScene() throws {
        let d = try detail("air", ["#", "##", "###"]).everyNight()
        for layout in [Layout.hanging, .frieze] {
            let threads = changed(weave(story(9), layout: layout), weave(story(9), layout: layout, details: [d]))
            let scenes = Dictionary(grouping: threads) { $0.pick / layout.picksPerScene }
            XCTAssertEqual(scenes.keys.sorted().map { scenes[$0]!.count }, [1, 2, 3])
        }
    }

    func testItKeepsToItsPlacesAndOutOfTheStoriesThatRefuseIt() throws {
        func comes(_ d: Detail, _ story: Story) -> Bool { !changed(weave(story), weave(story, details: [d.everyNight()])).isEmpty }
        XCTAssertTrue(comes(try detail("air"), story(6)))
        XCTAssertFalse(comes(try detail("air", extra: "places: sea\n"), story(6)), "nothing says these scenes are at sea")
        XCTAssertFalse(comes(try detail("air", extra: "not-in: t\n"), story(6)))
        XCTAssertFalse(comes(try detail("air"), story(6, header: "without: thing\n")))
        let dark = try Story(id: "t", markup: "title: T\n\n[[mood:dark]]" + String(repeating: "[[scene: hare]] one two\n", count: 6), cast: cast)
        XCTAssertFalse(comes(try detail("air"), dark))
        XCTAssertTrue(comes(try detail("air", extra: "dark: yes\n"), dark))
    }

    func testTheEndlessLoomHasThemTooAndTurningKeepsThem() throws {
        let d = try detail("air").everyNight()
        func loom(_ details: [Detail]) -> Weaver {
            var w = Weaver(seed: 5, style: .test, cast: cast, calmCast: TestCast.calm, layout: .hanging, story: nil, details: details)
            for _ in 0..<(14 * Layout.hanging.picksPerScene) { w.tick() }
            return w
        }
        XCTAssertFalse(changed(loom([]), loom([d])).isEmpty)
        XCTAssertEqual(loom([d]).turned(to: .frieze).turned(to: .hanging).cloth, loom([d]).cloth)
    }

    func testAPackFindsItsDetailsAndHidesNoneForABrokenOne() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let details = folder.appendingPathComponent("Details")
        try FileManager.default.createDirectory(at: details, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let pack = Pack(id: "p", name: "P", summary: "S", style: .test, cast: cast, calmCast: [], resources: folder)
        XCTAssertEqual(pack.details(), [])
        try bird.write(to: details.appendingPathComponent("bird.detail"), atomically: true, encoding: .utf8)
        try "nonsense".write(to: details.appendingPathComponent("broken.detail"), atomically: true, encoding: .utf8)
        try "Read me".write(to: details.appendingPathComponent("README.md"), atomically: true, encoding: .utf8)
        XCTAssertEqual(pack.detailIDs(), ["bird", "broken"])
        XCTAssertEqual(pack.details().map(\.id), ["bird"])
        XCTAssertThrowsError(try pack.detail(id: "broken"))
    }

    func testAStorySaysWhatMustStayOutOfIt() throws {
        let s = story(1, header: "without: lark, comet\n")
        XCTAssertEqual(s.without, ["lark", "comet"])
        XCTAssertEqual(s.warnings, [])
        XCTAssertEqual(story(1).without, [])
    }
}
