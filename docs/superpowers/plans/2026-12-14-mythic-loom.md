# Ted (self-weaving Greek myth tapestry) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A native iOS app that narrates three Greek myths while a hand-woven-looking black-figure frieze weaves itself in step with the words, plus an endless loom mode, a sleep timer and a gallery.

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
- Frieze height is 130 threads. Palette, exactly: Clay `#C2622D`, Glaze `#1B1410`, Slip `#EAD9B5`, Added red `#7B2A22`, Kiln `#120D0A`, Parchment `#CDB68C`.
- All text is set in IM Fell DW Pica (regular and italic), bundled; sizes follow Dynamic Type. No text on the tapestry.
- No stock system chrome is visible: no navigation bars, sheets, pill buttons, sliders or SF Symbols. Controls are real SwiftUI controls with custom styles, 44 pt minimum targets, and VoiceOver labels.
- Touch never changes what is woven and never pauses or seeks narration. No rewards, scores, streaks or end-of-story prompts.
- Reduce Motion: no ripple; the weave arrives in whole columns without easing.
- Bundle identifier `com.magiama9.ted`; display name `Ted`. No development team is set in the repo.
- Never commit an API key. Narration generation reads the key from the environment or relies on the session's network proxy.
- Develop on branch `claude/trusting-brahmagupta-dh99dd`. Commit after every task. Do not open a pull request unless asked.

## How work is verified

The writing session is Linux. Three loops, cheapest first:

1. **Local `swift test`** for `LoomKit`, if a Linux Swift toolchain installs (Task 1 tries; `download.swift.org` was reachable when this plan was written).
2. **CI** on every push: `swift test` for `LoomKit`, then an iOS Simulator build and the app's unit tests. Read results with `gh api repos/magiama9/Ted/actions/runs?branch=claude/trusting-brahmagupta-dh99dd&per_page=5`, then `gh api repos/magiama9/Ted/actions/runs/{id}/jobs` and `gh api repos/magiama9/Ted/actions/jobs/{job_id}/logs`. A task that touches app code is not done until its CI run is green.
3. **Device checks** by the product owner, collected in `docs/device-checklist.md` (Task 19). Tasks add lines to that file under a "Device checks" step; they do not block on them.

Where a task below says "Run tests", it means loop 1 if available, and always loop 2 after pushing.

## Execution and parallel lanes

The product owner chose native execution: one session does every task in order. The scaffold is nevertheless laid out so that fresh agents could take tasks later without reading the whole conversation. Three things make that possible, and Task 1 sets them up:

- **`CLAUDE.md` at the repo root** carries what any agent needs before touching code: the module map, the Global Constraints, the three verification loops and how to read CI, and the ownership table below. It points to the spec and this plan and repeats neither.
- **Each task owns its own files.** No two tasks create the same file. Where a task modifies another's file, it says so under Files.
- **Interfaces are contracts.** A task's Produces block is what later tasks compile against. Changing one means updating every task that consumes it, in the same commit as the plan edit.

Tasks that depend only on Task 1 or on finished `LoomKit` types can run side by side:

| Lane | Tasks, in order | Owns |
|---|---|---|
| Weaving | 2 → 3 → 4 → 5 → 6 → 7 | `LoomKit/Sources/LoomKit/` except `Melody.swift`, and their tests |
| Drawing | 8 → 9 (after Task 6) | `Ted/Frieze/` |
| Chrome | 10 (after Task 1) | `Ted/Theme/` except `Theme.swift`, `Ted/Resources/Fonts/` |
| Sound | 11, 12, 13 (11 after Task 7; 13 after Task 9) | `Ted/Audio/`, `Ted/Haptics/`, `LoomKit/.../Melody.swift` |
| Stories | 17 (after Task 6), then 18 | `LoomKit/.../Resources/Stories/`, `Ted/Resources/Narration/`, `scripts/` |
| Assembly | 14 → 15 → 16 → 19 (after all lanes) | `Ted/Session/`, `Ted/Screens/`, `Ted/Store/`, `docs/device-checklist.md` |

`project.yml` picks up sources by folder, so adding a file never requires editing it. Only Tasks 1 and 10 edit `project.yml`.

CI runs the `LoomKit` tests and the app build as two separate jobs, so a lane that only touches `LoomKit` gets its answer without waiting for the simulator.

## Review Focus

Failure modes the spec implies but states no behaviour for. Each has a test in the task named.

1. **Audio is interrupted mid-story** (a call, Siri, headphones pulled). Narration and weaving stop together and resume together; they never drift. Task 11 and Task 14.
2. **The app returns from the background or a locked screen far behind the narration.** The weave catches up to the current word in one step without animation stutter or a crash, however many words were missed. Task 14.
3. **A story names a motif the style does not have, or a cue is malformed.** The cue is skipped and the story still weaves; nothing crashes. Task 5 and Task 6.
4. **The Endless Loom runs for hours.** Memory stays bounded: old columns are dropped and tile images evicted. Task 6 and Task 8.
5. **Narration timings do not match the story text** (fewer or more words than the script, or times past the end of the audio). The word index is clamped; weaving never runs past the story or reads out of bounds. Task 7.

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
Ted/
  TedApp.swift, Info.plist values in project.yml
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
TedTests/*.swift
project.yml                 XcodeGen spec
scripts/generate_narration.py, scripts/export_motifs.py
.github/workflows/ci.yml
docs/device-checklist.md, README.md
```

---

### Task 1: Skeleton that builds in CI

**Files:**
- Create: `LoomKit/Package.swift`, `LoomKit/Sources/LoomKit/ThreadColor.swift`, `LoomKit/Tests/LoomKitTests/ThreadColorTests.swift`
- Create: `project.yml`, `Ted/TedApp.swift`, `TedTests/SmokeTests.swift`
- Create: `.github/workflows/ci.yml`, `.gitignore`, `README.md`, `CLAUDE.md`

**Interfaces:**
- Produces: `public enum ThreadColor: UInt8, CaseIterable, Codable, Sendable { case clay = 0, glaze = 1, slip = 2, red = 3 }`
- Produces: package `LoomKit` (library product `LoomKit`, resources `.process("Resources")`), app target `Ted`, test target `TedTests`, scheme `Ted`.

- [ ] **Step 1:** Try to install a Linux Swift toolchain with swiftly from `download.swift.org`. If it installs, record the `swift test --package-path LoomKit` command in `README.md`. If the download is refused, note that in `README.md` and rely on CI. Do not ask for network changes for this.
- [ ] **Step 2: Write the failing test** `ThreadColorTests.testRawValuesAreStable`: asserts `ThreadColor.clay.rawValue == 0`, `.glaze == 1`, `.slip == 2`, `.red == 3`, and `ThreadColor.allCases.count == 4`. (Raw values are stored in saved tapestries, so they must never change.)
- [ ] **Step 3:** Write `Package.swift` (`// swift-tools-version:5.10`, platforms `.iOS(.v18)`, `.macOS(.v14)`), `ThreadColor.swift`. Run tests; expect pass.
- [ ] **Step 4:** Write `project.yml`: app target `Ted` (iOS 18.0, sources `Ted`, local package `LoomKit`, `SWIFT_VERSION: 5`, bundle id `com.magiama9.ted`, `UIBackgroundModes: [audio]`, `UIUserInterfaceStyle: Dark`, `UIAppFonts` listing the two font files from Task 10, all four orientations on iPhone and iPad, `UILaunchScreen: {}`), unit-test target `TedTests`, shared scheme `Ted`. `.gitignore` ignores `*.xcodeproj`, `.build`, `DerivedData`.
- [ ] **Step 5:** `TedApp.swift`: a `@main` app showing an empty Kiln-coloured view. `SmokeTests.testLoomKitLinks` asserts `ThreadColor.allCases.count == 4`.
- [ ] **Step 6:** `ci.yml`, on push and pull request, two jobs on `macos-latest`. Job `loomkit`: checkout; `swift test --package-path LoomKit`. Job `app`: checkout; `brew install xcodegen && xcodegen generate`; pick the first available iPhone simulator from `xcrun simctl list devices available`; `xcodebuild test -project Ted.xcodeproj -scheme Ted -destination "platform=iOS Simulator,id=$SIM" CODE_SIGNING_ALLOWED=NO`.
- [ ] **Step 7:** `README.md`: what the app is (two sentences), and how to open it: `brew install xcodegen && xcodegen generate && open Ted.xcodeproj`, then choose a team under Signing.
- [ ] **Step 8:** `CLAUDE.md`, under 80 lines: one paragraph on what the app is; the module map (the File Structure tree with one line per folder); the Global Constraints verbatim; the three verification loops with the exact commands and the `gh api` calls for reading CI; the lane ownership table; links to the spec, this plan and the mockups. State that an agent given one task reads `CLAUDE.md`, that task, and the Interfaces blocks of the tasks it consumes.
- [ ] **Step 9:** Commit, push, read the CI run. Fix until green. If pushing a workflow file is refused for lack of permission, stop and tell the product owner; do not work around it.

### Task 2: Seeded randomness and the frieze grid

**Files:**
- Create: `LoomKit/Sources/LoomKit/SeededRandom.swift`, `Frieze.swift`
- Test: `LoomKit/Tests/LoomKitTests/SeededRandomTests.swift`, `FriezeTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct SeededRandom: RandomNumberGenerator { public init(seed: UInt64); public mutating func next() -> UInt64 } // SplitMix64
  public func hash2(_ a: Int, _ b: Int, seed: UInt64) -> UInt64      // stateless, for per-thread values
  public struct Frieze: Equatable, Sendable {
      public static let rows = 130
      public init()
      public var firstColumn: Int { get }          // index of the oldest column still held
      public var endColumn: Int { get }            // one past the newest column
      public mutating func append(column: [ThreadColor])          // precondition: count == rows
      public func color(column: Int, row: Int) -> ThreadColor     // precondition: firstColumn <= column < endColumn
      public mutating func dropColumns(before column: Int)
      public func encoded() -> Data
      public init(decoding data: Data) throws      // throws FriezeError.corrupt
  }
  ```

- [ ] **Step 1: Failing tests.** `testSameSeedSameSequence` (two generators, seed 42, first 100 values equal); `testDifferentSeedsDiffer`; `testKnownVector` (seed 0 first value `0xE220A8397B1DCDAF`, the published SplitMix64 vector); `testHash2IsStableAndSpreads` (same inputs equal; 1,000 distinct inputs give at least 990 distinct outputs). Frieze: `testAppendAndRead`; `testDropKeepsIndices` (append 10, `dropColumns(before: 4)`, then `firstColumn == 4`, `endColumn == 10`, `color(column: 7, row: 3)` unchanged); `testRoundTrip` (`Frieze(decoding: f.encoded()) == f`, including a non-zero `firstColumn`); `testCorruptDataThrows` (3 random bytes).
- [ ] **Step 2:** Run; expect failures.
- [ ] **Step 3:** Implement. Storage is a flat `[UInt8]`, column-major. Encoding: magic `TEDF`, version byte `1`, `firstColumn` and column count as little-endian `UInt32`, then 2 bits per thread.
- [ ] **Step 4:** Run; expect pass. Commit.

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

### Task 4: Style and borders

**Files:**
- Create: `LoomKit/Sources/LoomKit/Cue.swift`, `Style.swift`, `GreekBlackFigure.swift`
- Test: `LoomKit/Tests/LoomKitTests/StyleTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public enum Mood: String, CaseIterable, Codable, Sendable { case calm, wonder, storm, dark }
  public enum Cue: Equatable, Sendable { case motif(String, accent: Bool), mood(Mood), section }
  public struct Band: Equatable, Sendable { public enum Kind: Equatable { case solid(ThreadColor), tile(Motif, on: ThreadColor), field }
      public let firstRow: Int; public let rowCount: Int; public let kind: Kind }
  public struct Style: Sendable {
      public let id: String
      public let bands: [Band]                  // cover rows 0..<130 exactly once, top to bottom
      public let fieldRows: Range<Int>          // rows of the one .field band
      public let groundRow: Int                 // motifs stand with their last row on groundRow - 1
      public let motifs: MotifLibrary
      public let accentEvery: Int               // one accent (red) motif in this many
      public func borderVariants(for mood: Mood) -> (top: Motif, bottom: Motif)
      public func density(for mood: Mood) -> Double   // filler rosettes per 100 columns
  }
  public extension Style { static func greekBlackFigure() throws -> Style }
  ```
- Greek band table, rows from the top (spec "Frieze anatomy"): 0–2 solid glaze; 3 solid clay; 4–17 meander tile on clay; 18 clay; 19–20 glaze; 21 red; 22–101 field (80 rows); 102 red; 103–104 glaze; 105–107 clay; 108–119 ray tile on clay; 120–121 clay; 122 slip; 123 clay; 124–129 glaze. `groundRow = 102`. `accentEvery = 4`.
- Meander tile: the 8×7 chart in `docs/superpowers/mockups/motifs.py` (`MEANDER`), each cell doubled to 16×14. Ray tile: 6 wide, 12 tall, a stepped triangle (widths 1…6, two rows each). Mood variants: `storm` and `dark` use a mirrored meander and rays doubled in width; `calm` and `wonder` use the base tiles. Density: calm 1.4, wonder 2.0, storm 3.0, dark 0.8.

- [ ] **Step 1: Failing tests.** `testBandsCoverAllRowsOnce` (sum of `rowCount` is 130, contiguous from 0); `testFieldIsEightyRows` (`fieldRows == 22..<102`); `testGroundRow`; `testEveryBundledMotifFitsField`; `testBorderVariantsDifferForStorm` (storm top tile `!=` calm top tile); `testMoodRoundTripsRawValue`.
- [ ] **Step 2:** Implement. Run; expect pass. Commit.

### Task 5: Story markup

**Files:**
- Create: `LoomKit/Sources/LoomKit/Story.swift`
- Test: `LoomKit/Tests/LoomKitTests/StoryTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct Story: Equatable, Sendable {
      public let id: String; public let title: String
      public let words: [String]                // narration words in order, punctuation attached
      public let narrationText: String          // markup removed, paragraphs kept; what the voice reads
      public let cues: [Int: [Cue]]             // keyed by index of the word that follows the mark
      public let warnings: [String]             // skipped marks, human-readable
      public init(id: String, markup: String) throws     // StoryError.missingTitle, .noWords
      public static func bundled(id: String) throws -> Story
      public static let bundledIDs = ["theseus", "persephone", "arachne"]
  }
  ```
- Markup: first line `title: <text>`, a blank line, then prose. Marks are `[[motif:ship]]`, `[[motif:sword!]]` (the `!` asks for the accent colour), `[[mood:storm]]`, `[[section]]`. A mark attaches to the next word; a mark after the last word attaches to the last word. Words split on whitespace.

- [ ] **Step 1: Failing tests.** `testParsesTitleAndWords` (`"title: T\n\nOne [[motif:ship]]two three."` gives words `["One","two","three."]`, `cues[1] == [.motif("ship", accent: false)]`, `narrationText == "One two three."`); `testAccentMark`; `testMoodAndSection`; `testTwoMarksOnOneWord` keeps order; `testTrailingMarkAttachesToLastWord`; `testMissingTitleThrows`; `testNoWordsThrows`; **Review Focus 3:** `testMalformedMarksAreSkippedWithWarning` (`[[motif]]`, `[[mood:angry]]`, `[[bogus:x]]`, and an unclosed `[[motif:ship` each yield no cue, one warning, and are absent from `narrationText`).
- [ ] **Step 2:** Implement. Run; expect pass. Commit.

### Task 6: The weaver

**Files:**
- Create: `LoomKit/Sources/LoomKit/Weaver.swift`
- Test: `LoomKit/Tests/LoomKitTests/WeaverTests.swift`

**Interfaces:**
- Consumes: `SeededRandom`, `hash2`, `Frieze`, `Style`, `Cue`, `Mood`, `Motif`.
- Produces:
  ```swift
  public struct MotifPlacement: Equatable, Codable, Sendable {
      public let name: String; public let column: Int; public let row: Int
      public let width: Int; public let height: Int; public let accent: Bool }
  public struct Weaver: Sendable {
      public static let columnsPerWord = 2
      public init(seed: UInt64, style: Style)
      public private(set) var frieze: Frieze
      public private(set) var placements: [MotifPlacement]
      public private(set) var mood: Mood                       // starts .calm
      public var maxColumns: Int?                              // nil for stories; Endless Loom sets 4_000
      public mutating func advance(throughWord index: Int, cues: [Int: [Cue]])
      public mutating func tick()                              // Endless Loom: weave one column
      public static func weave(story: Story, seed: UInt64, style: Style) -> Weaver   // whole story at once
  }
  public func threadOffset(column: Int, row: Int, seed: UInt64) -> (dx: Float, dy: Float)   // each in -0.18...0.18 threads
  ```

Behaviour the tests do not fully determine:

- `advance(throughWord: i, …)` weaves every column up to `(i + 1) * columnsPerWord`, applying the cues of each word as its first column is reached. Calling it with an index already passed does nothing. Skipping ahead weaves all the columns in between, with their cues.
- Each column is built by walking `style.bands`: solids, tiles (indexed by absolute column so the pattern is continuous; a mood or section change takes effect at the next tile boundary), and the field.
- Field, in drawing order: clay ground; dye-lot streaks (runs of 1–5 rows, 80–400 columns long, drawn as an occasional single thread of glaze every 6–11 columns along the run, so the streak reads as a faint darker band); filler rosettes (a 3×3 plus sign of glaze, placed at `style.density(for: mood)` per 100 columns, never overlapping a motif); the wandering slip thread (one thread tall, moves in right-angle steps, changes row every 30–90 columns, stays inside the field, and when a motif with at least one unset edge cell on its left is queued it is routed to end on that motif's left edge); then motifs.
- Motif cues join a queue. The next motif starts at the first column that is at least 8 columns after the previous motif's last column. It stands on `groundRow`, except motifs 34 threads tall or less (star, crown), which float 30–46 rows above the ground. Its colour is red if the cue asked for the accent or if it is the `accentEvery`-th motif since the last red one; otherwise glaze.
- **Review Focus 3:** a motif cue whose name is not in `style.motifs` is dropped silently.
- `tick()` weaves one column with no story: every 400–900 columns it changes mood at random, and every 120–300 columns it queues a random motif from `["star","wheat","flower","thread"]`.
- **Review Focus 4:** after each appended column, if `maxColumns` is set and `frieze.endColumn - frieze.firstColumn > maxColumns`, drop the oldest columns and remove placements that lie wholly before `frieze.firstColumn`.

- [ ] **Step 1: Failing tests.** `testDeterministic` (two weavers, same seed, same story: `frieze` and `placements` equal); `testDifferentSeedsDiffer`; `testColumnsPerWord` (`advance(throughWord: 9, …)` gives `endColumn == 20`); `testAdvanceIsIdempotentAndMonotonic` (advance to 9, then to 4: no change); `testSkippingAheadEqualsStepping` (advance 0…49 one at a time equals a single advance to 49, same seed); `testBordersMatchStyle` (row 0 is glaze and row 21 is red in every column; rows 4–17 at column 0…15 equal the meander tile); `testMotifCueProducesPlacement` (cue `.motif("ship", accent: false)` at word 3 gives one placement named `ship` with `column >= 6`, and its set cells read back as glaze from the frieze); `testAccentCueWeavesRed`; `testEveryFourthMotifIsRed` (eight plain star cues give exactly two red placements); `testMotifsDoNotOverlap` (twenty cues on consecutive words: placements' column ranges are disjoint with gaps `>= 8`); `testUnknownMotifIsSkipped` (cue `.motif("dragon", …)`: no placement, no crash, later cues still placed); `testMoodChangesBorder`; `testFieldOnlyUsesPaletteWithinFieldRows`; `testEndlessCapsMemory` (`maxColumns = 500`, 5,000 ticks: `endColumn - firstColumn <= 500`, `endColumn == 5000`, every placement ends at or after `firstColumn`); `testThreadOffsetRangeAndStability`; `testWeaveStoryMatchesIncremental`.
- [ ] **Step 2:** Run; expect failures.
- [ ] **Step 3:** Implement. Draw all randomness from one `SeededRandom` advanced in column order, plus `hash2` for anything that must not depend on call order.
- [ ] **Step 4:** Run; expect pass. Commit.

### Task 7: Word timings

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

### Task 8: Drawing the frieze (approach A)

**Files:**
- Create: `Ted/Frieze/FriezeViewState.swift`, `FriezeView.swift`, `TileCache.swift`, `Ted/Theme/Theme.swift`
- Test: `TedTests/TileCacheTests.swift`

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
- Nothing outside `Ted/Frieze/` may import or mention `Canvas`, `TileCache` or the shader. This is the seam a full Metal renderer would replace.

Drawing rules:

- Thread size is `viewHeight / 130` when the view is wider than it is tall. When it is taller than wide (portrait, full screen), thread size is `viewWidth / 100` and the 130-thread frieze is centred vertically with `ClayGrain` above and below. Strips on Home and in the Gallery always use `viewHeight / 130`. The view shows whatever number of columns fits its width. The resting position puts column `edgeColumn` at nine-tenths of the width; `lookBack` shifts everything right.
- A tile is 64 columns, rendered once into a `CGImage` at screen scale when all its columns are woven: each thread is a rectangle of its colour, displaced by `threadOffset` × thread size, with a 1-pixel darker line on its lower and right edges for the over-under look. Tiles containing unwoven columns are drawn directly, not cached.
- The growing edge is ragged: each pair of rows ends `hash2(rowPair, 0, seed) % 17` columns short of `wovenColumns`. Beyond the weave: Kiln, with one slip-coloured vertical warp thread per column at 30% opacity.
- `dim` draws Kiln over everything at that opacity.
- **Review Focus 4:** the cache holds at most `limit` tiles and evicts the tile furthest from the one most recently requested.

- [ ] **Step 1: Failing tests** (`TileCacheTests`, app test target): `testRendersTileOfExpectedPixelSize` (thread size 3, scale 2: image is 384 × 780 pixels); `testCachesByIndex` (same index twice: `count == 1`, same image instance); `testEvictsBeyondLimit` (`limit: 4`, request tiles 0…9: `count == 4`, and tile 9 is still cached); `testInvalidateDropsLaterTiles`; `testPartialTileReturnsNil` (tile whose last column is not yet woven).
- [ ] **Step 2:** Implement `Theme`, `TileCache`, `FriezeViewState`, `FriezeView` (a `Canvas` that draws cached tile images, then live columns, then warp, then dim). Add a `#Preview` showing `Weaver.weave(story:seed:style:)` for a 40-word inline story with three motif cues, at `wovenColumns` 60.
- [ ] **Step 3:** Push; CI green. Commit.
- [ ] **Step 4: Device checks** to add to the checklist: the frieze is sharp, not blurred, on all three devices; scrolling a finished frieze in the Gallery holds 60 frames a second on the iPad Air.

### Task 9: Thread texture, ripple and touch

**Files:**
- Create: `Ted/Frieze/Weave.metal`, `Ted/Frieze/FriezeTouch.swift`
- Modify: `Ted/Frieze/FriezeView.swift`
- Test: `TedTests/FriezeTouchTests.swift`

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

- [ ] **Step 1: Failing tests.** `testTouchOnMotifSetsGlowAndEmitsEnter`; `testGlowDecaysToZeroInTwoSeconds`; `testCrossingEdgeEmitsEvent`; `testDragClampsToRange` (drag by 10,000 columns with `maxLookBack` 300: `lookBack == 300`; drag by −10,000: `0`); `testReleaseReturnsToZeroInThreeSeconds` (after `step` totalling 3.0 s, `lookBack == 0`; after 1.5 s it is strictly between 0 and the start); `testTouchOffMotifEmitsNothing`.
- [ ] **Step 2:** Implement the model, the shader and the gesture wiring. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** the ripple is visible but slight and never shows torn or stretched edges at the screen border; the sheen does not shimmer while the frieze scrolls; with Reduce Motion on there is no ripple; on the iPad Air the session holds a steady frame rate with four fingers down. If the iPad Air cannot hold 30 frames a second, record it: that is the trigger for the full Metal renderer.

### Task 10: The handcrafted chrome

**Files:**
- Create: `Ted/Theme/Fonts.swift`, `RoughShape.swift`, `PaintedButtonStyle.swift`, `Icons.swift`, `ClayGrain.swift`, `ClothTransition.swift`
- Create: `Ted/Resources/Fonts/IMFellDWPica-Regular.ttf`, `IMFellDWPica-Italic.ttf`, `Ted/Resources/Fonts/OFL.txt`
- Test: `TedTests/ThemeTests.swift`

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

- [ ] **Step 1: Failing tests.** `testFontsAreRegistered` (`UIFont(name: "IMFELLDWPica", size: 12)` and the italic name are non-nil; read the real PostScript names from the files and use them); `testRoughRectangleIsDeterministic` (same seed and rect: equal paths; different seed: different); `testRoughRectangleStaysNearRect` (bounding box within `wobble` of the rect on every side); `testRoughCircleDeterministic`.
- [ ] **Step 2:** Implement. Add `#Preview`s for a button in both variants, each icon, and `ClayGrain`. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** text is readable at the largest Dynamic Type size; buttons look brushed, not jagged.

### Task 11: Narration

**Files:**
- Create: `Ted/Audio/NarrationPlayer.swift`, `BundledNarrationPlayer.swift`, `SpeechNarrationPlayer.swift`, `AudioSession.swift`
- Test: `TedTests/NarrationTests.swift`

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
- **Review Focus 1:** on interruption began or route lost (headphones pulled), the owner pauses narration. On interruption ended with `shouldResume`, it resumes. `AudioSession` only reports; `SessionModel` (Task 14) decides.

- [ ] **Step 1: Failing tests.** `testFactoryFallsBackToSpeechWhenNoAudio` (a bundle with no narration files); `testSpeechRangeToWordIndex` (a pure static helper `SpeechNarrationPlayer.wordIndex(forCharacterLocation:in:)`: location 0 gives 0, the first character of the third word gives 2, a location in trailing whitespace gives the previous word); `testBundledPlayerClampsTimings` (construct with a 1-second silent audio file generated in the test, timings for 3 words, `wordCount` 5: no crash, `currentWordIndex` nil before play).
- [ ] **Step 2:** Implement. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** narration continues with the screen locked; lock-screen play and pause work; a phone call pauses the story and it resumes afterwards.

### Task 12: Music

**Files:**
- Create: `LoomKit/Sources/LoomKit/Melody.swift`, `Ted/Audio/MusicEngine.swift`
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

### Task 13: Haptics

**Files:**
- Create: `Ted/Haptics/LoomHaptics.swift`
- Test: `TedTests/HapticsTests.swift`

**Interfaces:**
- Consumes: `TouchEvent`.
- Produces: `final class LoomHaptics { init(clock: @escaping () -> TimeInterval = { CACurrentMediaTime() }); func handle(_ events: [TouchEvent]); func shouldTick(now: TimeInterval) -> Bool }`

Rules: one soft transient (intensity 0.25–0.4 chosen at random per tick, sharpness 0.3) per `crossedMotifEdge` or `enteredMotif`, at most eight a second. Does nothing on hardware without haptics (the iPad Air) and never throws to callers.

- [ ] **Step 1: Failing tests.** `testRateLimitEightPerSecond` (with an injected clock, 100 calls to `shouldTick` across 1.0 s return true at most 8 times); `testAllowsTickAfterGap`.
- [ ] **Step 2:** Implement. Push; CI green. Commit.
- [ ] **Step 3: Device check:** ticks on both iPhones feel soft, not buzzy.

### Task 14: The session model

**Files:**
- Create: `Ted/Session/SessionModel.swift`, `SleepTimer.swift`
- Test: `TedTests/SessionModelTests.swift`, `SleepTimerTests.swift`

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

- [ ] **Step 1: Failing tests,** using a `FakeNarration` (settable word index, playing and finished flags), a `FakeMusic`, and explicit `now` values. `testWeaveFollowsWordIndex` (index 9 then enough steps: `viewState.frieze.endColumn == 20` and `wovenColumns` reaches 20); `testPauseStopsWeaving`; `testTouchDoesNotAffectNarrationOrWeave` (feeding touches and drags leaves the fake narration untouched and the frieze equal to an untouched twin with the same seed); `testStoryEndCallsFinishedOnceAndEntersAfterStory`; `testAfterStoryKeepsWeavingAndDims` (after 5 minutes of steps `dim` is within 0.02 of 0.3, and `endColumn` has grown); `testEndlessLoomNeverCallsFinished`; **RF1:** `testInterruptionPausesAndResumes`, `testInterruptionDoesNotResumeAUserPause`; **RF2:** `testLargeJumpCatchesUpAtOnce` (index goes from 10 to 600 in one step: after that one step `wovenColumns >= 1198 − 4` and `endColumn == 1202`, with no intermediate steps required); `testReduceMotionJumpsWholeColumns` (`wovenColumns` is always integral). Sleep timer: `testOffNeverFades`; `testThirtyMinutes` (fade 0 at 29:59, about 0.5 at 30:30, expired at 31:00); `testEndOfStoryFadesAfterStoryEnds`; `testModelGoesAsleepAndStopsMusic`; `testIdleTimerDisabledWhileTellingAndRestoredWhenAsleep`.
- [ ] **Step 2:** Run; expect failures. Implement. Push; CI green. Commit.

### Task 15: Home and the session screen

**Files:**
- Create: `Ted/Screens/HomeView.swift`, `SessionView.swift`, `ControlsOverlay.swift`
- Modify: `Ted/TedApp.swift`
- Test: `TedTests/HomeModelTests.swift`

**Interfaces:**
- Consumes: everything from Tasks 8–14.
- Produces: `struct HomeEntry: Identifiable { let id: String; let title: String; let caption: String; let kind: SessionKind; let preview: FriezeViewState }`, `enum HomeModel { static func entries(style: Style) throws -> [HomeEntry]; static func caption(wordCount: Int) -> String }`.

Screens, matching the mockups:

- **Home:** `ClayGrain` background. Title "Which myth shall the loom weave tonight?" in `FellSize.screenTitle`. Four rows: the three bundled stories and "The endless loom". Each row is a button showing a strip of that story's frieze (woven whole with a fixed preview seed, drawn by `FriezeView` at about 84 pt high, `showsGrowingEdge: false`), the title in `FellSize.mythName`, and an italic caption: "N minutes" (word count ÷ 130, rounded) or "Music, no story". Below: two `PaintedButtonStyle` buttons, "Sleep timer" (with the moon icon; tapping cycles through `SleepSetting.allCases` and shows the current label, for example "Sleep in 30 minutes" or "Sleep timer off") and "Gallery". The rows scroll if they do not fit; the two buttons stay at the bottom.
- **Session:** `FriezeView` full screen, ignoring safe areas, status bar hidden, home indicator auto-hidden. A new random seed per session. Driven by `TimelineView(.animation)` calling `model.step(now:)`. A tap shows `ControlsOverlay` for 4 s (it stays while paused).
- **ControlsOverlay:** the frieze dims by a further 0.65. Close (top leading, 48 pt target, label "Close story"); sleep button (top trailing, same cycling behaviour); the story title in `FellSize.screenTitle`; a filled `RoughCircle` pause/play button, 76 pt; a progress thread (`RoughLine` in Slip at 30% for the track, full Slip for the told part, a 14 pt `RoughCircle` at the current point) with italic captions "N minutes told" and "N minutes left" (the second is omitted when `remaining` is nil). In the Endless Loom the title is "The endless loom" and there is no progress thread or pause button.
- Navigation uses the `cloth` transition. No `NavigationStack` bar is visible.
- VoiceOver: every button has a label; the tapestry is one element labelled "Tapestry being woven".

- [ ] **Step 1: Failing tests.** `testCaptionRoundsToMinutes` (1,300 words gives "10 minutes"; 1,170 gives "9 minutes"; 60 gives "1 minute"); `testEntriesListThreeStoriesThenLoom` (ids `["theseus","persephone","arachne","loom"]`; last caption "Music, no story"); `testPreviewsAreDeterministic` (two calls give equal `preview.frieze`).
- [ ] **Step 2:** Implement. Push; CI green. Commit.
- [ ] **Step 3: Device checks:** compare each screen with its mockup in both orientations and at the largest text size; nothing is clipped; the controls fade after four seconds.

### Task 16: Gallery

**Files:**
- Create: `Ted/Store/SavedTapestry.swift`, `Ted/Screens/GalleryView.swift`, `GalleryDetailView.swift`
- Modify: `Ted/TedApp.swift` (model container), `Ted/Screens/SessionView.swift` (save on finish)
- Test: `TedTests/SavedTapestryTests.swift`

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

- [ ] **Step 1: Failing tests** with an in-memory `ModelContainer`. `testRoundTripsFriezeAndPlacements`; `testCorruptFriezeThrowsNotCrashes`; `testDateLabels` (fixed `now` of Monday 14 December 2026 10:00: 02:00 the same day gives "Last night"; 21:00 the previous day gives "Last night"; 09:00 the same day gives "Today"; Saturday 12 December gives "Saturday"; 6 December gives "6 December").
- [ ] **Step 2:** Implement. Push; CI green. Commit.

### Task 17: The three retellings

**Files:**
- Create: `LoomKit/Sources/LoomKit/Resources/Stories/theseus.story`, `persephone.story`, `arachne.story`
- Test: `LoomKit/Tests/LoomKitTests/BundledStoriesTests.swift`

Writing rules (from the spec):

- Fresh prose written for the ear, based on public-domain tellings (Bulfinch's *Age of Fable*, Andrew Lang, Ovid and Hesiod in pre-1930 translations). Copy no sentences from any source, and nothing from modern retellings.
- 1,200 to 1,500 words each. Short sentences. Calm, unhurried, second half quieter than the first. Violence softened (the Minotaur is overcome, not butchered; Arachne's change is a mercy). Endings are settled: someone is home, or at rest.
- Titles: "Theseus and the thread", "Persephone and the seasons", "Arachne and Athena".
- Cues: 12 to 20 motif marks per story, spread through it, each placed just before the word that names the thing; 3 to 6 mood marks; a `[[section]]` at each change of scene. Use only the fourteen bundled motifs. Every story's last mood is `calm`.

- [ ] **Step 1: Failing tests.** For each id in `Story.bundledIDs`: `testParsesWithoutWarnings`; `testWordCountInRange` (1,200…1,500); `testMotifCueCount` (12…20) and every motif name is in `MotifLibrary.bundled()`; `testMoodCueCount` (3…6) and the last one is `.calm`; `testNoMotifStarvation` (no gap of more than 250 words without a motif cue); `testWeavesWholeStory` (`Weaver.weave` places at least 10 motifs).
- [ ] **Step 2:** Write the three stories. Run; expect pass. Commit.
- [ ] **Step 3:** Tell the product owner the stories are ready to read, with their paths. Their edits to the prose are welcome at any time before narration is generated.

### Task 18: Generated narration

**Files:**
- Create: `scripts/generate_narration.py`, `scripts/README.md`
- Create: `Ted/Resources/Narration/<id>.mp3` and `<id>.timings.json` for the three stories
- Test: `TedTests/BundledNarrationTests.swift`

**Interfaces:**
- Consumes: `Story.narrationText`, `Story.words`, `WordTimings.fromCharacterAlignment`.
- Script: `python3 scripts/generate_narration.py --story theseus --voice <voice_id> [--sample]`. It reads the `.story` file, strips marks the same way `Story` does, calls the ElevenLabs text-to-speech endpoint that returns character-level timestamps, and writes the audio and a timings file in the format of Task 7. `--sample` narrates only the first 60 words to `scratch/` for voice auditions. The key comes from the `ELEVENLABS_API_KEY` environment variable if set; otherwise the request is sent with a dummy key for the session's proxy to replace.

- [ ] **Step 1:** Read the current ElevenLabs API reference for the with-timestamps endpoint, model ids and long-text limits before writing the script. Do not rely on memory for request or response field names.
- [ ] **Step 2:** Ask the product owner to connect the key (the secure credential form for host `api.elevenlabs.io`, header `xi-api-key`). Do not ask for the key in chat.
- [ ] **Step 3:** Write the script. If a story exceeds the per-request text limit, split at paragraph breaks, pass the previous and next text for continuity where the API supports it, and offset each chunk's times by the running audio duration when joining.
- [ ] **Step 4:** Generate the same 60-word sample in four or five calm, warm narrator voices. Send the samples to the product owner and let them choose. Record the chosen voice id and model in `scripts/README.md`.
- [ ] **Step 5: Failing test** `BundledNarrationTests`: for each story id, the audio and timings exist in the app bundle; the timings decode; `starts.count == Story.bundled(id:).words.count`; starts are non-decreasing; the last end is within 2 s of the audio file's duration; `NarrationFactory.make` returns a `BundledNarrationPlayer`.
- [ ] **Step 6:** Generate all three. Run; expect pass. Push; CI green. Commit the audio and timings.
- [ ] **Step 7:** If the key is not available when this task is reached, finish Tasks 1–17 and 19 first; the app runs on the fallback voice until then. Say so plainly in the hand-over.

### Task 19: Device checklist and hand-over

**Files:**
- Create: `docs/device-checklist.md`
- Modify: `README.md`

- [ ] **Step 1:** Collect every "Device checks" line from Tasks 8–16 into `docs/device-checklist.md`, grouped by device (iPhone 14 Pro, iPhone 16 Pro, iPad Air 4th generation), each as a checkbox with what to do and what good looks like. Add: a full story end to end on each device; forty-five minutes of the Endless Loom on the iPad Air with battery percentage noted before and after; the story continues after locking the screen; the sleep timer fades screen and sound and the device then sleeps; a finished story appears in the Gallery and re-opens identical.
- [ ] **Step 2:** State at the top what would trigger the move to a full Metal renderer: under 30 frames a second on the iPad Air in a session, visible blur in the thread detail, or more than 15% battery an hour on an iPhone.
- [ ] **Step 3:** `README.md`: add how to run the tests, how to regenerate narration, and where the spec, plan and mockups are.
- [ ] **Step 4:** Push; CI green. Commit. Report to the product owner: what is built, what CI proves, and that everything on the checklist is unverified until they run it.
