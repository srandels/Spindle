# Spindle as a commons: traditions, contributions and forks

Date: 2026-12-14. Status: approved by the owner. Plan:
`docs/superpowers/plans/2026-12-14-open-contribution.md`.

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
2. **Settled (decided):** the eight existing ElevenLabs recordings stay in
   the public repository under their own notice, all rights reserved, and
   are not covered by the content licence. Their credits files say
   `reserved`. Contributed recordings are CC BY 4.0. The owner's reading of
   ElevenLabs' terms is that commercial use is allowed on the plan; whether
   output may be released under an open licence is unresolved, so it is not.
3. **Settled:** the repository is `srandels/Spindle`. The owner is setting
   up CI and branches; branch names are theirs.
