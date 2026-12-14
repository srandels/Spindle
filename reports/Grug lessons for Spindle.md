# Grug commits everywhere, and Spindle can too

grug is a free iPhone app by the two-person Dutch studio Ocho B.V. that shows one caveman-voiced line of advice each sunrise, drawn stroke by stroke in the founders' own handwriting. It won the 2026 Apple Design Award for Delight and Fun on 2 June 2026 ([Apple Newsroom](https://www.apple.com/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/)). Its lesson for Spindle is that commitment only counts when it reaches the boring surfaces: grug's status bar, release notes and award banner are all in character, and its makers say that stopping short would have left "a quote app with a cute font" ([Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)). Spindle already matches grug on honesty (no network, accounts, analytics or purchases) and on visual commitment (no stock chrome, one typeface, deliberate imperfection). It beats grug on the point where grug fails: a visually impaired reviewer reports that VoiceOver does not work in grug, because every word is drawn rather than set as text ([Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)). Three gaps remain for Spindle: its tapestry is as opaque to a screen reader as grug's lettering, its written voice is not yet defined beyond the app's own screens, and nothing has been tried on a device or by real listeners.

The evidence is thinner than the brief assumed. There is one real interview, one essay by a co-founder and one note on the studio's website; the developers have never said why grug is free; and the breakout came from Apple's award after nine quiet months, not from word of mouth.

## One line a day, three actions, and nothing else

grug's whole product fits in its own description: "open. read wisdom. maybe draw feeling. that all." ([App Store](https://apps.apple.com/us/app/grug/id6751649802)). **A new line arrives at sunrise**, earlier days sit in a strip along the bottom, and the slot after today reads "grug back sun rise" ([CoolCuration](https://coolcuration.com/cool/apps-grug-daily-wisdom)). The listener can draw on the page with a finger, share it, put it in a Home Screen or Lock Screen widget, and choose a page colour. A UK reviewer lists what is absent: "no journal, no streaks, no reminders you can set and no search of past advice" ([CoolCuration review](https://coolcuration.com/grug-app-review-uk)).

The makers are Jip van der Velde and Michel Elings, **two designers who have worked together since 2012** and founded Ocho in April 2025. The app first shipped on 4 September 2025 and is iPhone-only and English-only ([Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr); [App Store](https://apps.apple.com/us/app/grug/id6751649802)). They say OpenAI's Codex wrote the code; van der Velde calls grug "probably the first Apple Design Award winner built by two designers using Codex to write the code" ([X post, 3 June 2026](https://x.com/jipvandervelde/status/2062258773264408583)).

One correction to the brief: the style is not cave painting. It is rough pen lettering and doodles on coloured pages. The caveman lives in the voice and vocabulary (the phone is a "glowing rectangle", the Home Screen a "cave"), and no source confirms that a drawn caveman ever appears on screen. No source describes any sound or haptics either.

## Total commitment was a structural decision, not a style guide

The developers' account puts the voice first and the look second. Stock handwriting fonts "looked too clean and polished", so they asked, "almost as a joke", what would happen if they drew everything themselves. They built a letter-drawing canvas inside the app with a live preview of each new letter in a real line of wisdom, then an engine that renders text from those strokes in the original pen order ([Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)).

The decision Elings calls hardest was whether to use that engine for the whole app or only for the daily line. Using it everywhere "meant we had to build rendering, layout, animation, sizing, icons, and interaction states around our own stroke data. But that decision became the thing that makes grug feel like grug" ([Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)). The effect is that off-brand interface is impossible by construction, including the clock and battery, which are redrawn by hand. That is an inference from how the app is built; the developers publish no style rules.

The same rule runs through every surface the studio controls:

- **Release notes** read "grug hit bug with stick." and "grug fix share old wisdom. grug thank florian grug." ([App Store](https://apps.apple.com/us/app/grug/id6751649802)).
- **The website** labels the award "Won shiny box from fruit company" ([grug.so](https://grug.so)).
- **Apple's own Q&A** is headlined "grug team make app good".

Independent commentators single out exactly this. Apple's citation tells readers to "check out the app's hand-drawn status bar, and its release notes" ([Apple Design Awards](https://developer.apple.com/design/awards/)), and a curator names the hand-drawn clock and battery as her favourite detail ([weird little apps](https://weirdlittleapps.com/apps/grug/)).

Two further principles come from the developers' own words. Roughness is deliberate: "The imperfection is intentional. The roughness sets the stage for grug's character and for the idea behind the app: make the useful thing feel small enough to start." And the character has to be something people can answer: Elings was surprised by "how quickly people started speaking back to us in grug's voice. That showed us the character wasn't just decoration" ([Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)). A review-analytics firm found that **about 10% of reviewers write in grug's voice**, across 866 reviews averaging 4.85 stars ([Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)). Appbot sells review analysis and most of those reviews arrived in the month after the award, so the figures show enthusiasm at its peak.

## The honesty is real, but the makers have never explained it

The facts are solid. grug is free, lists no in-app purchases, needs no account, and carries the App Store privacy label "Data Not Collected" ([App Store](https://apps.apple.com/us/app/grug/id6751649802)). Apple made this part of the award: "no login, no cloud syncing, nothing extraneous" ([Apple Design Awards](https://developer.apple.com/design/awards/)).

The reasoning is missing. **No developer statement explains why grug is free**, whether it will stay free, or how it is paid for. Their only words on the subject are product copy: "no login. no cloud. no tracking. just you and today truth." ([grug.so](https://grug.so)). Four qualifications matter for anyone treating grug as a model:

- **It is one app's property, not a studio policy.** Ocho's privacy policy describes purchases, subscriptions, RevenueCat and anonymous usage statistics for its other apps, and does not name grug at all ([ocho.so/privacy](https://ocho.so/privacy)). That the paid apps carry grug is an inference, not something Ocho has said.
- **The privacy label is self-reported.**
- **grug does ask for a rating.** A teardown site catalogues a two-screen rating prompt among the app's flows ([Appllama](https://appllama.io/apps/6751649802/grug)).
- **Users do not name the stance.** Appbot's analysis reports no pricing, account or privacy theme; reviewers say "simple" (12.5% of reviews) and "love" (15.2%) ([Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)). The absence of friction is felt, not cited (inference).

The interview record is equally narrow. Nearly every quotation in circulation traces to the Apple Q&A, van der Velde's X essay of 3 June 2026, or the "note from us" on ocho.so. The research found no podcast, video interview, conference talk or developer blog post, and the founders' X timelines could not be read. The developers' stated motive is creative, not ethical: "For the past 15 years, so many of our ideas stopped at the mockup", and AI made it "cheap enough to be silly again" ([X post](https://x.com/jipvandervelde/status/2062258773264408583)). The essay's sharpest line: AI "cannot care. It cannot make your app memorable."

The breakout was a gatekeeper event. In April 2026 a developer who tried to buy the app found it had "only 50 reviews, no real revenue" ([Alex Hsu](https://alexhsu.com/en/grug)). After the award, review volume "went up roughly 30x in four weeks" ([Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)). The US listing now shows 4.8 from 3.6K ratings, and the only download estimate found is about 1K a month ([Appllama](https://appllama.io/apps/6751649802/grug)). No coverage turned up in major tech press, Reddit or Hacker News. Craft made grug eligible; Apple's editors made it known.

## Spindle already shares grug's spine, with real controls underneath

The comparison below sets grug's choices against Spindle's project guide (`CLAUDE.md`) and design spec (`docs/superpowers/specs/2026-12-14-mythic-loom-design.md`).

| grug | Spindle today | Reading |
|---|---|---|
| Free, no purchases, no login, no cloud, no tracking; never explained | "No network use, accounts, analytics or purchases in the app", listed in the commons design as part of the project's "constitution" | Spindle is stricter and has it in writing |
| Own stroke engine for all text, icons and states | No navigation bars, sheets, pill buttons, sliders or SF Symbols; brushed controls that are "real SwiftUI controls with custom styles... and VoiceOver labels" | Same commitment, safer construction |
| "The imperfection is intentional"; several drawn variants of each letter | Uneven weave, dye lots, a weaver's rhythm, and one wrong-coloured thread in each cloth, placed by the seed | Match |
| Text written in pen order, "like ink appearing on paper" | Cloth woven pick by pick in step with the spoken word | Match; this is Spindle's core |
| Lowercase-only type that doubles as the voice | One typeface for every word; numbers spelled out because the numerals misread | Match: a constraint turned into character |
| No streaks, feed or reminders; but a rating prompt | Anti-goals rule out rewards, streaks, scores and "any prompt, dialog or call to action at the end of a story" | Spindle is stricter; keep it so |
| Silent on who writes the lines | Home carries a plain line saying the voice is synthetic and the words are the same each night | Spindle is more candid |
| Letter canvas with live preview against a real line | `loom-preview` renders whole stories to a picture | Match: judge the craft against real content |

Two of Spindle's rules answer grug's reported failure directly. grug draws its words, so a screen reader finds nothing. Spindle keeps real controls with labels, sizes all text through Dynamic Type, and under Reduce Motion drops the ripple and weaves in whole columns. Ocho's open-source renderer exposes one semantic label per text view and honours Reduce Motion ([HandDrawnFont](https://github.com/ocho-git/HandDrawnFont)), which suggests the studio reached the same conclusion later. Whether the shipping app is fixed is unknown.

## Four places where grug argues for a change

**The tapestry needs a spoken description.** Spindle's spec promises "VoiceOver on the non-tapestry screens". The session screen is the product, and it is a `Canvas` with a shader, as silent to a screen reader as grug's lettering. The session controls also appear only after a tap and fade within seconds, which a VoiceOver user cannot rely on. The fix is cheap because each story script already marks every scene and who is in it. `Spindle/Frieze/` can expose one accessibility element whose label names the myth and the scene being woven; `Spindle/Session/` and the session screen can keep the controls present while VoiceOver runs. The spec's Platform line and `docs/device-checklist.md` should say so. A listener who cannot see the cloth still gets the whole telling, which is a better position than grug's reader, but only if they can start, pause and close it.

**Spindle has a look but not yet a written voice.** grug's makers found the voice before the look and carried it onto every surface. Spindle's spec defines palette, type and motion in detail, yet its copy rules stop at the title "Tonight's myth" and spelled-out numbers. A short voice rule in `CLAUDE.md`, a few lines on how the weaver speaks, would cover the session overlay, the sleep timer, the Gallery's empty state, the App Store description, release notes and the README. Spindle's voice should be the storyteller's, plain and quiet. The caveman joke is grug's design; the consistency is the part to take. VoiceOver labels stay literal.

**The surfaces outside the app's own screens are undecided.** grug's most retold detail is its status bar, the place where a themed app normally gives up. Spindle should not draw its own clock, which would fight the platform at bedtime. It does have equivalents the spec never mentions. One is the lock-screen player, which appears whenever audio continues with the screen locked. The others are the app icon, the launch screen, and the status bar on Home and Gallery. `Spindle/Audio/` can set the lock-screen artwork to the cloth so far and the title to the myth's name. This recommendation is an inference from grug's pattern, not something its developers advise.

**"Tonight's myth" promises one thing and Home shows a list.** grug's thesis is to "make the useful thing feel small enough to start", and its screen offers exactly one item. Spindle's catalogue has grown from three myths to eight, in three lengths, with two narrators. Home can put one myth forward for tonight, chosen from the date, with the rest below it and nothing locked. grug's locked "tomorrow" slot is the part not to copy: artificial scarcity sits badly with Spindle's rule that nothing asks anything of the listener.

One smaller point follows from grug's silence. Spindle's spec leaves "whether the app is free or paid" open, while the commons design calls Spindle "not a product to sell". Settle it as free, and say why in the README and store description. Spindle can also complete the App Store accessibility section, which grug's listing leaves blank ([App Store](https://apps.apple.com/us/app/grug/id6751649802)).

## Where grug is a warning

**Accessibility** is covered above. A UK reviewer says the lettering that won the award "also holds it back from a five" ([CoolCuration review](https://coolcuration.com/grug-app-review-uk)).

**Language.** About 19% of grug's reviews are in languages other than English, many from people who could not follow it; Appbot calls localisation "the single largest ceiling on the app's delight" ([Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)). Spindle's narration is recorded English audio and its commons design lists translation as a non-goal. That is a defensible choice, but it should be stated on the store listing.

**First use.** A handful of grug users never got in: "very difficult to figure out how to work it" ([Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)). Spindle carries the same risk in its brushed icons, its controls hidden behind a tap, and its drag to look back. Spindle's own mockup review already made the close and progress marks heavier. The safe rule is words over icon-only marks on Home, and a first story that starts with one tap and no instructions.

**Order of work.** Elings's first piece of advice is "Ship... Put something into the world, learn from what happens" ([Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)). Ocho released its lettering engine as open source only after the app had shipped and won. Spindle plans the reverse: its README says of the device checklist that "none of it has been checked yet", while the commons design schedules a refactor across most of the engine. Spindle's own reviewers scored the look "distinctive" but "not yet handcrafted (nobody above 3)". On van der Velde's account, the care that closes that gap is "every animation, every interaction", which for Spindle means device tuning. That grug's order should apply to Spindle is an inference.

**Partial commitment at the pack boundary.** The commons design lets a new tradition supply its cloth colours, cast and stories, while "the colours of the app's own chrome stay with the app". A Hindu cloth inside Greek pottery chrome and seventeenth-century English type is the "cute font" outcome Elings describes. The owner approved the pottery controls for the Greek app, and that stands. The question belongs to the day a second pack lands.

**Distribution.** Nothing in the evidence is a repeatable marketing method. grug had nine months of near-silence, and the developers have said nothing about launch tactics. The one transferable observation is that a single screenshot of grug explains it. Spindle's hanging cloth does the same.

## Conclusion

Set beside grug, Spindle has less visual catching-up to do than the brief implies. On honesty, imperfection, refusal of stock chrome and refusal of nagging, the spec already makes grug's choices, and writes them down where grug's makers left theirs unexplained. What grug adds is a test: follow the app outward to its least glamorous surface and see whether it is still itself. For Spindle those surfaces are the screen reader's description of the cloth, the lock screen, the release note and the empty Gallery.

grug's makers judge the app by one sentence, that it "makes the morning feel a little lighter". Spindle would benefit from one sentence of its own about the end of the day, used the same way: as the reason to say no.

## Recommended changes for Spindle, in priority order

1. **Make the session usable under VoiceOver.** Give the frieze one accessibility element that names the myth and the current scene. Keep the session controls present while VoiceOver runs. Change the spec's "VoiceOver on the non-tapestry screens". Touches `Spindle/Frieze/`, `Spindle/Session/`, `Spindle/Screens/` and `docs/device-checklist.md`.
2. **Get the app onto a device and in front of listeners before the commons refactor.** Work through `docs/device-checklist.md`, tune the weave by hand, and hold step 3 of the commons design's Coordination section until a small build has been used.
3. **Write a voice rule and apply it to every word.** Add a few lines to the Rules in `CLAUDE.md` and to "Controls and copy" in the spec. Cover the Gallery's empty state, sleep-timer wording, App Store description, release notes and README.
4. **Settle "free" and say why.** Close the spec's open question, state the reason in the README and store description, and declare the privacy and accessibility details on the listing. Never add a rating prompt.
5. **Dress the surfaces outside the app's own screens.** Lock-screen artwork and title from `Spindle/Audio/`; the app icon, launch screen and status-bar treatment from `Spindle/Theme/`.
6. **Make Home small enough to start.** Put one myth forward for tonight in `Spindle/Screens/`, lock nothing, prefer words to icon-only marks, and confirm that a new listener can start and pause without help.
7. **Record two decisions for later.** State on the listing that narration is English-only. Note in the commons design's "More than one pack" section that chrome and typeface will need an answer when a second tradition arrives.
