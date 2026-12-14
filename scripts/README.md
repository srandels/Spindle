# Developer tools

Nothing here ships in the app.

## export_motifs.py

Writes the border and ornament charts in `LoomKit/Sources/LoomKit/Resources/Motifs/` from the drawings in `docs/superpowers/mockups/`.

## narration.py

Makes the recorded narration the app bundles: one audio file and one timings file for each story, in `Ted/Resources/Narration/`. The timings say when each word is spoken, which is how the loom keeps pace with the voice.

The speech itself comes from ElevenLabs. It was generated through the ElevenLabs connector in a Claude session, which reports the time of every word along with the audio, so no API key is kept in this repository or needed by these tools.

1. Split the story into parts short enough to generate in one go. Parts break only between scenes.

   ```sh
   python3 scripts/narration.py parts theseus
   ```

   This writes `scratch/narration/theseus/part-01.txt` and so on.

2. Generate speech for each part with the voice and model below. Save the audio beside its text as `part-01.mp3` and the word times as `part-01.words.json`: a JSON list of `{"text", "start", "end"}` with times in seconds.

3. Join the parts and write the bundle files.

   ```sh
   python3 scripts/narration.py build theseus
   ```

   It stops with a message if the speech does not match the story's words, which means a part should be generated again.

### Directions for the voice

A story can tell the narrator how to speak: `[[voice: softly]]`, `[[voice: whispers]]`, `[[voice: long pause]]`. The parts step turns each into an audio tag in single square brackets before its word, which the `eleven_v4` model performs rather than reads. A direction holds until the next one. They are never shown, never woven, and are left out when the device's own voice reads the story.

### Spending

Speech costs ElevenLabs credits from the owner's monthly plan. The rule for this project while it is a prototype: stay inside the plan, never into overage. Check the remaining credits before a batch, price it first, make one take of each part, and never generate a part twice to "retry". A whole story is about 7,500 characters; all three were priced at roughly 11,000 credits.

If a story's prose changes, its narration must be made again: the timings are one entry for each word.

`scratch/` is not committed. Needs `ffmpeg` and a Swift toolchain.

### Voice

Not chosen yet. Five samples were made with the model `eleven_v4`:

| Voice | Id |
|---|---|
| Christopher, British man, gentle | `G17SuINrv2H9FC6nvetn` |
| Theo Silk, British man, deep and slow | `UmQN7jS1Ee8B1czsUtQh` |
| Emma Taylor, British woman, soft | `S9EGwlCtMF7VXtENq79v` |
| Hope, American woman, soothing | `iCrDUkL56s3C8sCRl7wb` |
| Rowan, British man, soft-spoken | `kLhAstPcnnPxqzk6gS5i` |
