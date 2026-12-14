# Japanese tales

Folk tales of Japan, woven in the manner of irezumi, the Japanese full-body tattoo. The second tradition made for Spindle.

## How it looks

Irezumi took its pictures from the woodblock prints of the nineteenth century, and a full piece has two parts: the main pictures, drawn large in heavy black line, and the background behind and between them (*gakubori*): bars of wind, rolling cloud, and waves with clawed crests, shaded from black to bare skin. Here the background is what joins the scenes. It runs unbroken behind every scene and through the space between scenes, where the Greek cloth weaves its key pattern.

- **Black is the body of it.** Bare ground is what is left out: a wind bar has one hard edge and fades to bare ground; a cloud is bare ground in a black sky.
- **One season to a story.** Whatever drifts through the piece (blossom, stars, maple or snow) is set once for a story and never changes inside it. Momotaro is told in spring, Tanabata on its summer night. A story's season is named in `Irezumi.storySeasons` in `Sources/JapaneseStyle.swift`; a story not named there is told in spring.
- **Mood changes the weather, never the season.** Calm: long level wind bars. Wonder: cloud that opens. Storm: cloud driven close and a crack of lightning. Dark: heavy black.
- **The order of the world.** Water underfoot only where the scene has water in it (a river, the sea, a boat, an island, the river of stars); stone underfoot on dry land; wind and cloud above.
- **One edge.** The background stops short of the cloth's edge in a row of round lobes, and after the last scene it closes to a clean band of bare ground.
- **The endless loom is a cherry blossom storm** (*sakura fubuki*).
- Shading (*bokashi*) is woven as a dither of black and grey threads thinning into bare ground. By firelight the ground goes dark and the line glows grey.

The style id is `japanese-irezumi`, drawn by the dressing in `Sources/Irezumi.swift`. Figures are drawn as tattoo flash (`Sources/Ink.swift`): a black line round bare ground or a flat fill.

### With respect

Irezumi is a living art with living masters, and has long been looked down on in its own country. This cloth draws on the tradition's public sources (the woodblock prints of the Edo period, above all Utagawa Kuniyoshi's, and the general grammar of the art: wind bars, cloud, wave, the peony edge, one season to a piece). It copies no artist's piece, traces nothing, and uses no crime-film imagery. There is no text on the cloth.

## Where the stories come from

Each is retold in new words, named in the `source:` line of its script. Both sources are in the public domain.

- *Momotaro, the peach boy*: after Yei Theodora Ozaki, *Japanese Fairy Tales* (1908). This retelling keeps Ozaki's order of events but follows the common telling in three places: the old woman's cakes are millet dumplings (*kibi dango*), the monkey opens the gate from inside, and the oni give their word and are spared rather than taken captive.
- *Tanabata, the weaver and the herdsman*: after Lafcadio Hearn, "The Romance of the Milky Way", in *The Romance of the Milky Way, and Other Studies and Stories* (1905). Hearn's weaver is the daughter of the god of the sky; here he is the king of the sky.

## What is here

| Folder | What it holds |
|---|---|
| `Stories/` | The scripts, `<id>.story`. |
| `Narration/` | Recordings, `<id>.m4a`, with the time of each word in `<id>.timings.json` and who speaks in `<id>.credits.json`. |
| `Motifs/` | Ornament charts. |
| `Sources/` | The pack, its style and dressing, and the cast: people (`People.swift`), and animals, places and things (`Things.swift`). |
| `Tests/` | What is particular to this tradition. |

## Who made it, and what you may do with it

Made by Sam Randels with Claude. The code is under the MIT licence. The stories and charts are under CC BY 4.0 (`LICENSE-CONTENT`). The recordings are not: they are all rights reserved, as `Narration/NOTICE.md` explains.
