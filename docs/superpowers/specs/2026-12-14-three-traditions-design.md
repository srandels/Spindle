# Three looms: Norse and Japanese traditions beside the Greek (design)

Date: 2026-12-14. Status: approach and outline approved by the owner in
conversation; this document is the written form, for the owner to correct.

Builds on `2026-12-14-mythic-loom-design.md` (the app) and
`2026-12-14-open-contribution-design.md` (tradition folders, called packs).
Written against `main` at `59780c8`.

Marks: **(decided)** is the owner's decision. **(call)** is the designer's
choice, open to correction.

## Intent

Spindle tells Greek myths on a cloth drawn like black-figure pottery. The
owner wants two more traditions: Norse **(decided)** and Japanese
**(decided)**. Each must be stylistically distinct, and each must have a
visual storytelling element of its own **(decided)**: a listener should feel
they are at a different loom, not looking at Greek figures in new colours.

The owner loves Japanese folk stories; Momotarō is a favourite and is one of
the first Japanese stories **(decided)**.

## Goals

- A Norse pack and a Japanese pack in the main app, each with its own
  palette, borders, cast, at least two stories, and one storytelling device
  that the other traditions do not have.
- The engine gains the few openings those devices need, so that a later
  tradition can bring a device of its own without editing engine files.
- Home shows three traditions without becoming a long undivided list.
- Every existing Greek cloth is woven exactly as before.

## Non-goals

- More than two stories a tradition in this round.

## Decided by the owner (14 December 2026)

Answered on the checklist page.

- **A voice for each tradition.** Yes. Samples were made (six, 935 credits)
  and the owner chooses by ear on the page.
- **The first stories** are the four named below, and the drafts in
  `docs/drafts` are good as drafts.
- **The app's look differs by tradition.** Each tradition has chrome of its
  own, not one look for all. What that is, is shown as mockups before it is
  built (see "A look for each tradition").
- **An endless loom for each tradition**, not Greek's alone.
- **Music for each tradition.**

## Anti-goals

- A re-skin: Norse or Japanese figures standing in a Greek procession under a
  different border.
- Any change to a Greek cloth. The fingerprints test must stay green without
  being re-recorded.
- Text on the cloth in any form: no runes in the serpent, no calligraphy, no
  seals. The rule in `CLAUDE.md` holds for every tradition.
- Pastiche or parody. Both traditions have living religious practice (Shinto;
  modern heathenry). Stories are retold from named sources, with respect.
- Breaking saved tapestries, or the four-colours-a-mode limit of the stored
  cloth.

## Approaches

**A. One storytelling device for each tradition, with the engine opened where
the devices need it (chosen).** Each pack supplies not only colours and cast
but how its scenes are framed and joined and what the running thread becomes.
Costs engine work before either pack can be finished, and care to keep Greek
unchanged.

**B. New packs on the engine as it is.** Possible today: a pack already
brings palette, borders, cast and its own figures. But every scene would
still be a row of figures on a ground line between two patterned bands, so
the traditions would differ only in costume. Fails the owner's "unique
visual storytelling element".

**C. A separate composer for each tradition.** Most freedom, but three
composers to keep in step with word timing, touch regions, layouts and saved
cloth, and nothing shared for the next contributor. Too much for what the
devices need.

The third tradition was chosen from several **(decided: Japanese)**. Persian
(the cloth as a carpet garden seen from above) was thought hard to read at
thread size; Akan Anansi stories fit the weaving theme but their cloth is
less figurative; Egyptian registers are too close to Greek.

## The three devices

| | Greek (as now) | Norse | Japanese |
|---|---|---|---|
| Drawn from | Attic black-figure pottery | Rune stones, Gotland picture stones, the Överhogdal and Oseberg weavings | Picture scrolls (emaki), indigo-dyed cloth |
| Scenes are | A procession in a register | A picture held inside a loop of the serpent | Places along one unbroken landscape |
| Between scenes | A band of key pattern | The serpent's knot | Mist |
| The running thread | A thin thread wandering through | The serpent itself | A stream or path through the land |
| Mood shows in | Which way the key turns, width of rays | How tightly the serpent knots | How the mist lies |
| The end | The thread runs out | The serpent bites its tail | The mist closes |

### Norse: the serpent

On rune stones a serpent's body forms the band that frames the stone. Here
it frames the story.

- One serpent runs the whole length of the cloth, folded double **(call)**.
  Its bend is at the first pick; from there the two halves of its body run
  down the two selvedges of a hanging cloth (the top and bottom bands of a
  frieze) and cross over each other between scenes. Each scene therefore
  sits inside a loop of its body. Head and tail are both at the far end.
- It replaces the Greek wandering thread: the cloth still has one unbroken
  line, here bent double, with a head and a tail.
- Mood shapes it. Calm: long open waves. Wonder: loose loops, with small
  tendrils. Storm: tight knots. Dark: dense braid. The change happens at the
  crossing between scenes, never mid-scene **(call)**.
- After the last scene the two halves meet and the head takes the tail in
  its mouth. Nothing already woven is changed.
- Figures follow the Överhogdal and picture-stone manner: small, profile,
  stiff and lively; men in tunics and wide trousers, women in trailing gowns
  with a knotted pony-tail, horses with high-stepping legs. They stand on a
  ground line as Greek figures do, but several small ones may share a scene
  at two heights, as on the picture stones **(call: only if it reads at
  thread size; the builder may keep one row)**.
- The kept mistake and the single out-of-place accent thread remain.

Palette **(call; to be tuned by eye in `loom-preview`)**: undyed linen
ground, woad blue-black figures, bleached highlight, madder red accent. By
firelight the ground goes dark and the figures and serpent glow dimly, as
Greek does.

| Slot | Day | Firelight |
|---|---|---|
| Ground | `#D6C9AE` | `#12100E` |
| Figure | `#1E3350` | `#7C8DA6` |
| Light | `#F4EEDF` | `#5F574A` |
| Accent | `#A23A28` | `#6A2419` |

Cast **(call)**: Odin, Thor, Loki, Freyja, Sif, Idun, a giant, a dwarf, a
man, a woman, a child; eight-legged horse, horse, goats and cart, raven,
wolf, eagle, squirrel, cat; longship with a chequered sail, hall, forge,
the world tree, a rainbow bridge, well, mountain, apple tree, rock; sea,
snow, grass; sun, moon, stars. Held: hammer, spear, horn, apples in a box,
golden hair, ring, staff.

Stories **(call)**, retold in our own words from the Prose Edda (public
domain translations: Brodeur 1916):

1. *Sif's golden hair*: Loki's mischief, the dwarves' forge, and the six
   gifts, ending with the hair that grows. Standard length.
2. *Idun's apples*: the apples lost and brought home; the gods grow young
   again by the fire. Short. The giant's end is left out or softened so the
   story ends calm.

Style id: `norse-serpent`. Pack id: `norse`.

### Japanese: the scroll

A picture scroll has no frames. Time passes as the eye travels, and mist
closes one moment and opens the next.

- No patterned border between scenes. Where Greek weaves the key pattern,
  this cloth weaves mist: horizontal drifts with rounded ends (the scrolls'
  *suyari-gasumi*), in the light thread, through which the land continues.
- The land is continuous. Hills, shore, pines and water carry on from one
  scene into the next through the mist, so the cloth reads as one journey.
  The same traveller appears again and again along it.
- The running thread is a stream or path. It enters each scene where it left
  the last and the land is laid around it. In *Momotarō* it is the river the
  peach comes down, then the road, then the sea.
- Mood shapes the mist. Calm: a few long thin drifts. Wonder: the mist parts
  wide and small things show in it (petals, stars). Storm: the drifts break
  into wind and wave lines. Dark: the mist lies thick and low and hides the
  far ground.
- At the end the mist closes over the land. Nothing is framed.
- A story says what the stream is by what its scene names **(call)**: a
  scene with `river` has the stream drawn as a river, with `road` as a road,
  with `sea` it widens into the sea. The story format gains no new mark.
- Edges are plain, like a scroll's silk mount: a narrow solid band and one
  accent line. No pattern.
- A frieze is the scroll as it is unrolled. A hanging cloth is a hanging
  scroll: the land steps downward, far above and near below, with mist
  between **(call)**.
- Figures follow the scrolls: small, rounded, a simple line for the face,
  robes as broad shapes. White on indigo reverses Greek's dark on light,
  which changes how figures must be drawn: shapes are solid light with detail
  cut back into them in ground colour.

Palette **(call; to be tuned by eye)**: indigo ground, undyed white figures,
pale blue for mist and water, vermilion accent.

| Slot | Day | Firelight |
|---|---|---|
| Ground | `#1D2B4A` | `#0E0F16` |
| Figure | `#EEE7D6` | `#8C8672` |
| Light | `#8EA6C2` | `#3D4A60` |
| Accent | `#C5432A` | `#7A2A1C` |

Because the ground is dark by day, "firelight" here is only dimmer and
warmer, not a reversal. The session's flame and sun button behaves as for
any tradition.

Cast **(call)**: Momotarō, old man, old woman, a girl, a young man, a
princess, a lord, an oni, a child; dog, monkey, pheasant, ox, magpie, crane,
turtle, hare; farmhouse, loom, boat, bridge, gate, pine, plum tree, bamboo,
island, a far mountain, washing rock; river, sea, rice field, grass; sun,
moon, stars, the river of stars. Held: peach, banner, millet dumplings, fan,
sword, shuttle, basket, staff.

Stories **(call on the second; Momotarō decided)**, retold in our own words
from the common stock. Named sources, both public domain: for Momotarō, Yei
Theodora Ozaki's *Japanese Fairy Book* (1903); for Tanabata, Lafcadio
Hearn's *The Romance of the Milky Way* (1905). The builder confirms each
source holds the tale before the story's header names it.

1. *Momotarō, the peach boy*: the peach in the river, the three companions
   won with dumplings, the island. The oni give in rather than being cut
   down, the treasure goes home, and it ends with the old couple at their
   door. Standard length.
2. *Tanabata, the weaver and the herdsman*: the weaver star at her loom, the
   river of stars, the bridge of magpies once a year. Short. A weaving story
   for a weaving app.

Style id: `japanese-scroll`. Pack id: `japanese`.

## A voice for each tradition **(raised by the owner; the rules are calls)**

Each tradition is told by narrators of its own, so that the voice changes
with the loom as the cloth does. The Greek stories keep the two they have.

- **Japanese**: a narrator who is a Japanese speaker telling the story in
  English, so that Momotarō, Orihime, Hikoboshi and *kibi dango* are said the
  way they are said in Japan.
- **Norse**: likewise a Scandinavian or Icelandic speaker telling it in
  English, for Iðunn, Þjazi and Sif. What one tradition gets, the other gets.
- What is chosen is a speaker, never an accent. A voice is picked because of
  who speaks it: one shared in the voice library by a speaker of that
  language, or a person recording their own. No voice is designed or
  prompted to "sound Asian" or "sound Viking": that is the pastiche the
  anti-goals rule out, and "Asian" is not one voice in any case. No voice
  imitates a real person without their consent (open-contribution design).
- A warm, unhurried storyteller first; where a candidate reads English
  stiffly or theatrically, a plainer one wins. These are stories to fall
  asleep to.
- The owner chooses by ear from two or three short samples a tradition, the
  same paragraph read by each, on the shared page.
- Narrators belong to the pack. A story's `narrator:` line names one of its
  pack's narrators (Greek's are `man` and `woman`); which library voice each
  is stays out of the app and out of the story, as now. If narrators are
  ever named in the app they get names of our own.
- A story without a recording is still complete and is read by the device's
  voice. The device voice will not say these names well, which is one more
  reason to record.
- Recordings made with ElevenLabs carry credits saying so and are `reserved`,
  like the Greek ones. Spending follows `scripts/README.md`: inside the
  plan, priced first, one take, with the owner's yes before any is spent.
  Samples are about 1,000 credits in all; the four stories about 11,000.

## Following the contribution process

The new traditions are added the way a contributor would add them
(`2026-12-14-open-contribution-design.md`), so the process is tried by its
first two users before anyone else meets it:

- Each tradition is proposed in an issue from the "Propose a tradition"
  template before work on it starts.
- One lane to a pull request: the folders refactor and the engine openings
  are app pull requests; each pack is one tradition pull request that
  changes nothing outside `Packs/<Name>/` except its lines in
  `Packs/Package.swift` and `Packs/Registry/Packs.swift`; recordings are
  recording pull requests; Home is an app pull request.
- Each pack arrives with at least two stories, a cast sheet that reads at
  cloth size, and a README naming its visual sources and story sources.
- Stories keep to the three lengths (short 500 to 700 words, standard 1,200
  to 1,500, long 2,400 to 2,800), end calm, carry `source:`, `tones:`,
  `characters:` and `order:`, and name only what their pack's cast can draw.
- `scripts/check content` passes, and the pictures CI renders are looked at.
- A recording is audio, timings and credits, one timing a word, under 12 MB.
- Where the process turns out wrong or missing for a second and third
  tradition, the guide is corrected in the same pull request.

## What the engine must open

How is the builder's; what must become possible is this. None of it may
change what Greek weaves.

1. **Border and edge patterns belong to the style.** Today a band is solid,
   `meander` or `rays`, and the weaver knows those two names. A style must be
   able to supply any patterned band, chosen by mood.
2. **A style can draw the space between scenes itself**, knowing the mood on
   each side, how far through the story the cloth is, whether this is the
   first or last crossing, and where the running thread enters and leaves.
   The serpent's knots and the mist are both this.
3. **A style says what the running thread is**: a thin thread (Greek), a
   broad body with a head and tail (Norse), or a stream the ground is laid
   around (Japanese). It stays one unbroken line.
4. **A style can ask for ground that carries across scenes** instead of each
   scene starting clean, and may draw into the border space (Greek figures
   already overhang a little).
5. **Selvedge may be patterned along its length**, not only striped, so the
   serpent can run in it.
6. Touch regions, word timing, both layouts, turning mid-story, Reduce
   Motion, the kept mistake and saved cloth work for every style without
   special cases in the app.

Sizes are fixed for every style **(call)**: 240 and 178 threads across, 152
and 236 picks a scene, 24 picks of register border, 12 of frieze gap, 8
threads of selvedge. Stored cloth and turning mid-story rest on them. Where
a device needs more room than its border gives (a knot, a drift of mist), the
style claims a margin inside the scene panel, a few threads at most, and the
composer keeps figures out of it.

**Endings (call).** A style may weave a tailpiece after the last word: one
more crossing (24 picks hanging, 12 frieze) in which the serpent bites its
tail or the mist closes. It comes after the story's last pick, so word
timing is untouched. Greek has none. After it the cloth carries on as it
does today, in its own tradition's style and calm cast: the border goes on
in its calm form (an open serpent band with no head, thin mist).

**An endless loom for each tradition (decided).** The loom chosen from Home
weaves in any tradition: its style, its calm cast, its border in the calm
form, with no story and no ending. Each pack supplies the calm scenes its
loom draws from, as Greek does now.

`LoomKit` still imports only `Foundation` and weaving stays a pure function
of seed, style, cast, layout and story.

## Order of work

These are separate pieces, each its own plan and pull request or run of pull
requests.

1. **Tradition folders (done).** Greek is in `Packs/Greek`, the rules every
   pack must pass are in `Packs/Checks`, the app takes its packs from
   `Packs/Registry/Packs.swift`, and `scripts/check content` runs the rules.
   Merged to `main` in pull request 11.
2. **Open the engine** (the section above), proved by Greek fingerprints and
   by a small test style that uses each opening.
3. **Norse pack**: style and serpent, cast sheet, two stories. Pictures to
   the owner before stories are finalised.
4. **Japanese pack**: style, mist and land, cast sheet, two stories. Pictures
   to the owner likewise.
5. **Home with three traditions, and a look for each**: mockups to the
   owner first, then build. Each tradition's endless loom is chosen here.
6. **Music for each tradition**: a pack names its scale and pluck; chosen by
   ear.
7. **Voices**: the owner chooses from the samples, then the recordings, one
   recording pull request a tradition.

Pieces 3 and 4 can run side by side once 2 is merged; each stays inside its
own pack folder.

## Home **(call; to be shown as mockups before building)**

The open-contribution design left this for when a second tradition exists.
Proposal: stories grouped by tradition, each group headed by the tradition's
name and a short strip of its own border in its own colours (key pattern,
serpent, mist) and ending with that tradition's endless loom, then the
sleep timer and Gallery as now. No
tabs, no picker, no new chrome. Gallery is unchanged: each saved cloth is
already shown in the colours of the style it was woven in.

## A look for each tradition **(decided; the particulars are calls, to be shown as mockups)**

The session, the controls and a tradition's part of Home take their colours
from the tradition being told, as the cloth does.

- A pack names its chrome colours beside its thread colours: a dark
  background and a text colour, by day and by firelight, in place of Kiln and
  Parchment. Proposed: Norse, a near-black blue with bleached-linen text;
  Japanese, deep indigo with paper-white text. Greek keeps Kiln and
  Parchment.
- The brushed outline of buttons and panels may follow the tradition's line:
  Greek as now, Norse a little knotted at the corners, Japanese a dry brush
  stroke. Only if it reads at button size.
- What does not change: the typeface (IM Fell DW Pica), the layout, the size
  and place of every control, 44 pt targets, VoiceOver labels, dark only, no
  stock chrome. A pack supplies colours and at most one stroke, never
  layout or code that draws controls.
- Chrome text meets the same contrast floor in every tradition.
- The Gallery and the parts of Home that belong to no tradition keep the
  Greek look, which is the app's own.

## Music for each tradition **(decided; the particulars are calls)**

The music is generated in the app from a scale and a plucked voice. A pack
names its own: the scale, the register, how the pluck sounds and how sparse
it is. It stays quiet, under the voice, never looping, shaped by the scene's
mood as now. No recordings, no imitation of a named piece.

- Greek: as now.
- Japanese: a five-note scale of the kind used for koto music, a brighter
  pluck with a longer ring, sparser.
- Norse: a narrow minor scale over a drone, a darker pluck nearer a lyre.

Both to be chosen by ear by the owner, from the app, before they are fixed.

## Checks

- Greek fingerprints unchanged at every step.
- Fingerprints recorded for each new story in both layouts, as for Greek.
- The pack rules of the open-contribution design apply to both new packs:
  every cast entry draws inside the panel in every pose; bands add up;
  figure and ground far enough apart to read by day and by firelight; at
  least two stories; stories pass the story rules; weaving is the same twice.
- New, for the devices: the serpent is one connected line from tail to head
  in both layouts for every story and several seeds; the Japanese stream is
  one connected line likewise; no scene's figures are hidden by mist or
  serpent.
- Looked at by the owner, on a shared page with the pictures: each cast
  sheet, each story in both layouts, by day and by firelight. Then on a
  device: legibility at arm's length, firelight dim enough to sleep beside,
  turning mid-story, touch glow on light-on-dark figures.

## Later

- More stories: Kaguya-hime, Urashima Tarō; Thor's journey to Utgard, the
  building of Asgard's wall.

## Left to the builder

- The shape of the engine openings, and whether the Norse two-height staging
  is worth its cost.
- Exact colours, tuned in `loom-preview` against the contrast rule.
- The final cast lists: add what the stories need, drop what they do not.
- Whether a Japanese hanging cloth steps the land downward as described or
  finds a better reading of a hanging scroll.

## For the owner

1. Choose a voice for each tradition from the samples on the checklist page.
2. Mockups of each tradition's look, and of Home, when they are made.
3. The music of each tradition, by ear, when it can be heard in the app.
4. The four stories cost about 11,000 credits to record. Asked separately,
   after the voices are chosen and the stories are final.
