# Spindle

A native iOS app that narrates Greek myths while a black-figure tapestry weaves itself in step with the words. Design: `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`. Plan: `docs/superpowers/plans/2026-12-14-mythic-loom.md`. Mockups: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft

Given one task from the plan, read this file, that task, and the Interfaces blocks of the tasks it consumes. Interfaces are contracts: changing one means updating every consumer and the plan in the same commit.

## Module map

| Path | What lives there |
|---|---|
| `LoomKit/Sources/LoomKit/` | Weaving logic: seed + style + story scenes -> cloth. Figures, cast, staging, weaver. Foundation only. |
| `LoomKit/Sources/loom-preview/` | Developer tool: renders figures, cast, scenes and whole stories to a picture. |
| `LoomKit/Sources/LoomKit/Resources/` | Motif charts (`Motifs/*.motif`) and story scripts (`Stories/*.story`). |
| `Spindle/Frieze/` | Drawing the frieze. The only place that knows about `Canvas`, tiles or the shader. |
| `Spindle/Theme/` | Colours, the typeface, brushed shapes, buttons, icons, transitions. |
| `Spindle/Audio/` | Narration players, audio session, generated music. |
| `Spindle/Haptics/` | Core Haptics. |
| `Spindle/Session/` | The session model that ties narration to weaving; sleep timer. |
| `Spindle/Screens/` | Home, session, controls, gallery. |
| `Spindle/Store/` | SwiftData model for saved tapestries. |
| `SpindleTests/` | App unit tests. |
| `scripts/` | Developer-side tools (motif export, narration generation). Not shipped. |

`project.yml` picks up sources by folder; adding a file never needs an edit to it.

## Rules

- Apple frameworks only at runtime. No third-party Swift packages.
- `LoomKit` imports only `Foundation`. It never reads the clock or the system random generator: weaving is a pure function of (seed, style, cues).
- iOS 18.0 minimum, iPhone and iPad, both orientations, dark only. Swift language mode 5.
- No network use, accounts, analytics or purchases in the app.
- The cloth is woven in registers, hanging by default (240 threads across, 152 picks a scene) or as a frieze (178 across, 236 picks a scene). A scene panel is 224 by 128 threads. Palette: Clay `#C2622D`, Glaze `#1B1410`, Slip `#EAD9B5`, Added red `#7B2A22`, Kiln `#120D0A`, Parchment `#CDB68C`.
- All text is IM Fell DW Pica, sized through Dynamic Type. No text on the tapestry.
- No stock system chrome: no navigation bars, sheets, pill buttons, sliders or SF Symbols. Controls are real SwiftUI controls with custom styles, 44 pt targets and VoiceOver labels.
- Touch never changes what is woven and never pauses or seeks narration. No rewards, scores or prompts.
- Reduce Motion: no ripple; the weave arrives in whole columns.
- `ThreadColor` raw values and the `Cloth` encoding are stored on users' devices. Never change them incompatibly.
- Never commit an API key.
- Write the failing test first. Commit after each task.

## Verifying

1. `swift test --package-path LoomKit` (works on Linux and macOS).
   To judge drawings by eye: `swift run --package-path LoomKit loom-preview story theseus hanging out.ppm --scale 2` (also `story loom` for the endless loom, `figures`, `cast`, `scene "<spec>"`; `--firelight`, `--seed N`).
2. CI on every push: job `loomkit` runs the package tests; job `app` generates the project, builds for the simulator and runs `SpindleTests`. Read it with:
   - `gh api "repos/magiama9/Spindle/actions/runs?branch=<branch>&per_page=5"`
   - `gh api repos/magiama9/Spindle/actions/runs/<id>/jobs`
   - `gh api repos/magiama9/Spindle/actions/jobs/<job_id>/logs`
   App code is not done until its CI run is green.
3. Anything only a device can show (look, feel, haptics, locked-screen audio, battery) goes in `docs/device-checklist.md` for the owner to check, and on the checklist page linked at its top. Say plainly that it is unverified.
4. Whenever the owner has to do, test or confirm something, in development as well as testing, put it on a shared page that both of you can tick and write notes on, not in a list in chat.

## Lanes

Each lane owns its folders; lanes can run side by side once their prerequisite is done.

| Lane | Plan tasks | Owns |
|---|---|---|
| Weaving | 2-10 | `LoomKit/Sources/LoomKit/` except `Melody.swift`, `LoomKit/Sources/loom-preview/` |
| Drawing | 11-12 | `Spindle/Frieze/` |
| Chrome | 13 | `Spindle/Theme/` except `Theme.swift`, `Spindle/Resources/Fonts/` |
| Sound | 14-16 | `Spindle/Audio/`, `Spindle/Haptics/`, `Melody.swift` |
| Stories | 20-21 | `Resources/Stories/`, `Spindle/Resources/Narration/`, `scripts/` |
| Assembly | 17-19, 22-23 | `Spindle/Session/`, `Spindle/Screens/`, `Spindle/Store/` |
