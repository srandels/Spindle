# Norse and Japanese: where the work stands

Left on 14 December 2026 for whoever picks this up. Delete this file when the
two traditions are in the app.

## What is where

| Branch | Holds | State |
|---|---|---|
| `main` | The engine's dressing (`LoomKit/Sources/LoomKit/Dressing.swift`): a style can draw its own crossings, edges and the ground behind figures, and is told the story's id and who is in each scene. | Merged (pull request 17). |
| `claude/three-traditions` | The design (`docs/superpowers/specs/2026-12-14-three-traditions-design.md`), the engine plan, four story drafts here in `docs/drafts`, and the owner's questions on the checklist. | Pull request 16, open. No code. Merge when the owner says so. |
| `claude/tradition-sketches` | Scratch drawing code in `docs/drafts/sketches`: the irezumi background, the first Japanese figures, the Norse serpent with stand-in figures. Its README says how to run it. | Pushed, no pull request. It is where the two packs start from, not something to merge as it is. |
| `claude/guard-main` | `scripts/guard-main`, the workflow that keeps GitHub's rules for `main` in step with `.github/ruleset-main.json`, and the owner's new username everywhere, the app's privacy and help links included. | Pushed, no pull request. The app's links answer 404 until this is merged and a new build goes out. |

In the pages repository, `spindle-app`, the branch `claude/new-username` changes the same username in the README and the help and privacy pages. Pushed, no pull request.

GitHub already guards `main` (ruleset applied by hand on 14 December). The workflow on `claude/guard-main` does nothing until the owner saves a `RULESET_TOKEN` secret; `docs/workflow.md` on that branch says how.

## Decided by the owner

- A voice of its own for each tradition; real speakers, never a put-on accent. Samples are on the checklist page; no voice is chosen yet.
- First stories: Sif's golden hair and Idun's apples; Momotaro and Tanabata. The drafts are fine as drafts.
- The app's look changes with the tradition, each tradition has its own endless loom, and each has its own music.
- The Japanese cloth is irezumi, and the owner likes the direction. One season to a story, weather from the mood, water or stone underfoot. The Japanese endless loom is a cherry blossom storm.
- About 11,000 ElevenLabs credits for the four recordings is **not** approved yet. Ask, with the price, before spending. One take; never regenerate to retry.

## Not answered yet

- Which voice for each tradition (`trad-voice-japanese`, `trad-voice-norse` on the checklist).
- Whether the Norse sketch is the right direction (`sketch-norse`).
- Whether summer's drifting stars should be something from the tattoo tradition instead, such as peony.
- Whether the endless blossom storm should keep cloud and driven wind in every scene, whatever the mood.

## Next, in order

1. Japanese pack: move the sketch into `Packs/Japanese` as a real pack. Still to draw for Tanabata: ox, magpie, loom, bridge, the river of stars, grass. Known faults in the figures: the peach is small, the oni crowds Momotaro and hides his banner, the reaching monkey reads as sitting, the roof hides the far mountain's snow, the stones are small.
2. Norse pack: real figures in place of the stand-ins.
3. Check each story against its named source, then put it through the story checks.
4. Home with three traditions, the look for each, the endless loom for each, music.
5. Recordings, after the owner's yes.
6. The contributor guides do not describe dressings yet.

## Things that are easy to get wrong

- The owner's irezumi reference book is on their Mac only. It is for learning from. None of its text or pictures go into the repository, the app, the checklist page or a commit, and nothing is traced from it.
- The live checklist page has a few items that are not in `checklist/index.html` (the book, GitHub billing, guarding main). Other sessions republish the page too: read the live version first and edit that, rather than publishing the file over it.
- Never change the id of a check already on the page.
