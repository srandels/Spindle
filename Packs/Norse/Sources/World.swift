import LoomKit

/// What the north holds besides its stories.
extension NorseCast {
    public var surroundings: Surroundings { Self.world }

    private static let world = Surroundings(
        signs: [
            (.sea, ["sea", "longship", "fishing-boat", "midgard-serpent", "gull", "swan"]),
            // Only a feast is a public place in these stories.
            (.town, ["feast-table", "trough"]),
            (.underworld, ["forge", "vats"]),
            // A hall is seen from outside, so what stands by it stands in the yard.
            (.field, ["farmer", "farmwife", "baugi", "thjalfi", "roskva", "grass", "hay", "apple-tree", "ox", "goat-cart", "goat",
                      "hall", "wall", "half-wall", "stone-sledge", "castle"]),
            (.wild, ["ash-tree", "oak", "pine", "well", "wolf", "glove", "sleeping-giant", "skrymir", "mare"]),
            (.heights, ["mountain", "snow", "cliff", "rock"]),
            (.field, ["horse", "foal", "sleipnir"]),
            (.heavens, ["rainbow-bridge", "stars", "moon", "sun"]),
            // Gods and giants with nothing round them are talking indoors.
            (.hall, Set(Who.allCases.filter { !Who.neighbours.contains($0) }.map(\.rawValue)).union(["curtain", "fire", "boar", "cat", "wolf-cub"])),
        ],
        guests: [
            // The shore.
            Guest("seal", in: [.sea], weight: 14), Guest("puffin", in: [.sea], weight: 12), Guest("salmon", in: [.sea], weight: 10),
            Guest("fish-rack", in: [.sea], weight: 10), Guest("whale", in: [.sea], weight: 6), Guest("reeds", in: [.sea], weight: 6, inTheDark: true),
            Guest("otter", in: [.sea, .wild], weight: 6), Guest("gull", in: [.sea], weight: 8),
            // The farm.
            Guest("sheep", in: [.field], weight: 14), Guest("cow", in: [.field], weight: 9), Guest("hen", in: [.field], weight: 13),
            Guest("turf-house", in: [.field], weight: 7), Guest("storehouse", in: [.field], weight: 9), Guest("beehive", in: [.field], weight: 8),
            Guest("fence", in: [.field], weight: 11, inTheDark: true), Guest("woodpile", in: [.field], weight: 9, inTheDark: true),
            Guest("churn", in: [.field], weight: 6), Guest("sledge", in: [.field, .heights], weight: 6), Guest("rowan", in: [.field, .wild], weight: 8),
            Guest("dog", in: [.field, .hall, .town], weight: 7),
            // Indoors.
            Guest("chest", in: [.hall], weight: 12, inTheDark: true), Guest("loom", in: [.hall], weight: 10), Guest("cauldron", in: [.hall, .town], weight: 10),
            Guest("barrels", in: [.hall, .town, .underworld], weight: 9, inTheDark: true), Guest("woodpile", in: [.underworld], weight: 9, inTheDark: true),
            // A feast is open to everyone, and has music.
            Guest("harper", "sit", holds: "lyre", in: [.town], weight: 24), Guest("old-man", "stand", holds: "staff", in: [.town], weight: 8),
            // The wood.
            Guest("fox", in: [.wild], weight: 10), Guest("hare", in: [.wild, .field, .heights], weight: 8), Guest("elk", in: [.wild], weight: 9),
            Guest("bear", in: [.wild], weight: 6), Guest("owl", in: [.wild], weight: 9), Guest("squirrel", in: [.wild], weight: 9),
            Guest("birch", in: [.wild, .field], weight: 9, inTheDark: true), Guest("ferns", in: [.wild], weight: 12, inTheDark: true),
            Guest("mushrooms", in: [.wild], weight: 10, inTheDark: true),
            // The fells.
            Guest("reindeer", in: [.heights], weight: 13), Guest("ptarmigan", in: [.heights], weight: 13), Guest("skis", in: [.heights], weight: 7),
            Guest("picture-stone", in: [.heights, .field], weight: 5, inTheDark: true), Guest("crane", in: [.heights, .wild], weight: 6),
            // The sky.
            Guest("geese", in: [.sea, .field, .heights, .wild, .heavens], weight: 9), Guest("swallow", in: [.field, .heavens], weight: 10),
            Guest("cloud", in: [.sea, .field, .heights, .heavens], weight: 9, inTheDark: true), Guest("northern-lights", in: [.heights, .heavens], weight: 2),
        ],
        companions: [
            Guest("hare"), Guest("hedgehog"), Guest("hen"), Guest("dog"), Guest("otter"), Guest("squirrel"), Guest("ptarmigan"), Guest("fox"),
            // Seldom seen.
            Guest("owl", weight: 1), Guest("white-reindeer", weight: 1), Guest("crane", weight: 1),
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
        ],
        keptOut: [
            // The wolf is the story, and no beast is his kin or his prey. A bear's
            // sinews went into the ribbon. The water is a lake.
            "fenrir": ["fox", "dog", "bear", "hare", "hen", "sheep", "cow", "elk", "reindeer", "white-reindeer", "whale", "seal", "puffin", "gull", "fish-rack"],
            // Whatever is in that sea is the Serpent; nobody else is out on it, and
            // Hymir pulls up nothing before Thor does. The ox is the only beast.
            "fishing": ["whale", "salmon", "fish-rack", "otter", "reeds", "cow"],
            // A bird of any size would be Loki in the falcon's feathers.
            "hammer": ["geese", "gull", "crane", "owl", "swallow", "ptarmigan", "hen", "salmon"],
            // The eagle is the giant, the falcon is Loki, and Idun is a nut: no other
            // bird, no nut in a squirrel's paws, no other red fruit.
            "idun": ["geese", "gull", "crane", "owl", "swallow", "ptarmigan", "hen", "puffin", "squirrel", "rowan", "salmon", "seal"],
            // Three vessels hold the mead and no others. Odin is a snake, then an eagle.
            "mead": ["barrels", "cauldron", "churn", "geese", "gull", "owl", "crane", "swallow", "ptarmigan", "beehive"],
            // The Ash has its own squirrel, stags and birds, and no tree stands by it.
            // Nothing with two round eyes may watch Odin give one.
            "mimir": ["squirrel", "elk", "reindeer", "white-reindeer", "owl", "birch", "rowan", "salmon", "otter", "crane", "hen"],
            // The ship is a gift, indoors, so no shore. Loki comes to the forge as a
            // biting fly, so no bees; he is a salmon another day.
            "sif": ["seal", "puffin", "salmon", "fish-rack", "whale", "reeds", "gull", "otter", "beehive"],
            // Goat, wolf, gull and swan each have their own line to say.
            "skadi": ["sheep", "dog", "fox", "gull", "owl", "geese", "puffin", "crane", "skis", "white-reindeer"],
            // The cat is the Serpent, the race is Thjalfi's, old age wears a woman's
            // shape, and a bag tied shut is the only baggage.
            "utgard": ["whale", "hare", "chest", "loom", "churn", "old-man", "cow"],
            // A hoofed stranger would be Loki. Only the horse hauls, only one wall
            // goes up, and the swallows come with the summer that ends the bargain.
            "wall": ["elk", "reindeer", "white-reindeer", "cow", "sledge", "fence", "swallow"],
        ]
    )

    private static func a(_ name: String, _ pose: String? = nil, _ holds: String? = nil) -> ActorSpec { ActorSpec(name: name, pose: pose, holds: holds) }
}
