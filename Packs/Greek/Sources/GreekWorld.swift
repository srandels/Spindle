import Foundation
import LoomKit

/// The world around the Greek stories: what else is there, when there is room.
extension GreekCast {
    var surroundings: Surroundings { GreekCast.world }

    private static let land: Set<Place> = [.shore, .hall, .town, .field, .wild, .heights, .open]
    private static let outside: Set<Place> = [.shore, .town, .field, .wild, .heights]

    private static let world = Surroundings(
        signs: [
            (.underworld, ["cerberus", "charon", "labyrinth"]),
            (.sea, ["waves", "dolphin"]),
            (.shore, ["ship", "rowing-boat", "fishing-net", "shells"]),
            (.heavens, ["clouds"]),
            (.hall, ["column", "throne", "table", "loom", "tapestry"]),
            (.town, ["temple", "gate"]),
            (.field, ["wheat-field", "hut", "olive", "flowers", "pomegranate-tree"]),
            (.heights, ["mountain", "rock"]),
            (.wild, ["tree", "reeds", "pool", "deer", "cave", "narcissus-flower", "twin-trees"]),
        ],
        guests: [
            Guest("swallow", in: [.shore, .town, .field, .heights, .open, .sea]),
            Guest("dove", in: [.town, .field, .hall, .open], weight: 7),
            Guest("butterfly", in: [.field, .wild, .town], weight: 7),
            Guest("bees", in: [.field, .wild], weight: 5),
            Guest("leaping-fish", in: [.sea], weight: 12), Guest("octopus", in: [.sea], weight: 8),
            Guest("crab", in: [.shore]), Guest("shells", in: [.shore], weight: 14), Guest("fishing-net", in: [.shore]),
            Guest("rowing-boat", in: [.shore], weight: 8), Guest("storage-jars", in: [.shore, .hall], weight: 8),
            Guest("krater", in: [.hall]), Guest("water-jar", in: [.hall, .town, .open], weight: 8), Guest("wool-basket", in: [.hall]),
            Guest("brazier", in: [.hall, .town]), Guest("lampstand", in: [.hall], weight: 12), Guest("couch", in: [.hall], weight: 7),
            Guest("chest", in: [.hall]), Guest("lyre-stand", in: [.hall], weight: 7),
            Guest("fountain", in: [.town], weight: 6), Guest("well", in: [.town, .field], weight: 6), Guest("cypress", in: [.town, .heights, .wild], weight: 8),
            Guest("child", in: [.town], weight: 6), Guest("water-carrier", in: [.town], weight: 6), Guest("piper", in: [.town], weight: 5),
            Guest("olive-basket", in: [.field], weight: 8), Guest("beehives", in: [.field], weight: 8), Guest("plough", in: [.field], weight: 7),
            Guest("vine", in: [.field, .town], weight: 7), Guest("fig-tree", in: [.field], weight: 7), Guest("sheep", in: [.field, .heights]),
            Guest("goat", in: [.heights, .field, .wild]), Guest("rooster", in: [.field], weight: 8),
            Guest("oak", in: [.wild], weight: 5), Guest("lily", in: [.wild, .field, .open]), Guest("frog", in: [.wild], weight: 7),
            Guest("crane", in: [.wild, .shore], weight: 7), Guest("lizard", in: [.heights, .town], weight: 7), Guest("boar", in: [.wild], weight: 3),
            Guest("grass", in: [.field, .wild, .heights, .shore], weight: 14), Guest("palm", in: [.shore], weight: 5),
            Guest("bats", in: [.underworld], inTheDark: true), Guest("asphodel", in: [.underworld], weight: 14, inTheDark: true),
        ],
        companions: [
            Guest("hare", in: land), Guest("hound", in: land), Guest("tortoise", in: land), Guest("fox", in: outside.union([.open])),
            Guest("goat", in: outside.union([.open])), Guest("crane", in: outside.union([.open])), Guest("owl", in: land),
            Guest("goose", in: land, weight: 8), Guest("rooster", in: land, weight: 8), Guest("lizard", in: land, weight: 6),
            // Most people will never see these.
            Guest("lion", in: [.wild, .heights, .field, .open], weight: 1), Guest("pegasus", in: outside.union([.open]), weight: 1),
            Guest("hippocamp", in: [.sea, .shore], weight: 1), Guest("sphinx", in: land, weight: 1),
        ],
        vignettes: [
            [ActorSpec(name: "fisher"), ActorSpec(name: "shells")],
            [ActorSpec(name: "shepherd"), ActorSpec(name: "sheep"), ActorSpec(name: "grass")],
            [ActorSpec(name: "sheep"), ActorSpec(name: "tree"), ActorSpec(name: "goat")],
            [ActorSpec(name: "olive-picker"), ActorSpec(name: "olive")],
            [ActorSpec(name: "water-carrier"), ActorSpec(name: "fountain")],
            [ActorSpec(name: "potter"), ActorSpec(name: "amphora"), ActorSpec(name: "krater")],
            [ActorSpec(name: "piper"), ActorSpec(name: "goat"), ActorSpec(name: "fig-tree")],
            [ActorSpec(name: "spinner"), ActorSpec(name: "loom"), ActorSpec(name: "wool-basket")],
            [ActorSpec(name: "child"), ActorSpec(name: "hound")],
            [ActorSpec(name: "crane"), ActorSpec(name: "reeds"), ActorSpec(name: "moon")],
            [ActorSpec(name: "frog"), ActorSpec(name: "pool"), ActorSpec(name: "butterfly")],
            [ActorSpec(name: "rowing-boat"), ActorSpec(name: "fishing-net"), ActorSpec(name: "swallow")],
            [ActorSpec(name: "octopus"), ActorSpec(name: "leaping-fish"), ActorSpec(name: "waves")],
            [ActorSpec(name: "dolphin"), ActorSpec(name: "waves"), ActorSpec(name: "stars")],
            [ActorSpec(name: "ship"), ActorSpec(name: "waves"), ActorSpec(name: "moon")],
            [ActorSpec(name: "cypress"), ActorSpec(name: "temple"), ActorSpec(name: "dove")],
            [ActorSpec(name: "hare"), ActorSpec(name: "lily"), ActorSpec(name: "tortoise"), ActorSpec(name: "grass")],
            [ActorSpec(name: "beehives"), ActorSpec(name: "bees"), ActorSpec(name: "flowers")],
            [ActorSpec(name: "oak"), ActorSpec(name: "owl"), ActorSpec(name: "stars")],
            [ActorSpec(name: "deer"), ActorSpec(name: "tree"), ActorSpec(name: "deer")],
            [ActorSpec(name: "vine"), ActorSpec(name: "storage-jars"), ActorSpec(name: "fox")],
            [ActorSpec(name: "plough"), ActorSpec(name: "olive-basket"), ActorSpec(name: "swallow"), ActorSpec(name: "grass")],
            [ActorSpec(name: "wheat-field"), ActorSpec(name: "sun"), ActorSpec(name: "swallow")],
            [ActorSpec(name: "hut"), ActorSpec(name: "rooster"), ActorSpec(name: "clouds")],
            [ActorSpec(name: "horse"), ActorSpec(name: "horse"), ActorSpec(name: "grass")],
            [ActorSpec(name: "palm"), ActorSpec(name: "crab"), ActorSpec(name: "shells"), ActorSpec(name: "sun")],
            [ActorSpec(name: "goose"), ActorSpec(name: "goose"), ActorSpec(name: "well")],
            [ActorSpec(name: "lion"), ActorSpec(name: "palm"), ActorSpec(name: "moon")],
            [ActorSpec(name: "couch"), ActorSpec(name: "lampstand"), ActorSpec(name: "hound")],
        ],
        keptOut: [
            // The owl is Athena, and comes when she does.
            "arachne": ["owl", "hippocamp"],
            // A singer thrown into the sea, with no boat to help him and one lyre.
            "arion": ["rowing-boat", "lyre-stand", "hippocamp", "pegasus"],
            // They are poor, they have one goose, and nobody else lives on that hill.
            "baucis": ["krater", "couch", "lampstand", "chest", "lyre-stand", "storage-jars", "goose", "rooster", "goat", "sheep", "hound",
                       "child", "water-carrier", "piper", "fountain", "sphinx"],
            // Nobody answers Echo.
            "echo": ["child", "water-carrier", "piper"],
            // The beasts come to hear him; none of them is the snake, and no pipes but his strings.
            "orpheus": ["lizard", "piper", "child", "water-carrier", "lyre-stand"],
            "orpheus-sirens": ["hippocamp", "rowing-boat"],
            // While Demeter grieves nothing grows and nothing hums.
            "persephone": ["flowers", "grass", "lily", "vine", "fig-tree", "bees", "beehives", "butterfly", "olive-basket", "plough", "sheep", "bats",
                           "child", "piper", "owl"],
            // Her house is empty of people, the light she brings is the only one,
            // and the sheep with golden fleeces are a task.
            "psyche": ["lampstand", "brazier", "sheep", "child", "water-carrier", "piper", "couch"],
            "theseus": ["asphodel", "rowing-boat"],
            // The sword and sandals are under the rock, and nothing else is hidden.
            "theseus-stone": ["chest", "sphinx"],
        ])
}
