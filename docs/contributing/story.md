# Adding a story

A story is one text file. You do not need a recording, an issue or a Mac: a story without a recording is read by the device's own voice, and that is a complete contribution.

You need git, and Swift 5.10 or later on Linux or a Mac. Run every command from the top of the repository.

## Steps

1. Set up and start a branch, as [CONTRIBUTING.md](../../CONTRIBUTING.md#setting-up) says.
2. Choose a myth that the tradition's `Stories/` folder does not already tell. Choose your sources by the rules under [Sources](#sources).
3. Choose a length from the table under [Lengths](#lengths).
4. Choose an id: a few lowercase letters, digits and hyphens, such as `theseus-stone`. It is the file's name, and it can never change once people have saved tapestries of the story.
5. Write `Packs/<Folder>/Stories/<id>.story`, where `<Folder>` is the tradition's folder, such as `Greek`. Follow [The file](#the-file), [The cast](#the-cast) and [The writing](#the-writing).
6. Run `scripts/check content`. It takes a few minutes. It must end with `OK:`. [If a check fails](#if-a-check-fails) says what the messages mean. A note that some fingerprints "are not recorded yet" is expected for a new story, and is not a failure. Leave it.
7. Draw the story in both layouts. For a Greek story whose id is `theseus-stone`:

   ```sh
   mkdir -p scratch
   swift run --package-path Packs loom-preview --pack greek story theseus-stone hanging scratch/hanging.png --scale 2
   swift run --package-path Packs loom-preview --pack greek story theseus-stone frieze scratch/frieze.png --scale 2
   ```

   Put your own story's id in place of `theseus-stone`. Git ignores `scratch/`. Another tradition's pack id is its folder's name in lowercase.
8. Look at both pictures. The mark that names a scene says what should be in it. Is everything there? Can you tell who is who, and what they are doing? Does a figure in front of something large, such as a ship, still stand out? If so, put fewer things in that scene, or change a pose. Add `--seed 2` to see another weaving: the staging differs every time, so judge more than one.
9. Read the story aloud, all the way through. If an agent wrote it, a person does this.
10. Commit that one file by name (`git add Packs/Greek/Stories/theseus-stone.story`), push your branch and open a pull request. Choose the lane "story", name the source, and paste the end of what `scripts/check content` printed.

Adding a story changes no other file. If you find yourself editing one, stop and say so in the pull request.

## The file

```
title: Theseus and the stone
source: After Plutarch and Bulfinch
narrator: man
tones: calm, tender
characters: Theseus, Aethra, Aegeus

[[scene: aethra stand | theseus stand | olive]]
[[mood:calm]]
[[voice: warmly]] Long before Theseus ever saw a maze, he was a boy in the little town of Troezen, by the sea.

[[scene: theseus reach | rock | tree]]
[[voice: curious]] For on the hillside above the town, under an old plane tree, there lay a great grey stone.
```

The example is cut short: each scene needs at least 40 words. `Packs/Greek/Stories/theseus-stone.story` is a whole one to read first.

### The header

Header lines come first, one to a line, and a blank line ends them.

| Line | Needed | What it holds |
|---|---|---|
| `title:` | Yes | The title, as Home shows it. |
| `source:` | Yes | Where the story comes from, as Home shows it, in a few words: `After Ovid and Bulfinch`. Titles, years and translators go in the tradition's README. |
| `narrator:` | No | Who begins. One word, made only of letters. `man` and `woman` are what the first stories use, but any such word will do. |
| `tones:` | In a Greek story | One to three of `calm`, `fun`, `dramatic`, `tender`, `bittersweet`, `wondrous`, with commas between. |
| `characters:` | In a Greek story | At least two people in the story, the most important first, with commas between. Spell each as the prose does: the checks look for the name there. |
| `without:` | No | What must not wander into this story, with commas between: names from [the cast](#the-cast), or ids of [hidden details](detail.md). See [What joins a story by itself](#what-joins-a-story-by-itself). |
| `order:` | No | A whole number: the story's place among its tradition's. Leave it out, and the story comes after those that have one, by title. |

Any other line of the form `word:` in the header is reported as a mistake.

### The marks

Marks stand in double square brackets. They are never spoken or shown. Everything else is read aloud.

| Mark | What it does |
|---|---|
| `[[scene: theseus stride sword \| labyrinth]]` | Starts a scene. It lists who and what is in it, with `\|` between them. |
| `[[mood:storm]]` | Changes the mood from the next word on: `calm`, `wonder`, `storm` or `dark`. It chooses the border and how busy the ground is. |
| `[[voice: softly]]` | Tells a recorded voice how to speak from here. Letters and spaces only. |
| `[[narrator: woman]]` | Changes who speaks from here. One word, letters only. |

- Put a scene mark before the first word. Every word belongs to the scene mark before it, and the scene is woven while those words are spoken.
- In a scene, each thing is a name, then for a figure a pose, then what it holds: `theseus stride sword`. The pose and the thing held may be left out, but to hold something a figure needs a pose.
- A voice direction lasts until the next one. After a change of narrator, give a new one.
- Put a voice direction before the very first word, after the scene and mood marks.

## The cast

A story may name only what its tradition can draw. See the whole Greek cast with:

```sh
swift run --package-path Packs loom-preview --pack greek cast scratch/cast.png
```

The picture has no labels. These are the Greek names, from `Packs/Greek/Sources/GreekCast.swift`. If the list there differs, it is right and this one is old. For another tradition, look in its own `Sources/`.

| Kind | Names |
|---|---|
| Roles | `hero` `youth` `sailor` `king` `god` `hermes` `dionysus` `minotaur` `elder` `eros` `maiden` `queen` `goddess` `athena` `weaver` `crone` |
| People by name | `theseus` `ariadne` `minos` `aegeus` `persephone` `demeter` `hades` `zeus` `arachne` `baucis` `philemon` `echo` `narcissus` `hera` `arion` `periander` `aethra` `pittheus` `psyche` `aphrodite` `orpheus` `eurydice` `charon` `jason` |
| Creatures | `bull` `horse` `chariot` `owl` `spider` `dolphin` `bird` `snake` `cerberus` `deer` `fish` `goose` |
| Things that stand | `ship` `labyrinth` `loom` `tapestry` `tree` `olive` `pomegranate-tree` `column` `temple` `throne` `gate` `rock` `mountain` `cave` `amphora` `altar` `tripod` `hut` `pool` `table` `twin-trees` `narcissus-flower` |
| Ground | `waves` `wheat-field` `flowers` `reeds` |
| Sky | `sun` `moon` `stars` `clouds` |
| Poses, for roles and people | `stand` `stride` `reach` `grapple` `kneel` `sit` `carry` `fall` |
| Things to hold, for roles and people | `sword` `spear` `sceptre` `thread` `torch` `wheat` `pomegranate` `flower` `crown` `spindle` `shuttle` `basket` `staff` `cup` `lyre` `lamp` `box` |

`chariot` has one pose, `driven`, with someone at the reins. Creatures and things take no pose and hold nothing.

If your hero is not among the people by name, use the role that fits: `king` for Ceyx, `queen` for Alcyone. A story about someone new needs no change to the cast. If it truly needs a new drawing, that is a change to the tradition: make it a pull request of its own, first.

Two to four things make a clear scene. If there is too much to fit, the loom shrinks the figures, moves wide things behind them, and may leave a thing out. Try one scene in six stagings with:

```sh
swift run --package-path Packs loom-preview --pack greek scene "theseus stride sword | labyrinth" scratch/scene.png
```

## What joins a story by itself

Every night weaves the story differently, and that needs no work from you. The loom chooses the borders, what people wear, how they stand and which side they come from. Where a scene has room it may also add something your script does not name: a hare in a field, a lamp in a hall, and one small companion that keeps turning up. These come from the tradition. They never replace what you named or make it smaller, and few of them come into a scene whose mood is `dark`.

So look at six nights side by side, and not at one:

```sh
swift run --package-path Packs loom-preview --pack greek nights theseus-stone scratch/nights.png --from 0 --scenes 8
```

Ask of each thing that has wandered in: does it say something the story does not mean? A second goose, when the couple have only one. A flower, while nothing grows. An owl, where Athena is not. If so, name it in the header, and it stays away:

```
without: goose, flowers, owl
```

## Lengths

| | Short | Standard | Long |
|---|---|---|---|
| Read aloud | 3 to 4 minutes | 7 to 8 minutes | about 14 minutes |
| Words | 500 to 700 | 1,200 to 1,500 | 2,400 to 2,800 |
| Scenes | 5 to 8 | 13 to 17 | 26 to 31 |
| Mood marks | 2 to 4 | 3 to 6 | 5 to 9 |
| Voice directions | 6 to 16 | 12 to 30, or 45 with two narrators | 30 to 60 |

For every length:

- Each scene holds 40 to 150 words.
- Every scene has something in it, and at most three scenes have no figure. A creature is not a figure.
- The last mood mark is `calm`.

Words are counted between spaces. A dash with a space on each side counts as a word, so leave it out.

## The writing

Spindle is for winding down, often at bedtime, for adults and children together.

- Write for the ear. Use short sentences and plain words, and names a voice can say.
- Write a fresh retelling in your own words.
- Soften violence. Tell a loss plainly and gently, and do not dwell on it.
- Settle the ending. The last scene is quiet, and nothing is left hanging.
- Use only plain keyboard characters: straight quotes and apostrophes, and no accents, long dashes or single-character ellipses. The checks refuse anything else, because a voice may stumble on it.
- Do not use square brackets in the prose.
- Do not speak to the listener about the app, and do not ask them to do anything.

Many of these traditions are living religions. Retell them from named sources and with respect, never as parody.

## Sources

Use sources in the public domain, or retell in your own words a tale that belongs to a tradition's common stock. Old translations are often free to use and modern ones are usually not: check the translator, not only the author. Copy nothing from a translation or retelling still in copyright. Name your sources in the `source:` line, and in full in the pull request.

## If a check fails

Look through the output for lines with `error:`. The useful part is at the end of each: the tradition and story, such as `greek/theseus-stone`, and what is wrong. Mistakes in the header and the marks are the exception. They come first in the line, in a list that "is not equal to" an empty one.

| The line says | What to do |
|---|---|
| `487 words, not 500...700` | Add or cut words. Under 900 words counts as short, and over 2,000 as long. |
| `scene 3: 38 words, not 40...150` | Move the scene mark, or write more. |
| `Nobody called "medusa" is in the cast` | Use a name from [The cast](#the-cast). |
| `theseus has no pose "run"` | Use a pose from the list. |
| `Unknown header line` | Correct the word before the colon, or put the blank line before the prose. |
| `in `without:`, is neither in the cast nor a hidden detail` | Correct the name in `without:`. |
| `must end calm` | Put `[[mood:calm]]` in the last scenes. |
| `should say how to begin` | Put a voice direction before the first word. |
| `has characters a voice may stumble on` | Replace the characters listed, which are often curly quotes. |
| `testEveryStoryIsTagged`, then your id and `[]` | A Greek story needs one to three `tones:`, and at least two `characters:`. |
| `is tagged with ..., who is never named in it` | Spell the name in `characters:` as the prose does, or take it out. |
