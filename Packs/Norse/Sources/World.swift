import LoomKit

/// What the north holds besides its stories.
extension NorseCast {
    public var surroundings: Surroundings { Self.world }

    private static let land: Set<Place> = [.field, .wild, .heights, .heavens, .open]

    private static let world = Surroundings(
        signs: [
            (.sea, ["fishing-boat", "midgard-serpent"]),
            (.shore, ["sea", "longship", "gull", "swan"]),
            // Only a feast is a public place in these stories.
            (.town, ["feast-table", "trough"]),
            (.underworld, ["forge", "vats"]),
            // A hall is seen from outside, so what stands by it stands in the yard.
            (.field, ["farmer", "farmwife", "baugi", "grass", "hay", "apple-tree", "ox", "goat-cart", "goat", "hall", "wall", "half-wall", "stone-sledge"]),
            (.wild, ["ash-tree", "oak", "pine", "well", "wolf", "wolf-bound", "glove", "sleeping-giant", "skrymir", "mare"]),
            (.heights, ["mountain", "snow", "cliff", "rock", "castle"]),
            (.heavens, ["rainbow-bridge"]),
            (.field, ["horse", "foal", "sleipnir"]),
            // These are always met indoors, when nothing else tells. The sun, the
            // moon and the stars tell nothing: they are everywhere.
            (.hall, ["curtain", "fire", "boar", "cat", "wolf-cub", "utgarda-loki", "logi", "thor-bride", "loki-maid", "heimdall", "frey"]),
        ],
        guests: [
            // The sea and its edge.
            Guest("seal", in: [.shore], weight: 14), Guest("puffin", in: [.shore], weight: 12), Guest("salmon", in: [.sea, .shore], weight: 10),
            Guest("fish-rack", in: [.shore], weight: 8), Guest("whale", in: [.sea, .shore], weight: 6), Guest("gull", in: [.sea, .shore], weight: 9),
            Guest("reeds", in: [.shore, .wild], weight: 6, inTheDark: true), Guest("otter", in: [.shore, .wild], weight: 7),
            // The farm.
            Guest("sheep", in: [.field, .open], weight: 12), Guest("cow", in: [.field], weight: 9), Guest("hen", in: [.field], weight: 13),
            Guest("turf-house", in: [.field], weight: 7), Guest("storehouse", in: [.field], weight: 9), Guest("beehive", in: [.field], weight: 8),
            Guest("fence", in: [.field, .open], weight: 10, inTheDark: true), Guest("woodpile", in: [.field, .underworld], weight: 9, inTheDark: true),
            Guest("churn", in: [.field], weight: 6), Guest("sledge", in: [.field, .heights], weight: 6), Guest("rowan", in: [.field, .wild, .open], weight: 8),
            Guest("dog", in: [.field, .hall, .town, .open], weight: 8),
            // Indoors.
            Guest("chest", in: [.hall, .underworld], weight: 12, inTheDark: true), Guest("loom", in: [.hall], weight: 10), Guest("cauldron", in: [.hall, .town, .underworld], weight: 10),
            Guest("barrels", in: [.hall, .town, .underworld], weight: 9, inTheDark: true),
            Guest("mouse", in: [.hall, .town, .underworld, .field], weight: 11, inTheDark: true),
            Guest("lamp", in: [.hall, .town, .underworld], weight: 12, inTheDark: true), Guest("ingots", in: [.underworld], weight: 12, inTheDark: true),
            Guest("sparks", in: [.underworld], weight: 14, inTheDark: true), Guest("hanging-lamp", in: [.hall, .town, .underworld], weight: 12, inTheDark: true),
            Guest("roots", in: [.underworld], weight: 12, inTheDark: true), Guest("tool-rack", in: [.underworld], weight: 12, inTheDark: true),
            Guest("herbs", in: [.hall, .town], weight: 12, inTheDark: true),
            // A feast is open to everyone, and has music.
            Guest("harper", "sit", holds: "lyre", in: [.town], weight: 24), Guest("old-man", "stand", holds: "staff", in: [.town], weight: 8),
            // The wood.
            Guest("fox", in: [.wild], weight: 10), Guest("hare", in: [.wild, .field, .heights, .open], weight: 8), Guest("elk", in: [.wild], weight: 9),
            Guest("bear", in: [.wild], weight: 6), Guest("owl", in: [.wild], weight: 9), Guest("squirrel", in: [.wild], weight: 9),
            Guest("birch", in: [.wild, .field, .open], weight: 10, inTheDark: true), Guest("ferns", in: [.wild, .open], weight: 11, inTheDark: true),
            Guest("mushrooms", in: [.wild], weight: 10, inTheDark: true),
            // The fells.
            Guest("reindeer", in: [.heights], weight: 13), Guest("ptarmigan", in: [.heights, .open], weight: 10), Guest("skis", in: [.heights], weight: 7),
            Guest("picture-stone", in: [.heights, .field, .open], weight: 6, inTheDark: true), Guest("crane", in: [.heights, .wild, .shore], weight: 6),
            // The sky.
            Guest("geese", in: [.sea, .shore, .field, .heights, .wild, .heavens, .open], weight: 9), Guest("swallow", in: [.field, .heavens, .open], weight: 9),
            Guest("cloud", in: [.sea, .shore, .field, .heights, .heavens, .open], weight: 9, inTheDark: true),
            Guest("northern-lights", in: [.heights, .heavens, .open], weight: 2),
        ],
        companions: [
            Guest("hare", in: land), Guest("hedgehog", in: land), Guest("mouse", in: land.union([.hall, .town, .underworld])), Guest("hen", in: land), Guest("dog", in: land.union([.shore, .hall, .town, .underworld])),
            Guest("otter", in: land.union([.shore])), Guest("squirrel", in: land), Guest("ptarmigan", in: land), Guest("fox", in: land),
            // Seldom seen.
            Guest("owl", in: land, weight: 1), Guest("white-reindeer", in: land, weight: 1), Guest("crane", in: land.union([.shore]), weight: 1),
        ],
        vignettes: [
            [a("spinner", "sit", "distaff"), a("sheep")],
            [a("weaver", "reach"), a("loom")],
            [a("fisher", "stand", "rod"), a("sea"), a("seal")],
            [a("fisher", "carry", "fish"), a("fish-rack"), a("gull")],
            [a("child", "stand"), a("goat"), a("birch")],
            [a("child", "stride", "basket"), a("rowan")],
            [a("harper", "sit", "lyre"), a("fire"), a("dog")],
            [a("smiths-boy", "reach", "tongs"), a("forge")],
            [a("skier", "stride"), a("pine"), a("snow")],
            [a("shepherd", "stand", "crook"), a("sheep"), a("cloud")],
            [a("milkmaid", "carry", "bucket"), a("cow")],
            [a("old-man", "sit"), a("turf-house")],
            [a("old-man", "stand", "staff"), a("beehive"), a("apple-tree")],
            [a("turf-house"), a("hen"), a("moon")],
            [a("storehouse"), a("hen"), a("fence")],
            [a("cauldron"), a("barrels"), a("dog")],
            [a("chest"), a("mouse"), a("herbs")],
            [a("elk"), a("birch")],
            [a("whale"), a("sea"), a("moon")],
            [a("reindeer"), a("snow"), a("northern-lights")],
            [a("bear"), a("beehive"), a("ferns")],
            [a("fox"), a("rowan"), a("ferns")],
            [a("longship"), a("sea"), a("geese")],
            [a("otter"), a("salmon"), a("reeds")],
            [a("owl"), a("oak"), a("stars")],
            [a("sledge"), a("pine"), a("snow")],
            [a("picture-stone"), a("hare"), a("grass")],
            [a("crane"), a("reeds"), a("sun")],
            [a("puffin"), a("puffin"), a("sea")],
            [a("squirrel"), a("oak"), a("mushrooms")],
        ]
    )

    private static func a(_ name: String, _ pose: String? = nil, _ holds: String? = nil) -> ActorSpec { ActorSpec(name: name, pose: pose, holds: holds) }
}
