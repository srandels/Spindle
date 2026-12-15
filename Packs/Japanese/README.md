# Japanese tales

Folk tales of Japan, woven in the manner of irezumi, the Japanese full-body tattoo. The second tradition made for Spindle.

## How it looks

Irezumi took its pictures from the woodblock prints of the nineteenth century, and a full piece has two parts: the main pictures, drawn large in heavy black line, and the background behind and between them (*gakubori*): bars of wind, rolling cloud, and waves with clawed crests, shaded from black to bare skin. Here the background is what joins the scenes. It runs unbroken behind every scene and through the space between scenes, where the Greek cloth weaves its key pattern.

- **Black is the body of it.** Bare ground is what is left out: a wind bar has one hard edge and fades to bare ground; a cloud is bare ground in a black sky.
- **One season to a story.** Whatever drifts through the piece (blossom, stars, maple or snow) is set once for a story and never changes inside it. Momotaro is told in spring, Tanabata on its summer night. A story's season is named in `Irezumi.storySeasons` in `Sources/JapaneseStyle.swift`; a story not named there is told in spring.
- **Mood changes the weather, never the season.** Calm: long level wind bars. Wonder: cloud that opens. Storm: cloud driven close and a crack of lightning. Dark: heavy black.
- **The order of the world.** Water underfoot only where the scene has water in it (a river, the sea, a boat, an island, the sea bed and what stands on it, the river of stars); stone underfoot on dry land; wind and cloud above.
- **One edge.** The background stops short of the cloth's edge, on most nights in a row of round lobes, and after the last scene it closes to a clean band of bare ground.
- **The endless loom is a cherry blossom storm** (*sakura fubuki*).
- Shading (*bokashi*) is woven as a dither of black and grey threads thinning into bare ground. By firelight the ground goes dark and the line glows grey.

The style id is `japanese-irezumi`, drawn by the dressing in `Sources/Irezumi.swift`. Figures are drawn as tattoo flash (`Sources/Ink.swift`): a black line round bare ground or a flat fill.

### What a night decides

Two people who hear the same tale get two cloths. A night makes these choices once, from its seed, and keeps them from the first scene to the last (`Weather` in `Sources/Irezumi.swift`, `Dress` in `Sources/Wardrobe.swift`):

- **The weather:** five winds (drifting, broad and fine bars, bars that curl at the end, and the stacked mist bands of old picture scrolls), four clouds, four waters, three kinds of ground, five edges, three weights of black, and four ways of drawing the season. The season itself is the story's and never changes.
- **Dress:** the colour of cloth, its pattern (stripes, checks, waves, hemp leaf, crests, scattered leaves, arrow feathers, dots, lattice, scales), hems, sashes, hair and hats, and small differences of build. What tells who someone is stays: Momotaro's red jacket and peach, Kaguya's hair, Kintaro's bib.
- **Places and animals:** the shape of a pine, the roof of a farmhouse, the painting on a screen, the cloth on a loom, the spots on a dog. Shiro never has any.
- **Who comes by:** guests where there is room, and one companion for the night. `Sources/World.swift` says who belongs where, and what belongs to which season; each story's `without:` line says what stays out of it. No person is ever a guest.
- **Now and then, something hidden:** most nights nothing, and at most two. They are in `Details/`, and reading the files spoils the finding.
- **The weaver's mark:** a small vermilion figure in a round crest at the head of the cloth, where a painter would set his seal.

### What stays out, and why

Guests and companions come by themselves, so each story names in its `without:` line what must not. Out of season comes first: a test says which names a story must add. `sheaves` and `lotus` are the usual ones, then spring's flowers and creatures in the autumn and winter tales. The rest would mean something nobody meant:

| Story | Stays out | Why |
|---|---|---|
| `momotaro` | other animals, crane, far sails | Any beast on the road would be one more companion. On the way to the island they saw only water. |
| `tanabata` | nothing to name | The magpies are the only birds in it. No other bird, flower or wheel belongs in the sky's country (`.heavens`), so none can come. |
| `kaguya` | moon, stars, fireflies; hare in the moon, frog, fox, tanuki; swallow, cranes; cloth rack | Nothing may shine before the moon does. She alone is not what she seems. The swallow has a part of its own, and a robe on a rack could be taken for the feather cloak. |
| `jellyfish` | crab, octopus, stars, far sails | A crab beside a monkey is another tale. The octopus is the doctor. |
| `urashima` | far sails, cherry tree, shells, cat, tanuki, frog | No boat was near. The spring in the palace is a wonder, so it must not be ordinary. |
| `kintaro` | other animals; stepping stones, waterwheel, kite | He knows every animal on the mountain by name. There was no way over the river until he made one. |
| `sparrow` | cat, crow, fox, tanuki; umbrella | What eats sparrows, and what could be taken for something out of the box. |
| `withered-trees` | everything in flower; fox, tanuki, hare, frog, crow; shrine, stone lantern | Nothing may flower before the ashes fall. Nothing may be taken for Shiro, or for his grave. |
| `mirror` | well, pond, water jar; crow, fox, tanuki, stone lantern | Nobody there had ever seen their own face, so there is no water to look in. Nothing speaks of a death out loud. |
| `fish-hook` | bream, octopus; deer, fox, tanuki, cranes, geese | The bream has the hook, and the octopus gives evidence. The hunter comes home with nothing, so there is no game about. |

A hidden detail names the stories it stays out of in its own `not-in:` line.

### With respect

Irezumi is a living art with living masters, and has long been looked down on in its own country. This cloth draws on the tradition's public sources (the woodblock prints of the Edo period, above all Utagawa Kuniyoshi's, and the general grammar of the art: wind bars, cloud, wave, the peony edge, one season to a piece). It copies no artist's piece, traces nothing, and uses no crime-film imagery. There is no text on the cloth.

## Who and what is in the cast

`swift run --package-path Packs loom-preview --pack japanese cast cast.png` draws all of it. Beyond the first two stories' figures:

- **People:** Kaguya (hair to her hem), the emperor (upright tail to his cap), a samurai (two swords, wide shoulders), a fisherman in a straw skirt and the same man old, the sea princess (a red scarf that floats), the sea king (a dragon on his head), Kintaro (a red bib and nothing on it), a mother, a daughter, a little girl, a villager (red headcloth), the bad neighbour, a sparrow in kimono, and the two brothers, hunter and fisher, with their knees tied in the old way.
- **Held:** axe, bow, bowl, box, branch, hoe, hook, jewel, letter, mallet, mirror, rod.
- **People no story names:** a farmer in a sedge hat, a woman with a basket of firewood on her back, a traveller in a straw cape. They are for the endless loom.
- **Held, beyond the stories:** pinwheel, umbrella, lantern, broom, sheaf, fish.
- **About the place:** crane and cranes, heron, crow, ducks, geese, plovers, cat (`sit`, `walk`, `sleep`), fox and white fox, tanuki, frog, crab, shrimp, seahorse, little fish, butterflies, dragonflies, fireflies, the hare in the moon, a paper crane.
- **Gardens and paths:** plum, wisteria, willow, camellia, chrysanthemums, pampas, irises, lotus, koi pond, stone lantern, torii, small shrine, kite; underfoot, stepping stones, fallen petals, fallen leaves, young rice, mats.
- **House, yard and shore:** hearth, lamp, flower vase, koto, water jar, spinning wheel, well, persimmons, rice sheaves, waterwheel, a kimono length on a rack, an umbrella set out to dry, a snowman, a man mending a net, a drying rack, far sails, shells, kelp.
- **Animals:** a white dog, bear, hare, deer, sparrow, swallow, turtle, jellyfish (`walk`, with his shell; `soft`, without), octopus, bream, wani, and a school of fishes.
- **One drawing for two.** The loom sets things side by side and never one on top of another, so anyone riding or climbing is drawn together with what carries them: `bear ridden`, `turtle ridden`, `jellyfish ridden`, `wani ridden`, `well-tree climbed`, `cherry-tree climbed`, `fallen-pine crossed`, `fishing-boat`, `basket-boat`. These count as animals or things, so a scene made only of them has no figure in it.
- **More than one state:** `cherry-tree` is `bare`, `bloom` or `climbed`; `small-box` and `big-box` are `shut` or `open`.
- **Out of season:** `cherry-tree` belongs to spring, `maple` to autumn and `snowfield` to winter. What else belongs to a season is listed in `JapaneseCast.seasonal`. Tests hold every story, and every guest, to the season.

## Where the stories come from

Each is retold in new words, named in the `source:` line of its script. The sources are in the public domain. "Ozaki" is Yei Theodora Ozaki, *Japanese Fairy Tales* (1908).

- *Momotaro, the peach boy*: after Yei Theodora Ozaki, *Japanese Fairy Tales* (1908). This retelling keeps Ozaki's order of events but follows the common telling in three places: the old woman's cakes are millet dumplings (*kibi dango*), the monkey opens the gate from inside, and the oni give their word and are spared rather than taken captive.
- *Tanabata, the weaver and the herdsman*: after Lafcadio Hearn, "The Romance of the Milky Way", in *The Romance of the Milky Way, and Other Studies and Stories* (1905). Hearn's weaver is the daughter of the god of the sky; here he is the king of the sky.
- *Kaguya, the shining princess*: after Ozaki, "The Bamboo-Cutter and the Moon-Child". Told under stars. Kept: the five suitors and their five errands, the Emperor's letters, the moon people, the smoke on Mount Fuji. Changed, mostly towards the old *Tale of the Bamboo Cutter* that Ozaki worked from: the fifth lord's fall from the swallow's nest and Kaguya's kind letter are from there, though here he gets over it; the goldsmiths are paid and not beaten afterwards; the feather cloak makes her forget. The old couple's evenings on the veranda at the end are added.
- *Urashima Taro*: after Ozaki, "The Story of Urashima Taro, the Fisher Lad". Told in spring. Kept: the turtle bought from the children, the garden of four seasons, the three days that were three hundred years, the box. Changed: the turtle is the princess's servant and not the princess herself, as it is usually told; the box holds his years; and he grows old on the beach and lives to tell the story, where in Ozaki he falls dead. Her moral about obedience is left out.
- *Kintaro, the strongest boy*: after Ozaki, "The Adventures of Kintaro, the Golden Boy". Told in autumn. Kept: the widowed mother on Mount Ashigara, the animals and their wrestling match, the tree pushed over for a bridge, the woodcutter who is a captain in disguise. Changed: the man-eating monster he kills at the end is left out, and he comes back to wrestle every autumn, which is added. The bear is a she. The character usually written on his bib is left off, as there is no text on the cloth.
- *The sparrows' inn*: after Ozaki, "The Tongue-Cut Sparrow". Told in winter; Ozaki names no season. Kept: the starch, the scissors, the search, the two baskets. Softened: the old woman snips only the tip of the tongue, and it has grown back. From the common telling: the sparrows' house is an inn, they wear kimono, and the warning is not to open the basket before home. Added: the old woman's bowl of starch at the end.
- *The old man who made the trees flower*: after Ozaki, "The Story of the Old Man Who Made Withered Trees to Flower". Told in spring. Kept: the dog who finds gold, the mortar, the ashes, the lord's tree. Softened: the dog's death is one sentence. Changed: the old couple plant a pine on his grave themselves, as it is usually told; and the neighbour has to sweep the lord's garden, where in Ozaki he goes to prison. The last cherry tree, in the shape of a sleeping dog, is added.
- *The mirror of Matsuyama*: after Ozaki, "The Mirror of Matsuyama". Told in winter. Kept: the present from the capital, the mother's promise, the girl who sees her in the glass. Left out, as in the short common telling: the jealous stepmother and what she accuses the girl of. Here the father does not tell the girl what a mirror is.
- *The lost fish hook*: after Ozaki, "The Happy Hunter and the Skillful Fisher". Told in autumn. Kept: the exchange, the thousand new hooks, the basket boat, the palace and the well, the bream's sore throat, the two jewels. Changed: the brothers go by Yamasachi and Umisachi, the names Japanese children know them by; there is one princess and not two; an octopus gives evidence in place of a cuttlefish; and Ozaki's crocodile is a *wani*, the sea beast of the old chronicle. Their marriage in the *Kojiki*, which Ozaki also leaves out, is not told. The talk with the sea at the end is added.
- *The jellyfish and the monkey*: after Ozaki, "The Jelly Fish and the Monkey". Told under summer stars. Kept: the Queen's illness, the errand, the slip of the tongue, the liver left hanging on a tree. Softened: the jellyfish is not beaten; his shell and bones are taken away and it does not hurt. Changed: the doctor is an octopus, as he often is. Added: the Queen laughs and is cured, where Ozaki does not say what became of her.

## What is here

| Folder | What it holds |
|---|---|
| `Stories/` | The scripts, `<id>.story`. |
| `Narration/` | Recordings, `<id>.m4a`, with the time of each word in `<id>.timings.json` and who speaks in `<id>.credits.json`. |
| `Motifs/` | Ornament charts. |
| `Details/` | Hidden details, `<id>.detail`: small things that turn up on a few nights. To add one, see [detail.md](../../docs/contributing/detail.md). |
| `Sources/` | The pack, its style and dressing, and the cast: people and what they hold (`People.swift`), how they are dressed (`Wardrobe.swift`), animals, places and things (`Things.swift`, `Beasts.swift`, `Places.swift`, `Visitors.swift`, `Garden.swift`, `Village.swift`), and what may turn up where (`World.swift`). |
| `Tests/` | What is particular to this tradition. |

## Who made it, and what you may do with it

Made by Sam Randels with Claude. The code is under the MIT licence. The stories and charts are under CC BY 4.0 (`LICENSE-CONTENT`). The recordings are not: they are all rights reserved, as `Narration/NOTICE.md` explains.
