import LoomKit
import XCTest
@testable import JapanesePack

/// The tattoo's background: what makes the pictures one piece.
final class IrezumiTests: XCTestCase {
    private func stretch(_ layout: Layout, mood: Mood, story: String?, names: [String] = [], scene: Int = 2,
                         previous: Mood = .calm, closes: Bool = false) -> Stretch {
        Stretch(layout: layout, scene: scene, mood: mood, previousMood: previous, seed: 11, afterStory: story == nil || closes,
                closesStory: closes, threadIn: 40, threadOut: 60, story: story, names: names)
    }

    private func count(_ panel: Panel, _ color: ThreadColor) -> Int {
        var n = 0
        for y in 0..<panel.height { for x in 0..<panel.width where panel[x, y] == color { n += 1 } }
        return n
    }

    func testStoriesKeepTheirSeason() {
        XCTAssertEqual(Irezumi.storySeasons["momotaro"], .blossom)
        XCTAssertEqual(Irezumi.storySeasons["tanabata"], .stars)
    }

    /// Every season, in every weather, on both layouts: the background is
    /// mostly black and bare ground, never empty, and the same when asked again.
    func testEverySeasonInEveryWeather() {
        let all = Dictionary(uniqueKeysWithValues: Season.allCases.map { ("story-\($0)", $0) })
        let dressing = Irezumi(seasons: all)
        for season in Season.allCases {
            for layout in [Layout.hanging, .frieze] {
                for mood in Mood.allCases {
                    for names in [[], ["boat"]] {
                        let s = stretch(layout, mood: mood, story: "story-\(season)", names: names, previous: mood == .calm ? .storm : .calm)
                        let what = "\(season) \(layout) \(mood) \(names)"
                        guard let back = dressing.backdrop(s), let cross = dressing.crossing(s) else { return XCTFail(what) }
                        XCTAssertGreaterThan(count(back, .glaze), back.width * back.height / 10, what)
                        XCTAssertGreaterThan(count(back, .clay), back.width * back.height / 10, what)
                        XCTAssertEqual(back, dressing.backdrop(s), what)
                        XCTAssertGreaterThan(count(cross, .glaze), 0, what)
                    }
                }
            }
        }
    }

    /// The season's mark is in the season's own colours: snow is bare ground
    /// only, and blossom and maple carry the accent.
    func testSeasonsDiffer() {
        let dressing = Irezumi(seasons: ["s": .snow, "b": .blossom, "m": .maple])
        let snow = dressing.backdrop(stretch(.hanging, mood: .dark, story: "s"))!
        let blossom = dressing.backdrop(stretch(.hanging, mood: .dark, story: "b"))!
        let maple = dressing.backdrop(stretch(.hanging, mood: .dark, story: "m"))!
        XCTAssertEqual(count(snow, .red), 0)
        XCTAssertGreaterThan(count(blossom, .red), 0)
        XCTAssertGreaterThan(count(maple, .red), 0)
        XCTAssertNotEqual(blossom, maple)
    }

    /// The piece stops short of the cloth's edge, leaving bare ground there.
    func testEdgesAreBare() {
        let dressing = Irezumi()
        for layout in [Layout.hanging, .frieze] {
            for mood in Mood.allCases {
                let back = dressing.backdrop(stretch(layout, mood: mood, story: nil))!
                if layout == .hanging {
                    for y in 0..<back.height { XCTAssertEqual(back[0, y], .clay); XCTAssertEqual(back[back.width - 1, y], .clay) }
                } else {
                    for x in 0..<back.width { XCTAssertEqual(back[x, 0], .clay); XCTAssertEqual(back[x, back.height - 1], .clay) }
                }
            }
        }
    }

    /// After the last scene the background closes to a clean band of bare ground.
    func testTheEndClosesClean() {
        let dressing = Irezumi()
        let end = dressing.crossing(stretch(.hanging, mood: .calm, story: "momotaro", previous: .storm, closes: true))!
        let open = dressing.crossing(stretch(.hanging, mood: .calm, story: "momotaro", previous: .storm))!
        let middle = (0..<end.width).filter { end[$0, end.height / 2] == .clay }.count
        // Bare all the way across, but for the line that edges the piece at each side.
        XCTAssertGreaterThanOrEqual(middle, end.width - 2)
        XCTAssertNotEqual(end, open)
        let frieze = dressing.crossing(stretch(.frieze, mood: .calm, story: "momotaro", closes: true))!
        XCTAssertGreaterThanOrEqual((0..<frieze.height).filter { frieze[frieze.width / 2, $0] == .clay }.count, frieze.height - 2)
    }

    // MARK: The night

    private func onNight(_ seed: UInt64, _ layout: Layout = .hanging, mood: Mood = .calm, story: String? = "s", scene: Int = 2, threadIn: Int = 40, closes: Bool = false, names: [String] = []) -> Stretch {
        Stretch(layout: layout, scene: scene, mood: mood, previousMood: .calm, seed: seed, afterStory: closes, closesStory: closes,
                threadIn: threadIn, threadOut: 60, story: story, names: names)
    }

    /// Two nights of one story have different weather, and the same season.
    func testTheNightDecidesTheWeather() {
        let weathers = Set((1...40).map { Weather(seed: UInt64($0)) })
        XCTAssertGreaterThan(weathers.count, 36, "hardly two alike")
        for path in [\Weather.wind, \.cloud, \.water, \.mark, \.edge, \.foot] {
            XCTAssertGreaterThanOrEqual(Set(weathers.map { $0[keyPath: path] }).count, 3)
        }
    }

    /// Whatever the weather, the rules hold: bare at the cloth's edge, black
    /// and bare ground both plenty, no red in the snow.
    func testEveryWeatherKeepsTheRules() {
        let dressing = Irezumi(seasons: ["w": .snow, "s": .blossom])
        for seed in UInt64(1)...16 {
            for mood in Mood.allCases {
                let names = seed % 2 == 0 ? ["sea"] : []
                let back = dressing.backdrop(onNight(seed, mood: mood, names: names))!
                XCTAssertGreaterThan(count(back, .glaze), 224 * 128 / 10, "\(seed) \(mood)")
                XCTAssertGreaterThan(count(back, .clay), 224 * 128 / 10, "\(seed) \(mood)")
                for y in 0..<128 where back[0, y] != .clay || back[223, y] != .clay { XCTFail("edge, night \(seed)") }
                XCTAssertEqual(count(dressing.backdrop(onNight(seed, mood: mood, story: "w", names: names))!, .red), 0, "red snow, night \(seed)")
            }
            let end = dressing.crossing(onNight(seed, closes: true))!
            XCTAssertGreaterThanOrEqual((0..<224).filter { end[$0, 12] == .clay }.count, 222, "the end, night \(seed)")
        }
    }

    /// The weaver's mark: in a crest at the head of the cloth, and nowhere else.
    func testTheWeaversMarkIsAtTheHead() {
        let dressing = Irezumi()
        func holds(_ get: (Int, Int) -> ThreadColor, _ width: Int, _ seed: UInt64) -> Bool {
            let mark = WeaversMark.motif(seed: seed), size = WeaversMark.size
            return (0...(width - size)).contains { x0 in
                (0...(24 - size)).contains { y0 in
                    (0..<size).allSatisfy { y in (0..<size).allSatisfy { x in (get(x0 + x, y0 + y) == .red) == mark.isSet(x: x, y: y) } }
                }
            }
        }
        for seed in UInt64(1)...6 {
            for threadIn in [40, 112, 120, 206] {
                let head = dressing.crossing(onNight(seed, scene: 0, threadIn: threadIn))!
                XCTAssertTrue(holds({ head[$0, $1] }, 224, seed), "night \(seed), thread at \(threadIn)")
            }
            let later = dressing.crossing(onNight(seed, scene: 1))!
            XCTAssertFalse(holds({ later[$0, $1] }, 224, seed))
            let frieze = onNight(seed, .frieze, scene: 0)
            let band = (0..<60).map { dressing.edge(frieze, side: .leading, at: $0, count: 25) ?? [ThreadColor](repeating: .clay, count: 25) }
            XCTAssertTrue(holds({ band[$0][$1] }, 60, seed))
            XCTAssertNil(dressing.edge(onNight(seed, .frieze, scene: 1), side: .leading, at: 18, count: 25))
        }
    }
}
