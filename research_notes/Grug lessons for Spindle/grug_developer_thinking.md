# Grug: the developers' own thinking (state as of 2026-12-14)

Research note on method and limits (read first):
- All quotes below were read from the raw page text (downloaded and read directly, not from search summaries), unless marked "paraphrase" or "third-party".
- The assignment said there have been "many spotlights and interviews". What I actually found is thinner: ONE real interview (Apple Developer Q&A), ONE long first-person essay by a co-founder on X, ONE first-person "note from us" on the studio website, plus the developers' own App Store copy, release notes, website copy and open-source READMEs. Everything else is third-party coverage that re-quotes those same sources. I found no podcast, video interview, Reddit AMA, Hacker News thread, conference talk or blog post by the developers.
- The developers have NOT (in anything I could find) explained the no-IAP / no-accounts decision or the economics in their own words. Those sections are mostly gaps and clearly labelled inference.

## Which app is this, and how confident am I?

### Takeaway
The app is "grug" (lowercase), an iPhone daily-wisdom app by Ocho B.V., a two-person Dutch studio (Jip van der Velde and Michel Elings); it won the 2026 Apple Design Award for Delight and Fun. Confidence that this is the app meant: high (roughly 95%) - it matches every element of the brief (hand-drawn primitive style, total commitment to a caveman character, free, no IAP, no login, no cloud, 2026 breakout).

### Cited Findings
- App Store listing: "grug", developer Ocho (seller Ocho B.V.), Free, no in-app purchases shown, Lifestyle, 22.9 MB, iOS 18+, 3.6K ratings at 4.8 (US store, fetched 2026-12-14), "Editors' Choice" badge, privacy label "The developer does not collect any data from this app." - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
- Apple named grug the app winner in "Delight and Fun": "grug is a playful way to discover and embrace daily wisdom. The affirmation app provides a delightful way to read daily neolithic grunts. With just a simple idea, each prompt is thoughtfully delivered to offer users a small but meaningful moment of reflection." (June 2026) - [Apple Newsroom](https://www.apple.com/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/)
- Apple's editorial framing (dated June 2, 2026 on the page): "it's the scribbled design that really pops; it's a little masterpiece of clever simplicity that never takes itself too seriously. (Check out the app's hand-drawn status bar and its release notes.) Appropriately for an app from the Stone Age, there's no login, no cloud syncing, nothing extraneous — just a simple idea that smart developer do good." - [Apple Developer: ADA Q&A: grug team make app good](https://developer.apple.com/news/?id=ux44ymcr)
- First release 4 September 2025 (v1.0.1/1.0.2 dated Sep 4 2025 in version history) - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
- The app's own description: "app simple like grug brain. open. read wisdom. maybe draw feeling. that all. no login. no cloud. no follow. just you and today truth." - [App Store](https://apps.apple.com/us/app/grug/id6751649802). The website variant reads "no login. no cloud. no tracking. just you and today truth." - [grug.so](https://grug.so)
- Things NOT to confuse it with: "Grugs: Caveman Platformer" (a game with in-app purchases) - [App Store](https://apps.apple.com/us/app/grugs-caveman-platformer/id1586801611); and the essay "The Grug Brained Developer" - [grugbrain.dev](https://grugbrain.dev/). A third-party blogger says the caveman-speak style "originated from The Grug Brained Developer" - that is the blogger's claim, not the developers' (June 4, 2026) - [Alex Hsu](https://alexhsu.com/en/grug)
- A third-party site (Appllama) page is titled "grug screens, onboarding and paywall" and mentions "22 screens locked ... with Pro". Reading the page, "Pro" is Appllama's own paid tier for viewing screenshots, not a grug paywall. No evidence of any paywall in grug. - [Appllama](https://appllama.io/apps/6751649802/grug)

### Inferences
- "Blowing up in 2026" is consistent with the data: third-party review analysis says the app "collected reviews at a trickle for nine months, then the ADA hit and volume went up roughly 30x in four weeks" - [Appbot, Aug 3 2026](https://appbot.co/blog/grug-ios-app-apple-design-awards/). The breakout was award-driven (June 2026), not a launch-day hit.
- "Caveman-like art style" in the brief is best read as: hand-drawn, deliberately rough lettering and doodle illustrations, with a caveman narrator. The primitive quality is in the line and the voice.

### Gaps
- Date discrepancy: Apple's page shows "June 2, 2026" for the Q&A; the curation site weirdlittleapps.com dates the same Q&A "16 may 2026". I could not resolve which is the original publication date (the page may have been published at finalist stage and re-dated at the win).
- Download and revenue numbers: none published by the developers that I could find.

## Who are the developers, what is their background, and why did they make this?

### Takeaway
Two designers (not engineers by trade), friends and collaborators since 2012, who founded Ocho in April 2025 and had AI (OpenAI Codex) write the code. They made grug because a joke between them was now cheap enough to build, and they say their aim is small apps with personality that make someone's morning lighter.

### Cited Findings
- Team facts from Apple: "Team name: Ocho / Available on: iPhone / Team size: 2 / Based in: Netherlands / Category: Delight and Fun"; interviewees "Jip van der Velde and Michel Elings of the Netherlands-based Ocho studio" - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- van der Velde: "We started working together in 2012, so by the time we launched Ocho in April 2025, there was a lot of trust and shared taste between us. A silly message can become a prototype; a joke can become a design direction. Because we know each other so well, we can move quickly, challenge each other honestly, and keep the work playful. The app came directly from that friendship and synergy — two close friends building something with care, speed, and surprise." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Studio's own "A note from us" (signed Jip and Michel, undated, on site as of 2026-12-14): "We're two designers who love making little things that make someone's day better. For years, too many of our ideas never made it past a mockup. Too strange. Too small. Too expensive to build." - [ocho.so](https://ocho.so)
- Same note: "AI changed what we could make. With tools like Codex, we can follow a funny idea further, try something unexpected, and turn it into an app you can actually hold. That's how grug came to life." - [ocho.so](https://ocho.so)
- Same note, the studio's stated purpose: "That's our vision for Ocho. Stay curious. Take small ideas seriously. Make apps with personality, for the people who connect with them. If something we make brings a little joy to your morning, we're doing what we came here to do." - [ocho.so](https://ocho.so)
- van der Velde on X (June 3, 2026; about 151K views, 744 likes when fetched): "grug is probably the first Apple Design Award winner built by two designers using Codex to write the code." - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- Same post, on agency: "We didn't prompt "build me an award-winning app, make no mistakes." It did not wake up one morning and decide the world needed grug. We did. We wanted to build it and AI was the tool that helped us take it all the way there." - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- Same post, on why now: "For the past 15 years, so many of our ideas stopped at the mockup. They were too weird, too small, too hard to explain, too expensive to build, too unlikely to survive a meeting. Now designers like us can build the fun little things. Designers like us can ship the crazy ideas. Designers like us can make unreasonable little things and see if the world cares." - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- Ocho's other apps listed on its site: Sudoku a Day, Peek Message, Zen Garden ("New from Ocho"), Backgammon; the privacy policy also names Photo Restore and Contacts on Map - [ocho.so](https://ocho.so), [ocho.so/privacy](https://ocho.so/privacy)
- Third-party (search-result level only, article itself returned 403 so NOT verified by me): an Authority Magazine interview with Michel Elings "of Vev" reportedly covers earlier work at Apple and a startup called Vev - [Medium / Authority Magazine](https://medium.com/authority-magazine/unlocking-financial-freedom-michel-elings-of-vev-on-innovative-side-hustle-strategies-fdab2fefde7b)

### Inferences
- The origin story is "designers who could finally ship", not "engineers who chose restraint". The motivation they state is creative (follow the funny idea all the way) rather than a manifesto against exploitative apps.
- "15 years" of ideas dying at mockup plus "survive a meeting" implies agency/product-company design careers before Ocho; they do not spell this out.

### Gaps
- Detailed career history (employers, roles) is not stated in any source I could read in full. The Elings/Apple/Vev background is unverified.
- No statement on how the idea for a caveman wisdom app specifically arose, beyond "a joke can become a design direction" and "Once we found grug's voice".
- Who writes the daily wisdom lines, and whether AI is involved in writing them, is not stated by the developers. (A third-party user's impression: "The writing is incredibly natural too, not something you could get from blindly prompting AI." - [Alex Hsu](https://alexhsu.com/en/grug))

## Art style and committing to a character/theme: what they say, how they kept it consistent, who drew it and how

### Takeaway
They drew every letter themselves on a canvas built inside the app, then built a rendering engine around that stroke data and - the decision they call hardest - used it for the WHOLE app (text, icons, status bar, interaction states), not just the hero text. Their stated reason: partial commitment would have produced "a quote app with a cute font"; total commitment produced "its own little world".

### Cited Findings
- Voice came first, look second. van der Velde: "Once we found grug's voice, we quickly started exploring the handwritten style. The first versions used existing handwritten fonts, but they looked too clean and polished. Almost as a joke, we asked: What if we draw the whole thing ourselves?" - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- How it was drawn. van der Velde: "In this case, the joke became the technical foundation. We built a font-drawing canvas directly inside grug, then built a rendering engine that could use those drawings as a custom type system. Above the drawing canvas, we had a live lesson preview, so every time we drew a new letter, we could immediately see how it changed a real grug wisdom line. That was the first moment the app started to feel alive." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Roughness is the point. van der Velde: "The final product is still very close to that early idea. We polished the experience through testing, but the core remained the same. The imperfection is intentional. The roughness sets the stage for grug's character and for the idea behind the app: make the useful thing feel small enough to start." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- The hardest decision. Elings: "Probably whether to make the whole app use our custom hand-drawn font engine, or only use it for the daily wisdom text. Using it everywhere was much harder — it meant we had to build rendering, layout, animation, sizing, icons, and interaction states around our own stroke data. But that decision became the thing that makes grug feel like grug. If we had compromised on the handwritten engine early, grug would probably feel like a quote app with a cute font. Instead, it feels like its own little world." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- The moment it clicked. van der Velde: "The first time we saw a grug lesson being written on screen with our own hand-drawn letters. It was just a screen recording, but it felt magical, not like a font fading in but like ink appearing on paper. It suddenly felt like grug was on the other side of the screen writing the lesson for you." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Character as more than decoration. Elings: "How quickly people started speaking back to us in grug's voice. That showed us the character wasn't just decoration." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- On what AI cannot supply. van der Velde: "grug would not have been this memorable if we didn't have Codex to go all-in on all the crazy ideas we had. If we had not decided to make the whole thing hand-drawn. If we had not spent days and nights obsessing over every detail, every animation, every interaction, every tiny bit of weirdness. That is the difference between slop and something with a soul." - [X post, June 3 2026](https://x.com/jipvandervelde/status/2062258773264408583)
- The character voice is held in EVERY surface the developers control (evidence of the rule in practice, not a stated rule):
  - Release notes, verbatim: "grug faster. grug more wise." (1.0.2, Sep 4 2025); "grug fix share" (1.0.3); "grug fix share old wisdom. grug thank florian grug." (1.0.5, Oct 2 2025); "grug fix broken things. grug say hi." (1.0.6, Mar 2 2026); "grug fix stuff. grug make widgets better." (1.1.0-1.1.3, Mar 2026); "grug hit bug with stick." (1.1.5-1.1.7, May 2026); "grug press word long. grug now able speak other language. grug want spread word to more grug." (1.1.8-1.2.0, June 2026); "grug make ready for larger cave" (1.5.0-1.5.3, Oct 2026). One lapse: 1.0.4 (Sep 18 2025) reads just "lockscreen widget". - [App Store version history](https://apps.apple.com/us/app/grug/id6751649802)
  - Feature list in voice: "share daily wisdom when sun rise / draw grug dream on wisdom / share with other grug / widget show wisdom on cave / grug work in light and dark cave or give grug shiny color" - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
  - Positioning in voice: "grug not guru. grug just know: small step every day make mountain move. perfect never come. better start with broken stick today than wait for perfect stick tomorrow." - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
  - The award itself, in voice, on their own sites: "Won shiny box from fruit company"; the download button label "for glowing rectangle" - [grug.so](https://grug.so)
  - Even the font download page: "reading glyph cave…", "icons live in Unicode private-use cave." - [handdrawn.software/grug](https://handdrawn.software/grug/)
- Technical shape of the lettering system, from their open-sourced package: it "renders text from real handwritten pen strokes. Glyphs are drawn in their original stroke order", ships "Multiple handwritten variations for most characters", "A bundled lowercase Latin typeface with digits and common punctuation", "Reduce Motion and semantic accessibility support", and "There is no database, networking, analytics, app-group, haptic, or host-app dependency." - [HandDrawnFont README](https://github.com/ocho-git/HandDrawnFont)
- Lowercase only is a rule of the typeface: "uppercase maps to hand-drawn lowercase forms. alternate drawings use OpenType features." - [handdrawn.software/grug](https://handdrawn.software/grug/)
- The studio describes the typeface as "A little wonky. A lot of character. The handwriting behind grug, made for words with personality." - [ocho.so](https://ocho.so)
- Third-party observations of the commitment: "my favorite tiny detail is the hand-drawn clock time and battery level in the top bar" (curator Vivian Qu) - [weirdlittleapps.com](https://weirdlittleapps.com/apps/grug/); a reviewer called the hand-drawn battery meter "a nudge and a wink between me and grug" (quoted by Appbot) - [Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)

### Inferences
- The consistency mechanism was structural, not a style guide: once all text and icons must pass through their own stroke engine, off-brand system UI is impossible by construction. The "rule" is effectively "nothing on screen that grug did not draw", extended to the status bar.
- Multiple drawn variants per glyph is how they avoid the uncanny "font" look (repeated identical letters) - consistent with their complaint that stock handwriting fonts were "too clean and polished".
- Order of operations worth noting: voice -> look -> tooling (canvas with live preview against real content) -> engine -> whole-app rollout. They judged each letter against a real wisdom line, not in isolation.
- What they refused: stock fonts, system UI chrome, and (implicitly) capital letters, plain-English marketing copy and conventional release notes.

### Gaps
- Which of the two drew the letters and illustrations ("we" throughout); no named illustrator.
- No written style rules or "grug grammar" rules have been published that I could find.
- No comment from the developers on the accessibility cost of drawn text. Third-party: a 3-star review titled "Love the design, but not accessible" reports VoiceOver and Select to Speak do not work (as reported by [Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/) and [CoolCuration, Oct 17 2026](https://coolcuration.com/grug-app-review-uk)). Note the open-source package claims "semantic accessibility support"; I could not determine whether the shipping app has since fixed this.

## No IAP / no subscription / no cloud / no accounts / privacy: what they say and the economics

### Takeaway
The developers state the fact in the product's own voice ("no login. no cloud. no tracking.") but I found NO statement from them explaining the decision or its economics. grug shows no purchases of any kind; the studio's other apps do take payments, so grug appears to be carried by the portfolio - that is my inference, not their claim.

### Cited Findings
- Their only direct words on it (product copy): "app simple like grug brain. open, read wisdom, maybe draw feeling. that all. no login. no cloud. no tracking. just you and today truth." - [grug.so](https://grug.so)
- App Store privacy label: "The developer does not collect any data from this app." (self-reported; not verified by Apple) - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
- Price Free; no in-app purchases listed (checked US store 2026-12-14) - [App Store](https://apps.apple.com/us/app/grug/id6751649802). UK store checked by a reviewer 11 Oct 2026: "grug is free, with no in-app purchases on the UK App Store ... There is nothing to upgrade to and nothing to cancel." - [CoolCuration](https://coolcuration.com/grug-app-review-uk)
- The studio's general privacy policy covers other apps and DOES describe monetization elsewhere: it lists "In-App Purchases/Subscriptions: Transaction data required to process purchases and subscriptions", says "RevenueCat processes purchase history ... to validate Pro access" for Backgammon, and says "Backgammon is ad-free." grug is not named in the policy at all. - [ocho.so/privacy](https://ocho.so/privacy)
- Third-party observation, April 2026 (before the award): grug "had only 50 reviews, no real revenue, and their Instagram hadn't been updated in months"; the developers had "already shipped four apps, including a Sudoku app that was doing really well". (Hsu's outside impression, not developer figures.) - [Alex Hsu, June 4 2026](https://alexhsu.com/en/grug)
- They turned down a purchase offer: paraphrase by Hsu - "They said they loved the app too and weren't looking to sell." - [Alex Hsu](https://alexhsu.com/en/grug)
- The closest thing to a stated value about audience and money. van der Velde: "We do not try to build for everyone, because when you do you end up building for no-one. The people who get grug really get it. And if it makes their morning feel a little lighter, that is all that matters to us." - [X post, June 3 2026](https://x.com/jipvandervelde/status/2062258773264408583)
- Their open-source components repeat the stance as engineering defaults: HandDrawnFont has "no database, networking, analytics"; Notebook has "no singleton, assets, network calls, analytics or external dependencies." - [HandDrawnFont](https://github.com/ocho-git/HandDrawnFont), [Notebook](https://github.com/ocho-git/notebook)

### Inferences
- grug most likely earns nothing directly. Plausible economics (inferred): (a) near-zero running cost because there is no server, account system or cloud; (b) AI-assisted build made the cost of making it low ("trying things becomes cheap enough to be silly again"); (c) the studio's paid apps (Sudoku a Day, Backgammon Pro, Photo Restore) pay the bills; (d) grug functions as the studio's reputation piece - the award banner sits at the top of ocho.so, above the new-app promotion.
- No-login/no-cloud reads as an extension of the character ("app simple like grug brain") and of scope discipline, rather than a privacy crusade - the same studio uses iCloud, Game Center, RevenueCat and anonymous analytics in other apps.
- So grug's non-exploitation should be described precisely: it is a property of this app, not a studio-wide policy.

### Gaps
- No developer statement on why grug is free, whether it will stay free, or whether a paid tier is planned. The October 2026 release note "grug make ready for larger cave" hints at something bigger coming but says nothing about what (could be iPad, could be anything) - [App Store](https://apps.apple.com/us/app/grug/id6751649802).
- No revenue, cost or download figures from the developers.
- Whether grug includes any analytics SDK: the privacy label says no data collected; the general policy mentions "Anonymous usage statistics" for the studio's apps without excluding grug explicitly.

## Scope, saying no to features, simplicity, feedback, updates, and what they would do differently

### Takeaway
The stated product idea is deliberately tiny - "make the useful thing feel small enough to start" - and the app does three things (read, draw, share) plus widgets. Their explicit advice is ship early, learn from real users, work with the platform, and "protect the fun". They have not published a list of rejected features or a "what we'd do differently".

### Cited Findings
- The product thesis. van der Velde: "the idea behind the app: make the useful thing feel small enough to start." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Whole feature set in their words: "open. read wisdom. maybe draw feeling. that all." - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
- Stability of the concept: "The final product is still very close to that early idea. We polished the experience through testing, but the core remained the same." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- On process and standards. van der Velde: "You have to bring the taste. You have to stay incredibly close. You have to take small steps, make thousands of tiny decisions, throw away good-enough work to get to your best work, and protect the thing that made the idea worth building in the first place." - [X post, June 3 2026](https://x.com/jipvandervelde/status/2062258773264408583)
- On not building for everyone: "There are plenty of people who do not get grug. That is totally fine." - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- On shipping. Elings: "Ship. When you build, you find new ideas, bad ideas, technical roadblocks, better directions, and real people. Put something into the world, learn from what happens, then keep going." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- On the platform. Elings: "Build with the platform, not against it. Apple gives developers powerful frameworks and a huge audience, but the best results come when you understand what the platform is good at and then add your own point of view." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- On enjoyment as a quality input. Elings: "Also, protect the fun. If you enjoy the process, you notice more details, you take bigger creative swings, and people feel that care in the final product." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- The feedback they value. Elings: "our most meaningful feedback has been people telling us that grug makes the morning feel a little lighter. The app is small, but that daily emotional effect is exactly what we hoped for." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Update cadence (facts): 4 releases in Sep-Oct 2025; then nothing for five months; 1.0.6 on Mar 2 2026 ("grug fix broken things. grug say hi."); widget work in March 2026; bug fixes May 2026 (around finalist announcement); long-press and other-language support June 2026 (post-award); 1.5.x in Oct 2026. Additions over 15 months: lock-screen widget, better widgets, long-press on words, "speak other language". - [App Store version history](https://apps.apple.com/us/app/grug/id6751649802)
- They respond to individual users: release note 1.0.5 "grug thank florian grug." - [App Store](https://apps.apple.com/us/app/grug/id6751649802); and they emailed a fan unprompted about the finalist news, per [Alex Hsu](https://alexhsu.com/en/grug)
- Extraction after shipping: they spun the app's internals out as open-source tools ("Small things from our apps, with a life of their own.") - [ocho.so](https://ocho.so)
- Third-party read on what users reward: "Complexity" was the third most-discussed review topic and 94% positive - "Users aren't complaining about complexity; they're praising its absence. Simplicity is grug's product". Reviewer vocabulary is "cozy, gentle, wholesome, wise. Nobody calls it "powerful," "premium," or "game-changing."" (866 reviews, Apr-Jun 2026) - [Appbot, Aug 3 2026](https://appbot.co/blog/grug-ios-app-apple-design-awards/)
- Third-party list of what is absent: "grug has no journal, no streaks, no reminders you can set and no search of past advice." - [CoolCuration, Oct 17 2026](https://coolcuration.com/grug-app-review-uk)
- Third-party list of where it falls short: language (19% of reviews are non-English, with requests for a Chinese version), onboarding ("very difficult to figure out how to work it"), accessibility - [Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)
- Third-party framing (a designer's blog, not the developers): "Its strength isn't what the two of them had the talent to add — it's everything they had the courage not to add." - [Clément Sauvage](https://clementsauvage.me/blog/recette-grande-app-ios)

### Inferences
- The June 2026 "speak other language" update lands right on the top user complaint (language) weeks after the award-driven review surge - suggests they do act on the bottom of the review distribution while leaving the core alone.
- The app sat essentially untouched from Oct 2025 to Mar 2026. Small scope made that possible without the app rotting; it also fits Hsu's impression that they had moved on before the award pulled them back.
- "Throw away good-enough work" plus "the core remained the same" = iterate hard on execution, not on concept.

### Gaps
- No developer-authored list of features they refused, and no "what we would do differently" statement anywhere I could find.
- No statement on roadmap, or on how they decide what to add.
- No statement on their testing process beyond "polished the experience through testing".

## Launch and marketing: how it spread, what worked, what surprised them

### Takeaway
There was no launch moment to speak of: the app shipped in September 2025 and stayed small (about 50 reviews by April 2026) until Apple's finalist/winner announcements in May-June 2026 multiplied attention roughly 30x. What the developers say surprised them is users talking back in grug's voice; they have said nothing about marketing tactics.

### Cited Findings
- Pre-award state (third-party, April 2026): "only 50 reviews, no real revenue, and their Instagram hadn't been updated in months." - [Alex Hsu](https://alexhsu.com/en/grug)
- Award effect (third-party): "grug collected reviews at a trickle for nine months, then the ADA hit and volume went up roughly 30x in four weeks." 866 reviews Apr-Jun 2026 across 72 countries, 4.85 average. - [Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)
- The surprise, in their words. Elings: "How quickly people started speaking back to us in grug's voice." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Independent confirmation of that behaviour: "Roughly 10% of reviewers write their review in grug's own voice ... You cannot fake this, and you cannot buy it." - [Appbot](https://appbot.co/blog/grug-ios-app-apple-design-awards/)
- Their one marketing-adjacent principle. van der Velde: "Make the weird thing. The right people will find it." and the sign-off "grug no wait for permission. grug back sun rise." - [X post, June 3 2026](https://x.com/jipvandervelde/status/2062258773264408583)
- The post-award essay itself was the main amplifier in design/tech circles (about 151K views) and was re-quoted by newsletters: Carly Ayres, "The extremely online report: June 2026" ("So, go make the weird thing.") - [Substack](https://carly.substack.com/p/the-extremely-online-report-june-a61); Vivian Qu, "Making space for weirdness and fun" (Aug 3 2026) - [Substack](https://vivqu.substack.com/p/making-space-for-weirdness-and-fun)
- Apple channels that featured it: Apple Newsroom winners post - [Newsroom](https://www.apple.com/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/); App Store finalists story ("Reading daily "grugs" ... is primal joy, and its scribbled design really pops.") - [App Store story](https://apps.apple.com/us/story/id1896693038); Apple "Hello" developer newsletter July 2026 - [Apple Developer](https://developer.apple.com/hello/july26/); iOS Today podcast ep. 808 read Apple's blurb on air and called it "an adorable little app" - [TWiT transcript](https://twit.tv/posts/transcripts/ios-today-808-transcript)
- Built-in sharing surfaces in the product: share a wisdom page, draw on it, home/lock-screen widgets - [App Store](https://apps.apple.com/us/app/grug/id6751649802)
- Channels they maintain: X @grug_speak, Instagram @grug_app, studio X @ocho_apps - [grug.so](https://grug.so), [ocho.so](https://ocho.so)
- After the win they converted attention into developer goodwill by releasing the font and engine free: Grug Hand is "free for personal and commercial products with attribution. do not resell it as its own thing." - [handdrawn.software/grug](https://handdrawn.software/grug/)
- The "built by designers with Codex" angle became the press hook: "Jip van der Velde and Michel Elings wrote the code using Codex and designed a rendering engine that swaps in hand-drawn lettering across the app." - [Carly Ayres, June 2026](https://carly.substack.com/p/the-extremely-online-report-june-a61)

### Inferences
- What "worked" was not marketing but being distinctive enough that Apple's editors picked it; nine months of obscurity preceded that. Craft was necessary, the award was the distribution event.
- A fully committed voice is itself a growth mechanic: it gives users something to imitate (reviews in grug-speak) and makes even release notes and award banners shareable.
- The brief's phrase "many spotlights and interviews" overstates the primary record: the coverage is real but mostly derivative of one Q&A and one X essay.

### Gaps
- No developer account of launch tactics, press outreach, ASO or ad spend; no statement on whether they nominated the app for the ADA.
- I could not read the X timelines of @jipvandervelde, @michelelings, @grug_speak or @ocho_apps (X blocks unauthenticated timeline access), so there may be shorter developer posts on launch, numbers or monetization that I missed. Only the one June 3 post was retrievable.
- No Hacker News, Reddit or Product Hunt launch threads found.

## Stated influences

### Takeaway
The developers name almost no influences. The only ones they state are their tools (Codex) and the platform (Apple frameworks); the link to "The Grug Brained Developer" is asserted by an outside blogger, not by them.

### Cited Findings
- Tooling credited: "With tools like Codex, we can follow a funny idea further" - [ocho.so](https://ocho.so); "Ever since we started building with AI a few years ago, we got bolder. You stop killing ideas just because they sound too hard to build. You get weirder when trying things becomes cheap enough to be silly again. You start following the strange little thought further than you normally would." - [X post, June 3 2026](https://x.com/jipvandervelde/status/2062258773264408583)
- Platform credited: "Build with the platform, not against it." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- Paper and ink as the reference feel: "not like a font fading in but like ink appearing on paper." - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr). Their other tools continue the theme: Graphite "draws what it sees the way a hand draws with a soft pencil"; Notebook is "A tactile little book" - [Graphite](https://github.com/ocho-git/graphite), [ocho.so](https://ocho.so)
- Third-party attribution only: "the whole caveman-speak style originated from The Grug Brained Developer"; also likens it to the "caveman skill" concept - [Alex Hsu](https://alexhsu.com/en/grug)

### Inferences
- The name "grug" and the grammar almost certainly draw on the long-running "grug" caveman internet meme, of which grugbrain.dev is the best-known developer-culture expression; the app's "app simple like grug brain" line echoes it. The developers do not confirm this anywhere I found.
- Their real influence appears to be analogue media (handwriting, pencil, notebooks) rather than other apps.

### Gaps
- No named apps, games, designers, books or essays cited by the developers in any source found.

## Concrete principles, rules of thumb and memorable lines (verbatim)

### Takeaway
A compact set of quotable principles exists, almost all from two sources (the Apple Q&A and the June 3 X essay). The strongest for another product team: commit to the idea everywhere or it is just decoration; make the useful thing feel small; AI lowers the cost of trying but cannot supply care.

### Cited Findings
- "If we had compromised on the handwritten engine early, grug would probably feel like a quote app with a cute font. Instead, it feels like its own little world." (Elings) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "The imperfection is intentional." (van der Velde) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "make the useful thing feel small enough to start." (van der Velde) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "A silly message can become a prototype; a joke can become a design direction." (van der Velde) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "the joke became the technical foundation." (van der Velde) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "That showed us the character wasn't just decoration." (Elings) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "Ship." / "Build with the platform, not against it." / "Also, protect the fun." (Elings) - [Apple Developer Q&A](https://developer.apple.com/news/?id=ux44ymcr)
- "AI can write your code. It can help you move fast. It can make impossible things feel possible. But it cannot care. It cannot make your app memorable. It cannot make your app feel like it has a soul." (van der Velde) - [X post, June 3 2026](https://x.com/jipvandervelde/status/2062258773264408583)
- "That is the difference between slop and something with a soul." (van der Velde) - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- "throw away good-enough work to get to your best work, and protect the thing that made the idea worth building in the first place." (van der Velde) - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- "We do not try to build for everyone, because when you do you end up building for no-one." (van der Velde) - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- "Make the weird thing. The right people will find it." (van der Velde) - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- "And I think that is why this award means so much to us. Not because what we were able to do using AI to build grug, but because Apple recognized the care we put inside all the weirdness." (van der Velde) - [X post](https://x.com/jipvandervelde/status/2062258773264408583)
- "Stay curious. Take small ideas seriously. Make apps with personality, for the people who connect with them." (Jip and Michel) - [ocho.so](https://ocho.so)
- "But the tools are only part of it. The care is ours to bring: the drawing, the animation, the tiny interaction we keep reworking until it feels right." (Jip and Michel) - [ocho.so](https://ocho.so)
- In-character lines from their own copy: "grug not guru."; "perfect never come. better start with broken stick today than wait for perfect stick tomorrow."; "grug know: big scary just many small rock wearing fur coat."; "no login. no cloud. no follow. just you and today truth."; "grug hit bug with stick." - [App Store](https://apps.apple.com/us/app/grug/id6751649802)

### Inferences
- Read together, their operating rules reduce to: (1) find the voice first; (2) let the voice dictate the look; (3) apply it to every surface, including the boring ones (status bar, release notes, award banner); (4) keep the function tiny so the commitment is affordable; (5) judge success by a single emotional outcome ("makes the morning feel a little lighter"); (6) accept that some people will not get it.
- Notably absent from their own words: anything about ethics of monetization, dark patterns or privacy as a cause. The "does not exploit users" reading is accurate as a description of the product but is the audience's and press's framing, not a manifesto the developers have published.

### Gaps
- Sources are narrow: nearly every quote traces to one Q&A (Apple, May/June 2026), one X essay (June 3 2026) and the studio site. If the caller has seen other interviews (podcasts, video, paywalled press), I did not find them and they should be supplied directly.
- X timelines and LinkedIn were not readable, and the Authority Magazine piece on Elings returned 403; any developer statements living only there are missing from these notes.
