# Norse myths

Myths of the old north, woven the way the north wove its own stories: in three dyes on undyed linen, inside the coils of a serpent. The third tradition made for Spindle.

## How it looks

Long before these myths were written down, people in Scandinavia hung narrow woven strips along the walls of their halls and told stories in them. A few survive: the Oseberg tapestry (buried in 834), the Överhogdal weavings (about 1100) and the Skog tapestry (1200s). The same people raised carved and painted stones, and on the later ones a serpent runs round the edge as a band, with the picture inside it. This cloth puts the two together.

- **Three dyes and bare linen.** Woad blue, madder red and weld yellow on an undyed ground: the dyes found in the old weavings. By firelight the ground goes dark and the blue turns pale.
- **Flat figures, cut apart by a line.** Nothing is shaded. A shape laid over another keeps one thread of bare ground round it, as a stone carver's cut parts an arm from the body behind. The pale wools are edged in blue so that they read on linen.
- **No gap left empty.** The old weavers put a small mark in every space: a lozenge, a cross of five threads, three dots. So does this cloth, more thickly in wonder and storm, and in blue alone when the mood is dark.
- **The serpent is the frame.** Its body is a band of even width with a blue edge, as on the Jelling stone and the rune stones of Uppland, with a plain pattern where the runes would be. It runs down both edges and crosses itself between scenes. Mood shows in how often it knots: once or three times when calm, more in wonder and storm, and a tight plait when dark.
- **It ends by taking its own tail.** Where the story closes, the head comes round and bites the tail, and from there the edge is a plain two-colour cord. The serpent that circles the world with its tail in its mouth is from Snorri's Edda. No carving of the Viking Age shows it so; on the stones head and tail are tied with a knot. The ending is the text's picture in the stones' drawing.
- **The endless loom has no end**, so there the serpent runs on.

The style id is `norse-serpent`, drawn by the dressing in `Sources/Serpent.swift`, with the night's choices in `Sources/Hide.swift`. People are drawn in `Sources/Folk.swift`, animals in `Sources/Beasts.swift`, places in `Sources/Places.swift` and other things in `Sources/Things.swift`; what no story names is in `Sources/Wild.swift` and `Sources/Yard.swift`, all with the helper in `Sources/Wool.swift`.

### What a night decides

No two cloths are alike, and each keeps its own choices from the first scene to the last.

- **The serpent** (`Sources/Hide.swift`): eight patterns of skin, four wools, four ways to coil, four places for the knots, five fillings between its two halves, four heads, eight families of small marks at three spacings, seven bands under the feet, and three cords for after the story.
- **The weaver's mark.** In the first border the serpent makes one small loop, and in it is a little figure that belongs to this cloth alone.
- **Clothes** (`Sources/Dress.swift`): the dye, the pattern and its wool, woven bands, hair, beards, cloaks and brooches, beads, leg windings and a little of the build. What someone is known by never changes: Thor keeps his red beard and blue tunic, Odin his hat, Sif her hair. Nor do the clothes of those who are in the cast under two names, such as Tyr before and after the wolf.
- **Things**: the sail, shields and stem of the ship, the gables, thatch, boards and door of the hall, the coat of the horse, the shape of the mountains, the waves, the flowers in the grass, the sun and the stars, the smithy, and more.
- **Who else is there** (`Sources/World.swift`): where there is room, a seal on the shore, a hen in the yard, an elk in the wood. One creature keeps each cloth company and turns up again and again. A few are seldom seen.
- **What is hidden.** On some nights there is also something very small that nobody mentions, from `Details/`. Most cloths have none.

The first choice of everything is how it was first drawn.

### What stays out, and why

Whatever joins a scene must not seem to be part of the story. Each script names what stays out of it, in its `without:` line.

| Story | What stays out | Why |
|---|---|---|
| `fenrir` | fox, dog, bear, and whatever a wolf would hunt; whale, seal, sea birds, drying fish | The wolf is the story, and no beast there is his kin or his prey. A bear's sinews went into the ribbon. The water is a lake. |
| `fishing` | whale, salmon, drying fish, otter, reeds, cow | Whatever is in that sea is the Serpent, and Hymir pulls up nothing before Thor does. The ox is the only beast. |
| `hammer` | every bird, the salmon | A bird would be Loki in the falcon's feathers, and the eight salmon are eaten at the feast. |
| `idun` | every bird, squirrel, rowan, salmon, seal | The eagle is the giant, the falcon is Loki and Idun is a nut. No other red fruit, and nobody else in the sea. |
| `mead` | barrels, cauldron, churn, beehive, the smith's bars, tools and sparks; birds | Three vessels hold the mead and no others, and nothing is forged. Odin is an eagle at the end. |
| `mimir` | squirrel, elk, reindeer, crane, hen, otter, salmon, owl, birch, rowan | The Ash has creatures of its own, and no tree stands beside it. Nothing with two round eyes may watch Odin give one. |
| `sif` | seal, puffin, gull, otter, salmon, whale, reeds, drying fish, beehive | The ship is a gift, shown indoors. Loki comes to the forge as a biting fly, so there are no bees. |
| `skadi` | sheep, dog, fox, birds, skis, the white reindeer | Goat, wolf, gull and swan each have their own part. The skis are hers. |
| `utgard` | mouse, hare, whale, cow, chest, churn, loom, old man | The cat is the Serpent and the race is Thjalfi's. Old Age has a shape of her own, and a bag tied shut is the only baggage. |
| `wall` | elk, reindeer, cow, sledge, fence, swallow | A strange beast with hooves would be Loki. Only the horse hauls, only one wall goes up, and swallows come with the summer that ends the bargain. |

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
| Heimdall | all in undyed wool, a red cloak | the Lay of Thrym calls him the brightest of the gods |
| Tyr | dark hair, yellow tunic; after the wolf, no right hand (`tyr-one-hand`) | Snorri |
| Njord | white beard, bare pale feet | Snorri gives him the fairest feet; the rest is ours |
| Skadi | a red fur collar; helmet and spear (`skadi-armed`), or skis and bow (`skadi-skis`) | Snorri |
| Thor as a bride, Loki as her maid | veil, necklace and keys over a red beard; a kerchief and the same curled moustache | the Lay of Thrym |
| Mimir | an old man in a long gown, with a horn | the horn is Snorri's |
| Kvasir | a long yellow gown | our own choice |
| Fjalar and Galar | dwarves with caps and no apron | our own choice |
| Gunnlod | yellow and red, hair tied up | our own choice |
| The giants | a head and more above the gods, broad, with big hands. Skrymir has a ragged yellow collar, Utgarda-Loki a crown and a yellow robe, Thrym a red cap and a fur, Hymir a long pale beard, Suttung a red one, the builder a mason's apron | Snorri says how big; the clothes are ours |
| Logi, Hugi, Elli | hair of flame; no colour at all; an old woman bent over | Fire, Thought and Old Age, as Snorri explains them |
| Thor as a boy, Thjalfi, Roskva, the farmers, a norn | plain clothes | Snorri names them and says little more |

Of beasts there are Sleipnir with his eight legs (and the foal and the mare), Thor's two goats and their cart, Hymir's ox, Fenrir as a cub, grown and bound, the grey cat, the Midgard Serpent awake and asleep, a snake, a swan and a gull. Of places and things: the half-built wall and the sledge of stones, the castle of Utgard, Skrymir asleep and his glove, an oak, a pine, the trough and the feast table, Mimir's well (with the eye in it, or without), the three vessels of mead, a cliff with a bore-hole, the curtain with the gods' feet below it, the fishing boat, snow and a hayfield. Of what no story names there are the hare, hedgehog, mouse, squirrel, otter, fox, bear, elk, reindeer (and a white one), owl, ptarmigan, crane, sheep, cow, hen, dog, seal, salmon, whale, puffin, swallow and wild geese; a turf house, a storehouse on posts, a rack of drying fish, a beehive, a warp-weighted loom, a cauldron over its fire, barrels, a churn, a chest, an oil lamp on a spike, bars of metal, a woodpile, a wattle fence, a sledge, skis and a picture stone; birch, rowan, ferns, mushrooms and reeds; clouds and the northern lights; and under a roof, sparks, a hanging lamp, herbs drying on a beam, a rack of smith's tools and the roots of some tree above. And ten people at their own work: a fisher, a spinner, a weaver, a child, a harper, a smith's boy, a shepherd, a milkmaid, a skier and an old man. In the hand: lyre, distaff, fishing rod, fish, basket, bucket, crook, tongs, scythe, whetstone, auger, ribbon, chain, bow, food bag and the long horn.

The sleeping Serpent has its tail in its mouth, as the edge of the cloth has when a story ends.

Women have their hair in a knot at the nape and a gown that trails behind, as on the stones and the silver figures. Nobody has horns on a helmet: that is a costume of the nineteenth century.

### With respect

These stories belong to the history of the Nordic countries, and to people who honour the old gods today. Some of the old north's signs have also been taken up, in the last hundred years, by people who preach hatred. This cloth gives them nothing to borrow.

- **No runes, anywhere.** No text is woven on any Spindle cloth, and several single runes are now used as hate signs.
- **None of these, though some are found on genuine Viking Age things:** hooked crosses of any kind (there are some on the Oseberg weaving itself), the three linked triangles called the valknut, a cross in a ring or sun wheel, the wolf hook. The sun here is a plain disc with dots round it. The wheel of Thor's cart is a solid disc with studs, and has no spokes, so that it cannot be taken for one. The weaver's mark is made by chance, so each is checked, and one that would look like a cross in a ring, a spoked wheel or one large cross gives way to another. The picture stone has a ship and a horse on it, and no writing. The small filler marks were chosen, and looked over as woven, so that none of them, and no gap between repeats, makes one of those shapes. That goes for runes too: a tiny plant is drawn with leaves and a tiny fir with a thick foot, since a bare stem with arms, or an arrow on a stick, is a rune at that size. A test looks for both.
- **Thor's hammer is a thing in a story**, held in a hand, never a badge on its own.
- **The eagle is a bird in flight**, never the spread, front-facing eagle of a coat of arms.
- We say "Norse myths" and not "Viking": the stories are older and wider than the raiders.

It copies no artist's work and traces nothing. The drawings follow the public grammar of the old pieces, which are in museums in Oslo, Östersund, Stockholm, Visby and Copenhagen.

## Where the stories come from

All but one are retold in new words from Snorri Sturluson's Prose Edda, in the English of Arthur Gilchrist Brodeur (1916). *The stolen hammer* is from the Lay of Thrym in the Poetic Edda, in the English of Henry Adams Bellows (1923). Each was checked against its source. They are told for bedtime, and where they leave the source they do it by leaving out, not by changing who did what.

- *Sif's golden hair* (Skáldskaparmál, chapter 35). Kept: Loki cuts the hair for mischief; the sons of Ivaldi make the hair, the spear Gungnir and the ship Skidbladnir; Loki wagers his head with Brokk that Brokk's brother Sindri cannot do as well; a fly bites three times; the boar, the ring Draupnir and the hammer with the short handle; the gifts go to the same gods; Loki keeps his head because he never wagered his neck. Changed: Snorri does not say the fly is Loki, and neither do we, though ours has "a look of Loki about it". Snorri ends with Brokk sewing Loki's lips shut; we stop before that. Snorri does not say dwarves are small, and neither do we.
- *Idun's apples* (Skáldskaparmál, chapter 1). Kept: Loki stuck to the eagle and his promise; Idun lured beyond the wall; the gods growing old; Freyja's feather cloak; Thjazi out at sea; Idun turned into a nut; the fire on the wall. Changed: Snorri begins with Odin, Loki and Hœnir cooking an ox that will not cook, which we leave out. Brodeur has "hawk's plumage" where the Old Norse word means a falcon's; we say falcon. Snorri never says the apples are golden, and we do not. In Snorri the gods kill Thjazi at the gate; here he comes down singed "and troubled the gods no more".
- *The wall of Asgard* (Gylfaginning, chapter 42). Kept: the builder and his price of Freyja, the sun and the moon; one winter, and no help but his horse Svadilfari; Loki's advice; three days left and only the gate to do; Loki as a mare, and the horse running after; the builder's rage, the broken oaths and Thor's hammer; Loki as the mother of the eight-legged foal. Changed: the builder's death is told in a sentence. That the gods finished the gate themselves is ours.
- *Thor at Utgard* (Gylfaginning, chapters 44 to 47). Kept: the goats that are eaten and get up again, and the lame one; Thjalfi and Roskva; the glove, the food bag and the three blows; Loki's eating, Thjalfi's running, the horn, the cat and the old woman, and what each of them really was; the castle that is gone when Thor lifts his hammer. Changed: the killing of the goats is passed over lightly, and Thor is less terrible to the farmer. The last evening on the beach is ours, made from Snorri's remark that the ebb tide is what Thor drank.
- *Thor goes fishing* (Gylfaginning, chapter 48). Kept: Thor as a boy; Hymir's scorn; the head of the biggest ox for bait; the rowing too far; Thor's feet through the boat and on the sea bed; Hymir cutting the line; the hammer thrown after the Serpent; Hymir knocked overboard and Thor wading home. Changed: the ox dies out of sight. Snorri is not sure what became of the Serpent, but thinks it lives. So do we, and we let it go to sleep.
- *The stolen hammer* (the Lay of Thrym). Kept: the order of every scene, from the waking to the hammer on the bride's knees; the feather cloak; Freyja's rage and her burst necklace; Heimdall's idea and Loki's argument for it; the ox, the eight salmon and the three barrels; the eight nights without food or sleep. Changed: the poem ends with Thor killing Thrym, his sister and all the giants. We say that it was the end of Thrym and that the rest "went the same way", and we leave out the sister's death. The drive home is ours.
- *Skadi and Njord* (Skáldskaparmál, chapter 1, for the marriage; Gylfaginning, chapter 23, for the nine nights). Kept: Skadi coming armed for her father; a husband chosen by his feet; Baldr hoped for and Njord found; Loki and the goat; her father's eyes as two stars; nine nights in the mountains and nine by the sea; the wolves, the swans and the gull; skis and bow. Changed: we do not say where on himself Loki tied the cord, only that it was not sensible. Their last talk and kind parting are ours; Snorri says only that she went back up to the mountain.
- *The binding of Fenrir* (Gylfaginning, chapter 34). Kept: Loki's three children; Tyr alone daring to feed the wolf; the two iron chains; the ribbon Gleipnir and its six things; the island in the lake; the wolf's doubts and his condition; Tyr's hand, and that all laughed but he; the stone that holds the ribbon; that the gods would not stain their holy place with his blood. Changed: we leave out the sword they set in his jaws and, except for one line, the end of the world. The evenings with Tyr before, and Tyr at the door after, are ours.
- *The mead of poetry* (Skáldskaparmál, chapter 1, Bragi's tale). Kept: the peace made by spitting in a jar; Kvasir; the two dwarves and their lie; the mead in two vats and a kettle; Suttung and the rock in the tide; Gunnlod in the mountain; the nine mowers and the whetstone; Baugi, the summer's work and the drill; the snake; three nights and three sips; the two eagles; the spilled share of bad poets. Changed: Kvasir and the mowers die in a sentence each, and the death of Suttung's parents is only "harm to a giant's family". Snorri says nothing of how Gunnlod felt. That Odin rewarded her badly is his own word, in the poem Hávamál (verses 105 and 110).
- *Odin at Mimir's well* (Gylfaginning, chapter 15). Snorri gives this tale three sentences: whose well it is, the horn, and the eye left in pledge for one drink. All that is kept, with the tree, its three roots and the women at the other well. The rest, what the two old men say and Odin's walk home, is ours.

## What is here

| Folder | What it holds |
|---|---|
| `Stories/` | The scripts, `<id>.story`. |
| `Narration/` | Recordings, `<id>.m4a`, with the time of each word in `<id>.timings.json` and who speaks in `<id>.credits.json`. |
| `Motifs/` | Ornament charts. They are patterns only, because they may stand in any story. |
| `Details/` | Hidden details, `<id>.detail`. Reading them spoils the finding. |
| `Sources/` | The pack, its style and dressing, and the cast. |
| `Tests/` | What is particular to this tradition. |

## Who made it, and what you may do with it

Made by Sam Randels with Claude. The code is under the MIT licence. The stories, charts and hidden details are under CC BY 4.0 (`LICENSE-CONTENT`). The recordings are not: they are all rights reserved, as `Narration/NOTICE.md` explains.
