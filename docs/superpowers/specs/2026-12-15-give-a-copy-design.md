# Giving away a copy of a tapestry

15 December 2026. Asked for by the owner: sharing "entirely without an account, tracking, or ideally the cloud in any way", and only if it fits an app that is "anti-bloat, anti-consumerism, and very analogue". Approved the same day.

## What it is

Handing somebody a piece of cloth. A finished tapestry in the Gallery can be given as **the cloth**, for somebody with Spindle, or as **a picture**, for anybody. It goes however the giver likes: AirDrop, Messages, a file on a stick.

## Approaches

1. **A short code** (story and seed) that the other phone weaves again. Tiny, and wrong: any change to the art changes the result. Four cloths woven with one seed before and after the art of 15 December all differed.
2. **The threads themselves in a file** (chosen). A whole story squeezes to about 23 to 49 KB. It opens the same in any later version, and even if its tradition is not in the other person's app.
3. **A picture with the cloth hidden in it.** One thing instead of two, but most messengers make pictures afresh and would lose it without a word.

## What is in the file

`.tapestry`, plain JSON so that anybody can see what it says: a format number, the story's title and id, the style's id, the day it was woven, the seed (it sets the music), which way it hangs, its colours by day and by firelight, and the threads (the `Cloth` encoding, squeezed, as base64). No name, no time of day, and nothing about the device or the app's other contents.

Files come from strangers, so reading one checks everything, holds to a limit on size before and after unsqueezing, and either gives a cloth or says it cannot.

## Giving

- One painted button, "Give a copy", on an opened, finished tapestry, and nowhere else. It offers "To another Spindle" and "As a picture". Each opens Apple's share sheet: the one exception to the rule against stock screens ([issue 47](https://github.com/srandels/Spindle/issues/47)).
- A story's cloth is many times longer than it is wide. The picture cuts it between scenes and hangs the lengths side by side, in the light it is being looked at. It has no words on it.

## Receiving

- Before it is opened, the file looks like what it is. In Messages, Mail and Files it shows the start of the cloth, as the Gallery does, and tapping it shows the whole cloth as "As a picture" draws it, with its title and one line: "To keep it and hear its music, share it to Spindle." Two Quick Look extensions in the app do this (`TapestryThumbnail/`, `TapestryPreview/`). A preview cannot open the app, so it says how.
- Which apps the share sheet shows first is iOS's choice, not the app's. Spindle owns the file's type, and iOS puts apps used often first, so it moves forward after the first time.
- Opening the file unrolls the cloth full screen, with its music. "Keep it" puts it in the Gallery, as "A gift, woven 3 December". Closing it keeps nothing.
- A cloth already in the Gallery is opened, not kept twice.
- If a story is being told, the gift waits until it is closed. Nothing interrupts a story.

## Never

Links, a feed, likes, counts, a stamp saying where it was made, a nudge when a story ends, or any use of the network by the app.
