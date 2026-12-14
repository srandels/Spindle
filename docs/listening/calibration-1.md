# Listening calibration 1

Written before the owner listened, so their impressions could not steer it. I cannot hear; each line below is a prediction from `scripts/listen.py` measurements of what a person will notice. Times are seconds into the sample. Confidence is mine.

The point is to learn which measured things a listener actually minds, so the thresholds in the tool can be set from that and not from guesses.

## Sample 1: Theseus, 2:23 to 3:02 (Ariadne's thread)

- 11 to 17 s: the two quoted sentences are a true whisper (8% and 20% voiced). High confidence you hear a whisper.
- 17 s, "However far you go": the voice comes back at full strength in the middle of her speech, 7.3 dB louder than the sentence before. **I predict this is the thing you notice**: either as a jolt, or as the whisper being forgotten. High confidence it is audible; medium that it bothers you.
- 26 s onward ([warmly]): nothing measurable changes. I predict you would not pick out where the direction begins.
- 35 s: a join between two takes, 0.9 s of silence, no loudness step. I predict you do not notice it.

## Sample 2: Theseus, 3:53 to 4:46 (the Minotaur)

- 1 to 13 s is marked [whispers] but measures as an ordinary low voice (27 to 72% voiced). I predict you hear quiet speech, not a whisper. Medium confidence.
- 13 s, "There stood the Minotaur": louder by 4 dB, pitch up about a fifth, wider range. High confidence you hear the telling lift.
- 20 to 23 s, "But Theseus did not run": pitch drops more than an octave from the sentence before. I cannot tell whether that is a good dramatic drop or a lurch. **Your call is the one I most want here.**
- 36 to 48 s ([slowly]): 141 words a minute against 166. I predict you hear it slow. Medium-high.
- 48 s: a 0.4 s breath in a 1.8 s gap. I predict you hear an out-breath and that it sounds natural. Medium.
- Overall: this is the loudest, most roused stretch of the story. Whether it is too much for bedtime the tool cannot say.

## Sample 3: Persephone, 7:35 to 8:19 (the ending)

- 13 to 17 s, "For the earth needs its rest": a true whisper (4% voiced).
- 17 s, "Under the snow": full voice returns, 9.9 dB louder. The whole close was meant to be whispered. **I predict this is the most jarring moment in any of the five samples.** High confidence.
- 17 to 36 s: [slowly] was asked for, and the pace does not drop. I predict it does not feel slow enough for a last paragraph. Medium.
- 37 to 38 s: 1.8 s of silence. I predict it reads as a deliberate pause, not a glitch. Medium-high.
- 38 s to the end: the last two lines are in ordinary voice. I predict the ending feels less hushed than you would want. Medium.

## Sample 4: Echo, 2:22 to 3:08 (the echoes)

- 14.6 s "Here!" and 22.4 s "Come!": the woman's one-word answers measure 4 to 7 dB louder than the man's lines around them. **I predict the echoes sound too loud and too near**: a second person calling out, not an echo. Medium-high.
- 13 s "Is anyone here?" and 34 s "Then let us meet": the man lifts his pitch about 8 semitones for Narcissus's speech. I predict you hear a character voice and that it is fine. Medium.
- Gaps before each echo are 0.4 to 0.7 s. I do not know whether that feels like an echo's delay, too slow, or too quick. **Your call.**
- 31 s "Hide from me?": matches the man's loudness, and is the only echo I predict sits well.
- Whether the two voices sound as if they are in the same room: the tool cannot say. Loudness over the whole story is within 1 dB between them.

## Sample 5: Baucis, 2:02 to 2:46 (the hearth)

- The name. At 7 s the man says it; at 19 s and 37 s the woman does. Two speech models wrote the man's as "Baucus" and the woman's as "Borsys". **I predict you hear two different pronunciations: his with a hard c (BAW-kis), hers with a soft c (BAW-sis).** Medium confidence; name hearing is the tool's weakest measure.
- 18 to 19 s: the voice changes from man to woman across a scene break, 0.9 s apart, loudness within 1.5 dB. I predict the handover feels smooth.
- 19 s onward ([softly]): not measurably softer than her ordinary reading. I predict you would not call it softer.
- Pace: she reads at about 180 words a minute against his 169. I predict she feels slightly brisk for this scene. Low-medium.

## What I cannot predict at all

Whether either voice is pleasant, whether the two belong together, whether sad sounds sad, and whether any of this would keep someone winding down.

## What the owner heard

- Abrupt volume shifts stood out most, above all in the man's sections where a whisper is followed by a sudden jump. This confirms the predictions for sample 1 at 17 s and the same pattern in sample 3.
- The octave drop in sample 2 at 20 s ("But Theseus did not run") was a nice dramatic reading, not a lurch.
- Nothing was said about the echoes' loudness, the name Baucis, pace, or the joins. Those predictions are untested, not confirmed.

## What changed because of it

- `narration.py build` now levels sentences (see `scripts/README.md`, "Levelling"). The 7.3 dB and 9.9 dB jumps measure about 3.5 and 4.5 dB afterwards, and no story has a sentence-to-sentence loudness jump of 5 dB or more. The five stories now sit within 0.7 dB of each other.
- `listen.py` reports pitch jumps between sentences as minor notes, not faults.
- Not changed: the voice still returns from whisper to ordinary voice in those places. Only the loudness of the return is eased.
