# Adding a hidden detail

A hidden detail is something small that the weaver slips into a cloth now and then: a wren asleep on the thread, a snail in the border. The app never mentions it. Somebody finds it in their own tapestry, or in a friend's, and nobody else has ever seen it.

It is one text file, drawn with four characters. You need git, and Swift 5.10 or later on Linux or a Mac. You need no Swift code, no issue and no drawing program. Run every command from the top of the repository.

## Steps

1. Set up and start a branch, as [CONTRIBUTING.md](../../CONTRIBUTING.md#setting-up) says.
2. Choose a tradition, and something that belongs in it. See [What makes a good one](#what-makes-a-good-one).
3. Write `Packs/<Folder>/Details/<id>.detail`. The id is lowercase letters, digits and hyphens, such as `sleeping-wren`, and nothing in the tradition's cast may have the same name.
4. Look at it in the cloth, on six nights and both ways round:

   ```sh
   mkdir -p scratch
   swift run --package-path Packs loom-preview --pack greek hidden sleeping-wren scratch/wren.png --scale 2
   swift run --package-path Packs loom-preview --pack greek hidden sleeping-wren frieze scratch/wren-frieze.png --scale 2
   ```

   Each picture is the one scene it is in. For a tale there is one for each chart, night by night. Can you tell what it is, at about the size of a phone? Is it easy to miss if you are not looking? Add `--firelight` to see it in a dark room.
5. Run `scripts/check content`. It must end with `OK:`.
6. Commit that one file, push your branch and open a pull request. Choose the lane "hidden detail". Adding one changes no other file.

## The file

```
rarity: rare
where: thread
places: field, wild
about: A wren asleep on the thread.
by: Maya Lind

...##....
..####...
+#o####..
..######.
...######
....#...#
```

The header comes first, one line each. An empty line ends it.

| Line | Needed | What it holds |
|---|---|---|
| `rarity:` | Yes | `uncommon`, one night in 15. `rare`, one in 100. `once-in-a-lifetime`, one in 1,000. |
| `where:` | Yes | `ground`, standing on the ground. `air`, anywhere on empty cloth. `thread`, sitting on the one light thread that wanders through the cloth. `under-thread`, hanging from it. `border`, set into the border between two scenes. |
| `about:` | Yes | What it is, and why it is there. For whoever reads the file: the app never shows it. |
| `by:` | Yes | Your name or handle. |
| `places:` | No | The kinds of scene it belongs in, with commas between: `sea` `shore` `hall` `town` `field` `wild` `heights` `heavens` `underworld` `open`. `open` is a scene where nothing says what kind of place it is. Leave the line out for anywhere. |
| `not-in:` | No | The ids of stories where it would say something wrong, with commas between. |
| `dark:` | No | `yes` if it may come into a scene whose mood is dark. Otherwise it stays away. |

Then the chart. Each character is one thread:

| Character | Thread |
|---|---|
| `#` | The figures' colour |
| `o` | The light colour, which is also the wandering thread's |
| `+` | The accent |
| `.` | Nothing: the ground shows |

Every row has the same length. A chart is at most 48 wide and 40 tall, or 10 by 14 for a border. Smaller is better: most are under 24 wide. A figure on the cloth is about 100 threads tall.

### A tale in several charts

Put several charts in one file, with an empty line between them, and the cloth tells a small tale: the first chart comes in one scene, the second some scenes later, and so on. A snail crosses the ground, or a flower opens. Three or four are enough.

## What makes a good one

- **It belongs.** It comes from the tradition's world, its myths or its art, and would make sense to somebody who knows them.
- **It is easy to miss.** Nothing in the story depends on it, and nobody is told that it is there.
- **It is a find.** A wink at another myth, something out of its usual place, a creature doing what people do.
- **It is kind.** Spindle is for winding down. Nothing frightening, and no jokes at a tradition's expense: many of these are living religions.
- **It is not a message.** No letters, numbers, runes, logos, brands, names or real people. No sign that is now used to show hate, and nothing that could be mistaken for one.
- **The rarer, the stranger.** An uncommon one is a small pleasure. Keep the wonders for once in a lifetime.

Draw it yourself. Do not copy a chart or a picture that is not yours to give.

## How it is woven

You need none of this to add one.

Each detail has its own chance, made from its id and the cloth's seed. So adding one changes no cloth but those it turns up on, and no recorded fingerprint. A cloth has at most two, the rarest first. A detail goes in last of all, where there is empty ground, and covers nothing. If there is no room in one scene it waits for the next. The same night always has the same ones. Once released, keep the id: changing it changes which nights it comes on.

## If a check fails

Look through the output for lines with `error:`.

| The line says | What to do |
|---|---|
| `missing("about")` | Add that line to the header. `missing("chart")`: put an empty line between the header and the chart. |
| `unreadable("rarity: often")` | Use one of the words in the table above. |
| `badChart(2)` | In the second chart, make every row the same length, and use only `#`, `o`, `+` and `.`. |
| `a chart is 60 by 20` | Make it smaller. |
| `no story ...` | Correct the story's id in `not-in:`. |
| `no cloth has room for it` | Make it smaller, or name more `places:`. A tale needs room for every one of its charts. |
