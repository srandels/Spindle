# Engine Dressing Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let a style draw everything on the cloth that is not a scene's figures (the space between scenes, the edges, the ground behind figures) without changing one thread of what Greek weaves.

**Architecture:** A style may carry a `Dressing`: a protocol of pure functions the weaver asks, once a scene, for a crossing panel, a backdrop panel and edge threads. Wherever the dressing declines (returns nil) or answers with the wrong size, the weaver weaves today's bands. The composer is untouched except for one switch that leaves out the vase painters' marks; the backdrop is laid under the composed panel afterwards.

**Tech Stack:** Swift 6.2 in language mode 5, Foundation only, XCTest. `swift test --package-path LoomKit`, `scripts/check engine`.

**Spec:** `docs/superpowers/specs/2026-12-14-three-traditions-design.md`, section "What the engine must open".

## Global Constraints

- `LoomKit` imports only `Foundation`; weaving is a pure function of seed, style, cast, layout and story. A dressing gets no clock and no random source of its own, only the cloth's seed.
- Every Greek fingerprint in `Packs/Greek/Tests/FingerprintTests.swift` stays as it is. No fingerprint is re-recorded.
- Sizes do not change: 240 and 178 threads across, 152 and 236 picks a scene, panel 224 by 128, 24 picks of register border, 12 of frieze gap, 8 threads of selvedge.
- `ThreadColor` raw values and the `Cloth` encoding do not change.
- The thin running thread is not opened: it is woven as today, on top of any crossing.
- Not to be changed in this work: the contributor guides, `CLAUDE.md`, `README.md`, `Packs/Greek/Tests`, `SpindleTests`, and Home, the Gallery and `Spindle/Frieze` in the app.
- One lane: this is an app (engine) pull request. No pack is added in it.
- Write the failing test first. Commit after each task.

## Review Focus

1. A dressing answers with a panel or an edge of the wrong size: the weaver weaves the bands instead, and never crashes or shifts the cloth.
2. A backdrop that covers the whole panel: every figure, the thread and the kept mistake still show, each with its rim of bare ground.
3. Turning the cloth mid-story and taking up a saved cloth with a dressed style: the same scenes, and `takeUp` still succeeds.
4. The endless loom and the cloth after a story ends: the dressing is asked for every scene, with `afterStory` true and `closesStory` true exactly once.
5. `maxPicks` set (old cloth let go): dressing still lines up with the picks that remain.

## Files

- Create `LoomKit/Sources/LoomKit/Dressing.swift`: `Stretch`, `EdgeSide`, `Dressing`.
- Modify `LoomKit/Sources/LoomKit/Panel.swift`: `underlaid(with:rim:)`.
- Modify `LoomKit/Sources/LoomKit/Style.swift`: two new stored properties with defaults.
- Modify `LoomKit/Sources/LoomKit/Composer.swift`: `marks:` switch.
- Modify `LoomKit/Sources/LoomKit/Weaver.swift`: asks the dressing.
- Create `LoomKit/Tests/LoomKitTests/DressingTests.swift`; add to `PanelTests.swift`, `ComposerTests.swift`.
- Modify `Packs/Checks/PackRules.swift`: `testDressingFits`.

---

### Task 1: Backdrop under a panel

**Files:** `Panel.swift`, `PanelTests.swift`

**Interfaces:**
- Produces: `extension Panel { public func underlaid(with backdrop: Panel, rim: Int) -> Panel }`. Ground is `.clay`. A thread takes the backdrop's colour when it is clay, is joined to the panel's outer edge through clay threads (up, down, left, right), and has no non-clay thread within `rim` threads of it (counting diagonals). Everything else is unchanged. A backdrop of another size returns `self`.

- [x] **Step 1: failing tests** in `PanelTests.swift`:
  - `testBackdropFillsOpenGround`: 20 by 20 clay panel, backdrop all `.slip`, rim 2: result is all slip.
  - `testBackdropKeepsARimRoundWhatIsDrawn`: one glaze thread at (10, 10), rim 2: (10,10) glaze; (8...12, 8...12) otherwise clay; (7,10) and (13,13) slip.
  - `testBackdropStaysOutOfEnclosedGround`: a glaze square outline from (4,4) to (15,15) one thread thick: (10,10) stays clay; (0,0) slip.
  - `testBackdropOfTheWrongSizeIsIgnored`: 10 by 10 backdrop on a 20 by 20 panel returns the panel unchanged.
- [x] **Step 2:** `swift test --package-path LoomKit --filter PanelTests` fails to compile: no `underlaid`.
- [x] **Step 3:** implement with a flood fill from the border threads and a box test for the rim.
- [x] **Step 4:** the filter passes.
- [x] **Step 5:** commit "A backdrop can be laid under a panel's open ground".

### Task 2: A scene without the vase painters' marks

**Files:** `Composer.swift`, `ComposerTests.swift`

**Interfaces:**
- Produces: `Composer.compose(_:mood:ornaments:cast:flow:threadIn:seed:mistake:marks:)` with `marks: Bool = true` as the last parameter. With `false`, `filler` draws nothing, in scattered ground and in ornament registers alike; the random draws are made as before, so the thread leaves the scene at the same place either way (its path between may differ, since it has less to go round).

- [x] **Step 1: failing tests** in `ComposerTests.swift`:
  - `testWithoutMarksNothingIsScattered`: empty `MotifLibrary`, `SceneSpec` with no actors, each mood, `marks: false`, `mistake: false`: the panel holds no `.glaze` and no `.red`.
  - `testMarksDoNotMoveWhereTheThreadLeaves`: the same call with `marks: true` and `false` gives the same `threadOut`.
  - `testMarksAreOnUnlessAsked`: the call without `marks:` equals the call with `marks: true`.
- [x] **Step 2:** the filter `ComposerTests` fails to compile.
- [x] **Step 3:** thread `marks` through `compose`, `ornamentRegister` and `filler`.
- [x] **Step 4:** `swift test --package-path LoomKit` passes.
- [x] **Step 5:** commit "The composer can leave out the vase painters' marks".

### Task 3: The dressing, and the weaver asking it

**Files:** `Dressing.swift`, `Style.swift`, `Weaver.swift`, `DressingTests.swift`

**Interfaces:**
- Produces:

```swift
/// One scene's share of the cloth, as a dressing is told of it.
public struct Stretch: Equatable, Sendable {
    public let layout: Layout
    public let scene: Int            // 0 for the first scene on the cloth
    public let mood: Mood
    public let previousMood: Mood    // the scene before; `mood` itself for scene 0
    public let seed: UInt64          // the cloth's seed
    public let afterStory: Bool      // beyond the story's last scene, or no story
    public let closesStory: Bool     // this stretch's crossing comes straight after the story's last scene
    public let threadIn: Int         // where the running thread enters the scene
    public let threadOut: Int        // and where it leaves
    public let story: String?        // the story's id; nil on a cloth with no story. Defaults to nil in `init`
    public let names: [String]       // the scene's actors by name, in script order. Defaults to `[]` in `init`
}
public enum EdgeSide: Sendable { case leading, trailing }

public protocol Dressing: Sendable {
    func crossing(_ stretch: Stretch) -> Panel?
    func backdrop(_ stretch: Stretch) -> Panel?
    func edge(_ stretch: Stretch, side: EdgeSide, at j: Int, count: Int) -> [ThreadColor]?
}
```

  All three have default implementations returning nil.
  - `crossing`: hanging, 224 wide by 24 tall, the border above the scene. Frieze, 12 wide by 128 tall, the gap after the scene, x along the cloth.
  - `backdrop`: 224 by 128, in the scene panel's own coordinates for either layout. Laid with `underlaid(with:rim: 2)`.
  - `edge`: `j` is the pick within the stretch (0..<152 hanging, 0..<236 frieze). Hanging: the 8 selvedge threads, `.leading` the left side and `.trailing` the right, each outer edge first. Frieze: `.leading` the threads above the field and `.trailing` those below, each outer edge first; `count` is how many.
  - `closesStory`: hanging, true for stretch `story.scenes.count` (its border follows the last scene). Frieze, true for stretch `story.scenes.count - 1` (its gap follows the last scene). Never true without a story.
- `Style.init` gains two trailing parameters: `scattersVaseMarks: Bool = true`, `dressing: (any Dressing)? = nil`, stored as public lets.
- The weaver builds the stretch in `begin(scene:)`, asks for crossing and backdrop once there, and keeps them with the composed scene. A crossing or backdrop of the wrong size, or an edge of the wrong count, is treated as nil. The running thread and any overhang are woven over the crossing as they are over bands now. `Composer.compose` is called with `marks: style.scattersVaseMarks`.

- [x] **Step 1: failing tests** in `DressingTests.swift`, using a private `Plain` dressing whose answers are fixed colours set by its properties, on `Style.test` rebuilt with it:
  - `testAStyleThatDeclinesIsWovenAsBefore`: a dressing using only the defaults gives the same cloth and scenes as `Style.test`, both layouts.
  - `testTheCrossingIsWoven`: crossing all `.red`. Hanging: in picks 0..<24 of each scene, threads 8..<232 are red, except the thread's column (slip) and any thread where the undressed cloth shows an overhang. Frieze: picks 224..<236 of each scene, field rows are red except row `threadOut`.
  - `testTheEdgesAreWoven`: edge all `.slip`. Hanging: threads 0..<8 and 232..<240 of every pick are slip. Frieze: every thread outside the field rows is slip.
  - `testEdgesRunOuterEdgeFirst`: edge answers `[.red] + rest .clay`: hanging threads 0 and 239 are red; frieze threads 0 and 177 are red.
  - `testTheBackdropLiesBehindTheFigures`: backdrop all `.slip`: every thread that is not clay in the undressed cloth's scene panels is unchanged; at least half of the clay threads have become slip; `scenes` (regions) are equal.
  - `testTheDressingIsToldWhereTheStoryEnds`: crossing red when `closesStory`, glaze when `afterStory` and not closing, else slip. Weave the story, `carryOnEndlessly()`, tick two more scenes' worth. Hanging: border of scenes 0...3 slip, scene 4 red, scene 5 glaze. Frieze: gaps of scenes 0...2 slip, scene 3 red, scene 4 glaze.
  - `testTheEndlessLoomNeverCloses`: no story, 3 scenes: every crossing glaze.
  - `testTheDressingIsToldTheMoods`: crossing colour by `previousMood`/`mood` for the story in `WeaverTests` (calm, storm from scene 2): stretch 2 has `previousMood == .calm`, `mood == .storm`.
  - `testAnswersOfTheWrongSizeAreIgnored`: crossing 10 by 10, backdrop 10 by 10, edge of 3: cloth equals the undressed cloth.
  - `testTurningAndTakingUpADressedCloth`: woven hanging then `turned(to: .frieze)` equals the frieze woven directly; a fresh weaver `takeUp`s the dressed cloth and returns true.
  - `testLettingOldClothGoKeepsTheDressingInStep`: `maxPicks = 200`, weave the story: the picks kept equal the same picks of the cloth woven without `maxPicks`.
  - `testAStyleCanRefuseTheVaseMarks`: `scattersVaseMarks: false`, no ornaments, no story, empty calm cast, 2 scenes: no red thread in any scene panel except the one kept mistake.
  - `testTheDressingIsToldTheStoryAndWhoIsInTheScene`: each stretch of the test story carries `story == "t"` and that scene's actor names in order.
  - `testAClothWithNoStoryNamesNone`: on the endless loom `story` is nil.
- [x] **Step 2:** `swift test --package-path LoomKit --filter DressingTests` fails to compile: no `Dressing`.
- [x] **Step 3:** implement.
- [x] **Step 4:** `swift test --package-path LoomKit` passes; `swift test --package-path Packs` passes with no fingerprint changed.
- [x] **Step 5:** commit "A style can dress the cloth: crossings, edges and the ground behind figures".

### Task 4: The rule every dressed pack must pass

**Files:** `Packs/Checks/PackRules.swift`

- [x] **Step 1:** add `testDressingFits`: for every pack whose style has a dressing, every layout and mood, and stretches 0, 1 and a closing one: a crossing that is not nil has the size in Task 3; a backdrop that is not nil is 224 by 128; an edge that is not nil has `count` threads; asking twice gives equal answers.
- [x] **Step 2:** `scripts/check engine` ends with `OK:`.
- [x] **Step 3:** commit "Pack rules: a dressing's answers fit the cloth".
