# Three looms: Norse and Japanese traditions beside the Greek (design)

Date: 2026-12-14. Status: approach and outline approved by the owner in
conversation; this document is the written form, for the owner to correct.

Builds on `2026-12-14-mythic-loom-design.md` (the app) and
`2026-12-14-open-contribution-design.md` (tradition folders, called packs).
Written against `main` at `59780c8`. Both packs, with their first two stories
and recordings, have since been built and merged. Home by tradition, a look
and an endless loom for each, and music for each have not.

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
  and the owner chose by ear: Hansi for Norse and Satsuki for Japanese, with
  Carin and Kei liked for more stories (see "A voice for each tradition").
- **The first stories** are the four named below, and their drafts were
  approved. They are now in each pack's `Stories` folder.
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
| Drawn from | Attic black-figure pottery | Rune stones, Gotland picture stones, the Överhogdal and Oseberg weavings | Irezumi, the full-body tattoo, and the woodblock prints it grew from |
| Scenes are | A procession in a register | A picture held inside a loop of the serpent | The main pictures of one unbroken composition |
| Between scenes | A band of key pattern | The serpent's knot | The background: wind bars, waves and cloud |
| The running thread | A thin thread wandering through | A thin thread, as Greek; the serpent runs beside it | A thin thread, as Greek; the background flows around it |
| Mood shows in | Which way the key turns, width of rays | How tightly the serpent knots | What the background is: wind, cloud, wave or heavy black |
| The end | The thread runs out | The serpent bites its tail | The background closes to a clean edge |

### Norse: the serpent

On rune stones a serpent's body forms the band that frames the stone. Here
it frames the story.

- One serpent runs the whole length of the cloth, folded double **(call)**.
  Its bend is at the first pick; from there the two halves of its body run
  down the two selvedges of a hanging cloth (the top and bottom bands of a
  frieze) and cross over each other between scenes. Each scene therefore
  sits inside a loop of its body. Head and tail are both at the far end.
- The thin wandering thread stays, as in every tradition. The serpent is a
  second unbroken line beside it, bent double, with a head and a tail.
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

### Japanese: one skin **(asked for by the owner)**

The owner asked that this cloth look and feel like irezumi, the Japanese
full-body tattoo. It suits the weaving better than the picture scroll first
proposed, and keeps what was good in it: no frames, one unbroken piece.

Irezumi took its pictures from the woodblock prints of the nineteenth
century, above all Utagawa Kuniyoshi's heroes, and Momotarō is one of its
old subjects. A full piece has two parts. The main pictures (a hero, a koi,
a peony) are drawn large in heavy black line. Behind and between them runs
the background, *gakubori*: bars of wind, rolling cloud, and waves with
fingered crests, shaded from black to bare skin. The background is what
makes many pictures one piece. That is this tradition's storytelling device.

- **The background never stops.** Wind bars, cloud and wave run behind every
  scene and straight through the space between scenes, where Greek weaves
  its key pattern. Scenes are not framed; the story's pictures sit in one
  continuous field, as on a back or a sleeve.
- **Black is the body of it.** The background is black, and bare ground is
  what the tattooer chose to leave out. A wind bar has one hard edge and
  fades to skin on the other; a cloud is bare skin in a black sky; a wave is
  a bare, clawed crest over a black hollow.
- **One season to a story (asked for by the owner).** A tattoo that sets
  cherry beside maple has two seasons on one body, and the tradition counts
  that a fault. Each story names its season once, and the same thing drifts
  through every scene and crossing of it, in the accent red or as bare
  skin: blossom in spring, stars in the summer night, maple in autumn, snow
  in winter. Momotaro is told in spring, when the peach is in flower.
  Tanabata is told on its own summer night, under its own stars.
- **The endless loom is a cherry blossom storm (decided by the owner).**
  With no story on the cloth it is always spring, and blossom and loose
  petals blow thick through wind and cloud, an old subject of the art
  (*sakura fubuki*).
- **Mood changes the weather, never the season.** Calm: long level wind
  bars with open ground between. Wonder: cloud that opens. Storm: cloud
  driven close, wind bars packed, a crack of lightning. Dark: heavy black
  with little bare ground, as in the oldest pieces.
- **The order of the world.** What is low in the world is low in the piece:
  water or stone at a scene's foot, wind, cloud and lightning above it.
  Water is drawn only where the scene has water in it (a river, the sea, a
  boat, an island), lying low when calm and lifted by a storm. On dry land
  the foot of the scene is stone.
- **One story, one piece.** Everything in a scene belongs to its tale or
  sits with it by old custom (the peach with Momotaro, pine with the road).
  The cast of a story is checked against this when the story is written, as
  a tattooer would refuse a snake in the snow.
- **Every picture keeps a rim of bare ground** between it and the
  background, the way a tattooer leaves skin around a figure so it reads.
- **Figures are drawn as the prints draw them**: a heavy black outline,
  flat black and bare-ground shapes, grey shading inside, red kept for a few
  things (the peach, the oni, a banner). Larger and bolder than the Greek
  figures, fewer to a scene.
- **Shading is done with thread.** Irezumi's graded shading (*bokashi*) is
  woven as a dither of black and grey threads thinning into bare ground.
  Four thread colours are enough for it.
- **Edges** end the way a piece ends on the body: the background stops a
  little short of the edge of the cloth in a row of round lobes, the peony
  edge (*botan-giri*), leaving a band of bare ground. One kind of edge for
  the whole cloth, and no patterned selvedge.
- **The end**: after the last scene the background closes to the same clean
  scalloped edge, and the cloth beyond it is bare.
- The thin running thread stays, as in every tradition, and passes through
  the background.

With respect: irezumi is a living art with living masters, and has been
looked down on in its own country. This cloth draws on the tradition's
public sources, the prints, and on its general grammar. It copies no
artist's piece, uses no crime-film imagery, and the pack's README names its
sources.

Palette **(call; to be tuned by eye)**: bare ground the colour of unbleached
paper, sumi black, a blue-grey for shading and background, vermilion.

| Slot | Day | Firelight |
|---|---|---|
| Ground | `#E8D8BE` | `#100E0D` |
| Figure | `#16181D` | `#9AA0A8` |
| Light | `#5F6E7E` | `#3E4651` |
| Accent | `#C5382B` | `#7E2A20` |

By firelight the ground goes dark and the line glows grey, as Greek's does.

Cast **(call)**: Momotarō, old man, old woman, a girl, a young man, a
princess, a lord, an oni, a child; dog, monkey, pheasant, ox, magpie, crane,
turtle, hare, koi; peony; farmhouse, loom, boat, bridge, gate, pine, plum tree, bamboo,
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

Style id: `japanese-irezumi`. Pack id: `japanese`.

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
- The owner chose by ear from three short samples a tradition, the same
  paragraph read by each, on the shared page:

  | Tradition | Narrator | Library voice | Tells |
  |---|---|---|---|
  | Norse | `man` | Hansi, a Swedish speaker | Sif, Idun |
  | Norse | `woman` | Carin, a Swedish speaker | Later stories |
  | Japanese | `woman` | Satsuki, a Japanese speaker | Momotaro, Tanabata |
  | Japanese | `man` | Kei, a Japanese speaker | Later stories |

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

None of it may change what Greek weaves: every Greek fingerprint stays as
it is. A style that asks for nothing is woven exactly as today.

A style may carry a **dressing**: its own drawing of everything on the cloth
that is not the scene's figures. The weaver asks it for four things and
falls back to today's bands wherever it declines.

1. **The crossing**: the space between two scenes (24 picks of border on a
   hanging cloth, the 12-pick gap on a frieze). The dressing is told the
   moods on each side, which scene comes next, whether the story has just
   ended, where the running thread passes, the story's id and the names of
   everything in the scene (so that a pack can keep one season through a
   story and put water only under a boat). The serpent's knot and the
   tattoo's background are both this.
2. **The edges**: the selvedge of a hanging cloth and the bands above and
   below a frieze, drawn pick by pick, so a serpent can run along them.
3. **The backdrop**: what lies behind a scene's figures. The weaver lays it
   only on open ground, never inside a figure, and keeps a rim of bare
   ground around everything the composer drew.
4. **No Greek marks.** The rosettes, crosses, diamonds and zigzags scattered
   in empty ground are the vase painters'. A style says whether it wants
   them; its own ornament charts are scattered either way.

Not opened **(call, changed from the first draft)**: the running thread.
One thin thread wanders unbroken through every cloth in every tradition. It
is the app's own signature, and the serpent and the tattoo's background are
drawn by the dressing beside it.

Touch regions, word timing, both layouts, turning mid-story, Reduce Motion,
the kept mistake and saved cloth work for every style without special cases
in the app.

Sizes are fixed for every style **(call)**: 240 and 178 threads across, 152
and 236 picks a scene, 24 picks of register border, 12 of frieze gap, 8
threads of selvedge. Stored cloth and turning mid-story rest on them.

**Endings (call).** A style may weave a tailpiece after the last word: the
crossing that follows the last scene, in which the serpent bites its tail or
the background closes. It comes after the story's last pick, so word
timing is untouched. Greek has none. After it the cloth carries on as it
does today, in its own tradition's style and calm cast: the border goes on
in its calm form (an open serpent band with no head, level wind bars).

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
4. **Japanese pack**: style, the tattoo's background, cast sheet, two stories. Pictures
   to the owner likewise.
5. **Home with three traditions, and a look for each**: mockups to the
   owner first, then build. Each tradition's endless loom is chosen here.
6. **Music for each tradition**: a pack names its scale and pluck; chosen by
   ear.
7. **Voices**: chosen. The recordings follow once the stories are final, one
   recording pull request a tradition.

Pieces 3 and 4 can run side by side once 2 is merged; each stays inside its
own pack folder.

## Home **(call; to be shown as mockups before building)**

The open-contribution design left this for when a second tradition exists.
Proposal: stories grouped by tradition, each group headed by the tradition's
name and a short strip of its own border in its own colours (key pattern,
serpent, wind bars) and ending with that tradition's endless loom, then the
sleep timer and Gallery as now. No
tabs, no picker, no new chrome. Gallery is unchanged: each saved cloth is
already shown in the colours of the style it was woven in.

## A look for each tradition **(decided; the particulars are calls, to be shown as mockups)**

The session, the controls and a tradition's part of Home take their colours
from the tradition being told, as the cloth does.

- A pack names its chrome colours beside its thread colours: a dark
  background and a text colour, by day and by firelight, in place of Kiln and
  Parchment. Proposed: Norse, a near-black blue with bleached-linen text;
  Japanese, sumi black with paper-coloured text and vermilion marks. Greek keeps Kiln and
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
  in both layouts for every story and several seeds; the tattoo's
  background is unbroken across every crossing; no scene's figures are
  hidden by background or serpent, and each keeps its rim of bare ground.
- Looked at by the owner, on a shared page with the pictures: each cast
  sheet, each story in both layouts, by day and by firelight. Then on a
  device: legibility at arm's length, firelight dim enough to sleep beside,
  turning mid-story, touch glow in each tradition.

## Later

- More stories: Kaguya-hime, Urashima Tarō; Thor's journey to Utgard, the
  building of Asgard's wall.

## Left to the builder

- The shape of the engine openings, and whether the Norse two-height staging
  is worth its cost.
- Exact colours, tuned in `loom-preview` against the contrast rule.
- The final cast lists: add what the stories need, drop what they do not.
- How the tattoo's shading is dithered so that it reads as a gradient at
  thread size and not as noise.

## For the owner

1. Mockups of each tradition's look, and of Home, when they are made.
2. The music of each tradition, by ear, when it can be heard in the app.
3. The four stories cost about 11,000 credits to record. Asked separately,
   once the stories are final.
