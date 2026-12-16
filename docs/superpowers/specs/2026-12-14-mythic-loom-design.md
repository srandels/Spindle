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

The weft is carried by a hand spindle drawn thread by thread, as the figures
are: a wooden shaft, a cop of wound thread that turns as it travels, and a clay
whorl banded with red. The weft trails from the side it last left and is beaten
in as the pass ends **(decided: a plain ellipse looked unfinished)**.

### By firelight (night rendering)

- The cloth has two renderings of the same threads. **By daylight** is
  black-figure: glaze figures on clay. **By firelight** is red-figure: dim
  clay figures on a black ground, much darker overall. Red-figure is the
  other great Attic style, so the night mode is as true to the source as the
  day mode.
- Firelight is the default from seven in the evening to seven in the
  morning; daylight otherwise. One control in the session overlay switches
  between them.
- Touch is answered by firelight just as by daylight, with ripple, glow and
  haptics **(decided after trying it: whoever touches the cloth means to)**.
- Dimming after the story ends and the sleep timer apply to both.

### The telling

- The narration is fixed for each myth: a hand-written retelling read by a
  generated ElevenLabs voice **(decided: keep ElevenLabs)**. Only the cloth
  changes from night to night.
- The app says so. Each myth names its sources, and Home carries a plain
  line saying the stories are read by a synthetic voice and that the words
  are the same each night while the cloth never is.

### Controls and copy

- Home's title is "Tonight's myth", and one story is put forward under it,
  larger than the rest **(decided)**. The date alone chooses it: every story
  has a turn before any comes round again, and it changes at five in the
  morning. Nothing is fetched. An unfinished story can be taken up from Home.
- A tapestry in the Gallery opens by daylight or firelight according to the
  hour, and can be switched while it is open.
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
(his), **Arion and the dolphin** (hers) and **Orpheus and the Sirens**
(hers); the long one is **Psyche and Eros** (hers). **Orpheus and Eurydice**
(his) is a standard one. It ends gently: the loss is told plainly, and the
last scene has the two of them together again in the fields below.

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
story tapestry is saved to the Gallery at the moment the story ends, and what
the loom weaves afterwards is added to it, up to about an hour's worth.

### Leaving part way, and turning the screen

**(decided)** A story left part way is kept too, once its first scene is
woven. The Gallery marks it "unfinished"; opening it offers "Carry on the
story", which takes up the telling five seconds before where it was left, on
the same cloth. Threads already woven are never changed by this.

**(decided)** Turning the screen lays the same tapestry the other way: the
same story, figures and seed, woven just as far, melting from one shape to
the other while the story goes on. Cloth that cannot be re-laid (a finished
one in the Gallery) is shown small enough that a whole scene fits.

**(decided)** Putting headphones on never stops a story. Taking them off
pauses it only if it would otherwise play aloud, and putting them back on
carries on.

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

While a tapestry is open the loom's music plays, quieter than in a session. It
stops when the app is left.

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
low folds spread from a finger to about 180 pt, shifting threads by up to 6 pt
and catching the light, and settle in under a second. Glow: a faint light on
the ground behind the touched figure, never on its own threads, fading over
two seconds.
Looking back: the cloth glides on after a flick, what is being looked at stays
still while the loom weaves on, and after a rest of two and a half seconds it
drifts back to the edge over three seconds (up to six from far back). The
spindle keeps its own pace, about two seconds a crossing at 55% strength,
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
   Since 15 December 2026 it draws raised thread: see
   `2026-12-15-woven-relief-design.md`.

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
