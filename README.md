# Spindle

Spindle tells Greek, Norse and Japanese stories aloud while a tapestry weaves itself on screen in step with the words. It is a native iOS app for winding down: something calm to look at while you listen.

The project is open to build on. You can add a story, a recording, a small hidden detail, a whole tradition with its own look, or a change to the app: start with [CONTRIBUTING.md](CONTRIBUTING.md). To make a version of your own, read [docs/contributing/forking.md](docs/contributing/forking.md).

## Open it in Xcode

The Xcode project is generated from `project.yml`.

```sh
brew install xcodegen
xcodegen generate
open Spindle.xcodeproj
```

The simulator needs nothing more. To run on a device, set your signing details once:

```sh
cp Config/Local.xcconfig.example Config/Local.xcconfig
```

Put your own bundle identifier prefix and Apple team ID in `Config/Local.xcconfig`, then run `xcodegen generate` again. Git ignores that file, so your details stay on your machine and survive regenerating the project. iOS 18 or later.

## Tests

The weaving logic and the stories are Swift packages with no UI dependencies, so their tests run anywhere Swift does, including Linux:

```sh
swift test --package-path LoomKit   # the loom
swift test --package-path Packs     # the traditions: stories, figures, recordings
```

The app's own tests run in Xcode (Product > Test) or in CI, which runs on every pull request. `scripts/check all` runs everything on your own Mac; `scripts/check content` is enough for a story, a hidden detail or a recording, and works on Linux.

To look at what the loom weaves without a device, render it to a picture:

```sh
swift run --package-path Packs loom-preview story theseus hanging out.png --scale 2
swift run --package-path Packs loom-preview cast cast.png
```

Add `--firelight` for the night palette and `--seed N` for a different weaving of the same story.

## Stories and narration

There are ten retellings in each tradition, as plain text in `Packs/<Folder>/Stories/`. Marks in double square brackets stage the scenes, set the mood, direct the voice and say which narrator speaks; everything else is read aloud. To add one, put its file in the folder: [docs/contributing/story.md](docs/contributing/story.md) has the format and the rules, and the tests in `Packs/Checks/` say if a story is too long or a scene names someone the loom cannot draw. If the prose of a recorded story changes, its recording no longer fits and must be made again.

No two nights weave the same cloth: each has its own borders, dress, company and weaver's mark. Now and then one has something hidden in it, from `Packs/<Folder>/Details/`. Each is one small text file, and [docs/contributing/detail.md](docs/contributing/detail.md) says how to add one.

Recorded narration lives in `Packs/<Folder>/Narration/` as `<id>.m4a` with `<id>.timings.json` and `<id>.credits.json` beside it. A story without a recording is read by the device's own voice. [docs/contributing/narration.md](docs/contributing/narration.md) says how to add one, and `scripts/README.md` describes the tools.

## Licences

The code is under the MIT licence (`LICENSE`). Stories, charts, hidden details, pictures and contributed recordings are under CC BY 4.0 (`LICENSE-CONTENT`). The owner's own recordings are all rights reserved: their credits files say `reserved`, and the `NOTICE.md` in each `Narration/` folder has the terms.

## Trying it on a device

`scripts/phone.sh` builds the app, installs it on a connected iPhone or iPad and opens it. `docs/device-checklist.md` lists everything that only real hardware can show, and links to the page where results are kept.

## Where things are

- `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`: the design.
- `docs/superpowers/plans/2026-12-14-mythic-loom.md`: the build plan.
- `docs/superpowers/mockups/`: the generator for the mockups and the first motif drawings. The mockups themselves: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft
- `docs/workflow.md`: how work gets from a branch to `main`, TestFlight and the App Store.
- `CONTRIBUTING.md` and `docs/contributing/`: how to add to Spindle, or fork it.
- `CLAUDE.md`: what an agent needs to know before changing code.
