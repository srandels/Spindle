# Norse myths

Myths of the old north, woven the way the north wove its own stories: in three dyes on undyed linen, inside the coils of a serpent. The third tradition made for Spindle.

## How it looks

Long before these myths were written down, people in Scandinavia hung narrow woven strips along the walls of their halls and told stories in them. A few survive: the Oseberg tapestry (buried in 834), the Överhogdal weavings (about 1100) and the Skog tapestry (1200s). The same people raised carved and painted stones, and on the later ones a serpent runs round the edge as a band, with the picture inside it. This cloth puts the two together.

- **Three dyes and bare linen.** Woad blue, madder red and weld yellow on an undyed ground: the dyes found in the old weavings. By firelight the ground goes dark and the blue turns pale.
- **Flat figures, cut apart by a line.** Nothing is shaded. A shape laid over another keeps one thread of bare ground round it, as a stone carver's cut parts an arm from the body behind. The pale wools are edged in blue so that they read on linen.
- **No gap left empty.** The old weavers put a small mark in every space: a lozenge, a cross of five threads, three dots. So does this cloth, more thickly in wonder and storm, and in blue alone when the mood is dark.
- **The serpent is the frame.** Its body is a band of even width, red with a blue edge and a row of yellow dots, as on the Jelling stone and the rune stones of Uppland, with the runes left out. It runs down both edges and crosses itself between scenes. Mood shows in how often it knots: once when calm, three times in wonder, five in storm, and a tight plait when dark.
- **It ends by taking its own tail.** Where the story closes, the head comes round and bites the tail, and from there the edge is a plain two-colour cord. The serpent that circles the world with its tail in its mouth is from Snorri's Edda. No carving of the Viking Age shows it so; on the stones head and tail are tied with a knot. The ending is the text's picture in the stones' drawing.
- **The endless loom has no end**, so there the serpent runs on.

The style id is `norse-serpent`, drawn by the dressing in `Sources/Serpent.swift`. People are drawn in `Sources/Folk.swift` and animals, places and things in `Sources/Things.swift`, both with the helper in `Sources/Wool.swift`.

### Who is who

Almost no god has a sure portrait from the Viking Age. Each figure is built from what is sure (how men and women were drawn on the Gotland picture stones and the small silver figures, and what they wore), with the one mark the texts give.

| Figure | Known by | From |
|---|---|---|
| Odin | broad hat, cloak, long white beard, a high seat | Snorri and the sagas |
| Thor | red beard, broad belt, the hammer | the sagas; the hammer's shape from pendants such as the one from Købelev, which names itself a hammer |
| Loki | curled moustache | the Snaptun stone, probably Loki |
| Frey | yellow tunic, red cloak | our own choice |
| Sif | gold hair to her feet; a kerchief when it is gone | Snorri |
| Idun | apron dress, a box of apples | Snorri says a chest of ash wood |
| Freyja | feather cloak, a broad necklace | Snorri |
| The dwarves | a smith's apron | no early source calls dwarves small, so they are as tall as anyone |

Women have their hair in a knot at the nape and a gown that trails behind, as on the stones and the silver figures. Nobody has horns on a helmet: that is a costume of the nineteenth century.

### With respect

These stories belong to the history of the Nordic countries, and to people who honour the old gods today. Some of the old north's signs have also been taken up, in the last hundred years, by people who preach hatred. This cloth gives them nothing to borrow.

- **No runes, anywhere.** No text is woven on any Spindle cloth, and several single runes are now used as hate signs.
- **None of these, though some are found on genuine Viking Age things:** hooked crosses of any kind (there are some on the Oseberg weaving itself), the three linked triangles called the valknut, a cross in a ring or sun wheel, the wolf hook. The sun here is a plain disc with dots round it. The small filler marks were chosen, and looked over as woven, so that none of them, and no gap between repeats, makes one of those shapes.
- **Thor's hammer is a thing in a story**, held in a hand, never a badge on its own.
- **The eagle is a bird in flight**, never the spread, front-facing eagle of a coat of arms.
- We say "Norse myths" and not "Viking": the stories are older and wider than the raiders.

It copies no artist's work and traces nothing. The drawings follow the public grammar of the old pieces, which are in museums in Oslo, Östersund, Stockholm, Visby and Copenhagen.

## Where the stories come from

Both are retold in new words from Snorri Sturluson's Prose Edda, in the English of Arthur Gilchrist Brodeur (1916), and each was checked against it. They are told for bedtime, and where they leave Snorri they do it by leaving out, not by changing who did what.

- *Sif's golden hair* (Skáldskaparmál, chapter 35). Kept: Loki cuts the hair for mischief; the sons of Ivaldi make the hair, the spear Gungnir and the ship Skidbladnir; Loki wagers his head with Brokk that Brokk's brother Sindri cannot do as well; a fly bites three times; the boar, the ring Draupnir and the hammer with the short handle; the gifts go to the same gods; Loki keeps his head because he never wagered his neck. Changed: Snorri does not say the fly is Loki, and neither do we, though ours has "a look of Loki about it". Snorri ends with Brokk sewing Loki's lips shut; we stop before that. Snorri does not say dwarves are small, and neither do we.
- *Idun's apples* (Skáldskaparmál, chapter 1). Kept: Loki stuck to the eagle and his promise; Idun lured beyond the wall; the gods growing old; Freyja's feather cloak; Thjazi out at sea; Idun turned into a nut; the fire on the wall. Changed: Snorri begins with Odin, Loki and Hœnir cooking an ox that will not cook, which we leave out. Brodeur has "hawk's plumage" where the Old Norse word means a falcon's; we say falcon. Snorri never says the apples are golden, and we do not. In Snorri the gods kill Thjazi at the gate; here he comes down singed "and troubled the gods no more".

## What is here

| Folder | What it holds |
|---|---|
| `Stories/` | The scripts, `<id>.story`. |
| `Narration/` | Recordings, `<id>.m4a`, with the time of each word in `<id>.timings.json` and who speaks in `<id>.credits.json`. |
| `Motifs/` | Ornament charts. |
| `Sources/` | The pack, its style and dressing, and the cast. |
| `Tests/` | What is particular to this tradition. |

## Who made it, and what you may do with it

Made by Sam Randels with Claude. The code is under the MIT licence. The stories and charts are under CC BY 4.0 (`LICENSE-CONTENT`). The recordings are not: they are all rights reserved, as `Narration/NOTICE.md` explains.
