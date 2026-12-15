# Every night its own cloth

15 December 2026. Asked for by the owner, who left the how to us: "make the tapestries actually feel unique each night. Imagine a world where there are thousands or millions of people using this and they can share the tapestries they wove as they listened and they're different from others'. You can also go ahead and add more art, characters, and objects to each tradition. Make it feel lived in."

## The problem

Two nights of one story look like one picture with its furniture moved. The seed chooses sides, sizes, a few degrees of pose, filler marks and the path of the thread. It never changes who is there, what they wear, or the border. Nothing a person could name differs between their cloth and a friend's.

## What success looks like

- Put two cloths of one story side by side and anyone can say three ways they differ without looking closely.
- A cloth holds together: what is chosen for the night is kept from the first scene to the last, so it reads as one weaver's work and not as noise.
- The story is still told. Nothing added contradicts the words or crowds out the people in them.

## Approaches

1. **More chance in what there is** (bigger shifts of pose and place). Cheap, and it does not answer the problem: the same nouns, shuffled.
2. **Several stagings written for each scene.** The best pictures, but 30 stories and 433 scenes of hand work, and still only two or three of each.
3. **A night with a character of its own** (chosen). The seed first decides what the night is like, and every scene is dressed from that. Traditions supply the art; every story gets it without being rewritten. Written stagings (2) can be added later to the scenes that deserve them.

## What a night decides

Kept for the whole cloth:

- **Borders.** Each tradition has a set, and the night takes its own. Mood still changes the variant.
- **Dress.** Each character has a look for the night (pattern, hem, hair, headwear) and wears it in every scene.
- **The companion.** One small creature or thing that turns up in some of the scenes, such as a hare at the edge of the field. A few are rare. The app never says so and never counts them: there are no rewards here.
- **The weaver's mark.** A small figure in the first border, made from the seed, which no other cloth is likely to share. It is the same left and right, so it can never come out as a hooked cross.

Decided for each scene:

- **What else is there.** A scene has a place (sea, hall, field, wild, underworld), read from what the script puts in it. Things that belong there may join, where there is room.
- **How people stand.** Each pose has several forms.

The endless loom gets small scenes of its own, in place of one or two lone things.

## Rules

- The people and things a script names are always drawn, and an addition never makes them smaller or hides them.
- An addition is never a person the story does not mention, unless the scene is a public place. Nothing joins a scene whose mood is dark unless the tradition says it may.
- A tradition that supplies none of this weaves exactly as before. That is how the engine change is kept apart from the change of look: the first moves no fingerprint.
- Weaving stays a pure function of seed, style and cues. `ThreadColor`, the `Cloth` encoding, story ids and style ids do not change. A tapestry already saved keeps its threads.
- Each tradition's own limits hold: no runes or hate signs in the Norse, and nothing from the owner's reference book in the Japanese.

## Also

- The endless loom is kept in the Gallery when it is left, once a scene is woven. Its first hour is kept, from the border with the weaver's mark on.

## Hidden details

Asked for later the same day: "a variety of background Easter eggs for each tradition (almost the way the single red thread works) ranging from uncommon to outright rare... a moment where someone shares their tapestry and someone else notices a little detail they've never seen before". And: people should be able to contribute, so building and guides keep that in mind.

- Each is one text file in a pack's `Details/`: a chart in the cloth's own threads, how rare it is, and where it can be. On the ground, in the air, sitting on the wandering thread, hanging from it, or in the border. Several charts make a tale told across the scenes.
- Rarity is one night in 15, 100 or 1,000. With about a dozen in a tradition, something is hidden on roughly one night in three.
- Each has its own chance, from its id and the seed. Adding one changes only the cloths it is on, and no fingerprint, so anybody can add one alone.
- It goes in last, covers nothing, and is not among the scene's regions: the app never names it, counts it or hints at it.
- What a story must not have in it is now the story's own business, in a `without:` line, so a writer edits one file and no Swift.

## Not now

Sharing. The owner pictured it, and the weaver's mark is made with it in mind, but how a tapestry leaves the app is a design of its own.

## Order of work

1. Engine: places, additions, companion, looks, pose forms, loom scenes, weaver's mark. No fingerprint moves.
2. Greek, Japanese and Norse, each its own pull request: borders, looks, additions and new art. Greek fingerprints change, and the pull request says so.
3. The endless loom in the Gallery.

## How it is judged

Tests: the same seed gives the same cloth; additions never shrink or cover a named actor; in a thousand seeds no two nights make the same choices; the three traditions pass the pack rules. By eye: contact sheets of one story on six nights, before and after. On a phone: the owner's checklist.
