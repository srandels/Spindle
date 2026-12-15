# Developer tools

Nothing here ships in the app.

## check

Runs what a contribution must pass, the same way CI does. It takes one argument:

| | Runs | Needs |
|---|---|---|
| `scripts/check content` | the tests of `Packs/`: every story, figure, hidden detail and recording | Swift, on Linux or a Mac |
| `scripts/check engine` | the tests of `LoomKit/`, then `content` | the same |
| `scripts/check app` | `engine`, then the app's build and tests | a Mac with Xcode and xcodegen. On Linux it stops after `engine` and says so |
| `scripts/check all` | `engine`, the tests of the tools here, then the app | the same |

The app is tested on the newest iPhone simulator installed. To use another, give its id: `SIMULATOR=<id> scripts/check app`.

It ends with the commit it checked and `OK:`, to paste into the pull request.

## app-touched

`scripts/app-touched` reads the names of changed files and says whether the app must be tested on a Mac because of them. CI asks it. `docs/workflow.md` says what the rule is and why.

## coverage

`scripts/coverage` runs the tests of both packages and prints how much of `LoomKit/Sources/LoomKit` and `Packs/*/Sources` they reach, in percent of lines. The files that fall short are listed on standard error. With `--check` it also fails if the number is more than 0.2 below `Packs/coverage-floor.txt`. CI runs it that way.

## guard-main

`scripts/guard-main` makes GitHub guard `main` the way `.github/ruleset-main.json` says. It needs `gh`, signed in as someone who administers the repository. When it runs, and by whom, is in `docs/workflow.md`.

## render-changed

`scripts/render-changed origin/main pictures` draws each story changed since `origin/main`, hanging and as a frieze, and the whole cast of any tradition whose figures or charts changed. CI attaches the same pictures to every pull request that has any.

## export_motifs.py

Writes the border and ornament charts in `Packs/Greek/Motifs/` from the drawings in `docs/superpowers/mockups/`.

## icon.py

Weaves the app icon from the cloth's four thread colours: `python3 scripts/icon.py spindle Spindle/Assets.xcassets/AppIcon.appiconset/icon.png`. The designs are `owl`, `spindle` and `loom`.

## narration.py

`--pack <id>` after any command below names a tradition other than the Greek one.

Makes the recorded narration the app bundles: one audio file and one timings file for each story, in its tradition's `Narration/` folder, such as `Packs/Greek/Narration/`. The timings say when each word is spoken, which is how the loom keeps pace with the voice.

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

   The local model spells names its own way (it wrote "Arian" for Arion) and joins or splits some words ("sundown", "anymore"). In a short part that alone can fall under the mark below: correct the spelling in `part-NN.words.json` and build again.

   It stops with a message if fewer than 97 in 100 of a part's words were found. That has so far meant the local model skipped a sentence, not that the voice did: listen to the part, and if the words are there, run the model again over just that stretch of audio before paying for a new take.

### Recording your own voice

Read the whole story aloud in one recording, word for word as it is written, without the marks in square brackets. Any format `ffmpeg` reads will do. Then:

```sh
python3 scripts/narration.py single theseus my-reading.wav --pack greek
```

It finds when each word is spoken, evens out the loudness as described below, and writes `<id>.m4a` and `<id>.timings.json` into the tradition's `Narration/` folder. Last, it prints the start of a `<id>.credits.json` for you to fill in and save beside them: who speaks, and the licence. Run `scripts/check content` to see that all three are right.

If the story has a recording already it stops, unless you add `--replace`. It calls no service and costs nothing. It needs `ffmpeg`, a Swift toolchain, and `pip install numpy scipy faster-whisper`; the speech model downloads once.

### Levelling

The voice sometimes whispers a sentence and returns at full strength in the next, 7 to 10 dB louder. The owner heard that as a jolt, so `build` evens it out: each voice's ordinary sentence is brought to -24 LUFS, quiet sentences keep a third of their drop below 2 dB, loud ones half of their lift above 3 dB, and no sentence rises more than 4 dB above the one before. A whisper stays a whisper and a dramatic passage keeps its lift. A single syllable that would go over -1 dBFS is held under it for a few hundredths of a second; the rest of the story keeps its level (before, one such peak made the whole of Psyche 2 dB quieter than the other stories). `--as-recorded` turns this off. It needs numpy and scipy. Tests: `python3 -m unittest scripts/test_narration.py`.

### Directions for the voice

A story can tell the narrator how to speak: `[[voice: softly]]`, `[[voice: whispers]]`, `[[voice: long pause]]`. The parts step turns each into an audio tag in single square brackets before its word, which the `eleven_v4` model performs rather than reads. A direction holds until the next one. They are never shown, never woven, and are left out when the device's own voice reads the story.

### Spending

Speech costs ElevenLabs credits from the owner's monthly plan. The rule for this project while it is a prototype: stay inside the plan, never into overage. Check the remaining credits before a batch, price it first, make one take of each part, and never generate a part twice to "retry". A whole story is about 7,500 characters and costs about half a credit a character: the first three stories together cost 11,086 credits, one take each, and the two short stories and the long one 9,856. The two Orpheus stories cost 4,710.

If a story's prose changes, its narration must be made again: the timings are one entry for each word.

`scratch/` is not committed. Needs `ffmpeg` and a Swift toolchain.

### Voices

Two narrators, model `eleven_v4`, chosen by the owner from samples:

| Narrator | Library voice | Id | Tells |
|---|---|---|---|
| `man` | Theo Silk, British, deep and slow | `UmQN7jS1Ee8B1czsUtQh` | Theseus; half of Baucis and Philemon and of Echo and Narcissus |
| `woman` | Emily, British, calm and soft | `Pq1mYZe3vRvysasMNyaJ` | Persephone, Arachne; the other half of the two-voice stories |

Each tradition has narrators of its own, chosen by the owner from samples. A narrator's word (`man`, `woman`) belongs to its pack, so the same word names a different voice in each.

| Pack | Narrator | Library voice | Id | Tells |
|---|---|---|---|---|
| `japanese` | `woman` | Satsuki, a Japanese speaker, warm and clear | `PMywtDIkmVxlM8xUM9s8` | Momotaro, Tanabata (4,867 credits for both); Kaguya, Urashima Taro, the sparrow, the mirror (16,626) |
| `japanese` | `man` | Kei, "Calm, Raspy and Youthful", a Japanese speaker | `qjx83Y0UcERgVPICvVpl` | Kintaro, the withered trees, the fish hook, the jellyfish (15,152; he costs about 0.57 credits a character, the others 0.5) |
| `norse` | `man` | Hansi, a Swedish speaker, kind and old | `RcEmXcISaHUgHOU4uNTz` | Sif, Idun (4,868 credits for both); the wall, Utgard, Fenrir, Mimir's well (15,835) |
| `norse` | `woman` | Carin, a Swedish speaker, warm and calm | `xnnGq1Fv5g07CTeUvRNQ` | Thor's fishing, the stolen hammer, Skadi, the mead (12,470, and 1,027 to record the last part of the mead again) |

A story says who begins with `narrator: man` in its header and marks each change with `[[narrator: woman]]`. A direction for the voice does not carry across a change, so each stretch begins with its own. When the voice changes inside a scene the join gets a shorter silence (0.3 s) than between scenes (0.6 s).

Carin's takes carry a low rumble, about 45 to 75 Hz, that the owner heard as a hum. Cut everything below 100 Hz before building: a sixth-order Butterworth high-pass run forwards and then backwards (`scipy.signal.sosfiltfilt`), so no word moves in time. Save the result beside each part as `part-NN.wav`, which `build` takes before the `.mp3`.

The app does not name its narrators. If it ever does, they get names of our own, not the library's.

## listen.py

Tells someone who cannot hear the narration what is in it. It measures the finished audio and writes a report with pictures; it does not judge whether the telling is good.

```sh
pip install -r scripts/requirements-listen.txt
python3 scripts/listen.py theseus
```

It reads `Packs/Greek/Narration/theseus.m4a` and its timings, and the part texts and word files in `scratch/narration/theseus/`. It writes `scratch/listening/theseus/report.md` and prints a short summary. A story takes about a minute on a laptop; the first run downloads a 1.6 GB speech model. It spends nothing and calls no service.

| Option | What it does |
|---|---|
| `--pack ID` | The tradition the story is in. Default `greek`. |
| `--no-second-pass` | Skips the larger speech model. Faster, but every mistake of the aligner then looks like a slip of the voice. |
| `--second-model NAME` | Which faster-whisper model checks the disputed words. Default `turbo`. |
| `--opinions` | Adds two small open models (below). About a minute more; needs `torch` and `transformers`. |

### What the report holds

1. **Words.** The aligner's transcript against the text sent to the voice. Spelling (grey, gray) and sound-alikes (quay, key) are set aside. Each remaining difference is listened to again by a second, larger model that is shown only the audio. If the second model hears the story's words, the first model was wrong and the voice was right. If both miss the word, it is listed as a place to listen to. Names are listed with every spelling the model gave them.
2. **Directions.** For each stretch under a direction: pace (words a minute with pauses; syllables a second without), median pitch and pitch range, loudness, how much of the speaking time is voiced, harmonics-to-noise ratio, cepstral peak, spectral tilt, and pauses. Each direction is then called performed, partly, not heard or opposite, by comparing its stretch with all the stretches not under that direction. `[whispers]` is judged sentence by sentence, because the voice tends to whisper one sentence and then forget. `[long pause]` and `[exhales]` are judged by the silence or breath found at that moment. `[warmly]` has no agreed measure and is only reported.
3. **Faults.** Clipping, silence cut into a voiced sound, long silences nobody asked for, loudness or pitch jumps from one sentence to the next, voiced sound more than an octave from the voice's centre, sound the aligner gave to no word, repeated phrases, and words the aligner had to stretch.
4. **Joins.** The last and first ten seconds on each side of every join between parts: the step in loudness, pitch, pace and tone, and the length of the silence.
5. **Pictures.** `overview.png` for the whole story and `part-NN.png` for each part (directions, waveform, loudness, pitch, pace, silences); `directions.png` (every stretch against the story); `join-N.png`; and a close-up for each fault and each moment, with the words, the spectrum and the pitch.

### Stories told by two voices

The tool reads `parts.json` to learn which voice speaks each part. Each voice's pitch is searched for in its own range, and a stretch under a direction is judged against the same voice's other stretches, never the other voice's. At a join where the voice changes, only the silence and the loudness are compared. A "Part by part" table shows whether each voice stays itself across its separate takes, and names any part 3 dB or 3 semitones from that voice's usual.

It also caught a fault in the build: `narration.py` once added up each part's stated length, which for an mp3 is a few hundredths of a second longer than its sound, so word times ran late by 0.7 s at the end of a twenty-part story. The build now counts decoded sound and stops if the finished file and the sum disagree.

### How far to trust each measure

| Measure | Trust | Why |
|---|---|---|
| Loudness, clipping, silences | High | Plain arithmetic on the samples. Loudness follows the broadcast standard (BS.1770) and matches `pyloudnorm` to 0.1 dB. |
| Pace | High for a stretch, lower for one sentence | Word times come from the aligner and are good to about a tenth of a second. Syllables are counted from spelling. |
| Voiced share, and so whisper or not | High | A true whisper has almost no voiced frames (under 15%); ordinary speech here has 45 to 60%. |
| Median pitch | High for the woman, fair for the man | The man's voice creaks at the ends of phrases and the tracker then halves or loses the pitch. |
| Pitch range | Fair | Wide for the same reason. Compare stretches of one story with each other; do not compare the two voices. |
| Harmonics-to-noise, cepstral peak, tilt | Fair | They move the right way for a true whisper. For `[softly]` they barely move, and that may be the voice or the measure. |
| Words | High that a listed slip needs a listen; fair that an unlisted word is right | Speech models tidy what they hear. A slurred word that two models both guess correctly from context will not be listed. |
| Names | Low | A steady spelling shows the name is said the same way each time. It cannot show that way is correct. |
| Verdicts (performed, partly, not heard) | A summary of the numbers beside them, no more | The thresholds are rough guesses at what a listener would notice: 1.5 dB, 7% of pace, one semitone. |

What it cannot tell at all: whether the reading is pleasant, moving, well-judged or right for a child at bedtime; whether a name is pronounced correctly; whether a pause feels natural. Those need ears.

### Second opinions (`--opinions`)

Several small open models were tried on the three stories. Two gave steady answers that the plain measures do not, and are kept:

- **`audeering/wav2vec2-large-robust-12-ft-emotion-msp-dim`** scores each stretch from 0 to 1 for how roused, how commanding and how pleasant the voice sounds. Roused and commanding are steady (they move by about 0.05 between ten-second pieces of one stretch) and separate the directions well: in Theseus, `[softly]` 0.18, `[warmly]` 0.31, `[dramatically]` 0.70. Pleasant is weaker (it moves by about 0.1 within a stretch) and should be read only when the gap is large. Its licence allows research use only, which is what this is; never ship it.
- **`bookbot/wav2vec2-ljspeech-gruut`** writes the sounds it hears under each name in phonetic letters. It is noisy on single sounds, so read it across all the times a name is said, not one at a time.

Tried and dropped:

| Model | Why dropped |
|---|---|
| emotion2vec+ base (through `funasr`) | Gives one label with a score of 1.00 for nearly everything, mostly "neutral", and flips between halves of the same stretch. It did find the sad and happy stretches, but the model above says the same with a number. Pulls in about forty packages. |
| `superb/wav2vec2-base-superb-er` | Calls every stretch "happy". |
| CLAP (`laion/clap-htsat-unfused`), prompts like "a calm bedtime narration" | Only "a person whispering" moved with the audio, and the voiced share already shows that more exactly. "Dramatic", "sad", "warm" and "soft" did not move. |
| TorchAudio SQUIM | Its quality guess rose and fell with how loudly the narrator spoke, not with any damage. |
| DNSMOS (through `speechmos`) | One score sat at 4.0 to 4.3 everywhere; the other wandered by half a point between halves of one stretch for no reason found. Both are built to hear noise and echo, and there is none. |
| UTMOS, NISQA | Would not install here (their weights are fetched from GitHub, which this machine could not reach). Not tested. |

A hosted model that takes audio in (Gemini, GPT-4o audio) would add the things this cannot: whether a name is said correctly, whether a stretch sounds sad or merely quiet, whether a pause feels natural, and a plain description of the voice. It costs money, sends the audio to a service, and gives a different answer each time, so use it for a second opinion on the places this report flags, not as a replacement.
