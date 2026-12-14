# Developer tools

Nothing here ships in the app.

## export_motifs.py

Writes the border and ornament charts in `LoomKit/Sources/LoomKit/Resources/Motifs/` from the drawings in `docs/superpowers/mockups/`.

## narration.py

Makes the recorded narration the app bundles: one audio file and one timings file for each story, in `Ted/Resources/Narration/`. The timings say when each word is spoken, which is how the loom keeps pace with the voice.

The speech itself comes from ElevenLabs. It was generated through the ElevenLabs connector in a Claude session, so no API key is kept in this repository or needed by these tools. The time of each word is worked out afterwards on the developer's machine.

1. Split the story into parts short enough to generate in one go. A part is one voice: it ends where the narrator changes, and otherwise only between scenes.

   ```sh
   python3 scripts/narration.py parts theseus
   ```

   This writes `scratch/narration/theseus/part-01.txt` and so on, and `parts.json`, which says which narrator speaks each part.

2. Generate speech for each part with its narrator's voice and the model below, one take, and save the audio beside its text as `part-01.mp3`.

3. Find when each word is spoken. This listens to the audio with a small speech model that runs locally and costs nothing (`pip install faster-whisper`; the model downloads once).

   ```sh
   python3 scripts/align.py scratch/narration/theseus/part-*.mp3
   ```

   It writes `part-01.words.json` beside each: a JSON list of `{"text", "start", "end"}` with times in seconds.

4. Join the parts and write the bundle files.

   ```sh
   python3 scripts/narration.py build theseus
   ```

   It stops with a message if fewer than 97 in 100 of a part's words were found. That has so far meant the local model skipped a sentence, not that the voice did: listen to the part, and if the words are there, run the model again over just that stretch of audio before paying for a new take.

### Directions for the voice

A story can tell the narrator how to speak: `[[voice: softly]]`, `[[voice: whispers]]`, `[[voice: long pause]]`. The parts step turns each into an audio tag in single square brackets before its word, which the `eleven_v4` model performs rather than reads. A direction holds until the next one. They are never shown, never woven, and are left out when the device's own voice reads the story.

### Spending

Speech costs ElevenLabs credits from the owner's monthly plan. The rule for this project while it is a prototype: stay inside the plan, never into overage. Check the remaining credits before a batch, price it first, make one take of each part, and never generate a part twice to "retry". A whole story is about 7,500 characters and costs about half a credit a character: the three stories together cost 11,086 credits, one take each.

If a story's prose changes, its narration must be made again: the timings are one entry for each word.

`scratch/` is not committed. Needs `ffmpeg` and a Swift toolchain.

### Voices

Two narrators, model `eleven_v4`, chosen by the owner from samples:

| Narrator | Library voice | Id | Tells |
|---|---|---|---|
| `man` | Theo Silk, British, deep and slow | `UmQN7jS1Ee8B1czsUtQh` | Theseus; half of Baucis and Philemon and of Echo and Narcissus |
| `woman` | Emily, British, calm and soft | `Pq1mYZe3vRvysasMNyaJ` | Persephone, Arachne; the other half of the two-voice stories |

A story says who begins with `narrator: man` in its header and marks each change with `[[narrator: woman]]`. A direction for the voice does not carry across a change, so each stretch begins with its own. When the voice changes inside a scene the join gets a shorter silence (0.3 s) than between scenes (0.6 s).

The app does not name its narrators. If it ever does, they get names of our own, not the library's.
