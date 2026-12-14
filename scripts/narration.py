#!/usr/bin/env python3
"""Turns generated speech into the narration files the app bundles.

Two steps, with the speech generated in between (see scripts/README.md):

  python3 scripts/narration.py parts theseus
      writes scratch/narration/theseus/part-NN.txt, the text to have spoken

  python3 scripts/narration.py build theseus
      reads part-NN.mp3 and part-NN.words.json from the same folder and
      writes Packs/Greek/Narration/theseus.m4a and theseus.timings.json

Or, with one recording of the whole story in your own voice:

  python3 scripts/narration.py single theseus my-reading.wav

Every step takes --pack <id> for a story of another tradition.

A words file is a JSON list of {"text", "start", "end"} in seconds, one entry
for each spoken word, as the speech service reports them.
"""
import argparse
import difflib
import json
import math
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRATCH = ROOT / "scratch" / "narration"
DEFAULT_PACK = "greek"


def out_dir(pack):
    """Where a pack's recordings are kept: Narration/ in the folder of its name under Packs/."""
    if not re.fullmatch(r"[a-z0-9-]+", pack):
        sys.exit(f"'{pack}' cannot be a pack: an id is lowercase letters, digits and hyphens.")
    packs = ROOT / "Packs"
    found = sorted(f.name for f in packs.iterdir() if f.is_dir() and f.name.lower() == pack) if packs.is_dir() else []
    return packs / (found[0] if found else pack[0].upper() + pack[1:]) / "Narration"


def work_dir(pack, story_id):
    """Where a telling is worked on. The Greek stories' takes were here before there were packs."""
    return SCRATCH / story_id if pack == DEFAULT_PACK else SCRATCH / pack / story_id


def story(pack, story_id):
    """The story as the app reads it: words, text and scenes."""
    target = work_dir(pack, story_id) / "story.json"
    target.parent.mkdir(parents=True, exist_ok=True)
    try:
        subprocess.run(["swift", "run", "--package-path", str(ROOT / "Packs"), "loom-preview",
                        "--pack", pack, "words", story_id, str(target)], check=True, stdout=subprocess.DEVNULL)
    except subprocess.CalledProcessError:
        sys.exit(f"Could not read the story {story_id} of the pack {pack}: the lines above say why.")
    return json.loads(target.read_text())


def directed(data, first, count):
    """Words first..first+count, each narrator direction in brackets before its word."""
    out = []
    for index in range(first, first + count):
        out += [f"[{d}]" for d in data.get("voiceDirections", {}).get(str(index), [])]
        out.append(data["words"][index])
    return out


def split_parts(data, max_chars):
    """The story cut into parts: one voice each, no longer than max_chars.

    A part ends where the narrator changes, and otherwise only between scenes.
    Each part is (narrator, words, ends_scene).
    """
    changes = {int(k): v for k, v in data.get("narrators", {}).items()}
    narrator = changes.get(0, "narrator")
    parts, current, voice = [], [], narrator
    for scene in data["scenes"]:
        first, count = scene["firstWord"], scene["wordCount"]
        cuts = sorted(i for i in changes if first < i < first + count)
        spans = list(zip([first] + cuts, cuts + [first + count]))
        for n, (lo, hi) in enumerate(spans):
            narrator = changes.get(lo, narrator)
            words = directed(data, lo, hi - lo)
            starts_scene = n == 0
            too_long = len(" ".join(current + words)) > max_chars
            if current and (narrator != voice or (starts_scene and too_long)):
                parts.append((voice, current, starts_scene))
                current = []
            voice = narrator
            current = current + words
    if current:
        parts.append((voice, current, True))
    return parts


def normal(word):
    return re.sub(r"[^a-z0-9]", "", word.lower())


def align(story_words, spoken):
    """A start and end for every story word, from the spoken words' times.

    Usually the two lists match one for one. Where the voice merged, split or
    dropped a word, the times of its neighbours are shared out evenly.
    """
    starts = [None] * len(story_words)
    ends = [None] * len(story_words)
    matcher = difflib.SequenceMatcher(a=[normal(w) for w in story_words], b=[normal(w["text"]) for w in spoken], autojunk=False)
    for tag, a0, a1, b0, b1 in matcher.get_opcodes():
        if tag == "equal":
            for k in range(a1 - a0):
                starts[a0 + k] = spoken[b0 + k]["start"]
                ends[a0 + k] = spoken[b0 + k]["end"]
        elif a1 > a0 and b1 > b0:
            begin, finish = spoken[b0]["start"], spoken[b1 - 1]["end"]
            step = (finish - begin) / (a1 - a0)
            for k in range(a1 - a0):
                starts[a0 + k] = begin + step * k
                ends[a0 + k] = begin + step * (k + 1)
    # Words the voice never said take a sliver of time between their neighbours.
    i = 0
    while i < len(starts):
        if starts[i] is None:
            j = i
            while j < len(starts) and starts[j] is None:
                j += 1
            before = ends[i - 1] if i > 0 else 0.0
            after = starts[j] if j < len(starts) else before
            step = (after - before) / (j - i)
            for k in range(i, j):
                starts[k] = before + step * (k - i)
                ends[k] = before + step * (k - i + 1)
            i = j
        else:
            i += 1
    # Times never run backwards.
    for k in range(1, len(starts)):
        starts[k] = max(starts[k], starts[k - 1])
        ends[k] = max(ends[k], starts[k])
    matched = sum(size for _, _, size in matcher.get_matching_blocks())
    return starts, ends, matched


def duration(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         check=True, capture_output=True, text=True)
    return float(out.stdout.strip())


RATE = 44100
LEVEL = -24.0        # where each voice's ordinary sentence sits, LUFS
QUIET_KNEE, QUIET_RATIO = -2.0, 3.0     # under the knee, a sentence keeps a third of its drop
LOUD_KNEE, LOUD_RATIO = 3.0, 2.0        # over it, half of its lift
MAX_STEP = 4.0       # the most one sentence may rise above the one before, dB
MAX_GAIN = 6.0


def hold_peaks(track, rate, ceiling):
    """The track with any moment louder than ceiling eased under it, and everything else as it was.

    One shouted syllable should not make a whole story quieter: the gain dips for a few
    hundredths of a second round the peak and nowhere else.
    """
    import numpy as np
    from scipy.ndimage import minimum_filter1d, uniform_filter1d
    size = np.abs(track)
    if not len(track) or float(size.max()) <= ceiling:
        return track
    need = np.minimum(1.0, ceiling / np.maximum(size, 1e-9))
    reach = max(3, int(rate * 0.02)) | 1
    gain = uniform_filter1d(minimum_filter1d(need, 2 * reach + 1, mode="nearest"), reach, mode="nearest")
    return (track * np.minimum(gain, need)).astype(track.dtype)


def settle(levels, usual):
    """The gain, in dB, to give each sentence so that none leaps out.

    The voice sometimes whispers a sentence and comes back at full strength in
    the next, 7 to 10 dB louder, which a listener hears as a jolt. Quiet
    sentences are lifted towards the voice's usual level, loud ones are eased a
    little, and what is left of a sudden rise is shared between the two sentences.
    """
    shaped = []
    for level in levels:
        d = level - usual
        if not math.isfinite(d):
            shaped.append(None)
        elif d < QUIET_KNEE:
            shaped.append(QUIET_KNEE + (d - QUIET_KNEE) / QUIET_RATIO)
        elif d > LOUD_KNEE:
            shaped.append(LOUD_KNEE + (d - LOUD_KNEE) / LOUD_RATIO)
        else:
            shaped.append(d)
    last = None
    for i, d in enumerate(shaped):
        if d is None:
            continue
        if last is not None and d - shaped[last] > MAX_STEP:
            over = d - shaped[last] - MAX_STEP
            shaped[last] += over / 2
            shaped[i] -= over / 2
        last = i
    return [0.0 if d is None else round(max(-MAX_GAIN, min(MAX_GAIN, d - (level - usual))), 3) + 0.0
            for d, level in zip(shaped, levels)]


def decoded(path):
    """A file's sound as samples. (A container's stated duration counts padding the
    decoder throws away, a few hundredths of a second for each mp3, so lengths are
    always taken from here.)"""
    import numpy as np
    out = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-af", f"aresample={RATE}", "-ac", "1", "-f", "f32le", "-"],
                         check=True, capture_output=True)
    return np.frombuffer(out.stdout, dtype=np.float32).astype(np.float64)


def loudness(weighted, a, b):
    """Gated loudness of seconds a..b of a K-weighted signal, LUFS."""
    import numpy as np
    x = weighted[int(a * RATE):int(b * RATE)]
    block = int(0.1 * RATE)
    if len(x) < block:
        return float("-inf")
    power = np.array([np.mean(x[i:i + block] ** 2) for i in range(0, len(x) - block + 1, block // 2)])
    power = power[power > 10 ** (-7.0)]
    if not len(power):
        return float("-inf")
    power = power[power > np.mean(power) / 10]
    return -0.691 + 10 * math.log10(np.mean(power))


def cmd_parts(args):
    data = story(args.pack, args.story)
    folder = work_dir(args.pack, args.story)
    for old in folder.glob("part-*.txt"):
        old.unlink()
    parts = split_parts(data, args.max_chars)
    manifest = []
    for n, (voice, words, ends_scene) in enumerate(parts, 1):
        name = f"part-{n:02d}"
        (folder / f"{name}.txt").write_text(" ".join(words) + "\n")
        manifest.append({"part": name, "narrator": voice, "endsScene": ends_scene})
        print(f"{name}.txt: {voice}, {len(' '.join(words))} characters")
    (folder / "parts.json").write_text(json.dumps(manifest, indent=1) + "\n")
    print(f"{sum(len(' '.join(w)) for _, w, _ in parts)} characters in {len(parts)} parts")


def cmd_build(args):
    assemble(story(args.pack, args.story), work_dir(args.pack, args.story), args)


def to_wav(source, target):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(source), "-ac", "1", "-ar", str(RATE), str(target)], check=True)


def hear(audio):
    """Finds when each word is spoken, with align.py, and writes it beside the audio."""
    subprocess.run([sys.executable, str(ROOT / "scripts" / "align.py"), str(audio)], check=True)


def credits_skeleton(data):
    """What a person fills in and saves as <id>.credits.json beside their recording."""
    narrators = list(dict.fromkeys(data.get("narrators", {}).values())) or ["narrator"]
    return {"licence": "CC-BY-4.0", "contributor": "YOUR NAME",
            "narrators": {n: {"name": "WHO SPEAKS", "generated": False} for n in narrators}}


def cmd_single(args):
    source = pathlib.Path(args.audio)
    if not source.is_file():
        sys.exit(f"There is no file {source}.")
    out = out_dir(args.pack)
    if (out / f"{args.story}.m4a").exists() and not args.replace:
        sys.exit(f"{args.story} already has a recording in {out}. Add --replace to write over it.")
    data = story(args.pack, args.story)
    folder = work_dir(args.pack, args.story) / "single"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "part-01.txt").write_text(" ".join(data["words"]) + "\n")
    (folder / "parts.json").write_text(json.dumps([{"part": "part-01", "narrator": "narrator", "endsScene": True}]) + "\n")
    to_wav(source, folder / "part-01.wav")
    hear(folder / "part-01.wav")
    assemble(data, folder, args)
    print(f"\nNow say whose it is. Fill this in and save it as {out / args.story}.credits.json:\n")
    print(json.dumps(credits_skeleton(data), indent=2))
    print("\nIf a service made the voice, set generated to true and add \"service\": \"its name\".")


def assemble(data, folder, args):
    """Joins the parts in a folder and writes the two files the app reads."""
    texts = sorted(folder.glob("part-*.txt"))
    if not texts:
        sys.exit("No parts. Run the parts step first.")
    manifest_file = folder / "parts.json"
    import numpy as np
    from listen import k_weight
    manifest = {m["part"]: m for m in json.loads(manifest_file.read_text())} if manifest_file.exists() else {}
    ends_scene = {name: m["endsScene"] for name, m in manifest.items()}
    starts, ends, offset, audio = [], [], 0.0, []
    sentences = []      # (narrator, start, end, loudness) in the finished file's time
    for text in texts:
        # Directions in square brackets are for the voice; they are not words of the story.
        words = re.sub(r"\[[^\]]*\]", " ", text.read_text()).split()
        source = text.with_suffix(".wav")
        if not source.exists():
            source = text.with_suffix(".mp3")
        spoken = json.loads(text.with_suffix(".words.json").read_text())
        spoken = [w for w in spoken if w.get("type", "word") == "word"]
        part_starts, part_ends, matched = align(words, spoken)
        if len(words) - matched > max(3, len(words) * 0.03):
            sys.exit(f"{text.name}: only {matched} of {len(words)} words were found in the speech. Listen to it, then align or generate it again.")
        if matched < len(words):
            print(f"{text.name}: {len(words) - matched} words placed by their neighbours")
        starts += [round(t + offset, 3) for t in part_starts]
        ends += [round(t + offset, 3) for t in part_ends]
        # A full breath between scenes; less when the other voice answers within one.
        silence = args.gap if ends_scene.get(text.stem, True) else args.answer_gap
        sound = decoded(source)
        weighted = k_weight(sound, RATE)
        first = 0
        for k, word in enumerate(words):
            if re.search(r"[.!?][\"'”’)]*$", word) or k == len(words) - 1:
                a, b = part_starts[first], part_ends[k]
                sentences.append((manifest.get(text.stem, {}).get("narrator", "narrator"), a + offset, b + offset, loudness(weighted, a, b)))
                first = k + 1
        audio += [sound, np.zeros(int(round(silence * RATE)))]
        offset += (len(audio[-2]) + len(audio[-1])) / RATE
    if len(starts) != len(data["words"]):
        sys.exit(f"The parts hold {len(starts)} words but the story has {len(data['words'])}. Run the parts step again.")

    out = out_dir(args.pack)
    out.mkdir(parents=True, exist_ok=True)
    target = out / f"{args.story}.m4a"
    # The parts, with a breath of silence between them, in one mono track.
    track = np.concatenate(audio)
    if not args.as_recorded:
        # Each voice's ordinary sentence is brought to one level, and no sentence leaps out of its neighbours.
        times, gains, moved = [], [], 0
        for narrator in dict.fromkeys(s[0] for s in sentences):
            mine = [s for s in sentences if s[0] == narrator]
            usual = float(np.median([s[3] for s in mine if s[2] - s[1] >= 1.0 and math.isfinite(s[3])]))
            for (_, a, b, _), gain in zip(mine, settle([s[3] for s in mine], usual)):
                times += [(a, LEVEL - usual + gain), (b, LEVEL - usual + gain)]
                moved += abs(gain) >= 1.0
            print(f"the {narrator}: usual sentence {usual:.1f} LUFS, moved to {LEVEL:.1f}")
        times.sort()
        curve = np.interp(np.arange(len(track)) / RATE, [t for t, _ in times], [g for _, g in times])
        track = track * 10 ** (curve / 20)
        print(f"{moved} of {len(sentences)} sentences eased by 1 dB or more")
        ceiling = 10 ** (-1.0 / 20)
        over = int(np.sum(np.abs(track) > ceiling))
        if over:
            peak = float(np.max(np.abs(track)))
            track = hold_peaks(track, RATE, ceiling)
            print(f"held {over / RATE:.2f} s of peaks (the loudest {20 * math.log10(peak):+.1f} dBFS) under -1 dBFS")
    command = ["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-",
               "-c:a", "aac", "-b:a", "72k", "-movflags", "+faststart", str(target)]
    subprocess.run(command, check=True, input=track.astype(np.float32).tobytes())
    total = duration(target)
    if abs(total - offset) > 0.1:
        sys.exit(f"{target.name} runs {total:.2f} s but its parts and gaps add up to {offset:.2f} s: the word times would drift.")
    (out / f"{args.story}.timings.json").write_text(json.dumps({"starts": starts, "ends": ends}, separators=(",", ":")) + "\n")
    print(f"{target.name}: {total / 60:.1f} minutes, {target.stat().st_size / 1e6:.1f} MB, {len(starts)} words, last word ends at {ends[-1]:.1f} s")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    parts = sub.add_parser("parts")
    parts.add_argument("story")
    parts.add_argument("--max-chars", type=int, default=2800)
    parts.set_defaults(run=cmd_parts)
    build = sub.add_parser("build")
    build.add_argument("story")
    build.add_argument("--gap", type=float, default=0.6, help="seconds of quiet between parts")
    build.add_argument("--as-recorded", action="store_true", help="leave every sentence at the loudness the voice gave it")
    build.add_argument("--answer-gap", type=float, default=0.3, help="seconds of quiet when the voice changes inside a scene")
    build.set_defaults(run=cmd_build)
    single = sub.add_parser("single")
    single.add_argument("story")
    single.add_argument("audio", help="one recording of the whole story, in any format ffmpeg reads")
    single.add_argument("--as-recorded", action="store_true", help="leave every sentence at the loudness it was spoken")
    single.add_argument("--replace", action="store_true", help="write over the recording the story already has")
    single.set_defaults(run=cmd_single, gap=0.6, answer_gap=0.3)
    for step in (parts, build, single):
        step.add_argument("--pack", default=DEFAULT_PACK, help="the tradition the story is in (default: greek)")
    args = parser.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
