# Ted

Ted tells Greek myths aloud while a tapestry weaves itself on screen in step with the words. It is a native iOS app for winding down: something calm to look at while you listen.

## Open it in Xcode

The Xcode project is generated from `project.yml`.

```sh
brew install xcodegen
xcodegen generate
open Ted.xcodeproj
```

Then pick your team under Signing & Capabilities for the Ted target, and run on a device or simulator. iOS 18 or later.

## Tests

The weaving logic is a Swift package with no UI dependencies, so its tests run anywhere Swift does, including Linux:

```sh
swift test --package-path LoomKit
```

The app's own tests run in Xcode (Product > Test) or in CI, which builds the app and runs every test on each push.

To look at what the loom weaves without a device, render it to a picture:

```sh
swift run --package-path LoomKit loom-preview story theseus hanging out.ppm --scale 2
swift run --package-path LoomKit loom-preview cast cast.ppm
```

Add `--firelight` for the night palette and `--seed N` for a different weaving of the same story.

## Stories and narration

The five retellings are plain text in `LoomKit/Sources/LoomKit/Resources/Stories/`. Marks in double square brackets stage the scenes, set the mood, direct the voice and say which narrator speaks; everything else is read aloud. Edit the prose freely: the tests in `BundledStoriesTests` say if a story has grown too long or a scene names someone the loom cannot draw.

Recorded narration lives in `Ted/Resources/Narration/` as `<id>.m4a` with `<id>.timings.json` beside it. A story without a recording is read by the device's own voice. `scripts/README.md` says how recordings are made.

## Trying it on a device

`docs/device-checklist.md` lists everything that only real hardware can show. None of it has been checked yet.

## Where things are

- `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`: the design.
- `docs/superpowers/plans/2026-12-14-mythic-loom.md`: the build plan.
- `docs/superpowers/mockups/`: the generator for the mockups and the first motif drawings. The mockups themselves: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft
- `CLAUDE.md`: what an agent needs to know before changing code.
