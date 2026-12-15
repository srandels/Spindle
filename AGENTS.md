# For AI agents

Read these, in this order, before changing anything:

1. [CLAUDE.md](CLAUDE.md): what is where, and the rules that always hold.
2. [CONTRIBUTING.md](CONTRIBUTING.md): the five lanes, and what is not accepted.
3. The one guide for your lane: [story](docs/contributing/story.md), [recording](docs/contributing/narration.md), [hidden detail](docs/contributing/detail.md), [tradition](docs/contributing/tradition.md) or [app](docs/contributing/app.md). Follow it from top to bottom.

Then:

- Keep to one lane in a pull request.
- Run your lane's command before you say you are done: `scripts/check content` for a story, a recording, a hidden detail or a tradition; `scripts/check app` for the app.
- Never weaken a check, or change a recorded fingerprint, to make your work pass.
- Never commit an API key. Do not use a paid service unless the person you work for has said yes.
- Report what you ran and how it ended, and what you could not check.
- A person reads the story, listens to the recording or looks at the pictures before the pull request is opened. Ask them to.
