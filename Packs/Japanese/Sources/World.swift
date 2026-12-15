import LoomKit

/// The world round the stories: where a scene is, and who may wander into it.
/// What must not is in each story's own `without:` line.
extension JapaneseCast {
    /// What belongs to some seasons only. Anything not named here is at home all
    /// year. A test tells which names a story of another season must keep out.
    static let seasonal: [String: Set<Season>] = [
        "plum": [.blossom], "wisteria": [.blossom], "cherry-tree": [.blossom], "fallen-petals": [.blossom], "kite": [.blossom, .snow],
        "butterflies": [.blossom, .stars], "frog": [.blossom, .stars], "irises": [.blossom, .stars], "paddy": [.blossom, .stars], "willow": [.blossom, .stars],
        "swallow": [.blossom, .stars], "koi-pond": [.blossom, .stars, .maple],
        "lotus": [.stars], "fireflies": [.stars], "dragonflies": [.stars, .maple],
        "maple": [.maple], "persimmons": [.maple], "chrysanthemums": [.maple], "pampas": [.maple], "sheaves": [.maple],
        "geese": [.maple], "fallen-leaves": [.maple],
        "snowman": [.snow], "camellia": [.snow], "snowfield": [.snow],
    ]

    var surroundings: Surroundings { Self.world }

    private static let world = Surroundings(signs: signs, guests: guests, companions: companions, vignettes: vignettes)

    /// The most telling first. Snow comes before a house, and a house before
    /// the grass it stands in; a person tells where they are only when
    /// nothing else does.
    private static let signs: [(place: Place, names: Set<String>)] = [
        (.underworld, ["seabed", "sea-palace", "coral"]),
        (.heavens, ["star-river", "loom", "bridge", "moon-carriage"]),
        (.sea, ["sea", "boat", "ship", "fishing-boat", "basket-boat", "wani", "far-sails"]),
        (.shore, ["island", "net-mender", "fish-rack"]),
        (.heights, ["snowfield"]),
        (.wild, ["maple", "bear", "fallen-pine"]),
        (.hall, ["screen", "mirror-stand", "tiny-girl", "hearth", "koto", "mats", "spinning-wheel"]),
        (.town, ["farmhouse", "hall", "inn", "mortar"]),
        (.field, ["grass", "road", "river", "washing-rock", "cherry-tree", "pine", "bamboo-grove", "shining-bamboo",
                  "willow", "paddy", "plum", "wisteria", "irises", "torii", "shrine", "stone-lantern", "well", "waterwheel", "koi-pond"]),
        (.hall, ["kaguya", "daughter", "little-girl", "sparrow-lady", "emperor"]),
        (.town, ["neighbour", "lord"]),
    ]

    /// The loom's scenes are all by the sea, in the fields or indoors, and it
    /// is always spring there. What belongs to another season may therefore
    /// come only to the yard, the mountain, the snow or the sky. Only autumn
    /// tales go up the mountain and only a winter one into the snow, so what
    /// belongs to those seasons comes there, and other tales need not name it.
    private static let guests: [Guest] = [
        // On the sea, and at its edge. What sits on the ground would stand in
        // the waves, so only the sky and the sails go out on the water.
        Guest("far-sails", in: [.sea], weight: 10),
        Guest("plovers", in: [.sea, .shore], weight: 12),
        Guest("crab", in: [.shore], weight: 10),
        Guest("shells", in: [.shore, .underworld], weight: 9),
        Guest("fish-rack", in: [.shore], weight: 5),
        // Under it.
        Guest("kelp", in: [.underworld], weight: 14, inTheDark: true),
        Guest("small-fry", in: [.underworld], weight: 14, inTheDark: true),
        Guest("shrimp", in: [.underworld], weight: 9),
        Guest("seahorse", in: [.underworld], weight: 9),
        Guest("fishes", in: [.underworld], weight: 10, inTheDark: true),
        Guest("bream", in: [.underworld], weight: 5),
        Guest("coral", in: [.underworld], weight: 6),
        Guest("octopus", in: [.underworld], weight: 3),
        // Indoors.
        Guest("lamp", in: [.hall], weight: 10, inTheDark: true),
        Guest("flower-vase", in: [.hall], weight: 10),
        Guest("koto", in: [.hall], weight: 7),
        Guest("mats", in: [.hall], weight: 10, inTheDark: true),
        Guest("water-jar", in: [.hall, .town], weight: 7),
        Guest("cat", "sleep", in: [.hall], weight: 8),
        // In the yard.
        Guest("well", in: [.town, .field], weight: 5, inTheDark: true),
        Guest("cloth-rack", in: [.town, .heavens], weight: 8),
        Guest("umbrella-drying", in: [.town], weight: 6),
        Guest("spinning-wheel", in: [.town], weight: 6),
        Guest("cat", "sit", in: [.town], weight: 6),
        Guest("persimmons", in: [.wild], weight: 8),
        Guest("sheaves", in: [.town], weight: 8),
        Guest("lotus", in: [.town], weight: 8),
        Guest("chrysanthemums", in: [.wild], weight: 9),
        Guest("dragonflies", in: [.wild, .heavens], weight: 8),
        Guest("camellia", in: [.heights], weight: 10),
        Guest("snowman", in: [.heights], weight: 8),
        // In the fields and along the road.
        Guest("plum", in: [.field, .town], weight: 8),
        Guest("wisteria", in: [.field], weight: 4),
        Guest("cherry-tree", "bloom", in: [.field], weight: 5),
        Guest("fallen-petals", in: [.field, .town, .open], weight: 7),
        Guest("butterflies", in: [.field, .town, .heavens, .open], weight: 8),
        Guest("swallow", in: [.field, .town, .sea, .shore, .open], weight: 6),
        Guest("kite", in: [.field, .town], weight: 5),
        Guest("irises", in: [.field], weight: 7),
        Guest("frog", in: [.field], weight: 8),
        Guest("paddy", in: [.field], weight: 5),
        Guest("willow", in: [.field, .town], weight: 6, inTheDark: true),
        Guest("heron", in: [.field, .shore], weight: 6),
        Guest("crane", in: [.field, .shore, .heights], weight: 6),
        Guest("cranes", in: [.field, .sea, .shore, .heights, .wild, .town, .open], weight: 5, inTheDark: true),
        Guest("ducks", in: [.field], weight: 5),
        Guest("hare", in: [.field, .heights], weight: 5),
        Guest("fox", "stride", in: [.field, .wild], weight: 4),
        Guest("stone-lantern", in: [.field, .town, .wild, .heights, .open], weight: 5, inTheDark: true),
        Guest("torii", in: [.field, .wild, .heights], weight: 5),
        Guest("shrine", in: [.field, .wild, .heights], weight: 4),
        Guest("waterwheel", in: [.field], weight: 5, inTheDark: true),
        Guest("koi-pond", in: [.field, .town], weight: 4),
        Guest("stepping-stones", in: [.field], weight: 4),
        // On the mountain in autumn, and in the snow.
        Guest("pampas", in: [.wild], weight: 11),
        Guest("geese", in: [.wild], weight: 9),
        Guest("fallen-leaves", in: [.wild], weight: 9),
        Guest("deer", in: [.wild, .heights], weight: 5),
        Guest("crow", in: [.wild, .heights, .town], weight: 5),
        Guest("pine", in: [.wild, .heights, .shore, .open], weight: 5, inTheDark: true),
        // In the sky's own country.
        Guest("fireflies", in: [.heavens], weight: 8, inTheDark: true),
        // Whatever the moon looks down on.
        Guest("moon", in: [.sea, .shore, .field, .heights, .wild], weight: 3, inTheDark: true),
        Guest("stars", in: [.sea, .shore, .field], weight: 2, inTheDark: true),
        // One night in a great many.
        Guest("paper-crane", in: [.hall, .town, .field, .open], weight: 1),
    ]

    private static let companions: [Guest] = [
        Guest("cat", "walk", in: [.hall, .town, .field, .shore, .open]),
        Guest("heron", in: [.field, .shore, .town, .heights, .wild, .open]),
        Guest("butterflies", in: [.field, .town, .sea, .shore, .hall, .heavens, .open]),
        Guest("frog", in: [.field, .town, .hall, .open]),
        Guest("tanuki", in: [.field, .town, .wild, .heights, .open]),
        Guest("seahorse", in: [.underworld]),
        // One night in a great many.
        Guest("white-fox", "sit", in: [.field, .town, .wild, .heights, .open], weight: 1, inTheDark: true),
        Guest("moon-hare", in: [.field, .town, .wild, .heights, .shore, .heavens, .open], weight: 1, inTheDark: true),
    ]

    private static func a(_ name: String, _ pose: String? = nil, _ holds: String? = nil) -> ActorSpec { ActorSpec(name: name, pose: pose, holds: holds) }

    /// The endless loom's small scenes: an ordinary spring day.
    private static let vignettes: [[ActorSpec]] = [
        [a("net-mender"), a("crab")],
        [a("child", "stand", "pinwheel"), a("butterflies"), a("grass")],
        [a("basket-woman", "stand"), a("plum")],
        [a("old-man", "sit", "rod"), a("willow"), a("river")],
        [a("crane"), a("pine")],
        [a("koi-pond"), a("irises")],
        [a("cat", "sleep"), a("hearth"), a("mats")],
        [a("villager", "stand", "umbrella"), a("frog"), a("stepping-stones")],
        [a("stone-lantern"), a("plum"), a("moon")],
        [a("torii"), a("shrine")],
        [a("old-woman", "sit", "bowl"), a("hearth")],
        [a("farmer", "stand", "hoe"), a("heron"), a("paddy")],
        [a("willow"), a("swallow"), a("river")],
        [a("frog"), a("irises")],
        [a("little-girl", "reach"), a("kite"), a("grass")],
        [a("traveller", "stride"), a("far-mountain"), a("road")],
        [a("old-woman", "sit"), a("spinning-wheel"), a("mats")],
        [a("villager", "stand", "broom"), a("cherry-tree", "bloom"), a("fallen-petals")],
        [a("ducks"), a("willow"), a("river")],
        [a("well"), a("basket-woman", "reach")],
        [a("waterwheel"), a("heron"), a("river")],
        [a("far-sails"), a("plovers"), a("sea")],
        [a("hare"), a("bamboo-grove"), a("moon")],
        [a("turtle", "stand"), a("crab"), a("island")],
        [a("cat", "sit"), a("wisteria")],
        [a("farmer", "kneel"), a("paddy"), a("cranes")],
        [a("traveller", "sit", "bowl"), a("pine"), a("road")],
        [a("tanuki"), a("stone-lantern"), a("moon")],
    ]
}
