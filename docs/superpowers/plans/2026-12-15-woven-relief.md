# Woven Relief Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Draw every cloth as raised, woven thread, with a few loose ends, without using more memory than a phone can spare.

**Architecture:** A new `Relief` draws any rectangle of a cloth's pixels from its thread colours and seed, on the CPU, in bands. `TileCache` makes relief tiles in the background, shows the present flat tile until one is ready, and holds tiles by bytes. Gallery pictures come from a small disk and memory store that works only for cells on screen.

**Tech Stack:** Swift 5 mode, SwiftUI `Canvas`, CoreGraphics, ImageIO, `NSCache`, XCTest. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-12-15-woven-relief-design.md`

**The look:** `docs/superpowers/mockups/woven-relief/sketch.swift.txt` is the throwaway program the owner approved, with pictures beside it. Its numbers are the design: take them as they are. Its structure is not: it has a global seed, hanging cloth only, dead branches (`woven: false`, `worn`), and needs about 195 MB for one tile.

## Global Constraints

- iOS 18.0 minimum, Swift language mode 5, Apple frameworks only. No network.
- Nothing in `LoomKit/` or `Packs/` changes. Fingerprints, the `Cloth` encoding and the `SavedTapestry` model do not change.
- The app never names a tradition.
- Every variation comes from (seed, pick, place across) and never from where a tile or band begins. No global state: two tiles are drawn at once.
- Tiles held: at most 64 MB. Scratch memory: at most 16 MB a draw, at most two draws at once. Gallery pictures held decoded: at most 40 MB.
- The main thread never draws more than 4 picks of relief at a time.
- Loose threads: 0.006 for each thread on an edge. No worn patches. One-thread gaps stay open.
- Reduce Motion: whole picks, no fade of the newest one.
- Write the failing test first. Commit after each task. Run `scripts/check app` before each commit that touches the app.

Run one test class with:

```bash
xcodegen generate --quiet && xcodebuild test -project Spindle.xcodeproj -scheme Spindle -destination "platform=iOS Simulator,id=$SIMULATOR" -derivedDataPath .build/app CODE_SIGNING_ALLOWED=NO -only-testing:SpindleTests/<Class>
```

`SIMULATOR` is one you made for this work. Shut it down afterwards.

## Review Focus

1. **A fast flick through a long finished cloth.** Cloth is always on screen, flat at worst, and never a dark hole or a stall. Task 3, `testATileNotReadyIsShownFlatAtOnce`.
2. **A memory warning, or an hour of narration with the screen locked.** Everything off screen is let go, and what is on screen stays. Task 3, `testLettingGoKeepsOnlyWhatIsOnScreen`.
3. **A Gallery of hundreds, scrolled quickly.** Cells that have left make no picture. Task 6, `testAPictureNobodyWaitsForIsNotMade`.
4. **The endless loom drops its oldest picks** while tiles beside them are being drawn. Missing neighbours count as the nearest pick held, and nothing traps. Task 1, `testDrawsBesideClothThatWasLetGo`.
5. **An unfinished tapestry is carried on after its Gallery picture was made.** The picture is made again. Task 6, `testAPictureIsMadeAgainWhenMoreIsWoven`.

## Files

| File | Responsibility |
|---|---|
| Create `Spindle/Frieze/Relief.swift` | What the threads are: reads the grid, decides floats, cords, loose ends |
| Create `Spindle/Frieze/ReliefPainter.swift` | Turns those into lit pixels, band by band |
| Create `Spindle/Store/GalleryPictures.swift` | Makes, stores and holds Gallery pictures |
| Modify `Spindle/Frieze/TileCache.swift` | Background relief tiles, flat stand-ins, byte budget |
| Modify `Spindle/Frieze/ClothView.swift`, `ClothViewState.swift`, `Weave.metal` | The edge, the arrival of tiles, no second sheen |
| Modify `Spindle/Session/SessionModel.swift` | Looks ahead on the loom |
| Modify `Spindle/Frieze/ClothPicture.swift`, `Spindle/Store/GivenCloth.swift` | "Give a copy" in relief |
| Modify `Spindle/Screens/GalleryView.swift`, `GalleryDetailView.swift`, `RootView.swift` | Cells that load themselves |

---

### Task 1: Relief for a hanging cloth

**Files:** Create `Spindle/Frieze/Relief.swift`, `Spindle/Frieze/ReliefPainter.swift`. Test: `SpindleTests/ReliefTests.swift`

**Interfaces — Produces:**

```swift
struct Relief: Sendable {
    /// Picks either side that can change how a thread looks.
    static let reach = 20
    struct PixelRect: Equatable, Sendable { var x, y, width, height: Int }
    let layout: Layout, seed: UInt64, palette: Palette, firelight: Bool, pixelsPerThread: CGFloat
    /// Draws `part` of a picture whose first pixel is the start of pick `start`. Nothing outside `part` is touched.
    /// `context` is sRGB, 8 bits, `noneSkipLast`, as `TileCache.canvas` makes.
    func draw(_ part: PixelRect, start: Int, cloth: Cloth, into context: CGContext)
    /// A picture of these picks alone. Nil if none is held.
    func image(picks: Range<Int>, cloth: Cloth) -> CGImage?
    /// The most memory `draw` works in for a part this wide.
    func scratchBytes(width: Int) -> Int
}
```

- [ ] **Step 1: Write the failing tests.** Helper `nearest(_ pixel:) -> ThreadColor`: the palette colour at the least RGB distance. Use `greek.style.palette`, 5 pixels a thread, and a real cloth: `Weaver.weave(story: greek.story(id: "theseus"), seed: 7, pack: greek, layout: .hanging).cloth`.

```swift
func testTheSameStretchIsTheSameWhereverItIsCut()   // image(0..<128), rows of picks 40..<104, against image(40..<104): no channel differs by more than 3
func testDrawnInPartsIsDrawnWhole()                 // a 64-pick picture drawn in parts of 37 pixel rows == drawn at once, byte for byte
func testASeedIsAlwaysTheSameClothAndAnotherIsNot() // seed 7 == seed 7; seed 7 != seed 8, on one Cloth
func testEveryThreadKeepsItsColour()                // for the middle pixel of each thread: nearest == its colour for at least 97% of threads
func testAGapOneThreadWideStaysOpen()               // all glaze with clay at across == 100: nearest is .clay at the middle of that thread in every pick
func testDrawsBesideClothThatWasLetGo()             // dropPicks(before: 64): image(64..<128) is not nil, image(0..<64) is nil
func testScratchStaysSmall()                        // scratchBytes(width:) <= 16 << 20 at width 1206 with 5.025 a thread, and at width 2752 with 11.5
```

- [ ] **Step 2: Run `ReliefTests`.** Expected: does not build, "cannot find 'Relief' in scope".
- [ ] **Step 3: Implement `Relief`.** Read the grid for the picks of `part` and `reach` either side. A pick that is not held reads as the nearest one that is. From it compute what the sketch calls `D`, `mass`, `tight` and the structure tensor, then list the strands: brocade floats, soumak cords, followed lines, loose ends. Keep the sketch's `woven: true` numbers. Key every random number by seed, absolute pick and place across, through a value passed in. Keep coordinates as a whole pick and a fraction, so that far down a long cloth they lose no precision.
- [ ] **Step 4: Implement `ReliefPainter`.** Supersample by `max(2, ceil(8 / pixelsPerThread))`. Work through `part` in bands short enough for `scratchBytes`, each with 3 threads of margin for shadows. A working pixel holds height (`Float`), colour and gloss (four `Float16`) and the strand's direction (`Int8`): about 13 bytes, against the sketch's 32. Reuse one band's memory for the next. Light, shadow and sheen as in the sketch. Run on the calling thread only: callers decide what runs side by side.
- [ ] **Step 5: Run `ReliefTests`.** Expected: PASS.
- [ ] **Step 6: Look at it.** Attach `image(picks: 152..<400)` for the first story of every pack to a test as an `XCTAttachment`, and compare with the pictures in `docs/superpowers/mockups/woven-relief/`.
- [ ] **Step 7: Commit.** `Draw a hanging cloth as raised thread`

### Task 2: The frieze, and firelight

**Files:** Modify `Relief.swift`, `ReliefPainter.swift`. Test: `SpindleTests/ReliefTests.swift`

**Interfaces — Consumes:** Task 1's `Relief`. **Produces:** the same, for `.frieze` and for `firelight: true`.

- [ ] **Step 1: Write the failing tests.**

```swift
func testAFriezeIsDrawnPickByColumn()       // 64 picks of a frieze at 5 pixels: 320 wide, 890 high; the 97% colour test holds
func testFriezeStretchIsTheSameWhereverItIsCut()
func testFloatsLieAlongThePick()            // a 40 by 40 block of glaze: in a hanging cloth brightness varies more down than across, in a frieze the reverse
func testLightComesFromTheUpperLeftEitherWay() // ground just right of and just below that block is darker than ground just left of and above it, in both layouts
func testFirelightUsesItsOwnColours()       // the 97% colour test against palette.firelight
```

- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** In a frieze floats run down the picture, but light is fixed to the screen. So turn the grid and the strands, never the finished picture.
- [ ] **Step 4: Run `ReliefTests`.** Expected: PASS. Attach and look at one frieze and one firelit cloth from each pack. Dark thread must not glare by firelight: if it does, lower the sheen for `firelight` only, and say so in the commit.
- [ ] **Step 5: Commit.** `Raised thread for the frieze and by firelight`

### Task 3: Tiles made in the background, within a budget

**Files:** Modify `Spindle/Frieze/TileCache.swift`, `Spindle/Frieze/ClothView.swift`, `Spindle/Frieze/Weave.metal`. Test: `SpindleTests/TileCacheTests.swift`

**Interfaces — Consumes:** `Relief`. **Produces** (the existing calls keep their signatures):

```swift
init(tilePicks: Int = TileCache.standardTilePicks, limit: Int = 24, budget: Int = 64 << 20)
var bytes: Int { get }                             // bytesPerRow * height, over every tile held
func isRelief(tile index: Int) -> Bool
var onArrival: (() -> Void)?                       // on the main thread, when a relief tile takes a flat one's place
func letGo(except visible: ClosedRange<Int>)
func isReady(_ visible: ClosedRange<Int>) -> Bool  // every whole tile in it is relief
```

- [ ] **Step 1: Write the failing tests.**

```swift
func testATileNotReadyIsShownFlatAtOnce()   // image(tile: 1) is not nil and isRelief(1) is false; after onArrival isRelief(1) is true, the size is the same and the picture is another
func testHoldsNoMoreThanItsBudget()         // budget of 5 tiles' bytes, tiles 0...9 asked for in turn: bytes <= budget
func testWhatIsOnScreenIsNeverLetGo()       // prepare(around: 2...5) with a budget of 3 tiles: 2...5 are all still held
func testReadyingNeighboursKeepsToTheBudget()  // budget of 6 tiles, 2 visible, reach 4: at most 6 held when all is quiet
func testLettingGoKeepsOnlyWhatIsOnScreen() // ten tiles held, letGo(except: 3...4): count == 2
func testLateTilesForAnOldLookAreIgnored()  // ask, change threadSize before it arrives: the old size never appears
```

- [ ] **Step 2: Run `TileCacheTests`.** Expected: the new ones FAIL.
- [ ] **Step 3: Implement the cache.** `image(tile:)` returns the relief tile if held; otherwise it returns the flat tile, drawn now with the present code and kept, and asks for the relief. Relief tiles are made on an `OperationQueue` with `maxConcurrentOperationCount = 2`, those on screen before neighbours. Cancel what has fallen out of reach before it starts. Let go furthest first while over `limit` or `budget`, never a tile in the latest `visible`. `prepare` narrows its reach to what the budget holds, where today it gives up. `signature` and `generation` go on guarding late work.
- [ ] **Step 4: Wire `ClothView`.** Count arrivals in a `@State` that the canvas reads, so a still cloth redraws when a tile comes. On `UIApplication.didReceiveMemoryWarningNotification` and on `scenePhase == .background` call `letGo(except:)`. A cloth with something already woven when it opens is held at no opacity until `isReady`, or for 0.6 s at most, then fades in over 0.25 s, so it is not seen to change.
- [ ] **Step 5: Remove the shader's own sheen** (`sheen` in `weave`): the relief has its light in it. Ripple, breath and candle stay.
- [ ] **Step 6: Run `TileCacheTests` and `ClothLightTests`.** Expected: PASS. Old tile tests that meant the flat picture now wait for `onArrival` or check the flat one by name. None is deleted.
- [ ] **Step 7: Look at it** in the simulator: open a finished tapestry in the Gallery, flick from end to end, turn the device, change the light.
- [ ] **Step 8: Commit.** `Finished cloth has raised thread, and holds only what is near`

### Task 4: The growing edge

**Files:** Modify `ClothViewState.swift`, `SessionModel.swift`, `ClothView.swift`, `TileCache.swift`. Test: `SpindleTests/SessionModelTests.swift`, `SpindleTests/TileCacheTests.swift`

**Interfaces — Consumes:** `Relief.reach`, Task 3's cache. **Produces:** `ClothViewState.ahead: Cloth?`, the same cloth woven up to `Relief.reach` picks further. It is for drawing only. Nil means `cloth` is all there is.

- [ ] **Step 1: Write the failing tests.**

```swift
// SessionModelTests
func testLooksAheadWithoutWeavingAhead() // after some steps: ahead.endPick == cloth.endPick + 20, every pick they share is equal, and what onSave is given has cloth.endPick picks
func testLooksPastTheEndOfTheStory()     // ahead's picks, taken when a story's last pick is woven, equal those the loom goes on to weave after it
func testTurningLooksAheadTheNewWay()    // after a turn: ahead.across == cloth.across
// TileCacheTests
func testWovenPickByPickIsTheSameAsWovenAtOnce() // partialImage for endPick 1...64 in turn, then the whole tile: equal to Relief.image of that tile, byte for byte
func testTakingUpAClothDoesNotDrawItAllAtOnce()  // the first partialImage(endPick: 60): returns at once, isRelief false; relief after onArrival
```

- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement `ahead`** in `SessionModel`: copy `weaver`, set the copy's `maxPicks` to nil, call `carryOnEndlessly()` on it, `tick()` it `Relief.reach` times. Without `carryOnEndlessly()` the copy would stop at the story's end, and the last 20 picks would change when the loom goes on. Do it again only when `weaver.cloth.endPick` or the layout changes, never once a frame.
- [ ] **Step 4: Implement the tile on the loom.** `ClothView` gives the cache `state.ahead ?? state.cloth`, and goes on deciding by `woven` what is shown. Up to 4 new picks are drawn at once on the main thread; more come from the background, with the flat tile until then.
- [ ] **Step 5: Implement the arriving pick.** Ask for the partial tile up to `woven + 1`, draw it clipped to `woven`, then its last pick alone at opacity `fraction`. This takes the place of the flat rectangles. With Reduce Motion `fraction` is 0, as now.
- [ ] **Step 6: Run both classes.** Expected: PASS. Then watch two minutes of a story in the simulator, in both layouts and by firelight: no jump where one tile ends and the next begins.
- [ ] **Step 7: Commit.** `The loom lays raised thread, pick by pick`

### Task 5: On the owner's phone. Stop here for the result.

**Files:** Create `SpindleTests/ReliefTimingTests.swift`. Modify `docs/device-checklist.md`, `checklist/index.html`

- [ ] **Step 1: Write `ReliefTimingTests`.** It prints the median of 20 for one 64-pick tile and for one added pick, at the device's own size in both layouts, and the app's highest `phys_footprint` after scrolling a 2,584-pick cloth from end to end. It is skipped on a simulator.
- [ ] **Step 2: Run it in Release on the connected phone** (`-configuration Release ENABLE_TESTABILITY=YES`, signing from `Config/Local.xcconfig`). Aims: a tile in 150 ms or less, an added pick in 8 ms or less, and a footprint no more than 80 MB above the same run on `origin/main`.
- [ ] **Step 3: Put the branch on the phone** with `scripts/phone.sh`. Add these to the checklist page, newest section first, with ids `relief-look`, `relief-edge`, `relief-fire`, `relief-flick`, `relief-warm`: the look in hand; the growing edge; firelight and the candle behind raised thread; a fast flick from end to end; warmth and battery after a whole story. Same words in `docs/device-checklist.md`.
- [ ] **Step 4: Commit, and stop.** `Measure the relief on a phone`. Give the owner the numbers. If an aim is missed, do not go on: bring the numbers and a proposal to draw tiles on the GPU, which changes mostly `ReliefPainter`, but also needs a small tolerance in the tests that compare pictures byte for byte, and a way to draw cloth woven while the app was off screen, where iOS allows no GPU work. If all are met, go on once the owner has looked.

### Task 6: Gallery pictures, made only when seen

**Files:** Create `Spindle/Store/GalleryPictures.swift`. Modify `GalleryView.swift`, `GalleryDetailView.swift`, `RootView.swift`. Test: `SpindleTests/GalleryPicturesTests.swift`

**Interfaces — Consumes:** `Relief.image(picks:cloth:)`, `GalleryLayout.shown`. **Produces:**

```swift
actor GalleryPictures {
    struct Key: Hashable, Sendable { let id: UUID; let layout: Layout; let picks: Int; let pixelWidth: Int }
    static let version = 1   // put up by one whenever the relief's look changes
    init(folder: URL = /* Caches/GalleryPictures */, memory: Int = 40 << 20,
         make: @escaping @Sendable (Cloth, Key, UInt64, Palette) -> CGImage?)
    /// From memory, or the folder, or made now. Nil if cancelled or unreadable.
    func picture(for key: Key, seed: UInt64, palette: Palette, cloth: @Sendable () throws -> Cloth) async -> CGImage?
    func forget(_ id: UUID)
}
```

`picks` is how many the cell shows or the cloth has, whichever is fewer. `pixelWidth` is the cell's width in pixels.

- [ ] **Step 1: Write the failing tests**, with a `make` that counts its calls.

```swift
func testAPictureIsMadeOnceAndThenRead()           // twice from one store, then from a new one on the same folder: made once
func testAPictureIsMadeAgainWhenMoreIsWoven()      // picks 152, then 384: made twice, and the older file is gone
func testAPictureNobodyWaitsForIsNotMade()         // 20 asked for, all but the first cancelled: made fewer than 4 times
func testAClearedFolderIsMadeAgain()               // remove the folder between two new stores: a picture comes back
func testForgettingRemovesTheFile()
func testAHalfWrittenFileIsMadeAgain()             // put 10 bytes at the key's file: a picture still comes back
func testHoldsNoMoreThanItsMemory()                // the NSCache's totalCostLimit is 40 << 20 and each cost is bytesPerRow * height
```

- [ ] **Step 2: Run `GalleryPicturesTests`.** Expected: does not build.
- [ ] **Step 3: Implement.** `NSCache` in front, then a file, then `make`. At most two made at once, with `Task.isCancelled` looked at before reading the cloth and before drawing. JPEG at quality 0.85, written atomically, named `<id>-<layout>-<picks>-<pixelWidth>-v<version>.jpg`. Read with `CGImageSourceCreateThumbnailAtIndex` and `kCGImageSourceShouldCacheImmediately`, so decoding is done here and not on the main thread. Nothing is added to `SavedTapestry`.
- [ ] **Step 4: Make cells load themselves.** Remove `pictures` and `readPictures()` from `GalleryView`. The rows stay in the `LazyVStack`. Each cell shows its flat `thumbnail`, read when the cell appears, and takes up the relief in `.task(id: key)`, which SwiftUI cancels when the cell leaves; the relief fades in over 0.2 s. The cell lets its pictures go when it disappears. Cloths whose thumbnail has no readable header are still left out, by a check that decodes nothing (`CGImageSourceCopyPropertiesAtIndex`).
- [ ] **Step 5: Make `GalleryItem.picture` computed** from `saved.thumbnail`. `GalleryDetailView` uses it only for the share preview, and `RootView.show` only to see that it can be read. `remove` also calls `forget`.
- [ ] **Step 6: Run `GalleryPicturesTests`, `GalleryLayoutTests`, `SavedTapestryTests`.** Expected: PASS.
- [ ] **Step 7: Measure.** In a simulator with 200 tapestries put in by a debug launch argument, scroll to the end and back. Memory in Xcode's gauge settles no more than 60 MB above an empty Gallery. Remove the argument. Write the number in the commit.
- [ ] **Step 8: Commit.** `Gallery pictures have raised thread, and only those on screen are held`

### Task 7: "Give a copy" as raised thread

**Files:** Modify `ClothPicture.swift`, `ClothImage.swift`, `GivenCloth.swift`. Test: `SpindleTests/GivenClothTests.swift`

**Interfaces — Consumes:** `Relief.draw`. `ClothPicture.make(cloth:layout:palette:firelight:)` gains `seed: UInt64`, from `GivenCloth.seed`. **Produces:** `ClothImage.jpeg(_ image: CGImage, quality: Double) -> Data?`

- [ ] **Step 1: Change `testThePictureIsTheClothThreadForThread`** to want the nearest palette colour at the middle of the thread, not the exact one, for 97% of threads sampled over every length. Add `testAGivenPictureIsAJPEGOfReasonableSize`: for the longest story of every pack, the data begins `FF D8` and is under 12 MB.
- [ ] **Step 2: Run `GivenClothTests`.** Expected: FAIL.
- [ ] **Step 3: Implement.** Draw each length into the picture's own context with `Relief.draw`, so nothing is held but that context and one band. The picture becomes a JPEG at 0.9, with `exportedContentType: .jpeg` and the ending `jpg`: raised thread makes a PNG many times larger. The `.tapestry` file does not change.
- [ ] **Step 4: Run `GivenClothTests`.** Expected: PASS. Share one picture of each tradition from the simulator and look at it.
- [ ] **Step 5: Commit.** `A picture given away shows raised thread`

### Task 8: Words, checks and the pull request

**Files:** Modify `CLAUDE.md`, `docs/device-checklist.md`, `checklist/index.html`, `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`

- [ ] **Step 1:** In the module map, `Spindle/Frieze/` also draws the relief, and `Spindle/Store/` also keeps Gallery pictures, which can always be made again. In the first design's renderer section, add one line pointing to this spec.
- [ ] **Step 2:** Add to the checklist page and `docs/device-checklist.md`: `relief-gallery` (cells fill in quickly and scrolling is smooth) and `relief-give` (a given picture looks right in Messages).
- [ ] **Step 3: Run `scripts/check all`.** Expected: `OK: all`, and no fingerprint changed.
- [ ] **Step 4: Commit.** `What raised thread changes, in words`. Then ask the owner before pushing and opening the pull request. It begins with what looks different, with before and after pictures.
