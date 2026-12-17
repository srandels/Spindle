# How work reaches people

Everything here is already set up. Follow it without asking the owner to explain it.

## The path

| Stage | What it is | Who sees it |
|---|---|---|
| Branch | One piece of work, tried on the owner's phone with `scripts/phone.sh` | The owner |
| `main` | Always works. Changes only through a pull request | Every session starts here |
| TestFlight (staging) | A build of a tagged commit on `main` | Invited testers |
| App Store (production) | The same build, promoted once it has been lived with | Everyone |

There are no staging or production branches. Spindle has no server: what differs between stages is who has the build, not the code. A tag on `main` says exactly what a build was made from.

TestFlight and the App Store are **not set up yet**. The steps, who does each, and the owner's go-ahead are on a page of their own: https://claude.ai/artifact/LjGvRwsv4F9yB7d4FDFufH (slug `9fc4af46-bfa0-4de3-b807-ce4cbcfb846c`). It works like the checklist page below. Read it before any release work, and do not prepare or upload a build until the owner has said yes there. See "Releases" below.

## Doing a piece of work

1. Begin from the latest `main`: `git fetch origin && git switch -c <topic> origin/main`. A session that has been given a branch name uses that name, started from `origin/main`.
2. Commit after each task, with a message that says what is different for someone using the app, then why.
3. If another session shares the branch, take in its work before committing: `git pull --rebase`. Never force-push a branch someone else may be using.
4. Update `docs/device-checklist.md` and the checklist page (below) with anything only a device or the owner can judge.
5. On a Mac, run `scripts/check all`. It runs what CI tests. `scripts/README.md` lists the shorter lanes.
6. Push and open a pull request into `main`. `.github/pull_request_template.md` says what to write.
7. The owner says when it merges, unless their request already did, and may say so before the checks finish. After that yes, and never before it, run `gh pr merge <number> --merge --auto`: GitHub merges it once both checks pass, with nobody waiting. The yes covers what the owner was told about. If the pull request then changes beyond fixing a failed check, turn it off with `gh pr merge <number> --disable-auto` and ask again. Merge commits keep each task's message and do not strand other branches, so the repository allows no other kind.
8. The branch is deleted on merging. New work starts from `main` again at step 1, even under the same branch name.

`main` is guarded by `.githooks/pre-push`, which `scripts/session-start.sh` turns on at the start of every Claude session; a person cloning by hand runs that script once. Do not get round it. GitHub enforces the same rules itself ("The rules for main").

## Going public

The repository has been public since 14 December 2026. Nothing is announced before the App Store release. What was checked and settled that day:

- No keys, passwords, device ids or signing details are in the files or the history.
- Commits made on the owner's Mac use their GitHub no-reply address, never a personal one. Check `git config user.email` before committing there.
- The code is under the MIT licence and the content under CC BY 4.0 (`LICENSE-CONTENT`). The owner's own recordings are covered by neither: all rights reserved.
- Still for the owner to decide: a private way to report a breach of `CODE_OF_CONDUCT.md`. It points to the issue tracker, which everyone can read.

## The rules for main

`.github/ruleset-main.json` is the rule itself: `main` cannot be deleted or rewritten, changes only through a pull request, by a merge commit, once "LoomKit tests" and "App build and tests" have passed. It asks for no approving review, so the owner can merge their own pull requests. Anyone may open a pull request from their own copy; nobody but the owner can merge one.

GitHub does not read that file by itself. `scripts/guard-main` hands it over: it adds the rules if the repository has none by that name and replaces them if it has, so it is safe to run again. Two things run it:

- **By hand**, from the owner's Mac: `scripts/guard-main`. Done on 14 December 2026, and the rules are active.
- **The "Guard main" workflow**, whenever the file changes on `main`. To change the rules, change the file in a pull request; nobody edits them on the website. The workflow needs a secret named `RULESET_TOKEN`: a fine-grained token for this repository alone with "Administration: read and write", which the built-in token cannot have. The owner makes it and saves it under Settings, Secrets and variables, Actions. Without it the workflow says so and does nothing. It runs only from `main`, never for a pull request, so a contribution cannot reach the token.

If the names of the checks in `ci.yml` change, change them in the file too; a test in `scripts/test_guard_main.py` fails otherwise.

Everything here is public, pull requests included: no personal details, and nothing about the owner's accounts.

## CI

`.github/workflows/ci.yml` runs on every pull request, testing it as it will be once merged.

- **LoomKit tests** run on Linux, where machines are plentiful and cheap. They also run on `main` after a merge. The job tests both packages, `LoomKit` and `Packs`, and the narration tools, which call no service here.
  - **Coverage.** It fails if the tests reach less of the loom and the packs than `Packs/coverage-floor.txt` says, by more than 0.2 of a percentage point. Run `scripts/coverage --check` to see the same, with the files that fall short. When it says "raise the floor", write the new number in that file. Nothing may lower it.
  - **Pictures.** If a story, figure or chart changed, the cloth is drawn and attached to the run as `woven-pictures`, and the run's summary lists them. Look at them before merging: `gh run download <run> -n woven-pictures`.
- **App build and tests** need a Mac, and GitHub's Macs are scarce. So this job runs only when a change can affect the app: its own code and tests, `project.yml`, `Config/`, the loom's sources, which traditions are registered, or `ci.yml`. `scripts/app-touched` is the rule. It names what needs no Mac, so anything new gets one until somebody says otherwise.
  - **What goes without one.** A story, a recording, a hidden detail, a tradition's drawings and their tests, documents and developer tools. Linux tests them all. What that could miss is an app test that leans on a tradition's art, or Swift that builds on Linux and not on a Mac.
  - **Why that is enough.** Nothing reaches anybody without a new version number, which is a change to `project.yml`: that pull request always gets a Mac, with everything merged before it. If its Mac job fails, fix it there, before the tag.
  - **Run it on any branch by hand** with `gh workflow run ci.yml --ref <branch>`. Do that, or run `scripts/check app` on a Mac, for a change to a tradition's drawing code that is larger than usual.

A pushed branch without a pull request runs nothing.

Read results with `gh pr checks <number>` and `gh run view <run> --log-failed`. Without `gh`:

- `gh api "repos/srandels/Spindle/actions/runs?branch=<branch>&per_page=5"`
- `gh api repos/srandels/Spindle/actions/runs/<id>/jobs`
- `gh api repos/srandels/Spindle/actions/jobs/<job_id>/logs`

"The job was not acquired by Runner" means GitHub had no machine free, not that anything failed. The "No Mac found" workflow asks again by itself, up to four times in all, so wait for it before calling a check failed. After that, run it again with `gh run rerun <run> --failed`. If that keeps happening, run `scripts/check all` on the owner's Mac and write the result and commit in the pull request, so that work can go on. It does not count as green: GitHub merges nothing until both of its own checks have passed, and nobody may go round that.

This repository uses SHA-256 object ids. `actions/checkout` cannot fetch it, so the jobs clone directly. The one action used, which keeps the pictures, is named by its commit, so that nobody outside can change it. The jobs can only read, and hold no secrets: keep it so, and never use `pull_request_target`, since a pull request may come from anyone. "No Mac found" may start a run again, and for that reason it runs from `main` and checks out nothing. Do not connect the owner's Mac to GitHub as a machine for these jobs: the repository is public, and a pull request from a stranger would run its code there.

## The checklist page

Anything the owner has to do, test, decide or confirm goes on a page you both work on, never in a list in chat: https://claude.ai/artifact/7vgRcBCfLqi6ogFCFEeaJ9 (slug `38158c3e-648b-4211-a10c-02921e297c9e`). Use the claude-artifacts tools. Only the owner's account can open it.

- **Read** the collection `results`. An id is `<device>~<check id>`, where device is `iphone14pro`, `iphone16pro`, `ipadair`, or `any` for checks that are the same everywhere. Fields: `state` (`pass`, `issue`, `skip`, or the key of a choice), `note`, `at`, and `by: "claude"` when a session filled it in. Compare `at` with when the build was installed: a note may be about an older one.
- **Answer** every note by writing `{text}` to `replies/<the same id>`.
- **Change the checks** in `checklist/index.html`, in the JSON block `id="data"`: newest section first. A section with `"any": true` is asked once, not for each device. An item with `choices` asks for a decision. Then publish that file to the same slug.
- **Never change the id of a check that is already there**, or its saved result is lost.
- `docs/device-checklist.md` holds the same checks in words. Keep the two in step.

## Putting it on a phone

`scripts/phone.sh` builds what would ship, installs it on the connected device and opens it. It needs a Mac with `Config/Local.xcconfig` filled in (see `README.md`). Cloud sessions cannot do this: say so, and leave it for a session on the owner's Mac.

## Help and privacy pages

Apple requires a privacy policy and a help page, each at a public address, and the policy must also be reachable inside the app (Settings, from the top right of Home).

- Privacy policy: https://srandels.github.io/spindle-app/privacy/
- Help: https://srandels.github.io/spindle-app/support/

They are plain HTML in a small public repository of their own, `srandels/spindle-app`, served by GitHub Pages from its `main`. They cannot come from this one: free GitHub Pages needs a public repository. A push there is live in about a minute.

- **Never rename that repository or its `privacy` and `support` folders.** The App Store listing and every released copy of the app point there.
- **The policy must be true of the app.** It says Spindle collects nothing, never goes online, asks for no permissions, and keeps tapestries only on the device. A change that makes any of that untrue changes the policy and its date first, and the App Store's privacy answers with it.
- The App Store's privacy answer today is "Data Not Collected".

## Releases

Once TestFlight is set up:

1. In a pull request, set `MARKETING_VERSION` in `project.yml` (0.2.0 for new things, 0.2.1 for fixes) and raise `CURRENT_PROJECT_VERSION` by one. It never goes down or repeats: Apple refuses a build number it has seen.
2. After it merges, tag that commit: `git tag -a v0.2.0 -m "<what is new, in a line>" && git push origin v0.2.0`.
3. Try it: `scripts/testflight.sh v0.2.0` builds that tag in a clean copy and checks what Apple would refuse. Nothing leaves the Mac.
4. Upload: the same command with `--upload`. Uploading, inviting testers and sending anything to App Review each need the owner's yes.
5. Promote to the App Store the same build the testers had. A fix is a new version through the same path, never a change to an old tag.

**Tools (decided 14 December 2026).** TestFlight builds use `scripts/testflight.sh`. It signs in with an App Store Connect API key if `ASC_KEY_ID` and `ASC_ISSUER_ID` are set in `Config/Local.xcconfig`, with the key itself at `~/private_keys/AuthKey_<key id>.p8`; otherwise it uses the Apple account in Xcode. Testers, groups and test notes go through [`asc`](https://github.com/rorkai/App-Store-Connect-CLI) with the same key. When the store page is written, add its [Claude skills](https://github.com/rorkai/app-store-connect-cli-skills) for the text, screenshots, checks before submission and release notes. Turn its telemetry off first (`asc telemetry disable`). The owner makes the Apple API key, with the least access that works, and it never goes in the repository. Nothing is submitted or published without the owner's yes.

Tapestries are kept on people's devices. Before any release, check that it opens what the last one saved: `SavedTapestryTests` holds the store as it was in 0.1.0, and each release that changes `SavedTapestry` adds its own.
