# Spindle (self-weaving Greek myth tapestry) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A native iOS app that narrates three Greek myths while a hanging cloth of staged black-figure scenes weaves itself downward in step with the words, plus an endless loom mode, a firelight night rendering, a sleep timer and a gallery.

**Architecture:** A Foundation-only Swift package, `LoomKit`, decides every thread from a seed, a style and word-indexed cues; it knows nothing about drawing. A SwiftUI app draws the frieze behind one narrow view boundary (SwiftUI `Canvas` plus a small Metal layer-effect shader, replaceable by a full Metal renderer), and drives it from a session model fed by a narration player. Music is synthesised live with `AVAudioEngine`; finished friezes are stored with SwiftData.

**Tech Stack:** Swift (language mode 5), SwiftUI, SwiftData, AVFoundation, Core Haptics, Metal shading language (stitchable shader only), XcodeGen for the project file, GitHub Actions (macOS runner) for build and tests, Python 3 for the developer-side narration script.

**Spec:** `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`. Mockups: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft. The generator that drew the mockups (including the fourteen motif drawings) is in `docs/superpowers/mockups/`.

## Global Constraints

- Apple frameworks only at runtime. No third-party Swift packages in the app or in `LoomKit`.
- `LoomKit` imports only `Foundation`. No `SwiftUI`, `UIKit`, `CoreGraphics`, `simd`.
- iOS 18.0 minimum. iPhone and iPad. Both orientations. Dark appearance only.
- Swift language mode 5 everywhere (`swift-tools-version:5.10`; `SWIFT_VERSION: 5`). The code is written without a local compiler, so strict concurrency is off on purpose.
- No network use, accounts, analytics or purchases in the app.
- Weaving is a pure function of (seed, style, word-indexed cues). Never read the clock or `SystemRandomNumberGenerator` inside `LoomKit`.
- A cloth is 240 threads across hanging (portrait, the default) or 178 as a frieze (landscape). Scene panels are 224 × 128 threads. Palette, exactly: Clay `#C2622D`, Glaze `#1B1410`, Slip `#EAD9B5`, Added red `#7B2A22`, Kiln `#120D0A`, Parchment `#CDB68C`.
- All text is set in IM Fell DW Pica (regular and italic), bundled; sizes follow Dynamic Type. No text on the tapestry.
- No stock system chrome is visible: no navigation bars, sheets, pill buttons, sliders or SF Symbols. Controls are real SwiftUI controls with custom styles, 44 pt minimum targets, and VoiceOver labels.
- Touch never changes what is woven and never pauses or seeks narration. No rewards, scores, streaks or end-of-story prompts.
- Reduce Motion: no ripple; the weave arrives in whole columns without easing.
- Bundle identifier `<prefix>.spindle`, where the prefix defaults to `app.spindle` (`Config/Base.xcconfig`) and each developer sets their own prefix and team in the git-ignored `Config/Local.xcconfig`; display name `Spindle`.
- Never commit an API key. Narration generation reads the key from the environment or relies on the session's network proxy.
- Develop on branch `claude/trusting-brahmagupta-dh99dd`. Commit after every task. Do not open a pull request unless asked.

## Revision 2

This plan was revised after the mockup review; the spec's "Revision 2" section is the authority. Tasks 1 and 3 were already done and stand. Task 2 is redone as `Cloth`. Tasks 4 to 9 are new (shapes, figures, the cast, the story format with scenes, staging, layouts and the weaver). The app tasks were renumbered (old 7–19 are now 10–22) and each carries a "Revision 2" note where the review changed it. Task 23 is new. Firelight palette, exactly: ground `#140E0B`, figures (was glaze) `#8A4520`, slip `#6E5F45`, red `#5A2018`.

## How work is verified

The writing session is Linux. Three loops, cheapest first:

1. **Local `swift test`** for `LoomKit`, if a Linux Swift toolchain installs (Task 1 tries; `download.swift.org` was reachable when this plan was written).
2. **CI** on every push: `swift test` for `LoomKit`, then an iOS Simulator build and the app's unit tests. Read results with `gh api repos/magiama9/Spindle/actions/runs?branch=claude/trusting-brahmagupta-dh99dd&per_page=5`, then `gh api repos/magiama9/Spindle/actions/runs/{id}/jobs` and `gh api repos/magiama9/Spindle/actions/jobs/{job_id}/logs`. A task that touches app code is not done until its CI run is green.
3. **Device checks** by the product owner, collected in `docs/device-checklist.md` (Task 22). Tasks add lines to that file under a "Device checks" step; they do not block on them.

Where a task below says "Run tests", it means loop 1 if available, and always loop 2 after pushing.

## Execution and parallel lanes

The product owner chose native execution: one session does every task in order. The scaffold is nevertheless laid out so that fresh agents could take tasks later without reading the whole conversation. Three things make that possible, and Task 1 sets them up:

- **`CLAUDE.md` at the repo root** carries what any agent needs before touching code: the module map, the Global Constraints, the three verification loops and how to read CI, and the ownership table below. It points to the spec and this plan and repeats neither.
- **Each task owns its own files.** No two tasks create the same file. Where a task modifies another's file, it says so under Files.
- **Interfaces are contracts.** A task's Produces block is what later tasks compile against. Changing one means updating every task that consumes it, in the same commit as the plan edit.

Tasks that depend only on Task 1 or on finished `LoomKit` types can run side by side:

| Lane | Tasks, in order | Owns |
|---|---|---|
| Weaving | 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 | `LoomKit/Sources/LoomKit/` except `Melody.swift`, `LoomKit/Sources/loom-preview/`, and their tests |
| Drawing | 11 → 12 (after Task 9) | `Spindle/Frieze/` |
| Chrome | 13 (after Task 1) | `Spindle/Theme/` except `Theme.swift`, `Spindle/Resources/Fonts/` |
| Sound | 14, 15, 16 (14 after Task 10; 16 after Task 15) | `Spindle/Audio/`, `Spindle/Haptics/`, `LoomKit/.../Melody.swift` |
| Stories | 20 (after Task 7), then 21 | `LoomKit/.../Resources/Stories/`, `Spindle/Resources/Narration/`, `scripts/` |
| Assembly | 17 → 18 → 19, then 22 → 23 (after every other lane) | `Spindle/Session/`, `Spindle/Screens/`, `Spindle/Store/`, `SpindleTests/` |

`project.yml` picks up sources by folder, so adding a file never requires editing it. Only Tasks 1 and 10 edit `project.yml`.

CI runs the `LoomKit` tests and the app build as two separate jobs, so a lane that only touches `LoomKit` gets its answer without waiting for the simulator.

## Review Focus

Failure modes the spec implies but states no behaviour for. Each has a test in the task named.

1. **Audio is interrupted mid-story** (a call, Siri, headphones pulled). Narration and weaving stop together and resume together; they never drift. Task 14 and Task 17.
2. **The app returns from the background or a locked screen far behind the narration.** The weave catches up to the current word in one step without animation stutter or a crash, however many words were missed. Task 17.
3. **A story names a motif the style does not have, or a cue is malformed.** The cue is skipped and the story still weaves; nothing crashes. Task 5 and Task 6.
4. **The Endless Loom runs for hours.** Memory stays bounded: old columns are dropped and tile images evicted. Task 6 and Task 11.
5. **Narration timings do not match the story text** (fewer or more words than the script, or times past the end of the audio). The word index is clamped; weaving never runs past the story or reads out of bounds. Task 10.

## File Structure

```
LoomKit/
  Package.swift
  Sources/LoomKit/
    SeededRandom.swift      seeded generator and hashing helpers
    ThreadColor.swift       palette indices
    Frieze.swift            the woven grid; encode/decode
    Motif.swift             motif charts and library
    Cue.swift               Cue, Mood
    Story.swift             story markup parser
    Style.swift             band layout, border tiles, mood rules
    GreekBlackFigure.swift  the one style
    Weaver.swift            seed + style + cues -> frieze
    WordTimings.swift       timings and ElevenLabs alignment conversion
    Melody.swift            note generation (no audio)
    Resources/Motifs/*.motif, Resources/Stories/*.story
  Tests/LoomKitTests/*.swift
Spindle/
  SpindleApp.swift, Info.plist values in project.yml
  Theme/        Theme.swift, Fonts.swift, RoughShape.swift, PaintedButtonStyle.swift,
                Icons.swift, ClayGrain.swift, ClothTransition.swift
  Frieze/       FriezeViewState.swift, FriezeView.swift, TileCache.swift,
                FriezeTouch.swift, Weave.metal
  Audio/        NarrationPlayer.swift, BundledNarrationPlayer.swift,
                SpeechNarrationPlayer.swift, AudioSession.swift, MusicEngine.swift
  Haptics/      LoomHaptics.swift
  Session/      SessionModel.swift, SleepTimer.swift
  Screens/      HomeView.swift, SessionView.swift, ControlsOverlay.swift,
                GalleryView.swift, GalleryDetailView.swift
  Store/        SavedTapestry.swift
  Resources/    Fonts/*.ttf, Narration/<id>.m4a, Narration/<id>.timings.json
SpindleTests/*.swift
project.yml                 XcodeGen spec
scripts/generate_narration.py, scripts/export_motifs.py
.github/workflows/ci.yml
docs/device-checklist.md, README.md
```

---

### Task 1: Skeleton that builds in CI

**Files:**
- Create: `LoomKit/Package.swift`, `LoomKit/Sources/LoomKit/ThreadColor.swift`, `LoomKit/Tests/LoomKitTests/ThreadColorTests.swift`
- Create: `project.yml`, `Spindle/SpindleApp.swift`, `SpindleTests/SmokeTests.swift`
- Create: `.github/workflows/ci.yml`, `.gitignore`, `README.md`, `CLAUDE.md`

**Interfaces:**
- Produces: `public enum ThreadColor: UInt8, CaseIterable, Codable, Sendable { case clay = 0, glaze = 1, slip = 2, red = 3 }`
- Produces: package `LoomKit` (library product `LoomKit`, resources `.process("Resources")`), app target `Spindle`, test target `SpindleTests`, scheme `Spindle`.

- [ ] **Step 1:** Try to install a Linux Swift toolchain with swiftly from `download.swift.org`. If it installs, record the `swift test --package-path LoomKit` command in `README.md`. If the download is refused, note that in `README.md` and rely on CI. Do not ask for network changes for this.
- [ ] **Step 2: Write the failing test** `ThreadColorTests.testRawValuesAreStable`: asserts `ThreadColor.clay.rawValue == 0`, `.glaze == 1`, `.slip == 2`, `.red == 3`, and `ThreadColor.allCases.count == 4`. (Raw values are stored in saved tapestries, so they must never change.)
- [ ] **Step 3:** Write `Package.swift` (`// swift-tools-version:5.10`, platforms `.iOS(.v18)`, `.macOS(.v14)`), `ThreadColor.swift`. Run tests; expect pass.
- [ ] **Step 4:** Write `project.yml`: app target `Spindle` (iOS 18.0, sources `Spindle`, local package `LoomKit`, `SWIFT_VERSION: 5`, bundle id `$(BUNDLE_ID_PREFIX).spindle`, `UIBackgroundModes: [audio]`, `UIUserInterfaceStyle: Dark`, `UIAppFonts` listing the two font files from Task 13, all four orientations on iPhone and iPad, `UILaunchScreen: {}`), unit-test target `SpindleTests`, shared scheme `Spindle`. `.gitignore` ignores `*.xcodeproj`, `.build`, `DerivedData`.
- [ ] **Step 5:** `SpindleApp.swift`: a `@main` app showing an empty Kiln-coloured view. `SmokeTests.testLoomKitLinks` asserts `ThreadColor.allCases.count == 4`.
- [ ] **Step 6:** `ci.yml`, on push and pull request, two jobs on `macos-latest`. Job `loomkit`: checkout; `swift test --package-path LoomKit`. Job `app`: checkout; `brew install xcodegen && xcodegen generate`; pick the first available iPhone simulator from `xcrun simctl list devices available`; `xcodebuild test -project Spindle.xcodeproj -scheme Spindle -destination "platform=iOS Simulator,id=$SIM" CODE_SIGNING_ALLOWED=NO`.
- [ ] **Step 7:** `README.md`: what the app is (two sentences), and how to open it: `brew install xcodegen && xcodegen generate && open Spindle.xcodeproj`, then choose a team under Signing.
- [ ] **Step 8:** `CLAUDE.md`, under 80 lines: one paragraph on what the app is; the module map (the File Structure tree with one line per folder); the Global Constraints verbatim; the three verification loops with the exact commands and the `gh api` calls for reading CI; the lane ownership table; links to the spec, this plan and the mockups. State that an agent given one task reads `CLAUDE.md`, that task, and the Interfaces blocks of the tasks it consumes.
- [ ] **Step 9:** Commit, push, read the CI run. Fix until green. If pushing a workflow file is refused for lack of permission, stop and tell the product owner; do not work around it.

### Task 2: Cloth (revised; replaces the Frieze grid)

**Status:** `SeededRandom` and `hash2` are done. `Frieze` exists with a fixed height of 130; this task replaces it.

**Files:**
- Create: `LoomKit/Sources/LoomKit/Cloth.swift`; delete `Frieze.swift`
- Test: `LoomKit/Tests/LoomKitTests/ClothTests.swift`; delete `FriezeTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct Cloth: Equatable, Sendable {
      public let across: Int                       // threads across the cloth; fixed for its life
      public init(across: Int)
      public var firstPick: Int { get }            // oldest pick still held
      public var endPick: Int { get }              // one past the newest
      public mutating func append(pick: [ThreadColor])           // precondition: count == across
      public func color(pick: Int, at index: Int) -> ThreadColor
      public mutating func dropPicks(before pick: Int)
      public func encoded() -> Data
      public init(decoding data: Data) throws      // ClothError.corrupt
  }
  ```
- A pick is one pass of the weft. In a hanging cloth a pick is a row and `at` counts from the left; in a frieze a pick is a column and `at` counts from the top. `Cloth` does not know which.
- Encoding: magic `TEDC`, version byte `1`, `across` as little-endian `UInt16`, `firstPick` and pick count as `UInt32`, then 2 bits per thread.

- [ ] **Step 1: Failing tests.** `testAppendAndRead` (across 7); `testDropKeepsIndices`; `testRoundTrip` for across 240 and 178, including a non-zero `firstPick`; `testEmptyRoundTrip`; `testCorruptDataThrows`; `testWrongWidthPickIsRejected` is not testable (precondition) and is omitted.
- [ ] **Step 2:** Implement by generalising `Frieze`. Run; expect pass. Commit.

### Task 3: Motif charts

**Files:**
- Create: `LoomKit/Sources/LoomKit/Motif.swift`, `scripts/export_motifs.py`, `LoomKit/Sources/LoomKit/Resources/Motifs/<name>.motif` (fourteen files)
- Test: `LoomKit/Tests/LoomKitTests/MotifTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct Motif: Equatable, Sendable {
      public let name: String; public let width: Int; public let height: Int
      public init(name: String, chart: String) throws      // MotifError.empty, .ragged, .badCharacter
      public func isSet(x: Int, y: Int) -> Bool            // false outside bounds
  }
  public struct MotifLibrary: Sendable {
      public init(charts: [String: String]) throws
      public static func bundled() throws -> MotifLibrary  // reads Resources/Motifs/*.motif
      public subscript(name: String) -> Motif? { get }
      public var names: [String] { get }                   // sorted
  }
  ```
- Chart format: one text line per row, `#` set, `.` unset, all lines the same length, trailing newline allowed.

- [ ] **Step 1: Failing tests.** `testParsesChart` (`"#.\n.#\n"` gives width 2, height 2, `isSet(0,0)`, not `isSet(1,0)`); `testRaggedThrows`; `testBadCharacterThrows`; `testEmptyThrows`; `testOutOfBoundsIsUnset`; `testBundledHasFourteen` (names equal `["bull","crown","flower","labyrinth","loom","owl","pomegranate","ship","spider","star","sword","thread","torch","wheat"]`); `testBundledFitInField` (every motif `height <= 76` and `width <= 80`).
- [ ] **Step 2:** `scripts/export_motifs.py`: import `MOTIFS` from `docs/superpowers/mockups/motifs.py` and write each image as a chart (pixel > 127 is `#`). Run it; commit the fourteen charts. These are the mockup placeholders; redrawing them is later art work, not part of this plan.
- [ ] **Step 3:** Implement `Motif.swift`. Run; expect pass. Commit.

### Task 4: Shapes and panels

**Files:**
- Create: `LoomKit/Sources/LoomKit/Drawing.swift`, `Panel.swift`
- Test: `LoomKit/Tests/LoomKitTests/PanelTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct Point: Equatable, Sendable { public var x: Double, y: Double; public init(_ x: Double, _ y: Double) }
  public enum Shape: Equatable, Sendable {
      case polygon([Point])
      case ellipse(center: Point, rx: Double, ry: Double, rotation: Double)
      case capsule(from: Point, to: Point, r0: Double, r1: Double)       // a tapered limb
      case line([Point], width: Double)
  }
  public struct Drawing: Equatable, Sendable {
      public var marks: [Mark]                     // painted in order, later over earlier
      public var anchors: [String: Point]          // "feet", "head", "hand", "backHand", "thread"
      public struct Mark: Equatable, Sendable { public var shape: Shape; public var color: ThreadColor }
      public init()
      public mutating func add(_ shape: Shape, _ color: ThreadColor)
      public mutating func append(_ other: Drawing)                      // marks only
      public var bounds: (minX: Double, minY: Double, maxX: Double, maxY: Double)?
      public func transformed(scale: Double, mirrored: Bool, dx: Double, dy: Double) -> Drawing
  }
  public struct Panel: Equatable, Sendable {
      public let width: Int, height: Int
      public init(width: Int, height: Int, fill: ThreadColor)
      public subscript(x: Int, y: Int) -> ThreadColor { get set }        // reads outside return the fill; writes outside are ignored
      public mutating func draw(_ drawing: Drawing)
      public mutating func draw(_ shape: Shape, _ color: ThreadColor)
      public mutating func stamp(_ motif: Motif, x: Int, y: Int, _ color: ThreadColor)
  }
  ```
- Coordinates: x to the right, y downward, in threads. A thread at (x, y) is painted when its centre (x + 0.5, y + 0.5) lies inside the shape. Mirroring flips x about 0 before scaling and offsetting; anchors transform with the marks.

- [ ] **Step 1: Failing tests.** `testPolygonFillsSquareExactly` (square 2…6 fills 16 threads); `testPolygonIsEvenOddAndHandlesConcave` (an L shape's notch stays unfilled); `testEllipseAreaIsClose` (rx 10, ry 6: painted count within 4% of π·60); `testRotatedEllipseDiffers`; `testCapsuleTapers` (r0 4, r1 1: width near the start is greater than near the end; both end caps painted); `testLineWidth` (horizontal line width 3 paints 3 rows); `testWritesOutsideAreIgnored`; `testLaterMarksPaintOver`; `testMirrorFlipsAboutZero` (a mark at x 2…5 lands at −5…−2; anchors flip too); `testTransformScalesAndOffsets`; `testStampMotif`; `testBounds`.
- [ ] **Step 2:** Implement. Run; expect pass. Commit.

### Task 5: Human figures

**Files:**
- Create: `LoomKit/Sources/LoomKit/Pose.swift`, `Human.swift`
- Create: `LoomKit/Sources/loom-preview/main.swift` and an executable target `loom-preview` in `Package.swift`
- Test: `LoomKit/Tests/LoomKitTests/HumanTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct Pose: Equatable, Sendable {      // angles in degrees; 0 is straight down for limbs, upright for the torso; positive swings forward
      public var lean, frontThigh, frontKnee, backThigh, backKnee: Double
      public var frontArm, frontElbow, backArm, backElbow, headTilt: Double
      public var hipDrop: Double                  // 0 standing … 1 seated or kneeling, as a fraction of leg length
      public static let names = ["stand", "stride", "reach", "grapple", "kneel", "sit", "carry", "fall"]
      public static func named(_ name: String) -> Pose?
      public func jittered(by degrees: Double, using rng: inout SeededRandom) -> Pose
  }
  public enum Role: String, CaseIterable, Sendable {
      case hero, youth, sailor, king, god, hermes, dionysus, minotaur            // drawn in glaze
      case maiden, queen, goddess, athena, weaver, crone                         // skin in slip
  }
  public enum Held: String, CaseIterable, Sendable {
      case sword, spear, sceptre, thread, torch, wheat, pomegranate, flower, crown, spindle, shuttle, basket, staff, cup
  }
  public enum Human {
      public static let height = 104.0            // threads, standing, feet at y = 0, head toward negative y
      public static func draw(role: Role, pose: Pose, holds: Held?, rng: inout SeededRandom) -> Drawing
  }
  ```
- `loom-preview` (developer tool, Linux and macOS): `swift run --package-path LoomKit loom-preview <what> <out.ppm> [--seed N] [--firelight]` writes a PPM picture at 4 pixels a thread. `<what>` is `figures` (every role in every pose, in a grid) in this task; later tasks add `cast`, `scene "<spec>"`, and `story <id> [hanging|frieze]`. It is how the drawings are judged without a device: convert the PPM to PNG with Python and look at it.

Drawing rules:

- The figure faces right; the caller mirrors it. Feet rest on y = 0. Anchors: `feet` (0, 0), `head`, `hand` (front wrist), `backHand`, and `thread` when holding the thread.
- Build from a skeleton: hip, knees, ankles, shoulders, elbows, wrists, head, placed from the pose angles. Limbs are tapered capsules; the chest is a polygon broad at the shoulders and narrow at the waist, as black-figure painters drew it; the head is in profile with nose and, by role, a pointed beard.
- Dress by role: short tunic (hero, youth, sailor, hermes); long robe (king, god, dionysus); long peplos to the ankle (all the women); nothing but a tail for the minotaur, which has a bull's head with horns in place of the human head.
- Marks of role: hero a sword belt; king a crown; god a wreath and full beard; hermes a brimmed hat and winged boots; dionysus an ivy wreath; athena a crested helmet and a round shield on the back arm; queen a veil; goddess a diadem; weaver hair bound up; crone a stoop (lean +14) and a stick if nothing else is held.
- Colour: men's flesh and hair in glaze. Women's skin (face, arms, feet) in slip with glaze hair. Garment hems, belts, beards of gods and the minotaur's eye in red. Incised detail (eye, garment folds, belt, kneecap) as slip lines one thread wide on glaze, or glaze on slip.
- Held things are drawn at the front hand, sized to the figure, and are part of the same drawing.

- [ ] **Step 1: Failing tests.** `testEveryRoleInEveryPoseDraws` (non-empty marks; bounds height between 40 and 135; `feet`, `head` and `hand` anchors present); `testStandingHeight` (stand: bounds top within 8 of −104, bottom within 3 of 0); `testSittingIsShorterThanStanding`; `testWomenUseSlipAndMenDoNot` (maiden has slip marks covering more than 60 threads when rasterised; hero's slip area is under 40); `testMinotaurHasHorns` (its rasterised top 12 rows are wider than the hero's); `testHeldItemExtendsBounds` (hero with spear is taller than hero without); `testThreadAnchorOnlyWhenHoldingThread`; `testJitterChangesDrawingAndIsSeeded` (same seed equal; different seed differs; jitter never moves any angle by more than the given degrees); `testUnknownPoseNameIsNil`.
- [ ] **Step 2:** Implement `Pose` and `Human`. Run; expect pass.
- [ ] **Step 3:** Implement `loom-preview figures`. Render, convert to PNG, and look. Redraw until a stranger would name the figures: a striding hero, a seated king, a maiden reaching, the Minotaur. Commit the code, not the pictures.

### Task 6: Creatures, set pieces and the cast

**Files:**
- Create: `LoomKit/Sources/LoomKit/Creatures.swift`, `SetPieces.swift`, `Cast.swift`
- Modify: `LoomKit/Sources/loom-preview/main.swift` (add `cast`)
- Test: `LoomKit/Tests/LoomKitTests/CastTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public enum CastCategory: Sendable { case figure, creature, setPiece, sky, ground }
  public struct CastEntry: Sendable { public let name: String; public let category: CastCategory
      public let poses: [String]; public let canHold: Bool }
  public enum Cast {
      public static let entries: [CastEntry]
      public static func entry(_ name: String) -> CastEntry?
      public static func draw(_ name: String, pose: String?, holds: String?, rng: inout SeededRandom) -> Drawing?
  }
  ```
- Names. Figures: every `Role` raw value, plus story names that alias a role and its usual marks: `theseus` (hero), `ariadne` (maiden), `minos` (king), `aegeus` (king), `persephone` (maiden), `demeter` (queen), `hades` (god), `zeus` (god), `arachne` (weaver), `athena`, `hermes`, `dionysus`, `minotaur`. Creatures: `bull`, `horse`, `chariot` (two horses and a car, driver optional by pose `driven`), `owl`, `spider`, `dolphin`, `bird`, `snake`, `cerberus`, `deer`. Set pieces: `ship`, `labyrinth`, `loom` (warp-weighted, with hanging weights), `tapestry` (a loom with a woven picture on it), `tree`, `olive`, `pomegranate-tree`, `column`, `temple`, `throne`, `gate`, `rock`, `mountain`, `cave`. Ground: `waves`, `wheat-field`, `flowers`, `reeds`. Sky: `sun`, `moon`, `stars`, `clouds`.
- Sizes are in threads against a 128-thread field: creatures and set pieces are drawn at the size they should have beside a 104-thread figure (ship about 150 wide; labyrinth about 96 square; bull about 110 long; owl about 34 tall). Each has a `feet` anchor on its ground line at its centre.
- An unknown name, pose or held thing returns `nil` for the name and falls back to the default pose or empty hand for the others.

- [ ] **Step 1: Failing tests.** `testEveryEntryDraws` (non-empty; fits in 224 × 128 after its own bounds; has `feet`); `testAliasesMatchRoles` (`theseus` draws something for every hero pose); `testUnknownNameIsNil`; `testUnknownPoseFallsBack`; `testCategories` (`ship` is `.setPiece`, `sun` is `.sky`, `waves` is `.ground`, `bull` is `.creature`, `ariadne` is `.figure`); `testEntryNamesAreUnique`; `testAtLeastFortyFiveEntries`.
- [ ] **Step 2:** Implement, one drawing at a time, looking at `loom-preview cast` as they accumulate. Run; expect pass. Commit.

### Task 7: Story format with scenes

**Files:**
- Create: `LoomKit/Sources/LoomKit/Cue.swift` (replace), `Scene.swift`, `Story.swift`
- Test: `LoomKit/Tests/LoomKitTests/StoryTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public enum Mood: String, CaseIterable, Codable, Sendable { case calm, wonder, storm, dark }
  public struct ActorSpec: Equatable, Codable, Sendable { public let name: String; public let pose: String?; public let holds: String? }
  public struct SceneSpec: Equatable, Codable, Sendable {
      public let actors: [ActorSpec]              // left to right; empty means an ornament register
      public let firstWord: Int; public let wordCount: Int
  }
  public struct Story: Equatable, Sendable {
      public let id: String; public let title: String; public let source: String
      public let words: [String]; public let narrationText: String
      public let scenes: [SceneSpec]              // contiguous, covering every word
      public let moods: [Int: Mood]               // by word index
      public let warnings: [String]
      public init(id: String, markup: String) throws     // StoryError.missingTitle, .noWords
      public static func bundled(id: String) throws -> Story
      public static let bundledIDs = ["theseus", "persephone", "arachne"]
  }
  ```
- Markup: header lines `title: …` and `source: …` (source optional, default empty), a blank line, then prose. Marks: `[[scene: theseus stride sword | minotaur grapple | labyrinth]]` and `[[mood:storm]]`. In a scene mark, actors are separated by `|`; each is a name, then an optional pose, then an optional held thing. A scene runs from its mark to the next scene mark. Words before the first scene mark form an ornament scene. A scene mark with no words before the next one is dropped with a warning.
- **Review Focus 3:** a malformed mark, an unknown mood, or an actor whose name is not in `Cast` is skipped with a warning and never appears in `narrationText`; a scene whose actors were all skipped becomes an ornament scene.

- [ ] **Step 1: Failing tests.** `testParsesHeaderWordsAndText`; `testSceneSpansToNextScene` (word ranges contiguous, summing to the word count); `testActorParsing` (`theseus stride sword` gives name, pose, holds; `labyrinth` gives name only); `testLeadingWordsBecomeOrnamentScene`; `testMoodByWord`; `testEmptySceneDroppedWithWarning`; `testUnknownActorSkippedWithWarning`; `testAllActorsUnknownBecomesOrnamentScene`; `testMalformedMarksAreSkippedWithWarning` (`[[scene]]`, `[[mood:angry]]`, `[[bogus:x]]`, unclosed `[[scene: ship`); `testMissingTitleThrows`; `testNoWordsThrows`.
- [ ] **Step 2:** Implement. Run; expect pass. Commit.

### Task 8: Staging a scene

**Files:**
- Create: `LoomKit/Sources/LoomKit/Composer.swift`
- Modify: `LoomKit/Sources/loom-preview/main.swift` (add `scene`)
- Test: `LoomKit/Tests/LoomKitTests/ComposerTests.swift`

**Interfaces:**
- Consumes: `Cast`, `Panel`, `Drawing`, `SceneSpec`, `Mood`, `MotifLibrary`, `SeededRandom`.
- Produces:
  ```swift
  public enum Flow: String, Codable, Sendable { case down, right }     // which way the cloth grows through the panel
  public struct Region: Equatable, Codable, Sendable { public let name: String
      public let x: Int, y: Int, width: Int, height: Int }             // in panel threads
  public struct ComposedScene: Equatable, Sendable {
      public let panel: Panel                     // 224 × 128, ground in clay
      public let regions: [Region]                // one per actor that was drawn
      public let threadOut: Int                   // where the wandering thread leaves, along the trailing edge
  }
  public enum Composer {
      public static let width = 224, height = 128, groundY = 120
      public static func compose(_ scene: SceneSpec, mood: Mood, ornaments: MotifLibrary, flow: Flow,
                                 threadIn: Int, seed: UInt64, mistake: Bool) -> ComposedScene
  }
  ```

Staging rules:

- Paint order: sky (top quarter), set pieces and ground, creatures, figures, then the wandering thread, then ornaments in whatever ground is left empty.
- Figures and creatures stand on `groundY`, in the order written, spread across the width with seeded gaps; each is scaled by a seeded factor between 0.88 and 1.06 and its pose jittered by up to 7 degrees. By default each faces the centre of the scene. Two neighbours where either is in pose `grapple` or `reach` overlap by 10 to 22 threads and face each other.
- Set pieces sit behind and to the sides; a set piece wider than 120 threads is placed first and figures stand before it. If everything cannot fit, the actors are scaled down together, never below 0.7; past that, the last set piece is dropped.
- With seeded probability one in three, the tallest figure is raised so that 3 to 6 threads of its head or spear cross the top edge (the caller lets this break into the border).
- The thread enters on the leading edge at `threadIn`, moves in right-angle steps through empty ground, passes through the `thread` anchor of any figure holding it (ending in that hand's ball and leaving from it), and exits on the trailing edge at `threadOut`. It never crosses a figure's body except at that anchor.
- Ornaments: by mood density (calm 3, wonder 5, storm 7, dark 2 per scene), small charts from `ornaments` placed in empty ground, never touching an actor's region. An ornament scene (no actors) is instead three rows of one repeated ornament with the thread weaving between them.
- `mistake`: exactly one thread, at a seeded place in open ground, is woven red.
- Everything is decided by `seed`; nothing else varies.

- [ ] **Step 1: Failing tests.** `testDeterministic`; `testDifferentSeedsStageDifferently` (regions differ for at least 9 of 10 seed pairs: this is the "no two the same" promise); `testActorsKeepWrittenOrder` (region centres ascend in x for the non-set-piece actors); `testRegionsInsidePanelExceptBorderBreak` (y may be as low as −6; nothing else leaves the panel); `testGrappleOverlapsAndOthersDoNot`; `testFiguresStandOnGround` (each figure region's bottom is within 2 of `groundY`); `testThreadConnectsEdges` (a slip path joins the leading edge at `threadIn` to the trailing edge at `threadOut`, for both flows); `testThreadPassesThroughHeldThread`; `testOrnamentSceneHasNoRegions`; `testCrowdedSceneStillFits` (six actors including two set pieces: no crash, at least four regions); `testMistakeIsExactlyOneThread` (panels with and without differ in exactly one thread, which is red); `testEmptyActorsDoNotCrash`.
- [ ] **Step 2:** Implement. Add `loom-preview scene "<spec>"` rendering the same scene with six seeds side by side. Look at Theseus's scenes; adjust staging until the six read as six different stagings of one moment. Run; expect pass. Commit.

### Task 9: Style, layouts and the weaver

**Files:**
- Modify: `LoomKit/Sources/LoomKit/Style.swift`, `GreekBlackFigure.swift`
- Create: `LoomKit/Sources/LoomKit/Layout.swift`, `Weaver.swift`
- Modify: `LoomKit/Sources/loom-preview/main.swift` (add `story`)
- Test: `LoomKit/Tests/LoomKitTests/StyleTests.swift` (revise), `WeaverTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public enum Layout: String, Codable, Sendable { case hanging, frieze
      public var across: Int { get }              // hanging 240, frieze 178
      public var picksPerScene: Int { get }       // hanging 152 (24 border + 128), frieze 236 (224 + 12 gap)
      public var flow: Flow { get } }             // hanging .down, frieze .right
  public struct Style: Sendable {                 // revised
      public let id: String
      public let ornaments: MotifLibrary
      public func meander(for mood: Mood) -> Motif            // 14 tall
      public func rays(for mood: Mood) -> Motif               // 12 tall
      public let friezeBands: [Band]                          // 178 threads: 22 above, 128 field, 28 below
      public let registerBorder: [Band]                       // 24 picks between hanging registers
      public let selvedge: [ThreadColor]                      // 8 threads, outer edge first
  }
  public struct WovenScene: Equatable, Codable, Sendable {
      public let index: Int; public let picks: Range<Int>     // including its border or gap
      public let firstWord: Int; public let wordCount: Int
      public let regions: [Region] }                          // translated into cloth coordinates: x is `at`, y is pick (hanging) or the reverse (frieze)
  public struct Weaver: Sendable {
      public init(seed: UInt64, style: Style, layout: Layout, story: Story?)     // nil story: the Endless Loom
      public let layout: Layout
      public private(set) var cloth: Cloth
      public private(set) var scenes: [WovenScene]            // scenes begun so far
      public private(set) var mood: Mood
      public var maxPicks: Int?
      public func targetPick(throughWord index: Int) -> Int
      public mutating func advance(throughWord index: Int)
      public mutating func tick()                             // Endless Loom: one pick
      public var mistakeScene: Int { get }
      public static func weave(story: Story, seed: UInt64, style: Style, layout: Layout) -> Weaver
  }
  public func threadOffset(pick: Int, at index: Int, seed: UInt64) -> (along: Float, across: Float)   // each −0.18…0.18 threads
  ```

Rules:

- Hanging: each scene is `registerBorder` (24 picks: glaze 2, red 1, clay 1, meander 14, clay 1, red 1, glaze 2, clay 2) then the panel's 128 rows. Every pick is `selvedge` (glaze 3, clay 1, red 1, clay 3), 224 threads, then the selvedge reversed. Where a scene's figure breaks the top edge, those threads are woven over the last clay picks of the border above it.
- Frieze: each scene is the panel's 224 columns then 12 picks of plain ground; every pick is the top bands (as the first mockups: rim 3, clay 1, meander 14, clay 1, glaze 2, red 1), 128 threads of field, then the bottom bands (red 1, glaze 2, clay 3, rays 12, clay 2, slip 1, clay 1, glaze 6).
- Scenes are composed when first reached, with `Composer`, seeded from the weaver's seed and the scene index, the current mood, and the thread carried from the previous scene. One scene, chosen by the seed, carries the mistake.
- **Timing.** Scene `k` occupies picks `k * picksPerScene ..< (k + 1) * picksPerScene`. `targetPick(throughWord: i)` for a word in scene `k` is the scene's first pick plus `picksPerScene * (i − firstWord + 1) / wordCount`, rounded down; so a scene finishes exactly as its last word is spoken. `advance` weaves up to the target and never back.
- Mood: a mood mark takes effect at the next scene and chooses the border variant and ornament density.
- Endless Loom: `tick()` weaves one pick. Scenes are invented from the seed: two ornament scenes in three; otherwise one or two creatures or set pieces from a calm list (`dolphin`, `bird`, `owl`, `deer`, `ship`, `tree`, `olive`, `waves`, `stars`, `moon`). Mood changes at random every 4 to 9 scenes. `maxPicks` drops the oldest picks and the scenes wholly before `cloth.firstPick` (**Review Focus 4**).

- [ ] **Step 1: Failing tests.** Style: `testFriezeBandsCover178`, `testRegisterBorderIs24`, `testSelvedgeIs8`, `testBorderVariantsDifferForStorm`. Weaver: `testDeterministic` (cloth and scenes equal for the same seed, both layouts); `testDifferentSeedsDiffer`; `testAcrossMatchesLayout`; `testTargetPickEndsSceneOnItsLastWord`; `testAdvanceIsMonotonic`; `testSkippingAheadEqualsStepping`; `testWeaveStoryMatchesIncremental`; `testHangingSelvedgeOnEveryPick` (threads 0–2 and 237–239 are glaze in every pick); `testHangingBorderHasMeander` (picks 4–17 of each scene match the meander tile across the middle); `testFriezeBandsOnEveryPick`; `testRegionsAreInClothCoordinates` (every region lies inside its scene's picks, allowing the border break); `testExactlyOneMistakeInWholeStory`; `testMoodAppliesFromNextScene`; `testEndlessTickWeavesAndCapsMemory` (`maxPicks` 600, 6,000 ticks: `endPick == 6000`, held picks ≤ 600, every scene ends at or after `firstPick`); `testThreadOffsetRangeAndStability`.
- [ ] **Step 2:** Implement. Add `loom-preview story <id> [hanging|frieze] [--firelight]`. Run; expect pass. Commit.

### Task 10: Word timings

**Files:**
- Create: `LoomKit/Sources/LoomKit/WordTimings.swift`
- Test: `LoomKit/Tests/LoomKitTests/WordTimingsTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct WordTimings: Codable, Equatable, Sendable {
      public let starts: [Double]; public let ends: [Double]      // seconds, one per word
      public init(starts: [Double], ends: [Double])
      public func wordIndex(at time: Double) -> Int?              // nil before the first word starts
      public func clamped(toWordCount n: Int) -> WordTimings
      public static func fromCharacterAlignment(characters: [String], starts: [Double], ends: [Double],
                                                words: [String]) throws -> WordTimings   // TimingError.mismatch
  }
  ```
- `wordIndex(at:)` returns the last word whose start is `<= time`; it holds that word through any silence until the next word starts, and returns the last word for any time after the end.
- Timings file format (`<id>.timings.json`): `{"starts":[…],"ends":[…]}`.

- [ ] **Step 1: Failing tests.** `testBeforeFirstWordIsNil`; `testDuringWord`; `testHoldsThroughSilence`; `testAfterEndIsLastWord`; `testAlignmentGroupsCharactersIntoWords` (characters of `"Hi there."` with rising times; words `["Hi","there."]`; starts equal the start of `H` and `t`, ends equal the end of `i` and `.`); `testAlignmentIgnoresWhitespaceRuns` (double spaces and newlines); `testAlignmentMismatchThrows` (characters spell different words); `testCodableRoundTrip`; **Review Focus 5:** `testClampToFewerWords` (10 timings clamped to 6 has 6); `testClampToMoreWordsPadsWithLastEnd` (6 timings clamped to 10 has 10, the extra starts equal the last end, so `wordIndex` never exceeds 9 and reaches 9 after the end); `testEmptyTimingsNeverCrash` (`wordIndex` is nil).
- [ ] **Step 2:** Implement. Run; expect pass. Commit.

### Task 11: Drawing the frieze (approach A)

**Files:**
- Create: `Spindle/Frieze/FriezeViewState.swift`, `FriezeView.swift`, `TileCache.swift`, `Spindle/Theme/Theme.swift`
- Test: `SpindleTests/TileCacheTests.swift`

**Interfaces:**
- Consumes: `Frieze`, `MotifPlacement`, `threadOffset`, `ThreadColor`.
- Produces:
  ```swift
  enum Theme { static let clay, glaze, slip, red, kiln, parchment: Color   // exact hexes from Global Constraints
               static func color(_ t: ThreadColor) -> Color }
  struct FriezeViewState: Equatable {
      var frieze: Frieze
      var placements: [MotifPlacement]
      var seed: UInt64
      var wovenColumns: Double        // fractional; columns beyond this are unwoven warp
      var edgeColumn: Double          // the column shown at the resting edge position
      var lookBack: Double            // columns the listener has dragged back; 0 at rest
      var touches: [CGPoint]          // in view coordinates
      var glow: [Int: Double]         // placement index -> 0...1
      var dim: Double                 // 0 none ... 1 black
      var showsGrowingEdge: Bool      // false for finished friezes in the Gallery
  }
  struct FriezeView: View { init(state: FriezeViewState) }      // the ONLY type other code uses to draw a frieze
  final class TileCache { init(tileColumns: Int = 64, limit: Int = 24)
      func image(tile index: Int, frieze: Frieze, seed: UInt64, threadSize: CGFloat, scale: CGFloat) -> CGImage?
      func invalidate(from column: Int); var count: Int { get } }
  ```
- Nothing outside `Spindle/Frieze/` may import or mention `Canvas`, `TileCache` or the shader. This is the seam a full Metal renderer would replace.

Drawing rules:

- Thread size is `viewHeight / 130` when the view is wider than it is tall. When it is taller than wide (portrait, full screen), thread size is `viewWidth / 100` and the 130-thread frieze is centred vertically with `ClayGrain` above and below. Strips on Home and in the Gallery always use `viewHeight / 130`. The view shows whatever number of columns fits its width. The resting position puts column `edgeColumn` at nine-tenths of the width; `lookBack` shifts everything right.
- A tile is 64 columns, rendered once into a `CGImage` at screen scale when all its columns are woven: each thread is a rectangle of its colour, displaced by `threadOffset` × thread size, with a 1-pixel darker line on its lower and right edges for the over-under look. Tiles containing unwoven columns are drawn directly, not cached.
- The growing edge is ragged: each pair of rows ends `hash2(rowPair, 0, seed) % 17` columns short of `wovenColumns`. Beyond the weave: Kiln, with one slip-coloured vertical warp thread per column at 30% opacity.
- `dim` draws Kiln over everything at that opacity.
- **Review Focus 4:** the cache holds at most `limit` tiles and evicts the tile furthest from the one most recently requested.

- **Revision 2.** The state type is `ClothViewState` and the view `ClothView`; fields use `cloth`, `scenes: [WovenScene]`, `layout`, `wovenPicks`, `edgePick`, and add `firelight: Bool`. Drawing works along a growth axis: downward for `.hanging`, rightward for `.frieze`. Thread size is the view's extent across the growth axis divided by `layout.across`. The resting position puts `edgePick` nine-tenths of the way along the growth axis. The growing edge is straight. The last, partial pick is revealed as a shuttle pass: fraction `wovenPicks − floor(wovenPicks)` of it, from the left on even picks and the right on odd ones (top and bottom for a frieze). Beyond the edge: warp threads at 30% slip, gathered in groups of 12 and tied to a row of loom weights (small glaze trapezoids) near the far edge of the view in the hanging layout. `Theme.color(_:firelight:)` maps threads through the day or firelight palette. Tiles are 64 picks along the growth axis. Tests keep their names with picks in place of columns; `testRendersTileOfExpectedPixelSize` expects 64 picks × 240 threads at the given thread size and scale.

- [ ] **Step 1: Failing tests** (`TileCacheTests`, app test target): `testRendersTileOfExpectedPixelSize` (thread size 3, scale 2: image is 384 × 780 pixels); `testCachesByIndex` (same index twice: `count == 1`, same image instance); `testEvictsBeyondLimit` (`limit: 4`, request tiles 0…9: `count == 4`, and tile 9 is still cached); `testInvalidateDropsLaterTiles`; `testPartialTileReturnsNil` (tile whose last column is not yet woven).
- [ ] **Step 2:** Implement `Theme`, `TileCache`, `FriezeViewState`, `FriezeView` (a `Canvas` that draws cached tile images, then live columns, then warp, then dim). Add a `#Preview` showing `Weaver.weave(story:seed:style:)` for a 40-word inline story with three motif cues, at `wovenColumns` 60.
- [ ] **Step 3:** Push; CI green. Commit.
- [ ] **Step 4: Device checks** to add to the checklist: the frieze is sharp, not blurred, on all three devices; scrolling a finished frieze in the Gallery holds 60 frames a second on the iPad Air.

### Task 12: Thread texture, ripple and touch

**Files:**
- Create: `Spindle/Frieze/Weave.metal`, `Spindle/Frieze/FriezeTouch.swift`
- Modify: `Spindle/Frieze/FriezeView.swift`
- Test: `SpindleTests/FriezeTouchTests.swift`

**Interfaces:**
- Produces:
  ```swift
  struct FriezeTouchModel {                       // pure; owned by SessionModel
      var lookBack: Double                        // columns
      var glow: [Int: Double]
      var touches: [CGPoint]
      mutating func touchesChanged(_ points: [CGPoint], threadSize: CGFloat, viewWidth: CGFloat,
                                   edgeColumn: Double, placements: [MotifPlacement]) -> [TouchEvent]
      mutating func dragged(byColumns: Double, maxLookBack: Double)
      mutating func released()
      mutating func step(dt: Double)              // decays glow over 2.0 s, returns lookBack to 0 over 3.0 s
  }
  enum TouchEvent: Equatable { case enteredMotif(Int), crossedMotifEdge(Int) }
  ```
- `FriezeView` gains `init(state:onTouches:onDrag:onRelease:onTap:)` closures; it applies `.layerEffect(ShaderLibrary.weave(…))`.

Rules:

- Shader `weave`: a stitchable layer effect taking thread size, up to four touch points with ages, and a Reduce Motion flag. It adds a faint per-thread sheen (lighter top-left, darker bottom-right of each thread cell, at most 6% change) and, within 60 pt of each touch, displaces sampling by up to 2 pt in a ripple that fades to nothing within 0.9 s of the touch ending.
- With Reduce Motion on, the ripple term is zero.
- A drag of more than 12 pt horizontally starts looking back; `lookBack` is clamped to `0...maxLookBack`, where `maxLookBack` is the number of woven columns to the left of the screen. On release it eases back to 0 over 3.0 s.
- A touch on a motif's bounding box sets its glow to 1 and emits `enteredMotif`; moving across the box edge emits `crossedMotifEdge`. Glow decays linearly over 2.0 s.
- A touch that ends within 0.3 s and 12 pt of where it began is a tap (`onTap`), used only to show the controls.
- Touch input never reaches the narration or the weaver.

- **Revision 2.** Regions come from `WovenScene.regions` (touching one glows that region and emits the events). Looking back is a drag along the growth axis. When `firelight` is true the model emits no events, sets no glow, and the shader's ripple is off; add `testFirelightDisablesGlowAndEvents`. Looking back still works by firelight.

- [ ] **Step 1: Failing tests.** `testTouchOnMotifSetsGlowAndEmitsEnter`; `testGlowDecaysToZeroInTwoSeconds`; `testCrossingEdgeEmitsEvent`; `testDragClampsToRange` (drag by 10,000 columns with `maxLookBack` 300: `lookBack == 300`; drag by −10,000: `0`); `testReleaseReturnsToZeroInThreeSeconds` (after `step` totalling 3.0 s, `lookBack == 0`; after 1.5 s it is strictly between 0 and the start); `testTouchOffMotifEmitsNothing`.
- [ ] **Step 2:** Implement the model, the shader and the gesture wiring. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** the ripple is visible but slight and never shows torn or stretched edges at the screen border; the sheen does not shimmer while the frieze scrolls; with Reduce Motion on there is no ripple; on the iPad Air the session holds a steady frame rate with four fingers down. If the iPad Air cannot hold 30 frames a second, record it: that is the trigger for the full Metal renderer.

### Task 13: The handcrafted chrome

**Files:**
- Create: `Spindle/Theme/Fonts.swift`, `RoughShape.swift`, `PaintedButtonStyle.swift`, `Icons.swift`, `ClayGrain.swift`, `ClothTransition.swift`
- Create: `Spindle/Resources/Fonts/IMFellDWPica-Regular.ttf`, `IMFellDWPica-Italic.ttf`, `Spindle/Resources/Fonts/OFL.txt`
- Test: `SpindleTests/ThemeTests.swift`

**Interfaces:**
- Produces:
  ```swift
  extension Font { static func fell(_ size: CGFloat, italic: Bool = false, relativeTo: Font.TextStyle = .body) -> Font }
  enum FellSize { static let screenTitle: CGFloat = 32, mythName: CGFloat = 22, control: CGFloat = 17, caption: CGFloat = 16 }
  struct RoughRectangle: Shape { init(seed: UInt64, wobble: CGFloat = 1.6, cornerRadius: CGFloat = 4) }
  struct RoughCircle: Shape { init(seed: UInt64, wobble: CGFloat = 1.6) }
  struct RoughLine: Shape { init(seed: UInt64, wobble: CGFloat = 1.2) }           // horizontal, fills its rect's width
  struct PaintedButtonStyle: ButtonStyle { init(filled: Bool = false, seed: UInt64 = 1) }
  enum LoomIcon { case close, pause, play, moon, back
      func view(size: CGFloat) -> some View }                                     // brush-stroke shapes, not SF Symbols
  struct ClayGrain: View { init() }                                               // Kiln with fired-clay grain
  extension AnyTransition { static var cloth: AnyTransition }                     // unrolls from the leading edge
  ```

Rules:

- Fonts: download the two IM Fell DW Pica files and their licence from the Google Fonts repository (`ofl/imfelldwpica`). If the download is refused from this session, stop and ask the product owner to add the two files; do not substitute another typeface. Register them in `project.yml` (`UIAppFonts`). `Font.fell` uses `Font.custom(_:size:relativeTo:)` so Dynamic Type applies.
- Rough shapes: the outline is the ideal shape with points every ~8 pt displaced along the normal by up to `wobble`, from `hash2`, joined with quadratic curves. Same seed, same outline, so buttons do not shimmer between frames.
- `PaintedButtonStyle`: outline in Slip at 1.5 pt (or filled Slip with Kiln content when `filled`), label in `Font.fell(FellSize.control)`, minimum height 48 pt, pressed state lowers opacity to 0.6. No capsule, no material.
- `ClayGrain`: Kiln base with a static noise overlay at about 16% opacity, generated once into an image and tiled.
- `cloth` transition: the incoming view is revealed by a mask growing from the leading edge over 0.6 s with a slight ease; with Reduce Motion it is a plain 0.2 s opacity fade.

- **Revision 2.** Add icons `flame`, `sun` and `backThirty` to `LoomIcon`, and draw `close` and the progress mark at a stroke of 3 pt. Minimum target 48 pt. Add `enum Spoken { static func number(_ n: Int) -> String; static func minutes(_ n: Int) -> String }` ("eleven", "eleven minutes", "one minute"; numbers above 99 fall back to digits) with tests `testSpellsOutNumbers` (0 "no", 1, 11, 21 "twenty-one", 45, 60, 99) and `testMinutesPlural`.

- [ ] **Step 1: Failing tests.** `testFontsAreRegistered` (`UIFont(name: "IMFELLDWPica", size: 12)` and the italic name are non-nil; read the real PostScript names from the files and use them); `testRoughRectangleIsDeterministic` (same seed and rect: equal paths; different seed: different); `testRoughRectangleStaysNearRect` (bounding box within `wobble` of the rect on every side); `testRoughCircleDeterministic`.
- [ ] **Step 2:** Implement. Add `#Preview`s for a button in both variants, each icon, and `ClayGrain`. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** text is readable at the largest Dynamic Type size; buttons look brushed, not jagged.

### Task 14: Narration

**Files:**
- Create: `Spindle/Audio/NarrationPlayer.swift`, `BundledNarrationPlayer.swift`, `SpeechNarrationPlayer.swift`, `AudioSession.swift`
- Test: `SpindleTests/NarrationTests.swift`

**Interfaces:**
- Produces:
  ```swift
  protocol NarrationPlayer: AnyObject {
      var currentWordIndex: Int? { get }        // nil until the first word begins
      var isPlaying: Bool { get }
      var isFinished: Bool { get }
      var progress: Double { get }              // 0...1
      var remaining: TimeInterval? { get }      // nil when unknown (speech fallback)
      func play(); func pause(); func stop()
  }
  final class BundledNarrationPlayer: NarrationPlayer { init(audioURL: URL, timings: WordTimings, wordCount: Int) throws }
  final class SpeechNarrationPlayer: NSObject, NarrationPlayer { init(story: Story) }
  enum NarrationFactory { static func make(for story: Story, bundle: Bundle = .main) -> NarrationPlayer }
  final class AudioSession { static let shared: AudioSession
      func activate() throws                    // .playback, spoken-audio mode off (music plays too)
      var onInterruptionBegan: (() -> Void)?; var onInterruptionEnded: ((_ shouldResume: Bool) -> Void)?
      var onRouteLost: (() -> Void)?
      var onRemotePlay: (() -> Void)?; var onRemotePause: (() -> Void)?
      func setNowPlaying(title: String) }
  ```

Rules:

- `NarrationFactory.make` returns a `BundledNarrationPlayer` when both `Narration/<id>.m4a` (or `.mp3`) and `Narration/<id>.timings.json` are in the bundle, else a `SpeechNarrationPlayer`.
- `BundledNarrationPlayer` uses `AVAudioPlayer`; `currentWordIndex` is `timings.clamped(toWordCount: wordCount).wordIndex(at: player.currentTime)`.
- `SpeechNarrationPlayer` speaks `story.narrationText` with the default English voice at a rate of 0.45 and maps `willSpeakRangeOfSpeechString` character ranges to word indices by counting whitespace-separated words before the range. It is scaffolding: no voice picker, no tuning.
- Lock screen: `AudioSession` also registers play and pause with `MPRemoteCommandCenter` (exposed as `onRemotePlay` and `onRemotePause` closures) and sets the now-playing title to the story title. No skip or seek commands are enabled.
- **Review Focus 1:** on interruption began or route lost (headphones pulled), the owner pauses narration. On interruption ended with `shouldResume`, it resumes. `AudioSession` only reports; `SessionModel` (Task 17) decides.

- **Revision 2.** `NarrationPlayer` gains `func seek(by seconds: TimeInterval)`; the bundled player clamps to the start; the speech fallback ignores it. Add `testSeekBackClampsAtStart`.

- [ ] **Step 1: Failing tests.** `testFactoryFallsBackToSpeechWhenNoAudio` (a bundle with no narration files); `testSpeechRangeToWordIndex` (a pure static helper `SpeechNarrationPlayer.wordIndex(forCharacterLocation:in:)`: location 0 gives 0, the first character of the third word gives 2, a location in trailing whitespace gives the previous word); `testBundledPlayerClampsTimings` (construct with a 1-second silent audio file generated in the test, timings for 3 words, `wordCount` 5: no crash, `currentWordIndex` nil before play).
- [ ] **Step 2:** Implement. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** narration continues with the screen locked; lock-screen play and pause work; a phone call pauses the story and it resumes afterwards.

### Task 15: Music

**Files:**
- Create: `LoomKit/Sources/LoomKit/Melody.swift`, `Spindle/Audio/MusicEngine.swift`
- Test: `LoomKit/Tests/LoomKitTests/MelodyTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct Note: Equatable, Sendable { public let frequency: Double; public let gapBefore: Double   // seconds since previous note
                                             public let velocity: Double; public let duration: Double }
  public struct MelodyGenerator: Sendable { public init(seed: UInt64); public var mood: Mood
      public mutating func next() -> Note }
  // app
  final class MusicEngine { init(seed: UInt64); var mood: Mood
      func start(); func stop(fadeOver seconds: TimeInterval)
      var volume: Float            // 0...1 master
      var ducked: Bool }           // true while narration is speaking: music at 45% of volume, eased over 0.8 s
  ```

Rules:

- Scale: the builder picks one seven-note mode in just intonation over a tonic near 147 Hz (D3) and states it in a comment; notes range over two octaves. Mood changes register and density, not the scale: calm gaps 1.6–3.4 s, wonder 1.0–2.4 s, storm 0.5–1.4 s in the lower octave, dark 2.4–4.5 s in the lower octave.
- Melodic motion is mostly stepwise (at least 70% of intervals are one scale step or a repeat). Velocity varies between 0.35 and 0.8. Gap and velocity carry a small random variation on every note (the handcrafted rule).
- `MusicEngine` renders with one `AVAudioSourceNode`: plucked-string voices (Karplus–Strong) for notes, plus a quiet drone on the tonic and fifth, through a gentle low-pass. It schedules notes from `MelodyGenerator` on a timer. It allocates nothing on the audio render thread.

- [ ] **Step 1: Failing tests.** `testDeterministic` (same seed: first 200 notes equal); `testGapsWithinMoodRange` for each mood over 500 notes; `testFrequenciesStayInTwoOctaves` (146…590 Hz); `testMostlyStepwise` (over 1,000 calm notes, at least 70% of consecutive frequency ratios are within one scale step); `testNoExactRepetitionOfLongPhrases` (no 16-note sequence of frequencies occurs twice in 2,000 notes); `testVelocityRange`.
- [ ] **Step 2:** Implement both. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** the music is quiet, never harsh, has no clicks at note starts, and does not audibly loop over ten minutes; it sits under the voice.

### Task 16: Haptics

**Files:**
- Create: `Spindle/Haptics/LoomHaptics.swift`
- Test: `SpindleTests/HapticsTests.swift`

**Interfaces:**
- Consumes: `TouchEvent`.
- Produces: `final class LoomHaptics { init(clock: @escaping () -> TimeInterval = { CACurrentMediaTime() }); func handle(_ events: [TouchEvent]); func shouldTick(now: TimeInterval) -> Bool }`

Rules: one soft transient (intensity 0.25–0.4 chosen at random per tick, sharpness 0.3) per `crossedMotifEdge` or `enteredMotif`, at most eight a second. Does nothing on hardware without haptics (the iPad Air) and never throws to callers.

- [ ] **Step 1: Failing tests.** `testRateLimitEightPerSecond` (with an injected clock, 100 calls to `shouldTick` across 1.0 s return true at most 8 times); `testAllowsTickAfterGap`.
- [ ] **Step 2:** Implement. Push; CI green. Commit.
- [ ] **Step 3: Device check:** ticks on both iPhones feel soft, not buzzy.

### Task 17: The session model

**Files:**
- Create: `Spindle/Session/SessionModel.swift`, `SleepTimer.swift`
- Test: `SpindleTests/SessionModelTests.swift`, `SleepTimerTests.swift`

**Interfaces:**
- Consumes: `Weaver`, `Story`, `Style`, `NarrationPlayer`, `MusicEngine`, `FriezeTouchModel`, `FriezeViewState`, `AudioSession`.
- Produces:
  ```swift
  enum SleepSetting: Equatable, CaseIterable { case off, minutes15, minutes30, minutes45, minutes60, endOfStory
      var label: String }     // "Off", "15 minutes", … , "End of story"
  struct SleepTimer { init(setting: SleepSetting)
      mutating func start(now: TimeInterval); mutating func storyEnded(now: TimeInterval)
      func fade(now: TimeInterval) -> Double      // 0 until expiry, rising to 1 over 60 s
      func isExpired(now: TimeInterval) -> Bool } // true once fade reaches 1
  enum SessionKind { case story(Story), endlessLoom }
  enum SessionPhase: Equatable { case telling, paused, afterStory, asleep }
  protocol MusicControlling: AnyObject { var mood: Mood { get set }; var ducked: Bool { get set }; var volume: Float { get set }
      func start(); func stop(fadeOver: TimeInterval) }           // MusicEngine conforms
  @Observable final class SessionModel {
      init(kind: SessionKind, seed: UInt64, style: Style, narration: NarrationPlayer?, music: MusicControlling,
           sleep: SleepSetting, reduceMotion: Bool, onStoryFinished: @escaping (FinishedTapestry) -> Void)
      private(set) var phase: SessionPhase
      private(set) var viewState: FriezeViewState
      var touch: FriezeTouchModel
      var sleepSetting: SleepSetting
      func start(now: TimeInterval); func step(now: TimeInterval)       // step is called every frame
      func pause(); func resume(); func close()
      func interruptionBegan(); func interruptionEnded(shouldResume: Bool)
  }
  struct FinishedTapestry { let storyID: String; let title: String; let seed: UInt64; let styleID: String
      let frieze: Frieze; let placements: [MotifPlacement] }
  ```

Rules:

- Each `step`: read `narration.currentWordIndex`; `weaver.advance(throughWord:cues:)`; set the target woven column; ease `viewState.wovenColumns` toward the target (see below); keep `edgeColumn` equal to `wovenColumns`; copy touch state into the view state; update music mood from the weaver's mood and `ducked` from `narration.isPlaying`; apply dimming and the sleep fade.
- Easing, the weaver's rhythm: `wovenColumns` moves toward the target in pulls. A pull covers up to 2 columns over 0.35 s with an ease-out, then rests 0.15–0.35 s (seeded). With Reduce Motion it jumps in whole columns with no easing.
- **Review Focus 2:** if the target is more than 40 columns ahead (the app was in the background), `wovenColumns` jumps straight to `target − 4` and eases the rest.
- **Review Focus 1:** `interruptionBegan()` pauses narration and sets phase `.paused`; weaving stops because the word index stops. `interruptionEnded(shouldResume: true)` resumes only if the pause came from an interruption, not from the listener.
- When narration finishes: call `onStoryFinished` exactly once with the frieze as woven; phase becomes `.afterStory`; the weaver switches to `tick()` at 6 columns a second with `maxColumns = 4_000`; music continues unducked; `viewState.dim` rises linearly from 0 to 0.6 over 10 minutes.
- Endless Loom sessions start in that ticking state with `dim` 0 and no narration, and never call `onStoryFinished`.
- Sleep: when the timer's fade begins, `dim` is the larger of its current value and the fade, and music volume is `1 − fade`. At expiry, phase becomes `.asleep`, music stops, and the idle timer is re-enabled. `endOfStory` expires its fade 60 s after the story ends. While phase is `.telling` or `.afterStory`, `UIApplication.shared.isIdleTimerDisabled` is true (set through an injected closure so tests do not touch `UIApplication`).
- `pause()` and `resume()` are the controls' buttons. `close()` stops everything.

- **Revision 2.** `SessionModel.init` takes `layout: Layout` and `firelight: Bool`; the weaver is built with the story (or `nil`) and advanced with `advance(throughWord:)`; state is in picks. `func backThirtySeconds()` calls `narration.seek(by: -30)`; the weave does not go back, so `wovenPicks` simply waits. `var firelight: Bool` can be toggled mid-session and is copied to the view state and the touch model. The pull is one pick: the shuttle pass takes 0.5 s, then a rest of 0.1–0.3 s, and if the target is more than 3 picks ahead the pass shortens to 0.12 s so the loom keeps up with speech (a scene needs about 4 picks a second). After the story the loom ticks at 2 picks a second with `maxPicks` 3,000. `FinishedTapestry` carries `cloth`, `scenes` and `layout`. `enum Firelight { static func isDefault(hour: Int) -> Bool }` is true for hours 19–23 and 0–6. Add tests `testBackThirtyDoesNotUnweave`, `testFirelightDefaultByHour`, `testFirelightToggleReachesViewState`.

- [ ] **Step 1: Failing tests,** using a `FakeNarration` (settable word index, playing and finished flags), a `FakeMusic`, and explicit `now` values. `testWeaveFollowsWordIndex` (index 9 then enough steps: `viewState.frieze.endColumn == 20` and `wovenColumns` reaches 20); `testPauseStopsWeaving`; `testTouchDoesNotAffectNarrationOrWeave` (feeding touches and drags leaves the fake narration untouched and the frieze equal to an untouched twin with the same seed); `testStoryEndCallsFinishedOnceAndEntersAfterStory`; `testAfterStoryKeepsWeavingAndDims` (after 5 minutes of steps `dim` is within 0.02 of 0.3, and `endColumn` has grown); `testEndlessLoomNeverCallsFinished`; **RF1:** `testInterruptionPausesAndResumes`, `testInterruptionDoesNotResumeAUserPause`; **RF2:** `testLargeJumpCatchesUpAtOnce` (index goes from 10 to 600 in one step: after that one step `wovenColumns >= 1198 − 4` and `endColumn == 1202`, with no intermediate steps required); `testReduceMotionJumpsWholeColumns` (`wovenColumns` is always integral). Sleep timer: `testOffNeverFades`; `testThirtyMinutes` (fade 0 at 29:59, about 0.5 at 30:30, expired at 31:00); `testEndOfStoryFadesAfterStoryEnds`; `testModelGoesAsleepAndStopsMusic`; `testIdleTimerDisabledWhileTellingAndRestoredWhenAsleep`.
- [ ] **Step 2:** Run; expect failures. Implement. Push; CI green. Commit.

### Task 18: Home and the session screen

**Files:**
- Create: `Spindle/Screens/HomeView.swift`, `SessionView.swift`, `ControlsOverlay.swift`
- Modify: `Spindle/SpindleApp.swift`
- Test: `SpindleTests/HomeModelTests.swift`

**Interfaces:**
- Consumes: everything from Tasks 11–14.
- Produces: `struct HomeEntry: Identifiable { let id: String; let title: String; let caption: String; let kind: SessionKind; let preview: FriezeViewState }`, `enum HomeModel { static func entries(style: Style) throws -> [HomeEntry]; static func caption(wordCount: Int) -> String }`.

Screens, matching the mockups:

- **Home:** `ClayGrain` background. Title "Which myth shall the loom weave tonight?" in `FellSize.screenTitle`. Four rows: the three bundled stories and "The endless loom". Each row is a button showing a strip of that story's frieze (woven whole with a fixed preview seed, drawn by `FriezeView` at about 84 pt high, `showsGrowingEdge: false`), the title in `FellSize.mythName`, and an italic caption: "N minutes" (word count ÷ 130, rounded) or "Music, no story". Below: two `PaintedButtonStyle` buttons, "Sleep timer" (with the moon icon; tapping cycles through `SleepSetting.allCases` and shows the current label, for example "Sleep in 30 minutes" or "Sleep timer off") and "Gallery". The rows scroll if they do not fit; the two buttons stay at the bottom.
- **Session:** `FriezeView` full screen, ignoring safe areas, status bar hidden, home indicator auto-hidden. A new random seed per session. Driven by `TimelineView(.animation)` calling `model.step(now:)`. A tap shows `ControlsOverlay` for 4 s (it stays while paused).
- **ControlsOverlay:** the frieze dims by a further 0.65. Close (top leading, 48 pt target, label "Close story"); sleep button (top trailing, same cycling behaviour); the story title in `FellSize.screenTitle`; a filled `RoughCircle` pause/play button, 76 pt; a progress thread (`RoughLine` in Slip at 30% for the track, full Slip for the told part, a 14 pt `RoughCircle` at the current point) with italic captions "N minutes told" and "N minutes left" (the second is omitted when `remaining` is nil). In the Endless Loom the title is "The endless loom" and there is no progress thread or pause button.
- Navigation uses the `cloth` transition. No `NavigationStack` bar is visible.
- VoiceOver: every button has a label; the tapestry is one element labelled "Tapestry being woven".

- **Revision 2.** Home's title is "Tonight's myth". Each row shows a hanging-cloth thumbnail (the first three registers of that myth, fixed preview seed) beside the title, an italic caption from `Spoken.minutes`, and the story's `source` line. Under the list, one italic line: "Read by a synthetic voice. The words are the same each night; the cloth never is." Home lays out in both orientations (a two-column grid of rows in landscape). The session's layout is `.hanging` when started in portrait and `.frieze` in landscape, and does not change if the device turns. Firelight defaults from `Firelight.isDefault(hour:)`. The overlay adds "Back thirty seconds" (label the same) beside the pause button and a flame/sun toggle (labels "By firelight" and "By daylight") beside the sleep button; captions use `Spoken`. Entry ids and tests are unchanged except captions ("ten minutes").

- [ ] **Step 1: Failing tests.** `testCaptionRoundsToMinutes` (1,300 words gives "10 minutes"; 1,170 gives "9 minutes"; 60 gives "1 minute"); `testEntriesListThreeStoriesThenLoom` (ids `["theseus","persephone","arachne","loom"]`; last caption "Music, no story"); `testPreviewsAreDeterministic` (two calls give equal `preview.frieze`).
- [ ] **Step 2:** Implement. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** compare each screen with its mockup in both orientations and at the largest text size; nothing is clipped; the controls fade after four seconds.

### Task 19: Gallery

**Files:**
- Create: `Spindle/Store/SavedTapestry.swift`, `Spindle/Screens/GalleryView.swift`, `GalleryDetailView.swift`
- Modify: `Spindle/SpindleApp.swift` (model container), `Spindle/Screens/SessionView.swift` (save on finish)
- Test: `SpindleTests/SavedTapestryTests.swift`

**Interfaces:**
- Produces:
  ```swift
  @Model final class SavedTapestry { var id: UUID; var storyID: String; var title: String; var date: Date
      var seed: Int64; var styleID: String; var friezeData: Data; var placementsData: Data
      init(_ finished: FinishedTapestry, date: Date)
      func frieze() throws -> Frieze; func placements() -> [MotifPlacement] }
  enum GalleryDate { static func label(for date: Date, now: Date, calendar: Calendar) -> String }
  ```

Rules:

- `onStoryFinished` inserts a `SavedTapestry`. The Endless Loom saves nothing.
- Gallery: back button (label "Back to myths"), title "Gallery", italic line "Every tapestry the loom has finished. No two are woven the same.", then newest first: a strip drawn by `FriezeView` from the stored frieze, the title, and a date label: "Last night" (finished between 15:00 yesterday and 06:00 today), "Today", the weekday name within the last six days, otherwise day and month ("9 December").
- Empty state: one italic line, "Nothing woven yet. Finished stories are kept here."
- Detail: the stored frieze full screen, horizontally scrollable by drag, with a close button. No narration, no music. A swipe-to-delete is not provided; deleting is a long press on a Gallery row followed by a "Remove" painted button in place of the date.
- A stored frieze that fails to decode is skipped in the list, not fatal.

- **Revision 2.** `SavedTapestry` stores `clothData`, `scenesData` (JSON of `[WovenScene]`) and `layout`. Gallery is a grid of hanging cloths (two columns in portrait, four in landscape), each drawn whole and scaled to fit a cell about 5:8, with title and date beneath; friezes are shown as a wide strip spanning the row. Detail scrolls along the cloth's growth axis, by daylight or firelight per the current default.

- [ ] **Step 1: Failing tests** with an in-memory `ModelContainer`. `testRoundTripsFriezeAndPlacements`; `testCorruptFriezeThrowsNotCrashes`; `testDateLabels` (fixed `now` of Monday 14 December 2026 10:00: 02:00 the same day gives "Last night"; 21:00 the previous day gives "Last night"; 09:00 the same day gives "Today"; Saturday 12 December gives "Saturday"; 6 December gives "6 December").
- [ ] **Step 2:** Implement. Push; CI green. Commit.

### Task 20: The three retellings

**Files:**
- Create: `LoomKit/Sources/LoomKit/Resources/Stories/theseus.story`, `persephone.story`, `arachne.story`
- Test: `LoomKit/Tests/LoomKitTests/BundledStoriesTests.swift`

Writing rules (from the spec):

- Fresh prose written for the ear, based on public-domain tellings (Bulfinch's *Age of Fable*, Andrew Lang, Ovid and Hesiod in pre-1930 translations). Copy no sentences from any source, and nothing from modern retellings.
- 1,200 to 1,500 words each. Short sentences. Calm, unhurried, second half quieter than the first. Violence softened (the Minotaur is overcome, not butchered; Arachne's change is a mercy). Endings are settled: someone is home, or at rest.
- Titles: "Theseus and the thread", "Persephone and the seasons", "Arachne and Athena".
- Cues: 12 to 20 motif marks per story, spread through it, each placed just before the word that names the thing; 3 to 6 mood marks; a `[[section]]` at each change of scene. Use only the fourteen bundled motifs. Every story's last mood is `calm`.

- **Revision 2.** Each story has a `source:` line naming its public-domain sources, and 13 to 17 `[[scene: …]]` marks in place of motif marks, each scene 60 to 130 words long, using only names, poses and held things that `Cast` and `Pose` know. People appear in most scenes: no more than three scenes per story are without a figure. Tests: replace the motif-count tests with `testSceneCount` (13…17), `testSceneLengths` (40…150 words), `testEverySceneActorIsInCast` (no warnings), `testMostScenesHaveFigures`, and keep the word-count, mood and whole-story weaving tests.

- [ ] **Step 1: Failing tests.** For each id in `Story.bundledIDs`: `testParsesWithoutWarnings`; `testWordCountInRange` (1,200…1,500); `testMotifCueCount` (12…20) and every motif name is in `MotifLibrary.bundled()`; `testMoodCueCount` (3…6) and the last one is `.calm`; `testNoMotifStarvation` (no gap of more than 250 words without a motif cue); `testWeavesWholeStory` (`Weaver.weave` places at least 10 motifs).
- [ ] **Step 2:** Write the three stories. Run; expect pass. Commit.
- [ ] **Step 3:** Tell the product owner the stories are ready to read, with their paths. Their edits to the prose are welcome at any time before narration is generated.

### Task 21: Generated narration

**Files:**
- Create: `scripts/generate_narration.py`, `scripts/README.md`
- Create: `Spindle/Resources/Narration/<id>.mp3` and `<id>.timings.json` for the three stories
- Test: `SpindleTests/BundledNarrationTests.swift`

**Interfaces:**
- Consumes: `Story.narrationText`, `Story.words`, `WordTimings.fromCharacterAlignment`.
- Script: `python3 scripts/generate_narration.py --story theseus --voice <voice_id> [--sample]`. It reads the `.story` file, strips marks the same way `Story` does, calls the ElevenLabs text-to-speech endpoint that returns character-level timestamps, and writes the audio and a timings file in the format of Task 10. `--sample` narrates only the first 60 words to `scratch/` for voice auditions. The key comes from the `ELEVENLABS_API_KEY` environment variable if set; otherwise the request is sent with a dummy key for the session's proxy to replace.

- [ ] **Step 1:** Read the current ElevenLabs API reference for the with-timestamps endpoint, model ids and long-text limits before writing the script. Do not rely on memory for request or response field names.
- [ ] **Step 2:** Ask the product owner to connect the key (the secure credential form for host `api.elevenlabs.io`, header `xi-api-key`). Do not ask for the key in chat.
- [ ] **Step 3:** Write the script. If a story exceeds the per-request text limit, split at paragraph breaks, pass the previous and next text for continuity where the API supports it, and offset each chunk's times by the running audio duration when joining.
- [ ] **Step 4:** Generate the same 60-word sample in four or five calm, warm narrator voices. Send the samples to the product owner and let them choose. Record the chosen voice id and model in `scripts/README.md`.
- [ ] **Step 5: Failing test** `BundledNarrationTests`: for each story id, the audio and timings exist in the app bundle; the timings decode; `starts.count == Story.bundled(id:).words.count`; starts are non-decreasing; the last end is within 2 s of the audio file's duration; `NarrationFactory.make` returns a `BundledNarrationPlayer`.
- [ ] **Step 6:** Generate all three. Run; expect pass. Push; CI green. Commit the audio and timings.
- [ ] **Step 7:** If the key is not available when this task is reached, finish Tasks 1–20 and 22 first; the app runs on the fallback voice until then. Say so plainly in the hand-over.

### Task 22: Device checklist and hand-over

**Files:**
- Create: `docs/device-checklist.md`
- Modify: `README.md`

- **Revision 2.** The checklist also covers: portrait hanging cloth and landscape frieze on each device; the shuttle pass is visible and calm; firelight is dark enough for a dark room at minimum brightness; switching firelight and daylight mid-story; back thirty seconds; figures are recognisable at arm's length.

- [ ] **Step 1:** Collect every "Device checks" line from Tasks 11–16 into `docs/device-checklist.md`, grouped by device (iPhone 14 Pro, iPhone 16 Pro, iPad Air 4th generation), each as a checkbox with what to do and what good looks like. Add: a full story end to end on each device; forty-five minutes of the Endless Loom on the iPad Air with battery percentage noted before and after; the story continues after locking the screen; the sleep timer fades screen and sound and the device then sleeps; a finished story appears in the Gallery and re-opens identical.
- [ ] **Step 2:** State at the top what would trigger the move to a full Metal renderer: under 30 frames a second on the iPad Air in a session, visible blur in the thread detail, or more than 15% battery an hour on an iPhone.
- [ ] **Step 3:** `README.md`: add how to run the tests, how to regenerate narration, and where the spec, plan and mockups are.
- [ ] **Step 4:** Push; CI green. Commit. Report to the product owner: what is built, what CI proves, and that everything on the checklist is unverified until they run it.

### Task 23: Mockups from the real engine

**Files:**
- Modify: the design canvas (https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft), and `docs/superpowers/mockups/README.md`

- [ ] **Step 1:** With `loom-preview`, render the Theseus cloth hanging by daylight and by firelight, the same myth with two other seeds, and the frieze. Convert to PNG.
- [ ] **Step 2:** Replace the canvas boards with portrait boards built around those pictures: the story session by firelight, the same by daylight, the session after a tap, Home ("Tonight's myth"), Gallery with hanging cloths, and one landscape frieze board. Keep the visual spec board and update its anatomy section to registers.
- [ ] **Step 3:** Tell the product owner the boards now show real engine output, and which things remain drawn by hand (chrome, type).

---

## Addendum: two narrators and two more stories

Added after Task 21 at the owner's request. Interfaces changed:

- `Story.narrators: [Int: String]` — who speaks, by first word index. Header `narrator: man|woman`; mark `[[narrator: ...]]`. Read only by `loom-preview words` and `scripts/narration.py`.
- `Story.bundledIDs` is now `["theseus", "persephone", "arachne", "baucis", "echo"]`. Home lists them all, then the loom.
- `Role.elder` (an old man; carries a staff unless given something else).
- Cast names added: figures `baucis`, `philemon`, `echo`, `narcissus`, `hera`; creature `goose`; set pieces `hut`, `pool`, `table`, `twin-trees`, `narcissus-flower`.
- `scripts/narration.py parts` writes `parts.json` (narrator of each part); `build` takes `--answer-gap`. `scripts/align.py` finds word times.
- `BundledStoriesTests` allows up to 45 voice directions in a story with two narrators.

## Addendum: three lengths, tones and characters

Added at the owner's request. Interfaces changed:

- `enum Tone: String, CaseIterable, Sendable { case calm, fun, dramatic, tender, bittersweet, wondrous }`.
- `Story.tones: [Tone]` and `Story.characters: [String]`, from the header lines `tones:` and `characters:`. An unknown tone is a parse warning. `Story.features(_ name: String) -> Bool` (whole name, any case).
- `Story.bundledIDs(tone:)`, `Story.bundledIDs(featuring:)`, `Story.bundledCharacters()` (each name once, in the order met). Nothing in the app calls these yet; the labels are not shown.
- `Story.bundledIDs` is now `["theseus", "persephone", "arachne", "baucis", "echo", "theseus-stone", "arion", "psyche"]`.
- `Role.eros` (a winged youth). `Held` gains `lyre`, `lamp`, `box`. Cast names added: `arion`, `periander`, `aethra`, `pittheus`, `psyche`, `aphrodite`.
- `BundledStoriesTests` judges a story by its length: short (under 900 words), standard, long (over 2,000). `BundledNarrationTests` asks a short story for 150 s of sound, any other for 300 s.
- `HomeModel.wordsPerMinute` is 180, the pace the recordings were measured at (it was 130, and promised 20 minutes for a 14 minute story).
- `loom-preview words` also prints `tones` and `characters`.
- `scripts/narration.py` `hold_peaks(track, rate, ceiling)`: a peak over -1 dBFS is eased where it happens and no longer turns the whole story down.

## Addendum: before the first local build

Interface changes made after the plan's tasks were complete:

- `NarrationPlayer` gains `var hasFailed: Bool { get }` (default `false`). `BundledNarrationPlayer` sets it, and `isFinished`, when the recording cannot be decoded.
- `SessionModel` gains `private(set) var voiceLost: Bool`. When the voice fails while telling, the session enters `.afterStory` without calling `onStoryFinished`, and the loom carries on.
- `HomeModel.previewSeed` is 42, chosen by eye. `HomeModel` holds the three plain messages shown when stories, a session or the voice cannot be had.
- `HomeView` takes `message: String?`, shown in place of the stories.
- `GalleryLayout.shown(width:height:isFrieze:) -> CGRect`: the part of a saved picture a Gallery cell shows (the cloth's beginning, at full width for a hanging and full height for a frieze).
- `LoomHaptics.engineStopped()` and `needsRestart`: a stopped engine is started again at the next tick.
- `loom-preview story loom` renders the endless loom's first six scenes.
- The app, its folders and targets are named Spindle. The bundle identifier is `<prefix>.spindle`; prefix and team come from `Config/Base.xcconfig` and the git-ignored `Config/Local.xcconfig`.
