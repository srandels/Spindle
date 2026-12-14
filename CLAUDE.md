# Ted

A native iOS app that narrates Greek myths while a black-figure tapestry weaves itself in step with the words. Design: `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`. Plan: `docs/superpowers/plans/2026-12-14-mythic-loom.md`. Mockups: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft

Given one task from the plan, read this file, that task, and the Interfaces blocks of the tasks it consumes. Interfaces are contracts: changing one means updating every consumer and the plan in the same commit.

## Module map

| Path | What lives there |
|---|---|
| `LoomKit/Sources/LoomKit/` | Weaving logic: seed + style + word-indexed cues -> thread grid. Foundation only. |
| `LoomKit/Sources/LoomKit/Resources/` | Motif charts (`Motifs/*.motif`) and story scripts (`Stories/*.story`). |
| `Ted/Frieze/` | Drawing the frieze. The only place that knows about `Canvas`, tiles or the shader. |
| `Ted/Theme/` | Colours, the typeface, brushed shapes, buttons, icons, transitions. |
| `Ted/Audio/` | Narration players, audio session, generated music. |
| `Ted/Haptics/` | Core Haptics. |
| `Ted/Session/` | The session model that ties narration to weaving; sleep timer. |
| `Ted/Screens/` | Home, session, controls, gallery. |
| `Ted/Store/` | SwiftData model for saved tapestries. |
| `TedTests/` | App unit tests. |
| `scripts/` | Developer-side tools (motif export, narration generation). Not shipped. |

`project.yml` picks up sources by folder; adding a file never needs an edit to it.

## Rules

- Apple frameworks only at runtime. No third-party Swift packages.
- `LoomKit` imports only `Foundation`. It never reads the clock or the system random generator: weaving is a pure function of (seed, style, cues).
- iOS 18.0 minimum, iPhone and iPad, both orientations, dark only. Swift language mode 5.
- No network use, accounts, analytics or purchases in the app.
- Frieze height is 130 threads. Palette: Clay `#C2622D`, Glaze `#1B1410`, Slip `#EAD9B5`, Added red `#7B2A22`, Kiln `#120D0A`, Parchment `#CDB68C`.
- All text is IM Fell DW Pica, sized through Dynamic Type. No text on the tapestry.
- No stock system chrome: no navigation bars, sheets, pill buttons, sliders or SF Symbols. Controls are real SwiftUI controls with custom styles, 44 pt targets and VoiceOver labels.
- Touch never changes what is woven and never pauses or seeks narration. No rewards, scores or prompts.
- Reduce Motion: no ripple; the weave arrives in whole columns.
- `ThreadColor` raw values and the `Frieze` encoding are stored on users' devices. Never change them incompatibly.
- Never commit an API key.
- Write the failing test first. Commit after each task.

## Verifying

1. `swift test --package-path LoomKit` (works on Linux and macOS).
2. CI on every push: job `loomkit` runs the package tests; job `app` generates the project, builds for the simulator and runs `TedTests`. Read it with:
   - `gh api "repos/magiama9/Ted/actions/runs?branch=<branch>&per_page=5"`
   - `gh api repos/magiama9/Ted/actions/runs/<id>/jobs`
   - `gh api repos/magiama9/Ted/actions/jobs/<job_id>/logs`
   App code is not done until its CI run is green.
3. Anything only a device can show (look, feel, haptics, locked-screen audio, battery) goes in `docs/device-checklist.md` for the owner to check. Say plainly that it is unverified.

## Lanes

Each lane owns its folders; lanes can run side by side once their prerequisite is done.

| Lane | Plan tasks | Owns |
|---|---|---|
| Weaving | 2-7 | `LoomKit/Sources/LoomKit/` except `Melody.swift` |
| Drawing | 8-9 | `Ted/Frieze/` |
| Chrome | 10 | `Ted/Theme/` except `Theme.swift`, `Ted/Resources/Fonts/` |
| Sound | 11-13 | `Ted/Audio/`, `Ted/Haptics/`, `Melody.swift` |
| Stories | 17-18 | `Resources/Stories/`, `Ted/Resources/Narration/`, `scripts/` |
| Assembly | 14-16, 19 | `Ted/Session/`, `Ted/Screens/`, `Ted/Store/` |
