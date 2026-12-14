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
}
