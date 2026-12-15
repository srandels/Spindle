# Greek myths

Ten retellings from ancient Greece and Rome, woven in the manner of Greek painted pottery. This is the first tradition made for Spindle, and the example to copy when starting another.

## How it looks

By day the cloth is Attic black-figure, the style of Athenian vase painters in the sixth century BC: dark glaze figures on a clay ground, detail incised in light lines, added red for hems and belts, and white slip for the skin of women. By firelight it turns to red-figure, the style that followed: the ground goes dark and the figures glow. The borders are the Greek key and the band of rays found at the foot of many vases.

Every night is woven differently. The night chooses its borders, what each person wears, how they stand, what a sail or a temple looks like, and a small creature that keeps it company. People of the time appear in the endless loom: a potter, a spinner, shepherds and fishers. The mark in the first border is made from the night itself.

## Where the stories come from

Each is retold in new words from old sources, named in the `source:` line of its script: Ovid, Virgil, Plutarch, Herodotus, Apuleius, Apollonius of Rhodes and the Homeric Hymn to Demeter, with Bulfinch's nineteenth-century retellings beside them. All are in the public domain.

## What is here

| Folder | What it holds |
|---|---|
| `Stories/` | The scripts, `<id>.story`. Found by folder: adding one changes no other file. |
| `Narration/` | Recordings, `<id>.m4a`, with the time of each word in `<id>.timings.json`. |
| `Motifs/` | Ornament charts, `<name>.motif`, one character for each crossing of threads. |
| `Details/` | Hidden details, `<id>.detail`: things a cloth has once in a while, and the app never mentions. Reading them spoils the finding. |
| `Sources/` | The pack itself, its style, the cast (people, creatures, things and set pieces), and the world around the stories, in `GreekWorld.swift`. |
| `Tests/` | What is particular to this tradition, with the fingerprints that show its weaving has not changed. |

## What stays out of a story, and why

The loom adds things to a scene where there is room. Each story's `without:` line names what would say something it does not mean.

| Story | What stays out | Why |
|---|---|---|
| Arachne | The owl | It is Athena's, and comes when she does. |
| Arion | Boats, another lyre, sea-horses and winged horses | Nobody helps him but the dolphin, and there is one lyre. |
| Baucis and Philemon | Fine furniture, animals, other people | They are poor, they have one goose, and nobody else lives on that hill. |
| Echo | Children, the water-carrier, the piper | Nobody answers her. |
| Orpheus | The lizard, other people, another lyre | The beasts come to hear him, and none of them may be taken for the snake. |
| Orpheus and the Sirens | The sea-horse and the rowing boat | There is one ship, and one wonder. |
| Persephone | Whatever grows or hums, animals, people | While Demeter grieves, nothing does. |
| Psyche | Lamps and fire, sheep, other people, the couch | Her lamp is the only light, the sheep are one of her tasks, and the house is empty. |
| Theseus | Asphodel, the rowing boat | The labyrinth is not the land of the dead, and there is one ship. |
| Theseus and the stone | The chest, the sphinx | What is hidden is under the stone, and nowhere else. |

## Who made it, and what you may do with it

Made by Sam Randels with Claude. The code is under the MIT licence. The stories, charts and hidden details are under CC BY 4.0 (`LICENSE-CONTENT`). The recordings are not: they are all rights reserved, as `Narration/NOTICE.md` explains.
