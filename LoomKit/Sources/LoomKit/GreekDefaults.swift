// Temporary: lets the app go on calling LoomKit without naming a cast until it
// takes its traditions from the registry. Nothing in LoomKit or its tests may
// use these. Goes away when Greek becomes a pack.

public extension Story {
    init(id: String, markup: String) throws {
        try self.init(id: id, markup: markup, cast: GreekCast())
    }
}

public extension Weaver {
    init(seed: UInt64, style: Style, layout: Layout, story: Story?) {
        self.init(seed: seed, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout, story: story)
    }

    static func weave(story: Story, seed: UInt64, style: Style, layout: Layout) -> Weaver {
        weave(story: story, seed: seed, style: style, cast: GreekCast(), calmCast: GreekCast.calm, layout: layout)
    }
}
