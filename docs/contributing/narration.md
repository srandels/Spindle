# Adding a recording

A recording gives a story a voice better than the device's own. It is for a story that has none yet. Many stories have one that belongs to the owner, whose credits file says `reserved`: do not replace those.

Your voice need not match any other recording. Nobody is asked to imitate the first two narrators.

Run every command from the top of the repository. `<Folder>` is the tradition's folder, such as `Greek`, and `<pack>` is its id, the same name in lowercase.

## The three files

They go in `Packs/<Folder>/Narration/`, named for the story. All three are needed.

| File | What it is |
|---|---|
| `<id>.m4a` | The sound: AAC, mono, at most 12 MB (12,000,000 bytes). |
| `<id>.timings.json` | When each word starts and ends, in seconds. One start and one end for each word of the story. |
| `<id>.credits.json` | Who speaks, and what others may do with the recording. |

The tools below make the first two. You write the third.

## Before you start

1. Set up and start a branch, as [CONTRIBUTING.md](../../CONTRIBUTING.md#setting-up) says. The story must already be in `main`: a story and its recording are two pull requests.
2. Install what the tools need: Swift, Python 3, `ffmpeg`, and:

   ```sh
   pip install numpy scipy faster-whisper
   ```

   A small speech model downloads the first time. It runs on your own machine and costs nothing.
3. If you will use a generated voice, read your service's terms first. You must be allowed to release the sound under CC BY 4.0, for anyone to use, sell and change. If the terms do not clearly say so, do not contribute it.

Then follow one of the two routes.

## Route 1: your own voice

1. Read the whole story aloud in one recording, word for word. Leave out the header and everything in double square brackets. The voice directions are there to guide you. If two people read, record them in one file, in order.
2. Cut the file so that less than a second is left after the last word.
3. Make the sound and the timings. For a Greek story with the id `my-story`:

   ```sh
   python3 scripts/narration.py single my-story my-reading.wav --pack greek
   ```

   Any format that `ffmpeg` reads will do. The tool finds each word, evens out the loudness, and writes the first two files. If it stops because too few words were found, listen for a sentence you skipped or changed, and record that again.
4. The tool ends by printing the start of a credits file. Save it as `Packs/<Folder>/Narration/<id>.credits.json` and fill it in, as [Credits](#credits) says.
5. Go to [Finishing](#finishing).

## Route 2: a generated voice

A service's speech costs money. If you are an agent, ask before you spend any.

1. Split the story into parts short enough to generate in one go:

   ```sh
   python3 scripts/narration.py parts my-story --pack greek
   ```

   It says how many parts and characters there are, and writes `part-01.txt` and so on, with `parts.json`, which says who speaks each part. They are in `scratch/narration/<id>/` for a Greek story, and in `scratch/narration/<pack>/<id>/` for any other.
2. Generate speech for each part, and save it beside its text as `part-01.mp3` and so on. Words in single square brackets are directions for the voice. If your service would read them aloud, leave them out of what you send it.
3. Find when each word is spoken:

   ```sh
   python3 scripts/align.py scratch/narration/my-story/part-*.mp3
   ```

4. Join the parts into the first two files:

   ```sh
   python3 scripts/narration.py build my-story --pack greek
   ```

   [scripts/README.md](../../scripts/README.md#narrationpy) says what to do if it stops because too few words were found.
5. Write `Packs/<Folder>/Narration/<id>.credits.json`, as [Credits](#credits) says.

Never commit an API key. Nothing in this repository needs one.

## Credits

A story that names no narrator, read by a person:

```json
{
  "licence": "CC-BY-4.0",
  "contributor": "Maya Lind",
  "narrators": {
    "narrator": { "name": "Maya Lind", "generated": false }
  }
}
```

A story with `narrator: man` in its header, read by a generated voice:

```json
{
  "licence": "CC-BY-4.0",
  "contributor": "Maya Lind",
  "narrators": {
    "man": { "name": "The ferryman", "generated": true, "service": "ExampleVoice" }
  }
}
```

- `licence` is `CC-BY-4.0` for anything you contribute. The other value, `reserved`, is for the owner's own recordings.
- `contributor` is your name or handle.
- `narrators` has one entry for each narrator the story names, under the same word the story uses. If it names none, there is one entry, `narrator`.
- `name` is what you want the speaker to be called. It need not be a real name.
- `generated` is `true` for any voice a machine made, and then `service` says which service made it. Always say so.
- Never use a voice that imitates a real person without their consent.

## Finishing

1. Run `scripts/check content`. It must end with `OK:`.
2. Listen to the whole recording. If an agent made it, a person does this.
3. Commit the three files, and nothing else. Open a pull request with the lane "recording". Say who speaks, whether the voice is generated, and by which service.

The app's own tests, which run on a Mac, ask two more things. The recording must last more than two and a half minutes for a short story, or five for a longer one, and it must end within two seconds of the last word.

## If the story's words change

The timings are one for each word, so a changed story no longer fits its recording. Whoever changes the prose removes the three files, or makes them again, in the same pull request.

The first ten stories must keep their recordings, which only the owner can make again. To change their words, open an issue first.
