# Spindle

A native iOS app that tells old stories while a tapestry weaves itself in step with the words. Three traditions, ten stories each: Greek (black-figure pottery), Norse (an embroidered serpent) and Japanese (irezumi). Design: `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`. Plan: `docs/superpowers/plans/2026-12-14-mythic-loom.md`. Mockups: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft

Given one task from the plan, read this file, that task, and the Interfaces blocks of the tasks it consumes. Interfaces are contracts: changing one means updating every consumer and the plan in the same commit.

## How work reaches main

`docs/workflow.md` has the whole process; read it before your first commit. In short:

- Start from the latest `origin/main` on a branch of your own. Never commit or push to `main`: it changes only through a pull request whose checks are green.
- There are no staging or production branches. TestFlight is staging and the App Store is production, both built from a version tag on `main`.
- Merge with a merge commit, when the owner says so. Only after that yes, let GitHub do it when the checks pass: `gh pr merge <number> --merge --auto`.
- The owner's results, notes and decisions are on the checklist page. Read it at the start of work on the app, and answer there.
- `scripts/phone.sh` puts the current commit on the owner's phone (from the owner's Mac only).
- If the process changes, change `docs/workflow.md` in the same pull request. What future sessions need to know belongs in this repository, not in one session's memory.

## Module map

| Path | What lives there |
|---|---|
| `LoomKit/Sources/LoomKit/` | Weaving logic: seed + style + story scenes -> cloth. Staging, weaver, and what a pack is. Foundation only, and no tradition by name. |
| `Packs/Greek/`, `Packs/Norse/`, `Packs/Japanese/` | One tradition each: style, cast and figures (`Sources/`), story scripts (`Stories/*.story`), motif charts (`Motifs/*.motif`), hidden details (`Details/*.detail`), recordings and their credits (`Narration/`). |
| `Packs/Registry/` | The list of traditions in the app. |
| `Packs/Checks/` | Rules every registered pack is tested against. |
| `Packs/Tools/` | `loom-preview`, a developer tool: renders figures, cast, scenes and whole stories to a picture. |
| `Spindle/Frieze/` | Drawing the cloth as raised thread (`Relief`), its candlelight and its breath. The only place that knows about `Canvas`, tiles or the shader. `loom-preview` draws the same cloth flat. |
| `Spindle/Theme/` | Colours, the typeface, brushed shapes, buttons, icons, transitions. |
| `Spindle/Audio/` | Narration players, audio session, generated music. |
| `Spindle/Haptics/` | Core Haptics. |
| `Spindle/Session/` | The session model that ties narration to weaving; sleep timer. |
| `Spindle/Screens/` | Home, session, controls, gallery, settings. |
| `Spindle/Store/` | SwiftData model for saved tapestries, the file a tapestry is given away in, and the Gallery's pictures, which can always be made again. Raise `GalleryPictures.version` when the relief's look changes. |
| `TapestryThumbnail/`, `TapestryPreview/` | Quick Look extensions: a given `.tapestry` file's picture in Messages, Mail and Files, and what opens when it is tapped there. Both build a few files of the app (`GiftPictures.swift` and what it draws with), named in `project.yml`. |
| `SpindleTests/` | App unit tests. |
| `scripts/` | Developer-side tools: checks, installing on a phone, motif export, narration. Not shipped. |
| `docs/contributing/` | One guide for each kind of contribution, and one for forks. |
| `checklist/` | The page the owner ticks. Published as an artifact; see `docs/workflow.md`. |

`project.yml` picks up the app's sources by folder; adding a file never needs an edit to it. The two Quick Look extensions are the exception: they name each file of the app they build, so a new file those files need is added there too. They take the app's version and build from the same settings, as Apple requires.

## Rules

- Apple frameworks only at runtime. No third-party Swift packages.
- `LoomKit` and the app never name a tradition: the app takes its packs from `Packs.all()`. A saved tapestry remembers the story's own id and its style's id, so neither may change.
- A story, a recording or a hidden detail adds its own files and edits no other. A tradition edits nothing outside its folder but `Packs/Package.swift` and `Packs/Registry/Packs.swift`.
- `LoomKit` imports only `Foundation`. It never reads the clock or the system random generator: weaving is a pure function of (seed, style, cues).
- iOS 18.0 minimum, iPhone and iPad, both orientations, dark only. Swift language mode 5.
- No network use, accounts, analytics or purchases in the app.
- The cloth is woven in registers, hanging by default (240 threads across, 152 picks a scene) or as a frieze (178 across, 236 picks a scene). A scene panel is 224 by 128 threads. Palette: Clay `#C2622D`, Glaze `#1B1410`, Slip `#EAD9B5`, Added red `#7B2A22`, Kiln `#120D0A`, Parchment `#CDB68C`.
- All text is IM Fell DW Pica, sized through Dynamic Type. Small print is `Theme.faint`, never a shade of its own. No text on the tapestry.
- The app looks the same in every tradition. A tradition shows in its cloth, its music, its voices and a strip of its border on Home.
- No stock system chrome: no navigation bars, sheets, pill buttons, sliders or SF Symbols. The one exception is Apple's share sheet, opened only from "Give a copy" in the Gallery. Controls are real SwiftUI controls with custom styles, 44 pt targets and VoiceOver labels.
- Touch never changes what is woven and never pauses or seeks narration. No rewards, scores or prompts: the app never mentions a hidden detail.
- Reduce Motion: no ripple, no breath, a steady light; the weave arrives in whole columns.
- `ThreadColor` raw values and the `Cloth` encoding are stored on users' devices, and so are `.tapestry` files people have given each other. Never change them incompatibly.
- Recorded fingerprints never change, unless the pull request is about how Greek looks and says so. Something new has none yet, and that is no failure.
- The coverage floor in `Packs/coverage-floor.txt` may go up and never down.
- Every recording has credits that say who speaks and whether the voice was generated. It is AAC, mono, at most 12 MB, with one timing for each word. If a story's words change, its recording is removed or made again in the same pull request.
- A change to one of these rules starts as an issue and needs the owner's yes before any work.
- Never commit an API key.
- Write the failing test first. Commit after each task.

## Verifying

1. `scripts/check content` for a story, a recording, a hidden detail or a tradition, and `scripts/check engine` for anything the loom weaves with. They run `swift test --package-path Packs`, and the second also `swift test --package-path LoomKit` (Linux and macOS). The tests of `Packs` hold the fingerprints: if one changes, every cloth would weave differently.
   To judge drawings by eye: `swift run --package-path Packs loom-preview story theseus hanging out.png --scale 2` (also `story loom` for the endless loom, `figures`, `cast`, `scene "<spec>"`, `nights <story>` for six nights side by side, `hidden <id>`; `--pack <id>`, `--firelight`, `--seed N`).
2. CI on every pull request: the package tests on Linux, then, if the change can affect the app, its build and tests on a Mac. `scripts/check all` runs the same on the owner's Mac; `content`, `engine` and `app` run less. App code is not done until these are green. Reading results, and what to do when GitHub has no Mac free: `docs/workflow.md`.
3. Anything only a device can show (look, feel, haptics, locked-screen audio, battery) goes in `docs/device-checklist.md` for the owner to check, and on the checklist page linked at its top. Say plainly that it is unverified.
4. Whenever the owner has to do, test or confirm something, in development as well as testing, put it on a shared page that both of you can tick and write notes on, not in a list in chat.

## Lanes

A pull request keeps to one lane, and follows that lane's guide from top to bottom. `CONTRIBUTING.md` has what is and is not accepted.

| Lane | Owns | Guide | Must pass |
|---|---|---|---|
| Story | One file in `Packs/<Folder>/Stories/` | `docs/contributing/story.md` | `scripts/check content` |
| Recording | Three files in `Packs/<Folder>/Narration/` | `docs/contributing/narration.md` | `scripts/check content` |
| Hidden detail | One file in `Packs/<Folder>/Details/` | `docs/contributing/detail.md` | `scripts/check content` |
| Tradition | Its own folder in `Packs/`, and its lines in `Packs/Package.swift` and `Packs/Registry/Packs.swift` | `docs/contributing/tradition.md` | `scripts/check content` |
| App | Everything else: `LoomKit/`, `Spindle/`, `SpindleTests/`, `Packs/Checks/`, `Packs/Tools/`, `scripts/`, CI | `docs/contributing/app.md` | `scripts/check app` |
