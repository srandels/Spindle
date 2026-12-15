# Changing the app, the loom or the tools

This is the lane for everything that is not a story, a recording, a hidden detail or a tradition.

## Steps

1. Read "Module map" and "Rules" in [CLAUDE.md](../../CLAUDE.md). The map says what each folder holds. The rules are copied [below](#the-standing-rules).
2. If your change touches a standing rule, open an issue and wait for the owner's yes before writing code. For any other new feature, an issue is a good way to ask whether it is wanted. A fix needs none.
3. Set up and start a branch, as [CONTRIBUTING.md](../../CONTRIBUTING.md#setting-up) says. To open the app in Xcode, follow [README.md](../../README.md#open-it-in-xcode).
4. Write a test that fails without your change. Run it and see it fail.
5. Make the change. Run the test and see it pass.
6. Run the check for what you touched:

   | You changed | Run |
   |---|---|
   | Anything in `Spindle/` or `SpindleTests/`, or `project.yml` | `scripts/check app` |
   | Anything in `LoomKit/` or `Packs/` | `scripts/check engine`, then `scripts/check app` if you have a Mac |
   | Anything in `scripts/` | `scripts/check all` |

   Without a Mac, run `scripts/check engine`, say so in the pull request, and leave the rest to CI. App code is not done until CI is green.
7. If you changed code in `LoomKit/` or `Packs/`, run `scripts/coverage --check`.
8. If you changed how something looks, run the app in the simulator and look at it.
9. Add whatever only a real device can show to `docs/device-checklist.md`, such as haptics, locked-screen audio or battery. Say in the pull request that it is unverified.
10. Open the pull request, with the lane "app and everything else". If anything looks or sounds different, say so first.

## Tests

- Every new behaviour has a test. Every fix has a test that failed before it.
- In the app, models and logic have tests. Views need none.
- Tests of `LoomKit` use the small cast in `LoomKit/Tests/LoomKitTests/TestCast.swift`. They name nothing from a real tradition.
- The tests must keep reaching as much of the loom and the packs as `Packs/coverage-floor.txt` says. The floor may go up, and never down.

## Fingerprints

The same story, seed and layout always give the same cloth, thread for thread. `Packs/Greek/Tests/FingerprintTests.swift` holds a fingerprint of every weaving of the first ten stories, the endless loom and the whole Greek cast. Hidden details are left out of them, so adding one changes none.

If that test fails and you did not mean to change how Greek looks, your change is wrong: fix the change, not the fingerprints. If you did mean to, the pull request is about how Greek looks. Say so, show before and after pictures, and record the fingerprints again in the same pull request. The command is in the comment above the test.

## The standing rules

Copied from [CLAUDE.md](../../CLAUDE.md). If the two ever differ, `CLAUDE.md` is right.

- Apple frameworks only at runtime. No third-party Swift packages.
- `LoomKit` and the app never name a tradition: the app takes its packs from `Packs.all()`. A saved tapestry remembers the story's own id and its style's id, so neither may change.
- A story, a recording or a hidden detail adds its own files and edits no other. A tradition edits nothing outside its folder but `Packs/Package.swift` and `Packs/Registry/Packs.swift`.
- `LoomKit` imports only `Foundation`. It never reads the clock or the system random generator: weaving is a pure function of (seed, style, cues).
- iOS 18.0 minimum, iPhone and iPad, both orientations, dark only. Swift language mode 5.
- No network use, accounts, analytics or purchases in the app.
- The cloth is woven in registers, hanging by default (240 threads across, 152 picks a scene) or as a frieze (178 across, 236 picks a scene). A scene panel is 224 by 128 threads. Palette: Clay `#C2622D`, Glaze `#1B1410`, Slip `#EAD9B5`, Added red `#7B2A22`, Kiln `#120D0A`, Parchment `#CDB68C`.
- All text is IM Fell DW Pica, sized through Dynamic Type. No text on the tapestry.
- No stock system chrome: no navigation bars, sheets, pill buttons, sliders or SF Symbols. The one exception is Apple's share sheet, opened only from "Give a copy" in the Gallery. Controls are real SwiftUI controls with custom styles, 44 pt targets and VoiceOver labels.
- Touch never changes what is woven and never pauses or seeks narration. No rewards, scores or prompts: the app never mentions a hidden detail.
- Reduce Motion: no ripple; the weave arrives in whole columns.
- `ThreadColor` raw values and the `Cloth` encoding are stored on users' devices. Never change them incompatibly.
- Recorded fingerprints never change, unless the pull request is about how Greek looks and says so. Something new has none yet, and that is no failure.
- The coverage floor in `Packs/coverage-floor.txt` may go up and never down.
- Every recording has credits that say who speaks and whether the voice was generated. It is AAC, mono, at most 12 MB, with one timing for each word. If a story's words change, its recording is removed or made again in the same pull request.
- A change to one of these rules starts as an issue and needs the owner's yes before any work.
- Never commit an API key.
- Write the failing test first. Commit after each task.
