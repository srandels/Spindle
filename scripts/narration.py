#!/usr/bin/env python3
"""Turns generated speech into the narration files the app bundles.

Two steps, with the speech generated in between (see scripts/README.md):

  python3 scripts/narration.py parts theseus
      writes scratch/narration/theseus/part-NN.txt, the text to have spoken

  python3 scripts/narration.py build theseus
      reads part-NN.mp3 and part-NN.words.json from the same folder and
      writes Ted/Resources/Narration/theseus.m4a and theseus.timings.json

A words file is a JSON list of {"text", "start", "end"} in seconds, one entry
for each spoken word, as the speech service reports them.
"""
import argparse
import difflib
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRATCH = ROOT / "scratch" / "narration"
OUT = ROOT / "Ted" / "Resources" / "Narration"


def story(story_id):
    """The story as the app reads it: words, text and scenes."""
    target = SCRATCH / story_id / "story.json"
    target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["swift", "run", "--package-path", str(ROOT / "LoomKit"), "loom-preview", "words", story_id, str(target)],
                   check=True, stdout=subprocess.DEVNULL)
    return json.loads(target.read_text())


def directed(data, first, count):
    """Words first..first+count, each narrator direction in brackets before its word."""
    out = []
    for index in range(first, first + count):
        out += [f"[{d}]" for d in data.get("voiceDirections", {}).get(str(index), [])]
        out.append(data["words"][index])
    return out


def split_parts(data, max_chars):
    """Whole scenes gathered into parts no longer than max_chars."""
    parts, current = [], []
    for scene in data["scenes"]:
        words = directed(data, scene["firstWord"], scene["wordCount"])
        if current and len(" ".join(current + words)) > max_chars:
            parts.append(current)
            current = []
        current = current + words
    if current:
        parts.append(current)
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


def cmd_parts(args):
    data = story(args.story)
    folder = SCRATCH / args.story
    parts = split_parts(data, args.max_chars)
    for n, words in enumerate(parts, 1):
        (folder / f"part-{n:02d}.txt").write_text(" ".join(words) + "\n")
        print(f"part-{n:02d}.txt: {len(' '.join(words))} characters")


def cmd_build(args):
    data = story(args.story)
    folder = SCRATCH / args.story
    texts = sorted(folder.glob("part-*.txt"))
    if not texts:
        sys.exit("No parts. Run the parts step first.")
    starts, ends, offset, audio = [], [], 0.0, []
    silence = args.gap
    for text in texts:
        # Directions in square brackets are for the voice; they are not words of the story.
        words = re.sub(r"\[[^\]]*\]", " ", text.read_text()).split()
        mp3 = text.with_suffix(".mp3")
        spoken = json.loads(text.with_suffix(".words.json").read_text())
        spoken = [w for w in spoken if w.get("type", "word") == "word"]
        part_starts, part_ends, matched = align(words, spoken)
        if matched < len(words) * 0.97:
            sys.exit(f"{text.name}: only {matched} of {len(words)} words were found in the speech. Generate it again.")
        if matched < len(words):
            print(f"{text.name}: {len(words) - matched} words placed by their neighbours")
        starts += [round(t + offset, 3) for t in part_starts]
        ends += [round(t + offset, 3) for t in part_ends]
        offset += duration(mp3) + silence
        audio.append(mp3)
    if len(starts) != len(data["words"]):
        sys.exit(f"The parts hold {len(starts)} words but the story has {len(data['words'])}. Run the parts step again.")

    OUT.mkdir(parents=True, exist_ok=True)
    target = OUT / f"{args.story}.m4a"
    command = ["ffmpeg", "-v", "error", "-y"]
    for mp3 in audio:
        command += ["-i", str(mp3)]
    # Join the parts with a breath of silence between them, in one mono track.
    chain = "".join(f"[{i}:a]aresample=44100,apad=pad_dur={silence}[a{i}];" for i in range(len(audio)))
    chain += "".join(f"[a{i}]" for i in range(len(audio))) + f"concat=n={len(audio)}:v=0:a=1[out]"
    command += ["-filter_complex", chain, "-map", "[out]", "-ac", "1", "-c:a", "aac", "-b:a", "72k", "-movflags", "+faststart", str(target)]
    subprocess.run(command, check=True)
    (OUT / f"{args.story}.timings.json").write_text(json.dumps({"starts": starts, "ends": ends}, separators=(",", ":")) + "\n")
    total = duration(target)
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
    build.set_defaults(run=cmd_build)
    args = parser.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
