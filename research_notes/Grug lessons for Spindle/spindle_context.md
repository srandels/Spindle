# Spindle context (the app the lessons are for) — copied from the repo, not web research

## CLAUDE.md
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
   - `gh api "repos/srandels/Spindle/actions/runs?branch=<branch>&per_page=5"`
   - `gh api repos/srandels/Spindle/actions/runs/<id>/jobs`
   - `gh api repos/srandels/Spindle/actions/jobs/<job_id>/logs`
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

## README.md
# Spindle

Spindle tells Greek myths aloud while a tapestry weaves itself on screen in step with the words. It is a native iOS app for winding down: something calm to look at while you listen.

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

The eight retellings are plain text in `LoomKit/Sources/LoomKit/Resources/Stories/`. Marks in double square brackets stage the scenes, set the mood, direct the voice and say which narrator speaks; everything else is read aloud. Edit the prose freely: the tests in `BundledStoriesTests` say if a story has grown too long or a scene names someone the loom cannot draw.

Recorded narration lives in `Spindle/Resources/Narration/` as `<id>.m4a` with `<id>.timings.json` beside it. A story without a recording is read by the device's own voice. `scripts/README.md` says how recordings are made.

## Trying it on a device

`docs/device-checklist.md` lists everything that only real hardware can show. None of it has been checked yet.

## Where things are

- `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`: the design.
- `docs/superpowers/plans/2026-12-14-mythic-loom.md`: the build plan.
- `docs/superpowers/mockups/`: the generator for the mockups and the first motif drawings. The mockups themselves: https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft
- `CLAUDE.md`: what an agent needs to know before changing code.

## Design spec
# Spindle: a self-weaving tapestry for Greek myths (design)

Date: 2026-12-14. "Spindle" is the repository name and the working title; the
shipping name is undecided.

Items marked **(decided)** were chosen by the product owner in conversation.
Items marked **(call)** were proposed by the designer and not objected to, or
settled by the designer; they can be changed without reopening the design.

## Revision 2: what changed after the mockup review

Eight fresh reviewers and a second session reviewed the mockups. The product
owner then decided the three points marked **(decided)** below. **Where this
section disagrees with anything later in the document, this section wins.**
The later sections still describe the look, the palette, the sound, the
session behaviour and the build approach, and those stand.

What the review found: the look is distinctive (six of eight gave it 4 of 5)
but not yet handcrafted (nobody above 3). All eight disbelieved "no two are
woven the same": two weavings of one myth looked like the same stamps
shuffled. Seven of eight read the motifs as icons, and six asked for people.
Seven of eight read it as pixel art, not cloth. All who were asked wanted it
upright. It is too bright and too busy for bed. Five of eight said the
narrator decides whether they stay.

### The cloth hangs and is woven downward (decided: vertical is the default)

- In portrait the cloth hangs from the top of the screen and grows downward,
  row by row, as on the warp-weighted loom of ancient Greece. Loose warp
  threads hang below the growing edge, gathered and weighted near the bottom
  of the screen. This is the default and the layout the app is designed
  around.
- A tall cloth is composed as stacked **registers**, as on the body of a
  vase: one scene per register, read top to bottom, with a patterned border
  between registers and a narrow selvedge down each side.
- The sideways frieze remains as the option. A session started with the
  device in landscape weaves one long register sideways, with the meander
  above and the rays below, as in the first mockups. A cloth keeps the
  layout it started with if the device is turned mid-session.
- The weaving logic treats direction and layout as parameters. A cloth is a
  grid with a fixed number of threads **across** and a growing number of
  **picks** (one pass of the weft). Nothing in it assumes which way is up.
- Home and Gallery work in both orientations, so nothing forces a rotation.

### Scenes with figures, not stamps (decided: staged figures, and many more drawings)

- The unit the loom weaves is a **scene**: figures in profile, standing on a
  ground line, overlapping and acting on each other, with the objects they
  hold or stand beside. Black-figure people are faceless silhouettes, so
  they are still symbols; this keeps the "symbolic, not illustrative" choice
  and replaces "objects only" with "figures with objects".
- Figures are drawn as shapes (limbs, torsos, garments, heads) posed from a
  small vocabulary (stand, stride, reach, grapple, kneel, sit, carry, fall)
  and turned into threads at weave time. Each weaving varies the staging:
  who stands where, how large, the exact gesture, what overlaps, and what
  breaks into the border. This is where "no two are woven the same" becomes
  visible.
- Black-figure conventions are followed: men in glaze; women's skin in slip;
  garment bands, beards and details in added red; details incised as single
  slip threads.
- The cast is broad from the start **(decided: "a lot more drawings and
  figures")**: people (hero, youth, maiden, king, queen, old woman, sailor,
  weaver), gods (Athena with helmet, spear and shield; Zeus or Hades with
  beard and sceptre; Demeter veiled; Hermes with hat and staff; Persephone;
  Dionysus), monsters and animals (the Minotaur with a bull's head, bull,
  horse and chariot, owl, spider, dolphin, birds, snake, the three-headed
  dog, deer), and set pieces and objects (ship, labyrinth, warp-weighted
  loom, tapestry on the loom, tree, column and temple, throne, gate, rock
  and mountain, waves, sun, moon, stars, pomegranate tree, wheat field,
  flowers, torch, sword, spear, shield, thread, crown, spindle, basket).
  Theseus is staged and judged first; the other two myths follow.
- The fourteen charts from the first mockups stay as small ornaments that
  fill the ground and the borders.
- One continuous slip thread runs through the whole cloth, from scene to
  scene, passing through the hand of any figure who holds it.
- **One kept mistake.** Each tapestry has one wrong-coloured thread, placed
  by the seed, as a hand weaver leaves one.
- Threads are finer: 240 across in portrait (about 1.6 pt on an iPhone), so
  outlines stop stair-stepping.
- A story's script marks each scene and who is in it. The loom weaves a
  scene over exactly the words of its passage, so each register finishes as
  its part of the story does. Each woven scene remembers the words that wove
  it, so that touching a figure to hear its line is possible later.

### The shuttle

Each new pick arrives as a pass across the cloth, alternating direction from
one pick to the next, with a beat after it. The growing edge is straight, as
cloth is; the ragged edge of the first mockups is dropped.

### By firelight (night rendering)

- The cloth has two renderings of the same threads. **By daylight** is
  black-figure: glaze figures on clay. **By firelight** is red-figure: dim
  clay figures on a black ground, much darker overall. Red-figure is the
  other great Attic style, so the night mode is as true to the source as the
  day mode.
- Firelight is the default from seven in the evening to seven in the
  morning; daylight otherwise. One control in the session overlay switches
  between them.
- By firelight, the ripple, the glow and the haptics are off. Dragging to
  look back still works.
- Dimming after the story ends and the sleep timer apply to both.

### The telling

- The narration is fixed for each myth: a hand-written retelling read by a
  generated ElevenLabs voice **(decided: keep ElevenLabs)**. Only the cloth
  changes from night to night.
- The app says so. Each myth names its sources, and Home carries a plain
  line saying the stories are read by a synthetic voice and that the words
  are the same each night while the cloth never is.

### Controls and copy

- Home's title is "Tonight's myth".
- Numbers in the interface are spelled out ("eleven minutes"), because the
  typeface's numerals read as letters at small sizes.
- The session overlay gains "Back thirty seconds". Going back never unweaves
  the cloth; the loom waits for the story to catch up.
- Touch targets are at least 48 pt and the close and progress marks are
  drawn heavier.
- Gallery shows each finished tapestry whole, as a hanging cloth; opening
  one lets it be scrolled from top to bottom.

### Considered and not taken

- A hand weaver's build order, with each shape woven separately, slit joins
  and hatching: a large cost for the renderer, and weaving row by row
  downward already answers the objection that the sideways edge looked
  like a printer head.
- Replacing the painted controls and fired-clay ground because they are
  pottery, not cloth: one reviewer's view; the product owner approved them.
- More than three myths in the first version: a matter of writing more
  later, not of how it is built.

### Later: a telling that differs each night (saved idea, not in this version)

The product owner likes this and wants it kept for a later version. The
ancient sources disagree with each other: Ariadne is abandoned on Naxos, or
taken by Dionysus, or dies on Cyprus; the number of pomegranate seeds
Persephone eats varies. A myth would be written as a spine with a few
**variant passages** at the points where the sources part, each variant
hand-written and recorded ahead of time. The same seed that stages the cloth
chooses the variants, so the loom "tells it a little differently tonight"
with every word still written by hand and nothing generated on the fly.

What it needs when its time comes: a story format in which a passage can
have alternatives, each with its own scenes; narration recorded per passage
and stitched in order at playback, with timings per passage; and a Gallery
entry that records which variants were told. The scene-per-passage structure
adopted in this revision is the first step toward it, since a scene is
already tied to exactly the words that weave it.

### Stories told by two voices (added after the first three)

The stories have two narrators, a man and a woman. Theseus is his;
Persephone and Arachne are hers. Two more stories are told by both:
**Baucis and Philemon**, where the voices take turns scene by scene and
share the last lines, and **Echo and Narcissus**, where she tells Echo's
part, he tells Narcissus's, and she speaks each echo.

A story names who begins with `narrator: man` or `narrator: woman` in its
header and marks each change with `[[narrator: ...]]`. Only the recording
tools read this; the weaving does not. Each stretch by one voice is recorded
on its own and the stretches are joined.

If narrators are ever named in the app, they get names of our own, not the
voice library's.

### Lengths, tones and characters (added with three more stories)

Stories come in three lengths. A short one is about three and a half
minutes (500 to 700 words, 5 to 8 scenes), a standard one seven or eight
(1,200 to 1,500 words, 13 to 17 scenes), a long one about fourteen (2,400 to
2,800 words, 26 to 31 scenes). The short ones are **Theseus and the stone**
(his) and **Arion and the dolphin** (hers); the long one is **Psyche and
Eros** (hers).

Every story carries two quiet labels in its header. `tones:` takes one to
three of calm, fun, dramatic, tender, bittersweet, wondrous. `characters:`
lists the people in it by name, the one it is about first. The loom never
reads them and the app does not show them yet. They are there so that the
app can later offer "something calm" or "more with Theseus" without anyone
re-reading the stories: `Story.bundledIDs(tone:)`,
`Story.bundledIDs(featuring:)` and `Story.bundledCharacters()`.

## Intent

A native iOS app in which a Greek myth is told aloud while a tapestry weaves
itself on screen in step with the telling. The tapestry is "visual white
noise": something calm to rest the eyes on while listening, in the way an
audiobook listener wants something undemanding to look at.

It is used in two ways, by adults and by children **(decided)**:

- **Passive**: the device is propped up or lying nearby. Nobody touches it.
- **Held**: an adult or child holds the device. The tapestry responds gently
  to touch, which gives restless hands something to do and helps the listener
  stay with the story.

It is for winding down, often at bedtime, but not only for sleep and not only
for children.

## Goals

- Telling and weaving feel like one thing: the tapestry visibly follows the
  story, word by word.
- No two tellings weave the same tapestry, but a finished tapestry can be
  reproduced exactly later.
- It is calm. Nothing in the app asks the listener to do anything once a
  session has started.
- The whole app feels handcrafted, immersive and distinctive **(decided)**. This applies to every screen, not only the tapestry. See
  "Made by hand" under Visual design.
- It uses only Apple frameworks, with no third-party runtime dependencies
  **(decided: "as iOS native as possible")**.
- It works fully offline.

## Non-goals (first version)

- Guided meditations or breathing exercises **(decided: later version)**.
- Mythologies other than Greek **(decided: Greek first)**. The look must be
  swappable so Norse, Egyptian and others can be added later.
- Illustrative, shaded or realistic pictures. The tapestry is symbolic
  **(decided)**; see Revision 2 for figures in silhouette.
- Playing the user's own audio, or generating stories or voices on the fly.
- Accounts, sync, purchases, analytics, or any network use **(call)**.

## Anti-goals

These would make the app a failure even if it works:

- Rewards, streaks, scores, goals, or anything that turns listening into a
  task.
- Touch that can interrupt, pause or derail the story by accident.
- Bright, fast or attention-grabbing visuals. If the eye is pulled, it has
  failed as white noise.
- Music that audibly loops.
- Any prompt, dialog or call to action at the end of a story.

## What the listener sees and does

### Home

A short list of myths (three in the first version) and one entry for the
Endless Loom. A sleep-timer control and a way into the Gallery. Kept sparse
and dark **(call)**.

### A story session

1. The listener picks a myth. The screen becomes the tapestry, full screen.
2. Narration begins over quiet generated music.
3. The tapestry is a long horizontal frieze that weaves in thread by thread
   at a growing edge and scrolls slowly so the growing edge stays in view,
   like a frieze unrolling **(decided)**.

   ```
    ╔═╗╔═╗╔═╗╔═╗╔═╗╔═╗╔═╗╔═╗╔═╗╔═╗╔═╗╔═    meander border
    ─────────────────────────────────────
        ship        star         bull  ░░   motifs appear as named;
     ~~~~~~~~~   ~~~~~~~~    ~~~~~~~ ░░░░   the weave fills in at the
    ─────────────────────────────────░░░░   growing edge
    ∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿∿    wave border
   ```

4. The look is Greek black-figure pottery rendered as weaving **(decided)**:
   terracotta ground, black silhouettes, cream and a little ochre as accents.
   Patterned borders (meander, wave, palmette, and similar) run along the top
   and bottom. The middle band carries silhouette motifs.
5. Motifs appear as the story names them **(decided)**: when the narrator
   says "ship", a ship is woven at the growing edge within the next few
   seconds. Someone glancing at a finished tapestry could recognise the myth.
6. The mood of the passage changes the weave **(call)**: for example a storm
   tightens and darkens it, calm loosens and lightens it; the border pattern
   may change between sections of the story.
7. A single tap shows minimal controls (pause, close, sleep timer) that fade
   after a few seconds **(call)**.

### Touch (held mode)

Gentle response only **(decided)**:

- Threads ripple under a finger and settle.
- A motif that is touched glows faintly and settles.
- Dragging horizontally slides the frieze back to look at what has already
  been woven; on release it drifts back to the growing edge.
- Soft haptic ticks as a finger crosses threads **(decided)**.

Touch never changes what is woven, never pauses or seeks the narration, and
never triggers any reward. The passive mode is the same screen with nobody
touching it.

### When a story ends

**(call)** Narration stops. Music and weaving continue as the Endless Loom,
with the screen slowly dimming. Nothing asks the listener to do anything. If
a sleep timer is set, screen and sound fade out when it expires. The finished
story tapestry is saved to the Gallery at the moment the story ends.

### Endless Loom

**(decided)** A mode with no narration: generated ambient music and a
tapestry that weaves abstract bands and borders, with occasional motifs, for
as long as it is left running. Optional sleep timer.

### Gallery

**(call)** Finished story tapestries, each shown as a scrollable frieze with
the myth's name and the date. A tapestry is stored as the woven thread grid
itself (a compact grid of palette indices, well under a megabyte), together
with its story, seed, style and a thumbnail. Storing the grid means later
changes to motifs, styles or weaving rules never alter a saved tapestry. The
seed is what makes a weave repeatable in tests and during a session.

### Sleep timer

**(call)** Off, 15, 30, 45 or 60 minutes, or "end of story". On expiry the
screen and sound fade out over about a minute and the device is allowed to
sleep. While a session is running the device is kept awake.

## Content

- **Texts** **(call)**: fresh retellings written for listening, based on
  public-domain sources (for example Bulfinch, Andrew Lang, Hesiod and Ovid
  in old translations). Modern retellings are not copied. Tone suits children
  and adults at bedtime: violence is softened, endings are settled.
- **First three myths** **(call)**: Theseus and the thread of Ariadne;
  Persephone and the seasons; Arachne and Athena. Each about ten minutes
  when read aloud (roughly 1,200 to 1,500 words). All three have weaving or
  thread in them. The builder may substitute if a retelling does not work.
- **Narration** **(decided: AI voice; the rest is a call)**: generated ahead
  of time with a high-quality voice service that returns word or character
  timings (ElevenLabs; the product owner has an account), and shipped in the app as
  audio plus a timing file. Generating it needs an API key from the product
  owner; that step is a developer-side script, not part of the app.
- **Fallback narrator** **(call)**: if a story has no bundled audio, the app
  narrates it with Apple's built-in speech synthesiser, which reports the
  word being spoken. This keeps the whole app working before any narration
  has been generated. It is scaffolding, not something listeners are meant to hear in the shipped app.

## Visual design

Mockups and a visual spec sheet are on a design canvas:
https://claude.ai/artifact/5ZCPDCSURmfmXfcXGeb8ft (private to the product
owner). They show the story session, the session after a tap, Home, Gallery
and the spec sheet. The values below are taken from it and are **(call)**
until the product owner approves the mockups.

**Palette**

| Name | Hex | Use |
|------|-----|-----|
| Clay | `#C2622D` | The woven ground. Never used in app chrome. |
| Glaze | `#1B1410` | Silhouettes, borders, stripes. |
| Slip | `#EAD9B5` | The thread, highlights, and all primary text. |
| Added red | `#7B2A22` | One accent motif in every few, and thin stripes. |
| Kiln | `#120D0A` | App background and unwoven warp. |
| Parchment | `#CDB68C` | Secondary text on Kiln. |

**Type (call).** Every word in the app is set in IM Fell DW Pica, a revival
of worn seventeenth-century metal type with slightly uneven letters, bundled
with the app (it is under the SIL Open Font License). 30 to 34 pt for screen
titles, 22 pt for myth names, 17 pt for controls, and its italic at 16 pt
for captions. All sizes follow Dynamic Type. No text appears on the
tapestry. This replaces the system fonts first proposed; a bundled font is
the one place the app steps away from system defaults, for the sake of the
handcrafted feel.

**Made by hand (the principle is decided; the rules are calls).**

- *Uneven weave.* No row is perfectly straight. Every thread sits a fraction
  off its place, differently in each tapestry, driven by the seed.
- *Dye lots.* Faint streaks run along the ground where one batch of thread
  gave way to the next.
- *Painted controls.* Buttons, icons and the progress thread look brushed in
  slip with a slightly unsteady hand. No stock system shapes are visible: no
  standard navigation bars, sheets, pill buttons, sliders or SF Symbols.
  They are still real SwiftUI controls with custom styles, so VoiceOver,
  Dynamic Type and 44 pt touch targets are kept.
- *Fired ground.* App backgrounds have the grain of fired clay, never a flat
  colour.
- *A weaver's rhythm.* The weave advances in small pulls with a breath
  between them, not at machine speed.
- *Cloth, not panels.* Screens unroll and roll away like cloth. Nothing
  slides in as a card or sheet.
- *Sound and touch.* Music and haptics follow the same rule: plucked notes
  vary slightly in timing and loudness, and haptic ticks vary slightly in
  strength.

**Frieze anatomy.** 130 threads tall, as long as the story. On an iPhone in
landscape one thread is 3 pt. Top to bottom: rim (3 threads), gap (1),
meander border (14), gap (1), two glaze stripes and one red stripe, the
field for motifs and the thread (80), one red stripe and two glaze stripes,
gap, ray border (12), gap, one slip stripe, foot (6). Motifs stand on the
lower stripe. A single slip-coloured thread wanders through the field in
right-angle steps and may lead into a motif (in the Theseus mockup it runs
into the labyrinth's entrance).

**Growing edge.** Rows end at slightly different lengths, so the edge is
ragged. Beyond it the unwoven warp shows as faint vertical slip threads on
Kiln. The edge rests about nine-tenths of the way across the screen.

**Motifs.** Charts of thread crossings, roughly 30 to 70 threads on a side
in the mockups (larger than the 24 by 24 first guessed above; the builder
may settle the size). The mockup set of fourteen: ship, labyrinth, bull,
sword, thread, crown, star, pomegranate, torch, wheat, flower, loom,
spider, owl. They are placeholders to be redrawn.

**Touch and motion (second round, after the first try on a phone).** Ripple:
low folds spread from a finger to about 130 pt, shifting threads by up to 5 pt
and catching the light, and settle in under a second. Glow: a soft light round
the touched figure's own outline, never a box, fading over two seconds.
Looking back: the cloth glides on after a flick, what is being looked at stays
still while the loom weaves on, and after a rest of two and a half seconds it
drifts back to the edge over three seconds (up to six from far back). The
shuttle keeps its own pace, about two seconds a crossing at 40% strength,
however fast picks are laid, and each pick fades in rather than being swept
across. Haptics: a soft tick as a finger crosses a motif edge, at
most eight a second. Controls: appear on a single tap and fade after a few
seconds; close, pause, sleep timer, title and a thin progress line.

**Screens.** Home lists each myth as a strip of its tapestry with its name
and length, then the Endless Loom, then Sleep timer and Gallery buttons.
Gallery lists finished tapestries as strips with name and date.

## How it is built

### Approaches considered

All three use only Apple frameworks; they differ in how the tapestry is
drawn.

- **A. SwiftUI drawing with a small shader on top.** The weave is drawn with
  SwiftUI `Canvas`. Finished sections are baked into images so only the
  growing edge is redrawn each frame. A small Metal shader applied as a
  SwiftUI layer effect adds thread texture and the touch ripple. Least code,
  easiest to adjust while finding the look. Limit: very fine thread detail
  across a full iPad screen has a ceiling.
- **B. Full Metal renderer.** Every thread drawn on the GPU. Richest look
  and lowest battery use; two to three times the work and slowest to adjust.
- **C. SpriteKit.** Good at animation and touch, but a tapestry is a grid of
  threads, not a scene of moving objects, and it mixes less cleanly with
  SwiftUI.

**Chosen: A, built so that B can replace it (decided).** The product owner
expects that a move to full Metal may be needed. The renderer must therefore
sit behind a narrow boundary: nothing outside the renderer may depend on
SwiftUI `Canvas`, and the weaving logic must not know how it is drawn.

### Parts

1. **Weaving logic (a Swift package with no UI dependencies)** **(call)**.
   Given a seed, a style and a stream of cues over time, it decides the
   colour of every thread crossing in the frieze, column by column. The same
   seed, style and cues always give the same tapestry. It imports only
   Foundation so it can be unit-tested without a device, and it uses its own
   seeded random number generator, not the system one.

   Weaving is driven by progress through the story (the index of the word
   being spoken), not by the clock. Each word advances the frieze by a set
   number of columns and cues are attached to word positions. Pausing, a
   slower voice, or swapping the fallback narrator for generated audio
   therefore never changes what is woven. Between words the renderer
   animates smoothly toward the current position. The Endless Loom has no
   words and advances on a steady tick instead.

2. **Style** **(call)**. A value describing one visual tradition: palette,
   the set of border patterns, the set of motifs, band layout, and how moods
   map to weave changes. "Greek black-figure" is the only style in the first
   version. Adding a tradition later means adding a style and stories, not
   changing the weaving logic or the renderer.

3. **Motifs** **(call)**. Each motif is a small grid of thread colours, like
   a cross-stitch chart (on the order of 24 by 24 crossings), so that it is
   woven, not pasted on. A first set of about 20 to 30 covers the three
   myths: for example ship, labyrinth, bull, thread spool, sword, crown,
   pomegranate, torch, wheat, flower, chariot, loom, spider, owl, olive
   branch, star, wave, sun, moon. Motifs are stored as data files.

4. **Story files** **(call)**. Each myth is a script: the text, with cue
   marks placed at words for motifs ("weave a ship here") and for mood or
   section changes. It is paired with the narration audio and the timing
   file. At playback, cue marks are resolved to times through the word
   timings and fed to the weaving logic.

5. **Renderer (approach A)**. Draws the frieze the weaving logic describes,
   bakes completed columns into image tiles, animates the growing edge, and
   applies the thread-texture and ripple shader. Exposes only: "show this
   frieze state at this scroll position, with these touch points".

6. **Narration player** **(call)**. Plays bundled audio with AVFoundation
   and reports the current word from the timing file; or, in fallback, drives
   `AVSpeechSynthesizer` and reports the word from its callbacks. Both sit
   behind one interface.

7. **Music** **(call)**. Generated live with `AVAudioEngine`: slow, sparse
   plucked notes with a lyre-like tone in an ancient Greek mode, over a soft
   drone, with seeded randomness so it never audibly loops. Mood cues shift
   register, density and mode. Music ducks slightly under narration.

8. **Haptics** **(call)**. Core Haptics; soft transient ticks as a finger
   crosses threads, rate-limited so they stay gentle. Silent on devices
   without haptic hardware (iPad).

9. **App shell** **(call)**. SwiftUI throughout. Gallery stored on the
   device with SwiftData. Audio continues with the screen locked and
   responds to the system's lock-screen controls.

### Platform **(call)**

iPhone and iPad, iOS 18 or later, both orientations (the frieze suits
landscape; portrait shows a taller band stack). Dark appearance only.
Respects Reduce Motion (weave appears in larger, slower steps with no
ripple) and VoiceOver on the non-tapestry screens.

## Constraints and how it gets verified

- The development session that writes the code runs on Linux with no Swift
  toolchain, Xcode or simulator, so nothing can be compiled or run there.
- **Continuous build (decided: the product owner allows any setup that
  helps).** A GitHub Actions workflow on a macOS runner builds the app for
  the simulator and runs the tests on every push. This is the main feedback
  loop, so the plan can use small steps that are each compile-checked. The
  weaving logic stays free of UI imports so its tests run with `swift test`.
- **The product owner's hardware (decided).** An M1 Max MacBook Pro running
  the latest Xcode; an iPhone 14 Pro, an iPhone 16 Pro and an iPad Air
  (4th generation). Anything that can only be judged on a device is checked
  there by the product owner: the look and feel of the weave, the shader,
  haptics, audio with the screen locked, battery use over a long session.
  The iPad Air has no haptics and is the slowest of the three, so it is the
  performance floor for approach A and the first place a move to full Metal
  would show itself as needed.
- **Narration (decided).** The product owner has an ElevenLabs account and
  will connect it when asked. The fallback narrator is therefore scaffolding
  only and gets minimal effort. The narration-generation script and the
  bundled-audio player are first-version deliverables, and the three myths
  ship with generated narration. The choice of voice is the product owner's,
  made by listening to samples.
- The project must be openable in Xcode without manual project surgery (for
  example a generated or hand-written Xcode project checked in, or a Swift
  package plus a thin app target). The builder chooses the mechanism.

## Left to the builder

- Exact thread resolution, column rate, scroll speed, dimming curve and
  fade timings, tuned on a device.
- The exact motif list and the motif drawings.
- The exact musical mode, tuning and synthesis method.
- File formats for stories, timings, motifs and styles.
- How mood maps to weave density, colour and border choice.
- Project layout, module names and Xcode project mechanism.
- Home, Gallery and controls layout, within "sparse and dark".
- Which three myths, if a listed one does not retell well.

## Open questions for the product owner

None blocking. To be raised when they matter: the shipping name; the choice
of narration voice; whether the app is free or paid.

## Open-contribution design (proposed)
# Spindle as a commons: traditions, contributions and forks

Date: 2026-12-14. Status: awaiting the owner's approval.

Written against the app as it stands on `claude/trusting-brahmagupta-dh99dd`
at `d3cad01`. The first design is
`docs/superpowers/specs/2026-12-14-mythic-loom-design.md` on that branch; this
document changes how the code is organised, not what the listener sees.

Marks: **(decided)** is the owner's decision. **(call)** is the designer's
choice, open to correction.

## Intent

Spindle is to be an open-source project that others build on, not a product
to sell. The weaving engine is the gift; the Greek myths are the first thing
made with it. Someone should be able to add Hindu myths in a wholly new art
style, in their own fork or as a pull request to the main app, without
learning the whole engine or editing its core.

Most of the work, the owner's and contributors', will be done by AI agents.
The written rules and the automatic checks are therefore the real interface
of the project: an agent that has read one guide and run one command should
know whether its change is acceptable.

## Goals

- Two kinds of contribution **(decided)**:
  - **Content**: written stories, narration (recorded by a person or
    generated), and, for those who write Swift, a new tradition with its own
    look.
  - **App**: features and fixes to the engine and the app.
- A new tradition is one self-contained folder **(decided)**. A fork that
  adds one changes nothing outside it, so it can keep pulling from the main
  repository, and can offer the folder back as a pull request unchanged.
- A story or a recording is a pull request that edits no file shared with
  other contributors.
- Everything a content contribution must satisfy is checked by a command
  that runs on Linux, without Xcode or a device.
- Clear written guidelines: what may be added, required tests, and the pull
  request process **(decided)**.

## Non-goals

- Adding a tradition without writing code **(decided: not wanted now)**.
- Downloading or installing content at run time. The app stays offline;
  traditions are compiled in.
- A designed way of choosing between traditions on Home. With one tradition
  Home is unchanged. With more, it does the plain thing described under
  "More than one pack"; anything richer is designed when a second tradition
  exists in the main app.
- Separate repositories or packages for traditions. The folder is shaped so
  it could be lifted out later; nothing is lifted now.
- Translation of the app or stories into other languages.

## Anti-goals

- A refactor that changes how any existing Greek story is woven. The same
  story, seed and layout must give the same cloth, thread for thread.
- Process heavy enough that a one-story pull request feels like paperwork.
- Rules that live only in the owner's head or in chat.
- Colliding with work the owner's local agents have in progress (see
  Coordination).

## Approaches

**A. Tradition folders in this repository (chosen by the owner).** Each
tradition is a folder holding its stories, recordings, ornament charts,
colours, borders and the Swift that draws its cast. The engine keeps what is
shared. Content pull requests stay inside one folder; a fork adds a folder.
Costs a real refactor to move what is Greek out of the engine, and
recordings make the repository grow.

**B. Each tradition as its own repository and Swift package.** Forks are
fully independent and the main repository stays small, but trying a
tradition means wiring up a second repository and every engine change must
be coordinated across repositories nobody controls. Too heavy for a project
this young. A is built so B remains possible.

**C. Keep the structure, remove hard-coded lists, write a guide.** Cheapest,
and stories become easy, but a new art style still means editing the
engine's core files, so forks drift and style pull requests are hard to
review. Fails the Hindu-myths case the owner named.

## How it is organised

### What is wrong today

- `Story.bundledIDs` lists the stories in code, and `BundledStoriesTests`
  pins their exact titles and how many there are of each length. Every new
  story edits those same lines.
- `Cast` is a global enum: Greek names (`theseus` is drawn as `hero`), Greek
  roles, creatures, set pieces and held things, with a `switch` in the
  engine. `Story` parsing, `Composer` and the endless loom's `calmCast` all
  reach into it.
- `Style` holds only borders, selvedge and ornaments. The colours are in the
  app (`Theme.hex`), named for Greek pottery.
- The app asks for `Style.greekBlackFigure()` by name in three places, and
  `loom-preview` in one.
- Recordings live in the app (`Spindle/Resources/Narration/`), away from the
  stories they belong to.

### The tradition folder **(call on the exact names)**

```
Packs/
  Greek/
    Stories/      theseus.story ...
    Narration/    theseus.m4a, theseus.timings.json, theseus.credits.json
    Motifs/       owl.motif ...
    Sources/      GreekPack.swift (the pack value), cast, costumes, style
    Tests/        anything particular to this tradition
    README.md     what the tradition is, its sources, who made it
```

A tradition is called a **pack** in code. The engine defines what a pack is;
a pack never changes engine files.

### What a pack supplies

- **Identity**: an id (`greek`), a name for people, a one-line description.
- **Style**: what `Style` holds today, plus the **palette**: the colour of
  each of the four thread slots by day and by firelight. The palette moves
  out of the app's `Theme` and into the style, and the app draws cloth with
  the colours of the style it was woven in. The colours of the app's own
  chrome (Kiln, Parchment, text) stay with the app.
- **Cast**: the names a story may use, each with its category, poses and
  whether it can hold things; the things that can be held; and how each is
  drawn. This replaces the global `Cast`. Story parsing, `Composer` and
  `Weaver` are handed a cast instead of reaching for the global one.
- **Calm cast**: the names the endless loom draws from.
- **Stories**: every `.story` file in its `Stories/` folder. Found by
  listing the folder, never from a list in code.
- **Narration**: optional, per story, in its `Narration/` folder.

### What stays in the engine

The cloth and its stored encoding; the weaver; the composer; panels and
drawing primitives; the seeded random generator; word timings; the story
format and its parser; motif charts; moods (the four stay fixed for every
tradition, since they drive weaving); tones; and the **posable body**: `Pose`
and the part of `Human` that turns a pose into a drawn figure.

How the body is split from Greek costume is the builder's to design, with
two conditions. A pack must be able to define a figure of its own (head,
hair, dress, attributes, extra limbs if it wants them) without editing an
engine file. And a pack must also be free to draw a figure entirely itself,
or from a chart, ignoring the shared body.

### Thread slots **(call)**

`ThreadColor` has four cases with stored raw values 0 to 3: `clay`, `glaze`,
`slip`, `red`. They become four slots whose meaning every tradition shares:
ground, figure, light and accent. The raw values never change. Renaming the
cases to the slot names is a mechanical change that touches most engine
files; it is done as the very last step of the refactor, alone in its own
commit, or left out if it would collide with local work.

A tradition is limited to four thread colours a mode. That is a property of
the cloth format on people's devices, and stays.

### Stories found by folder

- A story's id is its file name; ids are unique within a pack and are stored
  with the pack id wherever a story is remembered.
- Home lists stories by an optional `order:` number in the story's header,
  then by title. The eight Greek stories are given numbers that keep today's
  order.
- The tests stop pinning titles and counts. They become rules that run over
  every story of every pack (see Checks).

### Registering a pack

Swift packages cannot discover folders by themselves, so a pack is named in
one registry (and wherever the build must be told about its files). Adding a
tradition is rare and may edit those few shared lines; adding a story or a
recording must edit none. How the packs are compiled (targets, resources,
where the registry lives) is the builder's to settle, provided:

- pack code and stories build and test on Linux with `swift test`;
- `LoomKit` itself still imports only `Foundation` and depends on no pack;
- the app and `loom-preview` take packs from the registry and never name
  one, except that the app has a default pack (Greek) for the endless loom;
- no third-party packages.

### More than one pack **(call)**

So that a fork's new tradition shows up without touching shared app code:

- Home lists the stories of every registered pack in one list: packs in
  registry order, each pack's stories in its own order, the endless loom
  last. No new chrome. Where a row shows the story's source, it is preceded
  by the pack's name when more than one pack is registered.
- A story is woven in its own pack's style and cast.
- The default pack is the first in the registry. It supplies the endless
  loom and the fallback colours. A fork makes its own tradition the default
  by putting it first, a one-line change in the registry.
- This is model code with tests (ordering, labels, default), not only a
  swap of `Style.greekBlackFigure()`.

The stored style id `greek-black-figure` is kept as it is; the pack id
`greek` is new and sits beside it.

### Saved tapestries

A saved tapestry already stores its cloth, story id and style id. Gallery
colours it from the pack with that style id. If that pack is not in the
build (a fork removed it), it is shown in the default pack's colours rather
than failing. Existing saved tapestries must open unchanged.

### `loom-preview`

Takes a pack: `loom-preview --pack greek story theseus hanging out.ppm`, with
Greek the default so today's commands keep working. `cast` renders the
pack's whole cast sheet. It also gains a way to write PNG, so pictures can
be looked at on a pull request without converting.

## Narration from contributors

- A story needs no recording. Without one it is read by the device's voice,
  and that is a complete contribution.
- A recording is three files named for the story: audio, word timings, and
  `<id>.credits.json` saying, for each narrator in the story, who speaks
  under a name of the contributor's choosing, whether the voice was
  generated and if so by which service, and that the contributor has the
  right to release it under the content licence. A service's own name for a
  voice is optional. The eight existing recordings are credited as generated
  with ElevenLabs, by narrator (`man`, `woman`), without the library names,
  in keeping with the rule in `scripts/README.md` that the app does not use
  them.
- Audio is AAC in `.m4a`, mono, at most 12 MB a story **(call: today's
  longest is 7.9 MB)**. Level is brought to the project's standard by the
  existing `narration.py build`.
- A recording must match the story's words exactly: one timing for each
  word. If the prose changes, the recording is removed in the same pull
  request or remade.
- No voice that imitates a real person without their consent. Generated
  voices are welcome and are said to be generated in the credits.
- `scripts/narration.py`, `align.py` and `listen.py` are taught the pack
  folders (`--pack`), and the guide covers the path for someone recording
  their own voice: one audio file in, timings out.
- Voices need not match across stories. The two original narrators stay the
  owner's; nobody is asked to imitate them.

## Licences **(call)**

- Code: MIT, as now.
- Stories, motif charts, recordings and pictures: Creative Commons
  Attribution 4.0 (CC BY 4.0), in a `LICENSE-CONTENT` file. It is as
  permissive as MIT, suits writing and audio, and has no share-alike clause
  that might be argued to conflict with app store terms.
- Each story names its source in its header, as now. Sources must be in the
  public domain, or the retelling must be the contributor's own from a
  tradition's common stock. No text copied from a translation still in
  copyright.
- Opening a pull request states agreement to these licences (said in the
  pull request template; no separate signing step).

## What may be added

Kept short here; the guides carry the detail.

- **Stories**: retellings for winding down. The writing rules of the first
  design hold for every tradition: calm endings, the three lengths, plain
  words a voice can read. Many of these traditions are living religions:
  retell from named sources, with respect, never as parody.
- **Traditions**: any storytelling tradition with a visual tradition to draw
  on. A new pack arrives with at least two stories, a cast sheet that reads
  clearly at cloth size, and a README naming its visual sources.
- **App features**: anything that keeps the standing rules. The rules in
  `CLAUDE.md` (no network, no accounts, no analytics or purchases, no stock
  chrome, touch never changes the weaving, saved data never broken, Apple
  frameworks only) are the project's constitution. A change to one of them
  starts as an issue and needs the owner's yes before code is written.
- **Not accepted**: content generated in bulk and unread by its contributor;
  recordings without credits; anything that makes the app phone home.

Forks owe the main project nothing beyond the licences. The rules above are
what it takes to be merged, not what a fork must be.

## Checks

One command, `scripts/check`, runs what a contributor's lane requires and is
what CI runs. It works on Linux for everything but the app itself.

**Every story, in every pack** (replacing the pinned tests): parses with no
warnings; falls in one of the three lengths, with scene count, scene length,
mood count and voice-direction count in range for that length; ends calm;
names only what its pack's cast can draw, with figures in most scenes; has a
source; prose is plain for a voice; weaves whole in both layouts.

**Every recording**: audio, timings and credits all present; one timing for
each word of the story; within the size limit; credits complete.

**Every pack**: every cast entry draws something, inside the panel, in every
pose it claims and holding everything it may hold; the style's bands add up
(178 threads for the frieze, 24 picks for the register border, 8 for the
selvedge); a palette of four colours for day and for firelight, with figure
and ground far enough apart to read; at least two stories; weaving is the
same twice from the same seed.

**The refactor itself**: before anything moves, record a fingerprint of the
cloth for all eight stories, in both layouts, at several seeds, and of the
endless loom. After every step the fingerprints must be the same. These stay
in the repository as a permanent test that Greek weaving has not drifted;
a deliberate change to the look updates them in the same pull request and
says so.

**Code**: a failing test first, as now. Every new behaviour in the engine or
a pack has a test, and every fix has a test that failed before it. Line coverage
of the engine and the packs is measured in the Linux job and may not fall
below its level at the time of the refactor **(call: a ratchet, not a target
number)**. App coverage is not measured: the rule there is that models and
logic have tests and views need none, checked in review. App code is not
done until CI is green.

## Pull requests

- One lane to a pull request: a story, a recording, a tradition, or an app
  change. Mixed pull requests are sent back to be split.
- A template asks which lane, what was checked, whether an AI agent did the
  work and whether a person has read or listened to the result, and for
  content its source and credits.
- CI, on every pull request including those from forks: the Linux job runs
  `scripts/check` and renders pictures (each changed story woven in both
  layouts; the cast sheet for a changed pack) as a downloadable artifact,
  linked from the job summary. Fork pull requests cannot be given write
  access, so pictures are artifacts, not comments. The existing macOS jobs
  build the app and run its tests.
- Review: the owner (or an agent acting for the owner) merges. Content is
  reviewed by reading the story and looking at the pictures; a recording by
  listening, or by the `listen.py` report. App changes by code review.
- Anything only a device can show is listed in the pull request as
  unverified, as `CLAUDE.md` already requires.
- Issue templates: propose a story, propose a tradition, propose a feature,
  report a bug. A tradition or a rule change is discussed in an issue before
  work starts; a story needs no issue.

## Documents to write

- `CONTRIBUTING.md`: the front door. The lanes, what may be added, the one
  command, the pull request process. Short, with links.
- `docs/contributing/`: one guide a lane, each a checklist an agent can
  follow from top to bottom: `story.md` (with the story format and the
  writing rules in full), `narration.md`, `tradition.md` (what a pack is,
  how to start one from Greek, the cast sheet, the palette), `app.md`,
  and `forking.md` (your own name and bundle id, adding a pack, staying in
  step with the main repository).
- `AGENTS.md`: for agents that do not read `CLAUDE.md`; points to it and to
  `CONTRIBUTING.md` without repeating them.
- `CLAUDE.md`: module map and rules brought up to date; the owner's
  plan-lanes table replaced by the contribution lanes.
- `README.md`: says what the project is for and that it is open to build on.
- `LICENSE-CONTENT`, `CODE_OF_CONDUCT.md`, the pull request template and
  issue templates.

## Coordination

The refactor moves or edits most of `LoomKit/Sources/LoomKit/`, the story and
narration resources, `scripts/`, CI, and the app's Home, session and Gallery
code. It cannot be done alongside other work in those places.

- This design and its plan are written on `claude/blissful-knuth-s40wzr`,
  which adds only new files under `docs/`. It collides with nothing.
- Work is ordered so that the safe parts come first: (1) documents and
  templates that are new files; (2) the fingerprints test, added to the app
  branch as one new test file; (3) the refactor, in small commits each
  keeping the fingerprints green; (4) guides that describe the new layout;
  (5) CI.
- Step 3 needs a quiet window: the owner says which branch is the trunk,
  that local agents have pushed, and that they will hold off those folders
  until it is merged. Until then nothing in step 3 starts.
- The plan is written so that either this cloud session or the owner's local
  agents can carry out each step; it names the files each step owns.

## Left to the builder

- How packs are compiled and registered, within the conditions above.
- The shape of the engine's interface for a pack and a cast, and how the
  posable body is opened to a pack's own costumes.
- File format details of `credits.json` and the fingerprints.
- How coverage is measured and the ratchet stored.
- The wording of the guides.

## For the owner to settle

1. Which branch is the trunk, and what the local agents are working on now
   (decides when step 3 can run). `main` holds only the licence today.
2. Whether the existing ElevenLabs recordings may be published under CC BY
   in a public repository on the plan they were made with. If not, they stay
   in the repository under their own notice, or are left out of the public
   one.
3. The repository is named `Ted` while `CLAUDE.md` and CI read runs from
   `srandels/Spindle`. Which is it to be when it goes public?
