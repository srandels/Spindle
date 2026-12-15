# Adding a tradition, or art to one

A tradition is one folder under `Packs/`: its stories, its colours and borders, and the Swift that draws its cast. In code it is called a pack. It needs some Swift, but no Mac: it builds and is tested on Linux.

To add to a tradition that is already here, go to [Adding art](#adding-art-to-a-tradition-that-is-already-here) at the end.

Run every command from the top of the repository. This guide makes a tradition called Norse. Put your own name in its place everywhere.

## What you will make

- A folder, `Packs/Norse/`.
- Three added lines and one changed line in `Packs/Package.swift`, and two added lines in `Packs/Registry/Packs.swift`.

Touch nothing else, and nothing in `LoomKit/`. If the loom cannot do what your tradition needs, that is a pull request of its own in the [app lane](app.md), and it comes first. It must leave every Greek fingerprint unchanged.

**Check your borders now.** The loom draws three kinds of border band: solid stripes, and two that repeat a chart of yours across the cloth, called `meander` and `rays` after the Greek ones. A style must supply both kinds of chart, whether or not its bands use them. Each is in two colours, figure on ground. A border that needs anything more, such as a third colour or a pattern that turns the corner, needs an engine pull request first.

## 1. Talk it over

Open an issue with the "Propose a tradition" form, and wait for a yes before starting. It asks for your visual sources, your first two stories, and who will draw the cast. A fork needs no issue.

## 2. Make the folder

Set up and start a branch, as [CONTRIBUTING.md](../../CONTRIBUTING.md#setting-up) says. Then:

```sh
mkdir -p Packs/Norse/Stories Packs/Norse/Narration Packs/Norse/Motifs Packs/Norse/Details Packs/Norse/Sources Packs/Norse/Tests
```

| Folder | What goes in it |
|---|---|
| `Stories/` | At least two `.story` files |
| `Narration/` | Recordings, if any, and a `README.md` |
| `Motifs/` | At least one ornament chart, `<name>.motif` |
| `Details/` | Hidden details, if any, by [detail.md](detail.md), and a `README.md` |
| `Sources/` | `NorsePack.swift`, `NorseStyle.swift`, `NorseCast.swift` |
| `Tests/` | Tests of what is particular to your tradition |
| `README.md` | What the tradition is, its visual sources, where its stories come from, and who made it |

- Use only letters and digits in the folder's name. The pack's id is the same name in lowercase, `norse`. The tools find the folder that way.
- `Narration/` and `Details/` must each hold a file from the start, because git does not keep an empty folder and the build expects these two. Copy `Packs/Greek/Details/README.md`. Write a `Narration/README.md` that says: "Recordings of these stories go here. They are under CC BY 4.0, as each credits file says."
- `Packs/Greek/README.md` is the README to copy from.

## 3. Register it

In `Packs/Package.swift`, add a target and its tests after the Greek ones:

```swift
        .target(name: "NorsePack", dependencies: ["LoomKit"], path: "Norse", exclude: ["README.md", "Tests"], sources: ["Sources"],
                resources: [.copy("Stories"), .copy("Motifs"), .copy("Details"), .copy("Narration")]),
        .testTarget(name: "NorsePackTests", dependencies: ["NorsePack", "LoomKit"], path: "Norse/Tests"),
```

and add it to what the registry depends on:

```swift
        .target(name: "Packs", dependencies: ["LoomKit", "GreekPack", "NorsePack"], path: "Registry"),
```

In `Packs/Registry/Packs.swift`, add `import NorsePack` at the top, and one line to the list, after the others:

```swift
            try Norse.pack(),
```

The app needs no change: it takes every tradition in this list.

## 4. The pack

`Packs/Norse/Sources/NorsePack.swift` has the same shape as `Packs/Greek/Sources/GreekPack.swift`. Copy that file and change the names:

```swift
import Foundation
import LoomKit

/// The Norse myths, woven as a northern tapestry.
public enum Norse {
    public static func pack() throws -> Pack {
        guard let folder else { throw StoryError.missingResources }
        return Pack(
            id: "norse",
            name: "Norse myths",
            summary: "Myths of the north, woven as a wall hanging.",
            style: try Style.norseHanging(),
            cast: NorseCast(),
            calmCast: NorseCast.calm,
            resources: folder
        )
    }

    /// Where this pack's `Stories`, `Motifs` and `Narration` are.
    static var folder: URL? {
        // The bundle's layout differs between Apple platforms and Linux, so
        // look in each place the copied folders can end up.
        let bundle = Bundle.module
        let roots = [bundle.resourceURL, bundle.bundleURL].compactMap { $0 }
        return roots.flatMap { [$0.appendingPathComponent("Resources", isDirectory: true), $0] }
            .first { FileManager.default.fileExists(atPath: $0.appendingPathComponent("Stories").path) }
    }
}
```

`name` is what people see on Home. End it in myths, tales, stories or legends: the line that filters Home drops that word, so "Norse myths" is "Norse" there. `calmCast` lists what the endless loom draws: creatures and things from your cast, and no figures.

**The music.** A melody is made up as each story is told, and by default plays in an old Greek mode. To give your tradition its own, add a `tuning` after `resources: folder`:

```swift
            resources: folder,
            tuning: Tuning(tonic: 130.81, ratios: [1, 9.0 / 8, 6.0 / 5, 4.0 / 3, 3.0 / 2], pace: 1.1, ring: 1, brightness: 0.28, drone: 1.15)
```

`tonic` is the lowest note in hertz, and `ratios` are the five to seven notes of one octave as multiples of it, rising from 1. The other four are explained in `LoomKit/Sources/LoomKit/Tuning.swift`, and `testTuningIsPlayable` in `Packs/Checks/PackRules.swift` has their limits. It plays under a voice at bedtime, so keep it soft, and as loud as the others: `SpindleTests/MusicTests.swift` measures that, and can write 45 seconds of each tradition to listen to.

The pack's `id` and the style's `id` are remembered in people's saved tapestries. Once released, they never change.

## 5. The style

`Packs/Norse/Sources/NorseStyle.swift` holds the colours, the bands and the border charts:

```swift
import Foundation
import LoomKit

extension Style {
    static func norseHanging() throws -> Style {
        guard let folder = Norse.folder else { throw MotifError.missingResources }
        // 14 rows: a slanting stripe.
        let slant = (0..<14).map { y in String((0..<14).map { x in (x + y) % 14 < 7 ? "#" : "." }) }.joined(separator: "\n")
        // 12 rows: posts.
        let posts = [String](repeating: "###.", count: 12).joined(separator: "\n")
        return Style(
            id: "norse-hanging",
            // Ground, figure, light, accent.
            palette: try Palette(day: [0xD9CBA3, 0x1F2A3A, 0xF7F1DF, 0x9C3B2E],
                                 firelight: [0x12151B, 0x6F7F95, 0x8A8168, 0x6B2A20]),
            ornaments: try MotifLibrary(folder: folder.appendingPathComponent("Motifs", isDirectory: true)),
            friezeBands: [
                Band(4, .solid(.glaze)), Band(14, .meander), Band(4, .solid(.red)),
                Band(128, .field),
                Band(4, .solid(.red)), Band(12, .rays), Band(12, .solid(.glaze)),
            ],
            registerBorder: [Band(3, .solid(.glaze)), Band(14, .meander), Band(3, .solid(.glaze)), Band(4, .solid(.clay))],
            selvedge: [.glaze, .glaze, .red, .red, .glaze, .glaze, .clay, .clay],
            meanders: [.calm: try Motif(name: "slant", chart: slant)],
            rayTiles: [.calm: try Motif(name: "posts", chart: posts)]
        )
    }
}
```

**The four threads.** A cloth has four colours and no more. Their names in code come from Greek pottery, but every tradition uses them for the same four jobs:

| In code | Its job |
|---|---|
| `.clay` | The ground |
| `.glaze` | The figures |
| `.slip` | Light detail, and the one thread that wanders through the whole cloth |
| `.red` | The accent |

List the colours in that order, once for day and once for firelight, which is for a dark room. Figures against the ground need a contrast of at least 3 by day and 2.5 by firelight. The checks measure only that. Judge by eye that the light thread shows on both the ground and the figures.

**The bands.** They must add up:

- `friezeBands`, from top to bottom: 178 threads, with exactly one `.field` of 128.
- `registerBorder`, between the scenes of a hanging cloth: 24 picks, with no `.field`.
- `selvedge`, at each side of a hanging cloth, outer edge first: 8 threads.

**The border charts.** A `meander` chart is 14 rows tall and a `rays` chart is 12. They may be any width, and repeat across the cloth. Each needs a chart for `.calm`, or the app stops when it draws one. `.wonder`, `.storm` and `.dark` may have charts of their own, and use the calm one if they do not.

**Ornaments.** These fill empty ground. Each is a text file in `Motifs/`, such as `star.motif`: `#` is a thread in the figure's colour and `.` is ground. Every row is the same length, with nothing else in the file. Keep each at most 40 wide and 58 tall: a larger one is never used to fill the ground. Make at least one. The endless loom also weaves them in rows. The loom adds small marks of its own between them (a rosette, a cross, a diamond and a zigzag), which a tradition cannot change.

## 6. The cast

`Packs/Norse/Sources/NorseCast.swift` says what a story may name and how each thing is drawn. The smallest whole example is `LoomKit/Tests/LoomKitTests/TestCast.swift`. The Greek one is `GreekCast.swift`, with `Human.swift`, `Creatures.swift` and `SetPieces.swift` beside it.

```swift
import Foundation
import LoomKit

struct NorseCast: Cast {
    static let calm = ["raven", "ash-tree"]

    let entries = [
        CastEntry(name: "odin", category: .figure, poses: Pose.names, canHold: true),
        CastEntry(name: "raven", category: .creature, stagedAs: .sky, flits: true),
        CastEntry(name: "ash-tree", category: .setPiece),
        CastEntry(name: "fells", category: .setPiece, alwaysBehind: true),
        CastEntry(name: "snow", category: .ground),
    ]
    let heldNames: Set<String> = ["spear"]

    func drawFigure(_ name: String, pose: Pose, holds: String?, rng: inout SeededRandom) -> Drawing? {
        guard name == "odin" else { return nil }
        let body = Skeleton(pose: pose, build: Build())
        var d = Drawing()
        // From back to front: far limbs, trunk, near leg, head, what is held, near arm.
        body.arm(front: false, into: &d, .glaze)
        body.leg(front: false, into: &d, .glaze)
        d.add(.capsule(from: body.hip, to: body.shoulder, r0: 7, r1: 9), .glaze)
        body.leg(front: true, into: &d, .glaze)
        d.add(.ellipse(center: body.headCentre, rx: 6, ry: 7, rotation: body.headAngle), .glaze)
        d.add(.line([body.head(-9, -5), body.head(9, -5)], width: 2), .red)
        if holds == "spear" {
            d.add(.line([body.frontHand + Point(0, 24), body.frontHand + Point(0, -40)], width: 1.6), .glaze)
        }
        body.arm(front: true, into: &d, .glaze)
        return d
    }

    func drawThing(_ name: String, variant: String?, rng: inout SeededRandom) -> Drawing? {
        var d = Drawing()
        switch name {
        case "raven":
            d.add(.ellipse(center: Point(0, -6), rx: 10, ry: 4, rotation: -10), .glaze)
            d.add(.polygon([Point(-4, -8), Point(4, -8), Point(-8, -20)]), .glaze)
        case "ash-tree":
            d.add(.capsule(from: Point(0, 0), to: Point(0, -60), r0: 5, r1: 3), .glaze)
            d.add(.ellipse(center: Point(0, -78), rx: 26, ry: 22, rotation: 0), .glaze)
        case "fells":
            d.add(.line([Point(-90, 0), Point(-40, -70), Point(0, -30), Point(45, -90), Point(90, 0)], width: 2), .glaze)
        case "snow":
            for x in stride(from: -100.0, through: 100.0, by: 20) {
                d.add(.ellipse(center: Point(x + rng.double(in: -4...4), -2), rx: 8, ry: 2, rotation: 0), .slip)
            }
        default:
            return nil
        }
        return d
    }
}
```

**Where things sit.** One unit is one thread. `x` goes right and `y` goes down. Draw everything facing right, standing on `y = 0`, so that up is negative. A standing Greek figure is about 104 threads tall. A scene is 224 wide, with 120 above the ground line. The loom turns, scales and places each drawing.

**Each entry** has a `category`: `.figure`, `.creature`, `.setPiece`, `.ground` or `.sky`. Three more settings change how it is placed:

| Setting | What it does |
|---|---|
| `stagedAs: .sky` | Places it as something else: a bird is a creature, but belongs in the sky |
| `alwaysBehind: true` | Keeps it behind everything that stands, like a mountain |
| `flits: true` | For something in the sky: lets it face either way and sit lower |

**Names** are what a story script writes, so they have no spaces. One drawing may go by many names.

**Figures.** `Skeleton` works out where the joints fall in a pose, and `arm` and `leg` draw plain limbs there. The head, hair, dress and extra limbs are yours, and so is a seat: when `body.isSeated` is true, draw something to sit on, or the figure sits on air. You can also ignore `Skeleton` and draw a figure entirely your own way. The engine's eight poses come from `Pose.names`. For one of your own, implement `pose(named:)`, as `TestCast` does, and list its name in `poses`.

**Chance.** Take any variation from the `rng` you are handed. Never use the clock or the system's random numbers: the same seed must always give the same cloth.

**A ball of thread.** If a figure can hold thread, set `d.anchors["thread"]` to the point where it is held. The thread that wanders through the cloth will pass through it.

**What makes a night its own.** Everyone who listens should get a cloth nobody else has. `Cast` has four more things you may supply. Each has a default that changes nothing, so start without them. All four wait for `surroundings`: until a tradition has some, every night is the plain one.

| What | What it does |
|---|---|
| `forms(of:)` | Several ways to stand in one pose. `Pose.forms(of:)` has some ready for the engine's eight. The first must be the pose itself. |
| `drawFigure(_:pose:holds:look:rng:)` | The figure as it is dressed tonight. Ask the look: `look.choice(0, of: 3)` is the same answer in every scene of the night. Give each question its own number. Choice 0 must draw what the plain version draws. |
| `drawThing(_:variant:look:rng:)` | The same for creatures and things: a temple with four columns or six. |
| `surroundings` | The world around your stories: `guests` that may join a scene where there is room, `companions` of which a night takes one, `vignettes` for the endless loom, and `signs` that tell where a scene is. A story keeps out what would be wrong in it by naming it in its own `without:` line. |

Whoever the story names must still be known at a glance: change the hem, the hat or the pattern, and never the beard that says who it is. A guest must not say anything the story does not: no stranger at a deathbed. It never makes anyone smaller, and it stays out of a dark scene unless you set `inTheDark`.

The borders can differ as well: a `Dressing` is told the seed, and `Night(seed:).choice(_:of:)` gives one answer for the whole cloth. `WeaversMark.motif(seed:)` is a small figure no other cloth is likely to have. Set it in the crossing of scene 0.

Look at six nights side by side with `loom-preview nights <story> out.png --scale 1`, and at one character's wardrobe with `loom-preview looks <name> out.png`.

Every entry must draw something in every pose it lists, and a figure that can hold things must draw while holding each of them. Nothing may be wider than 224 threads, or reach more than 8 below its ground line, unless it is in the sky or in a hand.

## 7. The stories

Write at least two, by [story.md](story.md), using your cast's names. `tones:` and `characters:` are required only of Greek stories, but fill them in.

## 8. The tests

The rules in `Packs/Checks/` run over your tradition as soon as it is in the registry. Add what is particular to yours in `Packs/Norse/Tests/NorsePackTests.swift`. The folder needs at least one test:

```swift
import LoomKit
import XCTest
@testable import NorsePack

final class NorsePackTests: XCTestCase {
    /// Both are kept in people's saved tapestries, so neither may change.
    func testIdsNeverChange() throws {
        let pack = try Norse.pack()
        XCTAssertEqual(pack.id, "norse")
        XCTAssertEqual(pack.style.id, "norse-hanging")
    }
}
```

## 9. Check it and look at it

1. Run `scripts/check content`. It must end with `OK:`.
2. Run `scripts/coverage --check`. CI runs it too. It fails if your drawing code has too many lines that no test reaches. It lists them.
3. Draw the cast, every figure in every pose, and both stories in both layouts:

   ```sh
   mkdir -p scratch
   swift run --package-path Packs loom-preview --pack norse cast scratch/cast.png --scale 2
   swift run --package-path Packs loom-preview --pack norse cast scratch/cast-night.png --scale 2 --firelight
   swift run --package-path Packs loom-preview --pack norse figures scratch/figures.png --scale 2
   swift run --package-path Packs loom-preview --pack norse story my-story hanging scratch/hanging.png --scale 2
   swift run --package-path Packs loom-preview --pack norse story my-story frieze scratch/frieze.png --scale 2
   swift run --package-path Packs loom-preview --pack norse story loom hanging scratch/loom.png --scale 2
   ```

   Put your own story's id in place of `my-story`. Git ignores `scratch/`. The last picture is the endless loom, drawn from your `calmCast`. The app shows it on Home, after your tradition's stories.
4. Draw each thing a figure can hold, in six stagings. The sheet of poses does not show them all:

   ```sh
   swift run --package-path Packs loom-preview --pack norse scene "odin stand spear" scratch/spear.png
   ```
5. Look at them at about the size they will be on a phone, where the cloth is 240 threads wide. Can you tell the figures apart by their outline alone? Does each pose read? Is anything lost by firelight?

## 10. Open the pull request

Commit your folder and the two shared files, and nothing else. Choose the lane "tradition", link the issue, and name your visual sources. A person has looked at the pictures and read the stories first.

# Adding art to a tradition that is already here

The more there is in a tradition's world, the less any two nights are alike. What you add may turn up in every story without one of them being rewritten. It touches only the tradition's own folder and needs no issue. For something small and seldom seen, a [hidden detail](detail.md) is easier: it is one text file, and no Swift.

| To add | Where, in the tradition's `Sources/` |
|---|---|
| A creature, a thing or a person | An entry in its cast and a drawing, as in [The cast](#6-the-cast). Give it a name no one has. |
| Something that wanders into scenes | A `Guest` in its `surroundings`, with the `places` it belongs in. `weight` is how often it comes against the others: 10 is usual and 1 is rare. |
| A companion for the night | The same, in `companions`. A creature or a thing, never a person. |
| A small scene for the endless loom | A list of two to four names in `vignettes`. People may be in one. |
| Another hat, hem or sail | A further choice where the drawing asks its `look`. Add it after the others: choice 0 stays what it was. |
| An ornament | A `.motif` file in `Motifs/`, as in [The style](#5-the-style). |

1. Never change how something already there is drawn, unless that is what the pull request is about.
2. Look at it alone (`loom-preview cast`, or `looks <name>` for a wardrobe), and then in company: `loom-preview nights <story>` for at least three stories, and `nights loom`.
3. Read the stories it could wander into. If it would say something wrong in one, add its name to that story's `without:` line. This is the one case where an art pull request edits a story, and it changes none of the words.
4. Run `scripts/check content` and `scripts/coverage --check`.
5. A new guest changes which guests come on other nights too. That is expected. For Greek it also changes recorded fingerprints: say so in the pull request, show six nights before and after, and record them again, as [app.md](app.md#fingerprints) says.
6. Open the pull request with the lane "tradition", and name your visual sources. A person has looked at the pictures first.
