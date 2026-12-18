# Contributing to Spindle

Spindle is meant to be built on, not sold. It tells a myth aloud while a tapestry weaves itself on screen in step with the words: something calm to look at while you listen. The weaving engine is the gift, and the Greek, Norse and Japanese stories are the first things made with it. You can add a story, a recording, a small hidden detail, new art, or a whole new tradition with its own look, or improve the app. You can also [make your own fork](docs/contributing/forking.md) and owe nothing beyond the licences.

## The five lanes

| Lane | What you add | Guide | Run before you say it is done |
|---|---|---|---|
| Story | One `.story` file | [story.md](docs/contributing/story.md) | `scripts/check content` |
| Recording | Three files for a story that has no recording | [narration.md](docs/contributing/narration.md) | `scripts/check content` |
| Hidden detail | One small chart that turns up in a few people's cloths | [detail.md](docs/contributing/detail.md) | `scripts/check content` |
| Tradition | One folder under `Packs/`, and its lines in two shared files | [tradition.md](docs/contributing/tradition.md) | `scripts/check content` |
| App | Features and fixes to the app, the loom or the tools | [app.md](docs/contributing/app.md) | `scripts/check app`, on a Mac |

New people, creatures, things and small scenes for a tradition that is already here are the tradition lane too: see [Adding art to a tradition](docs/contributing/tradition.md#adding-art-to-a-tradition-that-is-already-here).

Not sure where to begin? A hidden detail is the smallest: one text file, and no code.

`scripts/check content` needs only Swift, and runs on Linux or a Mac. `scripts/check app` needs a Mac with Xcode and `xcodegen`.

A story, a recording, a hidden detail or new art needs no issue first. A new tradition, or a change to a standing rule, starts as an issue, before any work is done.

Bugs and ideas go in the [issue tracker](https://github.com/srandels/Spindle/issues). What is planned for the next version is under its milestone. An issue marked `not now` is on record, but the owner is not building it for the present; one also marked `help wanted` is open to anyone who wants to take it on.

## What is not accepted

- Text made in bulk that its contributor has not read.
- Recordings without credits, or a voice that imitates a real person without their consent.
- Text copied from a translation or retelling still in copyright.
- Parody. Many of these traditions are living religions.
- Anything that makes the app use the network.

The standing rules of the app are in [CLAUDE.md](CLAUDE.md), under "Rules". They change only through an issue that the owner has agreed to.

## Setting up

1. Fork the repository on GitHub, and clone your fork.
2. Run `scripts/session-start.sh` once. It turns on a git hook that stops an accidental push to `main`.
3. Start a branch from the latest `main`: `git switch -c my-change origin/main`.

[docs/workflow.md](docs/workflow.md) describes how work reaches `main` and how to read the results of the checks. Parts of it, such as releases and the owner's checklist page, are for the owner.

## Opening a pull request

1. Keep to one lane. A pull request that mixes lanes is sent back to be split.
2. Fill in the template. It asks for the lane, what you ran, who did the work, and, for content, its source and credits.
3. Wait for the checks to go green. `LoomKit tests` tests the loom and every tradition, on Linux. `App build and tests` runs on a Mac, and is skipped when nothing you changed can affect the app.
4. If you changed a story, a figure, a chart or a hidden detail, `LoomKit tests` also draws it. The pictures are attached to that run as `woven-pictures`. Look at them.
5. Say plainly what you could not check, such as anything only a real device can show.
6. The owner reviews and merges. A story is read, a recording is listened to, and code is read.

## Licences

Code is under the [MIT licence](LICENSE). Stories, charts, pictures and contributed recordings are under [CC BY 4.0](LICENSE-CONTENT). Opening a pull request means that you may release your work under these licences, and that you do.

The owner's own recordings, whose credits files say `reserved`, are not covered: all rights are reserved, as the `NOTICE.md` beside them says ([the Greek one](Packs/Greek/Narration/NOTICE.md), for example).

## Working with an AI agent

Agents are welcome here, and much of the project was made with them. Point yours at [AGENTS.md](AGENTS.md). Before the pull request is opened, a person reads the story, listens to the recording or looks at the pictures. Say in the pull request that an agent did the work, and who has read or heard the result.

## How we treat each other

See the [code of conduct](CODE_OF_CONDUCT.md).
