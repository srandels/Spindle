#!/usr/bin/env python3
"""Listens to a finished narration and writes down what it hears.

  python3 scripts/listen.py theseus

reads Packs/Greek/Narration/theseus.m4a and theseus.timings.json, and the
part texts and word files in scratch/narration/theseus/, and writes
scratch/listening/theseus/report.md with pictures beside it.

It measures; it has no taste. See scripts/README.md for what each number can
and cannot be trusted for. Nothing here costs money or uses the network after
the speech models have downloaded once.

  --pack ID          the tradition the story is in (default: greek)
  --no-second-pass   skip the larger speech model (word check is then weaker)
  --second-model M   the larger faster-whisper model (default: turbo)
  --opinions         also ask two small open models: how roused and how pleasant
                     each stretch sounds, and the sounds heard under each name
                     (needs torch and transformers; see the README)
"""
import argparse
import difflib
import json
import math
import pathlib
import re
import subprocess
import sys

import numpy as np

from narration import DEFAULT_PACK, out_dir, work_dir

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "scratch" / "listening"

RATE = 24000          # analysis sample rate; a whole number of samples in every HOP
HOP = 0.01            # seconds between analysis frames
JOIN_GAP = 0.6        # the silence narration.py puts between parts
ANSWER_GAP = 0.3      # and the shorter one where the voice changes inside a scene
JOIN_WINDOW = 10.0    # seconds compared on each side of a join

NAMES = ["Aegeus", "Theseus", "Ariadne", "Minos", "Dionysus", "Naxos", "Demeter", "Persephone",
         "Hades", "Hermes", "Arachne", "Athena", "Lydia", "Crete", "Athens", "Minotaur", "Zeus", "Helios",
         "Baucis", "Philemon", "Phrygia", "Echo", "Narcissus", "Hera", "Nemesis"]

# Directions that mark a moment, not a manner of speaking.
EVENTS = {"long pause", "pause", "short pause", "exhales", "sighs", "inhales", "breathes", "laughs"}

# What each manner should do to the measures: (measure, direction, weight).
# Weight 2 marks the cue that defines the direction; weight 1 a supporting cue.
EXPECT = {
    "softly": [("lufs", -1, 2), ("hnr", -1, 1), ("tilt", +1, 1)],
    "whispers": [("voiced", -1, 2), ("hnr", -1, 2), ("lufs", -1, 1), ("cpps", -1, 1)],
    "slowly": [("rate", -1, 2), ("wpm", -1, 2), ("pause_share", +1, 1)],
    "dramatically": [("lufs", +1, 2), ("range", +1, 2), ("f0", +1, 1)],
    "sad": [("f0", -1, 1), ("range", -1, 2), ("rate", -1, 1), ("lufs", -1, 1)],
    "happy": [("f0", +1, 2), ("range", +1, 2), ("rate", +1, 1), ("lufs", +1, 1)],
    "curious": [("f0", +1, 1), ("range", +1, 2)],
    "mischievously": [("range", +1, 1)],
    "warmly": [],
}
# The smallest change worth calling audible, per measure.
STEP = {"lufs": 1.5, "hnr": 1.5, "tilt": 2.0, "voiced": 0.08, "cpps": 1.0, "rate": 0.07, "wpm": 0.07,
        "pause_share": 0.05, "f0": 1.0, "range": 0.25}
RELATIVE = {"rate", "wpm", "range"}     # compared as a ratio, the rest as a difference
LABEL = {"lufs": "loudness", "hnr": "harmonics-to-noise", "tilt": "spectral tilt", "voiced": "voiced share",
         "cpps": "cepstral peak", "rate": "syllables a second", "wpm": "words a minute",
         "pause_share": "share of time paused", "f0": "pitch", "range": "pitch range"}

# Spellings and sound-alikes a speech model cannot tell apart from the story's word.
SAME = [("grey", "gray"), ("colour", "color"), ("honoured", "honored"), ("harbour", "harbor"),
        ("bare", "bear"), ("quay", "key"), ("thyme", "time"), ("there", "their"), ("there", "theyre"),
        ("their", "theyre"), ("to", "too"), ("to", "two"), ("sea", "see"), ("son", "sun"), ("knew", "new"),
        ("night", "knight"), ("wove", "woe"), ("hair", "hare"), ("sail", "sale"), ("sails", "sales"),
        ("whole", "hole"), ("one", "won"), ("by", "bye"), ("our", "hour"), ("heard", "herd"),
        ("rode", "road"), ("through", "threw"), ("would", "wood"), ("no", "know"), ("dew", "due"),
        ("towards", "toward"), ("travellers", "travelers"), ("traveller", "traveler"), ("neighbours", "neighbors"),
        ("neighbour", "neighbor"), ("goodnight", "good night"), ("ok", "okay"), ("o", "oh"), ("aegeus", "aegius"), ("aegeus", "agius"),
        ("aegeus", "aegis"), ("aegeus", "egeus")]


# ---------------------------------------------------------------- reading

def decode(path, rate, start=None, length=None):
    command = ["ffmpeg", "-v", "error"]
    if start is not None:
        command += ["-ss", f"{start:.3f}", "-t", f"{length:.3f}"]
    command += ["-i", str(path), "-f", "f32le", "-ac", "1", "-ar", str(rate), "-"]
    raw = subprocess.run(command, check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)


def duration(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         check=True, capture_output=True, text=True)
    return float(out.stdout.strip())


def normal(word):
    return re.sub(r"[^a-z0-9]", "", word.lower())


def canonical(word):
    """One spelling for words that sound the same, so only real differences are left."""
    w = normal(word)
    for a, b in SAME:
        if w == b:
            w = a
    w = re.sub(r"our$", "or", w)
    w = re.sub(r"ise(d|s)?$", r"ize\1", w)
    return w


def syllables(word):
    w = re.sub(r"[^a-z]", "", word.lower())
    if not w:
        return 0
    special = {"aegeus": 3, "theseus": 3, "ariadne": 4, "persephone": 4, "arachne": 3, "dionysus": 4,
               "demeter": 3, "hades": 2, "hermes": 2, "athena": 3, "lydia": 3, "naxos": 2, "minos": 2,
               "crete": 1, "athens": 2, "people": 2, "every": 2, "quiet": 2, "lion": 2}
    if w in special:
        return special[w]
    groups = re.findall(r"[aeiouy]+", w)
    n = len(groups)
    if w.endswith("e") and not w.endswith(("le", "ee", "ye")) and n > 1:
        n -= 1
    if w.endswith("ed") and n > 1 and not w.endswith(("ted", "ded")):
        n -= 1
    if w.endswith("es") and n > 1 and not w.endswith(("ses", "zes", "ches", "shes", "xes", "ces", "ges")):
        n -= 1
    return max(n, 1)


class Story:
    pass


def load(story_id, pack=DEFAULT_PACK):
    s = Story()
    s.id = story_id
    bundle = out_dir(pack)
    s.m4a = bundle / f"{story_id}.m4a"
    if not s.m4a.exists() or not s.m4a.with_suffix(".timings.json").exists():
        sys.exit(f"No narration for {story_id}: {s.m4a} and its timings must exist. Run scripts/narration.py build first.")
    timings = json.loads((bundle / f"{story_id}.timings.json").read_text())
    s.starts, s.ends = np.array(timings["starts"]), np.array(timings["ends"])
    folder = work_dir(pack, story_id)
    texts = sorted(folder.glob("part-*.txt"))
    if not texts or not s.m4a.exists():
        sys.exit(f"Nothing to listen to for {story_id}: need {s.m4a} and {folder}/part-*.txt")
    s.words, s.tags_at, s.parts, s.heard = [], {}, [], []
    manifest = {}
    if (folder / "parts.json").exists():
        manifest = {m["part"]: m for m in json.loads((folder / "parts.json").read_text())}
    offset = 0.0
    for text in texts:
        first = len(s.words)
        pending = []
        for token in re.findall(r"\[[^\]]*\]|\S+", text.read_text()):
            if token.startswith("["):
                pending.append(token[1:-1].strip().lower())
            else:
                if pending:
                    s.tags_at[len(s.words)] = pending
                    pending = []
                s.words.append(token)
        length = len(decode(text.with_suffix(".mp3"), 44100)) / 44100     # decoded, as narration.py counts it
        spoken = [w for w in json.loads(text.with_suffix(".words.json").read_text()) if w.get("type", "word") == "word"]
        about = manifest.get(text.stem, {})
        gap = JOIN_GAP if about.get("endsScene", True) else ANSWER_GAP
        s.parts.append({"name": text.stem, "first": first, "count": len(s.words) - first, "offset": offset,
                        "length": length, "mp3": text.with_suffix(".mp3"), "gap": gap,
                        "narrator": about.get("narrator", "narrator")})
        s.heard.append(spoken)
        offset += length + gap
    if len(s.words) != len(s.starts):
        sys.exit(f"{story_id}: the parts hold {len(s.words)} words but the timings hold {len(s.starts)}. Build the narration again.")
    s.joins = [after["offset"] - before["gap"] / 2 for before, after in zip(s.parts, s.parts[1:])]
    s.narrators = list(dict.fromkeys(p["narrator"] for p in s.parts))
    s.audio = decode(s.m4a, RATE)
    s.length = len(s.audio) / RATE
    return s


# ---------------------------------------------------------------- measuring

def k_weight(x, rate):
    """The two filters of ITU-R BS.1770 loudness."""
    from scipy.signal import lfilter
    def biquad(kind, fc, q, gain_db=0.0):
        a_ = 10 ** (gain_db / 40)
        w0 = 2 * math.pi * fc / rate
        alpha = math.sin(w0) / (2 * q)
        c = math.cos(w0)
        if kind == "shelf":
            r = 2 * math.sqrt(a_) * alpha
            b = [a_ * ((a_ + 1) + (a_ - 1) * c + r), -2 * a_ * ((a_ - 1) + (a_ + 1) * c), a_ * ((a_ + 1) + (a_ - 1) * c - r)]
            a = [(a_ + 1) - (a_ - 1) * c + r, 2 * ((a_ - 1) - (a_ + 1) * c), (a_ + 1) - (a_ - 1) * c - r]
        else:
            b = [(1 + c) / 2, -(1 + c), (1 + c) / 2]
            a = [1 + alpha, -2 * c, 1 - alpha]
        return np.array(b) / a[0], np.array(a) / a[0]
    for b, a in (biquad("shelf", 1500.0, 1 / math.sqrt(2), 4.0), biquad("pass", 38.0, 0.5)):
        x = lfilter(b, a, x)
    return x


def frame_power(x, rate, window):
    """Mean power in a window centred on every HOP."""
    hop = int(round(rate * HOP))
    c = np.concatenate([[0.0], np.cumsum(x * x)])
    n = len(x) // hop
    centres = np.arange(n) * hop + hop // 2
    half = int(rate * window / 2)
    lo = np.clip(centres - half, 0, len(x))
    hi = np.clip(centres + half, 0, len(x))
    return (c[hi] - c[lo]) / np.maximum(hi - lo, 1)


def db(power):
    return 10 * np.log10(np.maximum(power, 1e-12))


def runs(mask):
    """(first, one-past-last) of every run of True."""
    edges = np.diff(np.concatenate([[0], mask.astype(np.int8), [0]]))
    return list(zip(np.where(edges == 1)[0], np.where(edges == -1)[0]))


def measure(s):
    import parselmouth
    from scipy.signal import stft
    x = s.audio
    s.level = db(frame_power(x, RATE, 0.025))                    # plain level, dBFS
    kx = k_weight(x, RATE)
    s.moment = -0.691 + db(frame_power(kx, RATE, 0.4))           # momentary loudness, LUFS
    s.short = -0.691 + db(frame_power(kx, RATE, 3.0))            # short-term loudness, LUFS
    s.kpower = frame_power(kx, RATE, HOP)
    n = len(s.level)
    s.t = np.arange(n) * HOP + HOP / 2

    # Pitch, in two passes: a wide search finds the voice, a second search fits it.
    sound = parselmouth.Sound(x, sampling_frequency=RATE)
    wide = sound.to_pitch_ac(time_step=0.02, pitch_floor=50, pitch_ceiling=600)
    rough = wide.selected_array["frequency"]
    rough_t = wide.xs()
    # Each voice is searched for in its own range, over the parts it speaks.
    s.owner = np.zeros(n, int)
    for k, part in enumerate(s.parts):
        end = s.parts[k + 1]["offset"] if k + 1 < len(s.parts) else s.length + 1
        s.owner[(s.t >= part["offset"]) & (s.t < end)] = s.narrators.index(part["narrator"])
    s.f0, s.hnr, s.centre = np.zeros(n), np.full(n, -200.0), np.ones(n)
    s.centres, s.floor, s.ceiling = {}, float("inf"), 0.0
    for number, narrator in enumerate(s.narrators):
        mine = s.owner == number
        rough_mine = mine[np.clip((rough_t / HOP).astype(int), 0, n - 1)] & (rough > 0)
        centre = float(np.median(rough[rough_mine]))
        floor, ceiling = max(45.0, centre / 1.9), centre * 2.6
        s.floor, s.ceiling = min(s.floor, floor), max(s.ceiling, ceiling)
        pitch = sound.to_pitch_ac(time_step=HOP, pitch_floor=floor, pitch_ceiling=ceiling, voicing_threshold=0.5, octave_jump_cost=0.5)
        nearest = np.clip(np.round((s.t - pitch.xs()[0]) / HOP).astype(int), 0, len(pitch.xs()) - 1)
        f0 = pitch.selected_array["frequency"][nearest]
        f0[(s.t < pitch.xs()[0] - HOP) | (s.t > pitch.xs()[-1] + HOP)] = 0
        s.f0[mine] = f0[mine]
        s.centres[narrator] = float(np.median(f0[mine & (f0 > 0)]))
        s.centre[mine] = s.centres[narrator]
        harm = sound.to_harmonicity_cc(time_step=HOP, minimum_pitch=floor)
        nearest = np.clip(np.round((s.t - harm.xs()[0]) / HOP).astype(int), 0, len(harm.xs()) - 1)
        s.hnr[mine] = harm.values[0][nearest][mine]
    s.voice_centre = s.centres[s.narrators[0]]
    s.voices = " and ".join(f"the {name}'s voice centred on {s.centres[name]:.0f} Hz" for name in s.narrators) if len(s.narrators) > 1 \
        else f"voice centred on {s.voice_centre:.0f} Hz"
    s.sound = sound

    # Spectral tilt: how much stronger the low band is than the high band, in dB.
    hop = int(round(RATE * HOP))
    freqs, _, spec = stft(x, fs=RATE, nperseg=4 * hop, noverlap=3 * hop, boundary="zeros", padded=True)
    power = np.abs(spec[:, :n]) ** 2
    if power.shape[1] < n:
        power = np.pad(power, ((0, 0), (0, n - power.shape[1])))
    low = power[(freqs >= 80) & (freqs < 1000)].sum(axis=0)
    high = power[(freqs >= 2000) & (freqs < 5000)].sum(axis=0)
    s.tilt = db(low) - db(high)
    s.spec_db, s.spec_freqs = db(power), freqs

    # Speech and silence. The threshold sits well under the level of running speech.
    in_words = np.zeros(n, bool)
    for a, b in zip(s.starts, s.ends):
        in_words[int(a / HOP):int(b / HOP) + 1] = True
    s.speech_level = float(np.percentile(s.level[in_words], 70))
    s.quiet = s.level < s.speech_level - 32
    s.pauses = [(a * HOP, b * HOP) for a, b in runs(s.quiet) if (b - a) * HOP >= 0.15]
    s.paused = np.zeros(n, bool)
    for a, b in s.pauses:
        s.paused[int(a / HOP):int(b / HOP)] = True
    s.noise_floor = float(np.median(s.level[s.paused])) if s.paused.any() else float("nan")

    gated = s.moment[(s.moment > -70)]
    gated = gated[gated > db(np.mean(10 ** (gated / 10))) - 10]
    s.lufs = float(db(np.mean(10 ** (gated / 10))))
    full = decode(s.m4a, 44100)
    s.peak = float(20 * math.log10(max(np.max(np.abs(full)), 1e-9)))
    from scipy.signal import resample_poly
    worst = int(np.argmax(np.abs(full)))
    near = full[max(0, worst - 2000):worst + 2000]
    s.true_peak = float(20 * math.log10(max(np.max(np.abs(resample_poly(near, 4, 1))), 1e-9)))
    hot = np.abs(full) >= 0.985
    s.clips = [(a / 44100, (b - a)) for a, b in runs(hot) if b - a >= 3]
    s.syll = np.array([syllables(w) for w in s.words])


def loudness(s, a, b):
    """Gated loudness of a stretch, LUFS."""
    m = s.moment[int(a / HOP):max(int(b / HOP), int(a / HOP) + 1)]
    m = m[m > -70]
    if not len(m):
        return float("nan")
    m = m[m > db(np.mean(10 ** (m / 10))) - 10]
    return float(db(np.mean(10 ** (m / 10))))


def cpps(s, a, b):
    """Smoothed cepstral peak prominence: high for a clear voice, low for a breathy or whispered one."""
    from parselmouth.praat import call
    try:
        part = s.sound.extract_part(from_time=a, to_time=min(b, a + 30.0))
        cep = call(part, "To PowerCepstrogram", 60, 0.002, 5000, 50)
        return float(call(cep, "Get CPPS", "no", 0.02, 0.0005, 60, 330, 0.05, "parabolic", 0.001, 0.05, "Straight", "Robust"))
    except Exception:
        return float("nan")


def stretch(s, first, last, with_cpps=True):
    """Every measure for words first..last (inclusive)."""
    a, b = float(s.starts[first]), float(s.ends[last])
    i, j = int(a / HOP), max(int(b / HOP), int(a / HOP) + 1)
    speaking = ~s.paused[i:j]
    f0 = s.f0[i:j]
    voiced = (f0 > 0) & speaking
    words = last - first + 1
    spoken_time = max(speaking.sum() * HOP, 1e-3)
    semis = 12 * np.log2(f0[voiced] / s.centre[i:j][voiced]) if voiced.any() else np.array([0.0])
    hnr = s.hnr[i:j][voiced]
    hnr = hnr[hnr > -100]
    out = {
        "start": a, "end": b, "seconds": b - a, "words": words,
        "wpm": 60 * words / max(b - a, 1e-3),
        "rate": float(s.syll[first:last + 1].sum()) / spoken_time,
        "f0_hz": float(np.median(f0[voiced])) if voiced.any() else float("nan"),
        "f0": float(np.median(semis)),
        "range": float(np.percentile(semis, 95) - np.percentile(semis, 5)),
        "lufs": loudness(s, a, b),
        "hnr": float(np.mean(hnr)) if len(hnr) else float("nan"),
        "voiced": float(voiced.sum() / max(speaking.sum(), 1)),
        "tilt": float(np.median(s.tilt[i:j][voiced])) if voiced.any() else float("nan"),
        "pause_share": float(1 - speaking.sum() / max(j - i, 1)),
        "pauses": [(p, q) for p, q in s.pauses if p >= a and q <= b],
    }
    if voiced.sum() * HOP < 0.3:
        out["f0"] = out["f0_hz"] = out["range"] = float("nan")     # too little voice to name a pitch
    out["cpps"] = cpps(s, a, b) if with_cpps else float("nan")
    return out


def spans(s):
    """The stretches each direction governs. A manner holds until the next manner; an event marks a moment."""
    s.events, s.spans = [], []
    manner, first, after = ["(none)"], 0, None
    part_starts = {p["first"] for p in s.parts[1:]}
    for index in range(len(s.words) + 1):
        tags = s.tags_at.get(index, []) if index < len(s.words) else None
        if index in part_starts:
            # The voice is asked afresh for each part: a direction does not reach into the next one.
            if index > first:
                s.spans.append({"tags": manner, "first": first, "last": index - 1, "after": after})
            manner, first, after = ["(none)"], index, None
        if tags is None or tags:
            new_manner = [t for t in (tags or []) if t not in EVENTS]
            moments = [t for t in (tags or []) if t in EVENTS]
            for t in moments:
                s.events.append({"tag": t, "word": index})
            # A moment also ends a stretch, so what follows it is measured on its own:
            # the voice sometimes drops the manner after one.
            if index > first:
                s.spans.append({"tags": manner, "first": first, "last": index - 1, "after": after})
            if tags is not None:
                after = moments[0] if moments and not new_manner else None
                manner, first = (new_manner or manner), index
    for sp in s.spans:
        sp.update(stretch(s, sp["first"], sp["last"]))
        sp["part"] = next(n for n, p in enumerate(s.parts) if p["first"] <= sp["first"] < p["first"] + p["count"])
        sp["narrator"] = s.parts[sp["part"]]["narrator"]
    s.whole = stretch(s, 0, len(s.words) - 1, with_cpps=False)
    s.whole["cpps"] = float(np.nansum([sp["cpps"] * sp["seconds"] for sp in s.spans]) / sum(sp["seconds"] for sp in s.spans))

    # Sentences, for the natural wobble from one to the next.
    s.sentences, first = [], 0
    for index, word in enumerate(s.words):
        if re.search(r"[.!?][\"'”’)]*$", word) or index == len(s.words) - 1:
            s.sentences.append(stretch(s, first, index, with_cpps=False) | {"first": first, "last": index})
            first = index + 1


def pooled(s, chosen, key):
    """A measure over several spans, weighted by their length."""
    chosen = [sp for sp in chosen if not math.isnan(sp[key])]
    total = sum(sp["seconds"] for sp in chosen)
    return sum(sp[key] * sp["seconds"] for sp in chosen) / total if total else float("nan")


def change(key, value, reference):
    """(size of the change in STEP units, words describing it)."""
    if math.isnan(value) or math.isnan(reference):
        return 0.0, "not measurable"
    if key in RELATIVE:
        ratio = value / reference - 1
        return ratio / STEP[key], f"{ratio * 100:+.0f}%"
    diff = value - reference
    unit = {"lufs": " dB", "hnr": " dB", "tilt": " dB", "cpps": " dB", "f0": " semitones", "voiced": "", "pause_share": ""}[key]
    if key in ("voiced", "pause_share"):
        return diff / STEP[key], f"{diff * 100:+.0f} points"
    return diff / STEP[key], f"{diff:+.1f}{unit}"


def judge(s):
    """Says, for each direction, whether the measures moved the way the direction asks."""
    silences = [q - p for p, q in s.pauses]
    sentence_gaps = []
    for sen in s.sentences[:-1]:
        gap = [q - p for p, q in s.pauses if p <= s.ends[sen["last"]] + 0.15 and q >= s.starts[sen["last"] + 1] - 0.15
               and q > s.ends[sen["last"]] - 0.1 and p < s.starts[sen["last"] + 1] + 0.1]
        if gap:
            sentence_gaps.append(max(gap))
    s.sentence_gap = float(np.median(sentence_gaps)) if sentence_gaps else float("nan")
    s.sentence_gap_p90 = float(np.percentile(sentence_gaps, 90)) if sentence_gaps else float("nan")
    s.sentence_gaps = sentence_gaps
    for n, sp in enumerate(s.spans):
        sp["verdicts"] = []
        previous = s.spans[n - 1] if n and s.spans[n - 1]["part"] == sp["part"] else None
        for tag in sp["tags"]:
            cues = EXPECT.get(tag)
            if cues is None:
                sp["verdicts"].append((tag, "unknown", "no acoustic definition for this direction; measures reported only"))
                continue
            if not cues:
                sp["verdicts"].append((tag, "unmeasured", "warmth has no agreed acoustic measure; see the table for what changed"))
                continue
            # Against the same voice only: the man's ordinary reading is no measure of the woman's.
            others = [o for o in s.spans if tag not in o["tags"] and o["narrator"] == sp["narrator"]]
            got = need = 0.0
            against = 0.0
            notes = []
            for key, sign, weight in cues:
                size, text = change(key, sp[key], pooled(s, others, key) if others else pooled(s, [o for o in s.spans if o["narrator"] == sp["narrator"]], key))
                need += weight
                moved = size * sign
                if moved >= 1:
                    got += weight
                elif moved <= -1:
                    against += weight
                mark = "yes" if moved >= 1 else ("opposite" if moved <= -1 else "no")
                notes.append(f"{LABEL[key]} {text} ({mark})")
            if got >= need * 0.6:
                verdict = "performed"
            elif got >= need * 0.3 and against < got:
                verdict = "partly"
            elif against >= need * 0.5:
                verdict = "opposite"
            else:
                verdict = "not heard"
            if tag == "whispers":
                # A whisper has no voice in it at all; a hushed voice is not one. The voice often
                # whispers one sentence and then forgets, so each sentence is judged on its own.
                inside = [sen for sen in s.sentences if sen["first"] >= sp["first"] and sen["last"] <= sp["last"]] or [sp]
                true = [sen for sen in inside if sen["voiced"] < 0.15]
                each = "; ".join(f"{at(sen['start'])} “{' '.join(s.words[sen['first']:sen['first'] + 4])}…” {sen['voiced'] * 100:.0f}% voiced, {sen['lufs']:.0f} LUFS"
                                 for sen in inside if "first" in sen and sen is not sp)
                if len(true) == len(inside):
                    verdict = "performed"
                    notes = [f"a true whisper throughout ({sp['voiced'] * 100:.0f}% voiced)"] + notes
                elif true:
                    verdict = "partly"
                    notes = [f"{len(true)} of {len(inside)} sentences are a true whisper, the rest are voiced"] + notes
                elif sp["voiced"] < pooled(s, others, "voiced") - 0.08:
                    verdict = "partly"
                    notes = [f"hushed but never a true whisper ({sp['voiced'] * 100:.0f}% voiced)"] + notes
                else:
                    verdict = "not heard"
                    notes = [f"an ordinary voice ({sp['voiced'] * 100:.0f}% voiced)"] + notes
                if each:
                    notes.append("sentence by sentence: " + each)
            step = ""
            if previous:
                key, sign, _ = max(cues, key=lambda c: c[2])
                _, text = change(key, sp[key], previous[key])
                step = f"; against the stretch just before: {LABEL[key]} {text}"
            sp["verdicts"].append((tag, verdict, ", ".join(notes) + step))
    for ev in s.events:
        w = ev["word"]
        before = float(s.ends[w - 1]) if w else 0.0
        after = float(s.starts[w]) if w < len(s.words) else s.length
        # The silence the direction should have made: the longest one touching the gap before its word.
        near = [(p, q) for p, q in s.pauses if q > before - 0.4 and p < after + 0.4]
        best = max(near, key=lambda pq: pq[1] - pq[0]) if near else None
        ev["time"] = before
        ev["pause"] = (best[1] - best[0]) if best else 0.0
        ev["pause_at"] = best
        i, j = int((before - 0.3) / HOP), int((after + 0.3) / HOP)
        noisy = (~s.quiet[i:j]) & (s.f0[i:j] == 0) & (s.level[i:j] > s.speech_level - 26)
        outside = np.ones(j - i, bool)
        ev["breath"] = max([(b - a) * HOP for a, b in runs(noisy & outside)], default=0.0)
        if "pause" in ev["tag"]:
            if ev["pause"] >= max(1.0, 1.5 * s.sentence_gap):
                ev["verdict"] = "performed"
            elif ev["pause"] >= 1.15 * s.sentence_gap:
                ev["verdict"] = "partly"
            else:
                ev["verdict"] = "not heard"
            ev["note"] = (f"{ev['pause']:.2f} s of silence; an ordinary pause between sentences in this story is "
                          f"{s.sentence_gap:.2f} s (nine in ten are under {s.sentence_gap_p90:.2f} s)")
        else:
            gap = after - before
            ev["verdict"] = "performed" if ev["breath"] >= 0.25 else ("partly" if ev["breath"] >= 0.12 else "not heard")
            ev["note"] = (f"{ev['breath']:.2f} s of unvoiced sound near the gap before the word "
                          f"(gap {gap:.2f} s, silence in it {ev['pause']:.2f} s)")


# ---------------------------------------------------------------- words

def word_check(s, second_model):
    """Compares what a speech model heard with the text sent to the voice."""
    s.slips, s.cleared, s.same = [], [], []
    s.name_hearings = {}
    model = None
    for part, spoken in zip(s.parts, s.heard):
        words = s.words[part["first"]:part["first"] + part["count"]]
        a = [canonical(w) for w in words]
        b = [canonical(w["text"]) for w in spoken]
        matcher = difflib.SequenceMatcher(a=a, b=b, autojunk=False)
        ops = matcher.get_opcodes()
        for tag, a0, a1, b0, b1 in ops:
            if tag == "equal":
                for k in range(a1 - a0):
                    word, got = words[a0 + k], spoken[b0 + k]["text"]
                    for name in NAMES:
                        if normal(word).startswith(normal(name)):
                            s.name_hearings.setdefault(name, []).append((float(s.starts[part["first"] + a0 + k]), got.strip(".,;:!?\"'")))
                    if normal(word) != normal(got):
                        s.same.append((float(s.starts[part["first"] + a0 + k]), word, got))
                continue
            story_words = words[a0:a1]
            heard = [w["text"] for w in spoken[b0:b1]]
            if "".join(canonical(w) for w in story_words) == "".join(canonical(w) for w in heard):
                s.same.append((float(s.starts[part["first"] + a0]) if a0 < len(words) else 0.0, " ".join(story_words), " ".join(heard)))
                continue
            for k, word in enumerate(story_words):
                for name in NAMES:
                    if normal(word).startswith(normal(name)):
                        s.name_hearings.setdefault(name, []).append(
                            (float(s.starts[part["first"] + a0 + k]), "(" + " ".join(heard).strip(".,;:!?\"'") + ")"))
            g0 = part["first"] + max(a0 - 5, 0)
            g1 = part["first"] + min(a1 + 5, len(words)) - 1
            item = {"part": part["name"], "story": " ".join(story_words) or "(nothing)", "first_heard": " ".join(heard) or "(nothing)",
                    "context": " ".join(s.words[g0:g1 + 1]), "start": float(s.starts[g0]), "end": float(s.ends[g1]),
                    "at": float(s.starts[part["first"] + min(a0, len(words) - 1)]), "g0": g0, "g1": g1,
                    "w0": part["first"] + a0, "w1": part["first"] + a1}
            if second_model:
                if model is None:
                    from faster_whisper import WhisperModel
                    model = WhisperModel(second_model, device="cpu", compute_type="int8")
                clip = decode(s.m4a, 16000, max(item["start"] - 0.25, 0), item["end"] - item["start"] + 0.5).astype(np.float32)
                segments, _ = model.transcribe(clip, language="en", word_timestamps=True, beam_size=5,
                                               condition_on_previous_text=False, temperature=0.0)
                second = [w for seg in segments for w in seg.words]
                item["second_heard"] = " ".join(w.word.strip() for w in second)
                want = [canonical(w) for w in s.words[g0:g1 + 1]]
                got = [canonical(w.word) for w in second]
                inner = difflib.SequenceMatcher(a=want, b=got, autojunk=False)
                lo, hi = item["w0"] - g0, item["w1"] - g0
                wrong = []
                for t2, x0, x1, y0, y1 in inner.get_opcodes():
                    if t2 == "equal":
                        continue
                    if "".join(want[x0:x1]) == "".join(got[y0:y1]):
                        continue
                    # Differences at the cut edges of the clip are the clip's fault, not the voice's.
                    if x1 <= 1 or x0 >= len(want) - 1:
                        continue
                    if x0 < hi + 1 and x1 > lo - 1 or (x0 == x1 and lo - 1 <= x0 <= hi + 1):
                        wrong.append((" ".join(s.words[g0 + x0:g0 + x1]) or "(nothing)",
                                      " ".join(w.word.strip() for w in second[y0:y1]) or "(nothing)"))
                item["second_diff"] = wrong
                if not wrong:
                    s.cleared.append(item)
                    continue
                item["agree"] = any(canonical(h) == canonical(item["first_heard"]) for _, h in wrong)
            s.slips.append(item)
    # Words the aligner stretched: a sign of something extra or garbled under them.
    s.stretched = []
    for i, w in enumerate(s.words):
        length = s.ends[i] - s.starts[i]
        inside = [(p, q) for p, q in s.pauses if p > s.starts[i] - 0.05 and q < s.ends[i] + 0.05 and q - p > 0.3]
        if length > 0.55 + 0.33 * s.syll[i] and not inside:
            s.stretched.append((float(s.starts[i]), w, float(length)))


# ---------------------------------------------------------------- faults

def at(seconds):
    return f"{int(seconds // 60)}:{seconds % 60:04.1f}"


def find_faults(s):
    faults = []

    def add(kind, time, text, a=None, b=None, serious=True):
        faults.append({"kind": kind, "time": time, "text": text, "a": a if a is not None else time - 3,
                       "b": b if b is not None else time + 3, "serious": serious})

    for time, count in s.clips[:20]:
        add("clipping", time, f"{count} samples in a row at full scale")
    if s.true_peak > -0.3 and not s.clips:
        add("peak", float(np.argmax(np.abs(s.audio)) / RATE), f"peak {s.true_peak:+.1f} dBTP leaves no headroom", serious=False)

    # Dropouts: the level falls off a cliff inside a word and comes straight back.
    in_word = np.zeros(len(s.level), bool)
    for a, b in zip(s.starts, s.ends):
        in_word[int((a + 0.06) / HOP):max(int((b - 0.06) / HOP), 0)] = True
    fine = db(frame_power(s.audio, RATE, HOP))
    for a, b in runs(fine < s.speech_level - 45):
        length = (b - a) * HOP
        if 0.02 <= length <= 0.25 and a > 3 and b < len(fine) - 3:
            # A stop consonant also goes silent, but the voice fades into it; a dropout cuts a loud voiced sound dead.
            cut_in = fine[a - 2] > s.speech_level - 8 and s.f0[a - 2] > 0
            cut_out = fine[b + 1] > s.speech_level - 8 and s.f0[b + 1] > 0
            if cut_in and cut_out and in_word[a:b].mean() > 0.5:
                add("dropout", a * HOP, f"{length * 1000:.0f} ms of silence cut into a loud voiced sound")

    # Long silences that no direction or join asked for.
    asked = [ev["pause_at"] for ev in s.events if ev.get("pause_at")]
    limit = max(1.6, 2.2 * s.sentence_gap)
    for p, q in s.pauses:
        if q - p < limit or p < 0.05 or q > s.length - 0.05:
            continue
        if any(p - 0.1 <= j <= q + 0.1 for j in s.joins) or any(abs(p - ap) < 0.2 for ap, _ in asked):
            continue
        k = int(np.searchsorted(s.starts, q - 0.05))
        text = " ".join(s.words[max(k - 3, 0):k]) + " | " + " ".join(s.words[k:k + 3])
        add("long silence", p, f"{q - p:.2f} s of silence with no direction asking for it (ordinary sentence pause {s.sentence_gap:.2f} s): “{text}”",
            p - 2.5, q + 2.5)

    # Sudden steps from one sentence to the next.
    tag_starts = {sp["first"] for sp in s.spans}
    part_starts = {p["first"] for p in s.parts}
    lufs_steps = np.array([b["lufs"] - a["lufs"] for a, b in zip(s.sentences, s.sentences[1:])])
    f0_steps = np.array([b["f0"] - a["f0"] for a, b in zip(s.sentences, s.sentences[1:])])
    s.step_spread = (float(np.nanstd(lufs_steps)), float(np.nanstd(f0_steps)))
    for n, (a, b) in enumerate(zip(s.sentences, s.sentences[1:])):
        if b["first"] in part_starts or min(a["seconds"], b["seconds"]) < 1.2:
            continue
        why = " at a change of direction" if b["first"] in tag_starts else " with no change of direction"
        words = " ".join(s.words[b["first"]:b["first"] + 5])
        if abs(lufs_steps[n]) >= max(5.0, 3 * s.step_spread[0]):
            add("loudness jump", b["start"], f"{lufs_steps[n]:+.1f} dB from one sentence to the next{why}: “{words}…”",
                b["start"] - 4, b["start"] + 4, serious=b["first"] not in tag_starts)
        if not math.isnan(f0_steps[n]) and abs(f0_steps[n]) >= max(5.0, 3 * s.step_spread[1]):
            add("pitch jump", b["start"], f"{f0_steps[n]:+.1f} semitones from one sentence to the next{why} (a character's voice, or a slipped register): “{words}…”",
                b["start"] - 4, b["start"] + 4, serious=False)     # the owner heard one of these as good dramatic reading, not a fault

    # Octave slips and odd registers inside a sentence: voiced stretches far from the voice's centre.
    semis = np.where(s.f0 > 0, 12 * np.log2(np.maximum(s.f0, 1) / s.centre), 0)
    for a, b in runs((s.f0 > 0) & (np.abs(semis) > 13)):
        if (b - a) * HOP >= 0.25:
            k = int(np.searchsorted(s.starts, a * HOP)) - 1
            add("register", a * HOP, f"{(b - a) * HOP:.2f} s at {np.median(s.f0[a:b]):.0f} Hz, {np.median(semis[a:b]):+.0f} semitones from the voice's "
                f"centre, on “{' '.join(s.words[max(k, 0):k + 2])}” (may be creak, a squeak, or the pitch tracker's mistake)", serious=False)

    # Sound that belongs to no word.
    word_edge = np.zeros(len(s.level), bool)
    for a, b in zip(s.starts, s.ends):
        word_edge[max(int((a - 0.12) / HOP), 0):int((b + 0.12) / HOP) + 1] = True
    loud = (s.level > s.speech_level - 24) & ~word_edge
    event_times = [ev["time"] for ev in s.events if "pause" not in ev["tag"]]
    for a, b in runs(loud):
        if (b - a) * HOP >= 0.25:
            time = a * HOP
            k = int(np.searchsorted(s.starts, time))
            asked_for = any(abs(time - e) < 2.0 for e in event_times)
            voiced = float((s.f0[a:b] > 0).mean())
            sort = "voiced (speech or a hum)" if voiced > 0.5 else "unvoiced (a breath, a hiss or a click)"
            add("stray sound", time, f"{(b - a) * HOP:.2f} s of {sort} sound between “{s.words[max(k - 1, 0)]}” and “{s.words[min(k, len(s.words) - 1)]}” "
                f"that the aligner gave to no word: a breath or noise, or the next word really starts here and its timing is late"
                + (" (an [exhales] direction sits here)" if asked_for else ""), serious=not asked_for)

    for item in s.slips:
        heard = item.get("second_diff") or [(item["story"], item["first_heard"])]
        said = "; ".join(f"“{a}” heard as “{b}”" for a, b in heard)
        add("word", item["at"], f"{said} — in “{item['context']}”", item["start"] - 0.5, item["end"] + 0.5)
    for time, word, length in s.stretched:
        add("stretched word", time, f"“{word}” lasts {length:.2f} s by the aligner: check for a drawl, an extra sound or a mis-timed word", serious=False)

    # Repeats: the same two words heard twice running where the story has them once.
    for part, spoken in zip(s.parts, s.heard):
        h = [normal(w["text"]) for w in spoken]
        text = " ".join(normal(w) for w in s.words[part["first"]:part["first"] + part["count"]])
        for i in range(len(h) - 3):
            if h[i] and h[i:i + 2] == h[i + 2:i + 4] and " ".join(h[i:i + 4]) not in text:
                add("repeat", spoken[i]["start"] + part["offset"], f"“{' '.join(h[i:i + 4])}” heard, not in the story")

    faults.sort(key=lambda f: f["time"])
    for n, f in enumerate(faults, 1):
        f["n"] = n
    s.faults = faults


def joins(s):
    s.join_notes = []
    for n, time in enumerate(s.joins):
        before_part, after_part = s.parts[n], s.parts[n + 1]
        last = before_part["first"] + before_part["count"] - 1
        first = after_part["first"]
        a0 = max(int(np.searchsorted(s.starts, s.ends[last] - JOIN_WINDOW)), before_part["first"])
        b1 = min(int(np.searchsorted(s.ends, s.starts[first] + JOIN_WINDOW)) - 1, first + after_part["count"] - 1)
        before, after = stretch(s, a0, last), stretch(s, first, max(b1, first))
        silence = float(s.starts[first] - s.ends[last])
        gap = [(p, q) for p, q in s.pauses if p <= time <= q]
        if gap:
            silence = gap[0][1] - gap[0][0]
        changes = before_part["narrator"] != after_part["narrator"]
        note = {"n": n + 1, "time": time, "silence": silence, "before": before, "after": after,
                "voices": f"{before_part['narrator']} → {after_part['narrator']}" if changes else before_part["narrator"],
                "asked": before_part["gap"],
                "tags_before": next(sp["tags"] for sp in s.spans if sp["first"] <= last <= sp["last"]),
                "tags_after": next(sp["tags"] for sp in s.spans if sp["first"] <= first <= sp["last"])}
        steps = {k: after[k] - before[k] for k in ("lufs", "f0", "tilt", "hnr", "cpps")}
        steps["rate"] = after["rate"] / before["rate"] - 1
        note["steps"] = steps
        flags = []
        if abs(steps["lufs"]) >= 3:
            flags.append(f"loudness steps {steps['lufs']:+.1f} dB")
        # Between two voices only loudness and silence can be compared; pitch and tone differ by nature.
        if abs(steps["f0"]) >= 3 and not changes:
            flags.append(f"pitch steps {steps['f0']:+.1f} semitones")
        if abs(steps["tilt"]) >= 5 and not changes:
            flags.append(f"tone steps {steps['tilt']:+.1f} dB of tilt")
        if silence > max(2.5, 3 * s.sentence_gap):
            flags.append(f"{silence:.2f} s of silence is long beside the story's {s.sentence_gap:.2f} s sentence pause")
        if silence < 0.5 * s.sentence_gap and before_part["gap"] >= JOIN_GAP:
            flags.append(f"{silence:.2f} s of silence is short beside the story's {s.sentence_gap:.2f} s sentence pause")
        if flags and note["tags_before"] != note["tags_after"]:
            flags.append("the direction changes at this join, so some step is expected")
        if flags and changes:
            flags.append("the voice changes here")
        note["flags"] = flags
        s.join_notes.append(note)

    # Each part is a separate take: does a voice stay itself from one of its parts to the next?
    s.part_notes = []
    for n, part in enumerate(s.parts):
        m = stretch(s, part["first"], part["first"] + part["count"] - 1, with_cpps=False)
        s.part_notes.append(m | {"n": n + 1, "narrator": part["narrator"], "drift": []})
    for narrator in s.narrators:
        mine = [m for m in s.part_notes if m["narrator"] == narrator and m["seconds"] >= 4]
        if not mine:
            continue
        usual = {k: float(np.nanmedian([m[k] for m in mine])) for k in ("lufs", "f0", "wpm")}
        for m in s.part_notes:
            if m["narrator"] != narrator:
                continue
            m["usual"] = usual
            if m["seconds"] < 4:
                continue        # a line or two: too short to say
            if abs(m["lufs"] - usual["lufs"]) >= 3:
                m["drift"].append(f"loudness {m['lufs'] - usual['lufs']:+.1f} dB from the {narrator}'s usual")
            if abs(m["f0"] - usual["f0"]) >= 3:
                m["drift"].append(f"pitch {m['f0'] - usual['f0']:+.1f} semitones from the {narrator}'s usual")


# ---------------------------------------------------------------- second opinions

EMOTION_MODEL = "audeering/wav2vec2-large-robust-12-ft-emotion-msp-dim"
PHONE_MODEL = "bookbot/wav2vec2-ljspeech-gruut"


def opinions(s):
    """Two small open models that gave steady, useful answers on these voices. See the README for the ones dropped."""
    import torch
    from transformers import AutoModelForCTC, AutoProcessor, Wav2Vec2Processor
    from transformers.models.wav2vec2.modeling_wav2vec2 import Wav2Vec2Model, Wav2Vec2PreTrainedModel
    s.opinions = {}
    wave = decode(s.m4a, 16000).astype(np.float32)

    # 1. How roused, how commanding and how pleasant the voice sounds, each from 0 to 1.
    class Head(torch.nn.Module):
        def __init__(self, config):
            super().__init__()
            self.dense = torch.nn.Linear(config.hidden_size, config.hidden_size)
            self.dropout = torch.nn.Dropout(config.final_dropout)
            self.out_proj = torch.nn.Linear(config.hidden_size, config.num_labels)

        def forward(self, x):
            return self.out_proj(torch.tanh(self.dense(x)))

    class Emotion(Wav2Vec2PreTrainedModel):
        def __init__(self, config):
            super().__init__(config)
            self.wav2vec2 = Wav2Vec2Model(config)
            self.classifier = Head(config)
            self.post_init()

        def forward(self, x):
            return self.classifier(self.wav2vec2(x)[0].mean(dim=1))

    try:
        processor = Wav2Vec2Processor.from_pretrained(EMOTION_MODEL)
        model = Emotion.from_pretrained(EMOTION_MODEL).eval()
        for sp in s.spans:
            # Sentences gathered into pieces of about ten seconds; the spread between pieces says how steady the reading is.
            pieces, first = [], None
            for sen in s.sentences:
                if sen["first"] < sp["first"] or sen["last"] > sp["last"]:
                    continue
                first = sen["start"] if first is None else first
                if sen["end"] - first >= 8 or sen["last"] == sp["last"]:
                    pieces.append((first, sen["end"]))
                    first = None
            pieces = pieces or [(sp["start"], sp["end"])]
            scores = []
            with torch.no_grad():
                for a, b in pieces:
                    clip = wave[int(a * 16000):int(b * 16000) + 1600]
                    values = processor(clip, sampling_rate=16000)["input_values"][0]
                    scores.append(model(torch.tensor(values).reshape(1, -1))[0].numpy())
            lengths = np.array([b - a for a, b in pieces])
            scores = np.array(scores)
            sp["mood"] = (scores * lengths[:, None]).sum(axis=0) / lengths.sum()
            sp["mood_spread"] = scores.std(axis=0) if len(scores) > 1 else np.zeros(3)
            sp["mood_pieces"] = [(a, b, sc) for (a, b), sc in zip(pieces, scores)]
        total = sum(sp["seconds"] for sp in s.spans)
        s.opinions["mood"] = sum(sp["mood"] * sp["seconds"] for sp in s.spans) / total
        del model
    except Exception as error:      # the models are an extra; never let them stop the report
        s.opinions["mood_error"] = repr(error)[:200]

    # 2. The sounds of each name, each time it is said, in phonetic letters.
    try:
        processor = AutoProcessor.from_pretrained(PHONE_MODEL)
        model = AutoModelForCTC.from_pretrained(PHONE_MODEL).eval()
        vocab = {v: k for k, v in processor.tokenizer.get_vocab().items()}
        readings = {}
        for i, word in enumerate(s.words):
            name = next((n for n in NAMES if normal(word).startswith(normal(n))), None)
            if not name:
                continue
            a, b = float(s.starts[i]), float(s.ends[i])
            x0 = max(a - 1.0, 0.0)
            values = processor(wave[int(x0 * 16000):int((b + 1.0) * 16000)], sampling_rate=16000, return_tensors="pt")
            with torch.no_grad():
                ids = model(values.input_values).logits.argmax(-1)[0].numpy()
            times = np.arange(len(ids)) * 0.02 + 0.0125 + x0
            sounds, previous = [], None
            for time, index in zip(times, ids):
                if index != previous and a - 0.08 <= time <= b + 0.06 and not vocab[index].startswith(("[", "<", "|")):
                    sounds.append(vocab[index])
                previous = index
            readings.setdefault(name, []).append((a, b - a, "".join(sounds)))
        s.opinions["names"] = readings
    except Exception as error:
        s.opinions["names_error"] = repr(error)[:200]


# ---------------------------------------------------------------- pictures

INK, SOFT, GRID, PAPER = "#191919", "#666666", "#e4e4e4", "#ffffff"
FAMILY = {"softly": "#257de0", "whispers": "#6a4ce2", "slowly": "#00b894", "warmly": "#f47230",
          "dramatically": "#ec4647", "sad": "#ee7fac", "happy": "#f2a600", "curious": "#f2a600",
          "mischievously": "#f2a600", "(none)": "#9c9c9c"}
FAULT = "#b3261e"


def setup():
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    plt.rcParams.update({"font.size": 13, "axes.edgecolor": SOFT, "axes.labelcolor": INK, "text.color": INK,
                         "xtick.color": SOFT, "ytick.color": SOFT, "axes.grid": True, "grid.color": GRID,
                         "grid.linewidth": 0.8, "axes.spines.top": False, "axes.spines.right": False,
                         "figure.facecolor": PAPER, "axes.facecolor": PAPER, "font.family": "DejaVu Sans"})
    return plt


def clock(x, _=None):
    return f"{int(x // 60)}:{int(x % 60):02d}"


def envelope(s, a, b, columns):
    i, j = int(a * RATE), int(b * RATE)
    x = s.audio[i:j]
    size = max(len(x) // columns, 1)
    x = x[:len(x) // size * size].reshape(-1, size)
    return np.linspace(a, b, len(x)), x.min(axis=1), x.max(axis=1)


def tag_strip(ax, s, a, b, small=False):
    ax.set_ylim(0, 3)
    ax.set_yticks([])
    ax.grid(False)
    for side in ("left", "bottom"):
        ax.spines[side].set_visible(False)
    shown = [sp for sp in s.spans if sp["end"] > a and sp["start"] < b]
    for n, sp in enumerate(shown):
        colours = [FAMILY.get(t, "#9c9c9c") for t in sp["tags"]]
        x0, x1 = max(sp["start"], a), min(sp["end"], b)
        for k, colour in enumerate(colours):
            ax.axvspan(x0, x1, ymin=k / len(colours) * 0.3, ymax=(k + 1) / len(colours) * 0.3, color=colour, lw=0)
        ax.plot([x0, x0], [0, 0.9 + 0.68 * (n % 3) + 0.5], color=SOFT, lw=0.8)
        ax.text(x0 + (b - a) * 0.002, 1.05 + 0.68 * (n % 3), "+".join(sp["tags"]), fontsize=10.5 if not small else 12, va="bottom", ha="left", color=INK)
    for ev in s.events:
        if a <= ev["time"] <= b:
            ax.plot([ev["time"]], [0.5], marker="v", color=INK, ms=9)
            ax.text(ev["time"], 0.62, " " + ev["tag"], fontsize=10.5, rotation=0, va="bottom", ha="right", color=INK, style="italic")


def mark_joins(axes, s, a, b):
    for time in s.joins:
        if a <= time <= b:
            for ax in axes:
                ax.axvline(time, color=INK, lw=1.4, ls=(0, (4, 3)))


def shade(axes, s, a, b):
    for ax in axes:
        for sp in s.spans:
            if sp["end"] > a and sp["start"] < b:
                ax.axvspan(max(sp["start"], a), min(sp["end"], b), color=FAMILY.get(sp["tags"][0], "#9c9c9c"), alpha=0.07, lw=0)


def overview(s, path, a=None, b=None, title=None):
    plt = setup()
    from matplotlib.ticker import FuncFormatter, MultipleLocator
    a, b = (0.0, s.length) if a is None else (a, b)
    fig, axes = plt.subplots(6, 1, figsize=(20, 14.5), sharex=True,
                             gridspec_kw={"height_ratios": [1.5, 1.5, 1.6, 2.2, 1.6, 1.3], "hspace": 0.2})
    strip, wave, loud, pitch, rate, pause = axes
    fig.suptitle(title or f"{s.id}: the whole narration, {clock(s.length)}", x=0.045, ha="left", fontsize=17, y=0.985)
    tag_strip(strip, s, a, b)
    strip.set_title("Directions (a manner holds until the next; ▼ marks a moment) — dashed lines are the joins between parts; red numbers are entries in the report's fault list",
                    loc="left", fontsize=12, color=SOFT)
    for f in s.faults:
        if f["serious"] and a <= f["time"] <= b:
            strip.text(f["time"], 2.95, str(f["n"]), color=FAULT, fontsize=11, ha="center", va="top", fontweight="bold")
            wave.axvline(f["time"], color=FAULT, lw=1, alpha=0.8)

    t, lo, hi = envelope(s, a, b, 2400)
    wave.fill_between(t, lo, hi, color="#3d3d3d", lw=0)
    wave.set_ylim(-1.02, 1.02)
    wave.set_ylabel("waveform")
    wave.set_yticks([-1, 0, 1])

    i, j = int(a / HOP), int(b / HOP)
    tt = s.t[i:j]
    quiet_free = np.where(s.short[i:j] > -60, s.short[i:j], np.nan)
    loud.plot(tt, quiet_free, color="#257de0", lw=2)
    for sp in s.spans:
        if sp["end"] > a and sp["start"] < b:
            loud.plot([sp["start"], sp["end"]], [sp["lufs"]] * 2, color=INK, lw=1.6)
    loud.axhline(s.lufs, color=SOFT, lw=1, ls=":")
    loud.set_ylabel("loudness\nLUFS")
    loud.set_ylim(s.lufs - 12, s.lufs + 8)
    loud.text(b, s.lufs + 7.5, "blue: 3 s loudness · black: each direction's own · dotted: whole story ", ha="right", va="top", fontsize=11, color=SOFT)

    f0 = s.f0[i:j]
    ok = f0 > 0
    pitch.scatter(tt[ok], f0[ok], s=1.2, color="#6a4ce2", lw=0)
    for sp in s.spans:
        if sp["end"] > a and sp["start"] < b and not math.isnan(sp["f0_hz"]):
            pitch.plot([sp["start"], sp["end"]], [sp["f0_hz"]] * 2, color=INK, lw=1.6)
    pitch.set_yscale("log")
    low, high = np.percentile(s.f0[s.f0 > 0], [0.5, 99.5])
    pitch.set_ylim(low * 0.9, high * 1.1)
    ticks = [t_ for t_ in (50, 60, 80, 100, 120, 150, 200, 250, 300, 400, 500) if low * 0.9 < t_ < high * 1.1]
    pitch.set_yticks(ticks)
    pitch.set_yticks([], minor=True)
    pitch.set_yticklabels([str(t_) for t_ in ticks])
    pitch.set_ylabel("pitch\nHz")
    pitch.text(b, high * 1.08, "dots: pitch every 10 ms · black: each direction's median ", ha="right", va="top", fontsize=11, color=SOFT)

    mids = (s.starts + s.ends) / 2
    grid = np.arange(a, b, 1.0)
    window = 12.0
    wpm = np.array([60 * np.sum((mids > g - window / 2) & (mids <= g + window / 2)) / window for g in grid])
    edge = (grid < a + window / 2) | (grid > b - window / 2)
    rate.plot(grid[~edge], wpm[~edge], color="#00b894", lw=2)
    for sp in s.spans:
        if sp["end"] > a and sp["start"] < b:
            rate.plot([sp["start"], sp["end"]], [sp["wpm"]] * 2, color=INK, lw=1.6)
    rate.axhline(s.whole["wpm"], color=SOFT, lw=1, ls=":")
    rate.set_ylabel("pace\nwords/min")
    rate.text(b, rate.get_ylim()[1], "green: 12 s window · black: each direction's own ", ha="right", va="top", fontsize=11, color=SOFT)

    for p, q in s.pauses:
        if q > a and p < b and q - p >= 0.3:
            pause.plot([p, p], [0, q - p], color="#3d3d3d", lw=1.6, solid_capstyle="butt")
    pause.axhline(s.sentence_gap, color=SOFT, lw=1, ls=":")
    for ev in s.events:
        if "pause" in ev["tag"] and ev.get("pause_at") and a <= ev["time"] <= b:
            pause.plot([ev["pause_at"][0]] * 2, [0, ev["pause"]], color=FAULT, lw=3, solid_capstyle="butt")
            late = ev["pause_at"][0] > a + 0.9 * (b - a)
            pause.text(ev["pause_at"][0], ev["pause"] + 0.1, f"{ev['pause']:.1f} s, asked for" if late else f" {ev['pause']:.1f} s, asked for", fontsize=11,
                       va="bottom", ha="right" if late else "left", color=INK)
    pause.set_ylabel("silences\nseconds")
    pause.set_ylim(0, max(3.0, max((q - p for p, q in s.pauses), default=1) * 1.1))
    pause.set_xlabel("time, minutes:seconds")
    shade([wave, loud, pitch, rate, pause], s, a, b)
    mark_joins(axes, s, a, b)
    span = b - a
    pause.xaxis.set_major_locator(MultipleLocator(30 if span > 240 else 10))
    pause.xaxis.set_minor_locator(MultipleLocator(10 if span > 240 else 2))
    pause.xaxis.set_major_formatter(FuncFormatter(clock))
    pause.set_xlim(a, b)
    fig.subplots_adjust(left=0.06, right=0.965, top=0.93, bottom=0.05)
    fig.savefig(path, dpi=100)
    plt.close(fig)


def zoom(s, a, b, path, title, mark=None):
    plt = setup()
    a, b = max(a, 0.0), min(b, s.length)
    fig, axes = plt.subplots(4, 1, figsize=(20, 11.5), sharex=True, gridspec_kw={"height_ratios": [1.0, 1.6, 2.6, 1.5], "hspace": 0.16})
    words, wave, spec, loud = axes
    fig.suptitle(title, x=0.045, ha="left", fontsize=16, y=0.985)
    words.set_ylim(0, 3)
    words.set_yticks([])
    words.grid(False)
    for side in ("left", "bottom"):
        words.spines[side].set_visible(False)
    k0, k1 = int(np.searchsorted(s.ends, a)), int(np.searchsorted(s.starts, b))
    size = 14 if k1 - k0 < 22 else (12 if k1 - k0 < 34 else 10)
    for n, k in enumerate(range(k0, k1)):
        row = n % 3
        words.plot([s.starts[k], s.ends[k]], [0.15 + row * 0.95] * 2, color=SOFT, lw=2, solid_capstyle="butt")
        words.text(s.starts[k], 0.25 + row * 0.95, s.words[k], fontsize=size, va="bottom", ha="left", color=INK)
        if k in s.tags_at:
            spec.text(s.starts[k], 7900, " " + " ".join(f"[{t}]" for t in s.tags_at[k]), fontsize=13, fontweight="bold", va="top", ha="left",
                      color=INK, bbox={"facecolor": PAPER, "edgecolor": SOFT, "pad": 3}, zorder=6)
            for ax in (wave, spec, loud):
                ax.axvline(s.starts[k], color=INK, lw=1.2, ls=":", zorder=5)
        for ax in (wave, spec, loud):
            ax.axvline(s.starts[k], color=GRID, lw=0.8, zorder=0)
    words.set_title("Story words where the aligner put them (grey bar = the word's span)", loc="left", fontsize=12, color=SOFT)

    t, lo, hi = envelope(s, a, b, 2400)
    wave.fill_between(t, lo, hi, color="#3d3d3d", lw=0)
    peak = max(np.max(np.abs(lo)), np.max(np.abs(hi)), 0.05)
    wave.set_ylim(-peak * 1.1, peak * 1.1)
    wave.set_ylabel("waveform")
    for p, q in s.pauses:
        if q > a and p < b:
            wave.axvspan(max(p, a), min(q, b), color="#f2a600", alpha=0.18, lw=0)
            if q - p >= 0.4:
                wave.text((max(p, a) + min(q, b)) / 2, peak, f"{q - p:.2f} s", ha="center", va="top", fontsize=11, color=INK)

    i, j = int(a / HOP), int(b / HOP)
    top = s.spec_freqs <= 8000
    image = s.spec_db[top, i:j]
    spec.imshow(image, origin="lower", aspect="auto", extent=(a, b, 0, 8000), cmap="Greys",
                vmin=np.percentile(image, 99.7) - 62, vmax=np.percentile(image, 99.7))
    spec.grid(False)
    f0 = s.f0[i:j]
    ok = f0 > 0
    spec.scatter(s.t[i:j][ok], f0[ok] * 10, s=7, color="#6a4ce2", lw=0)
    spec.set_ylabel("spectrum, Hz\n(violet: pitch ×10)")
    loud.plot(s.t[i:j], np.maximum(s.moment[i:j], s.lufs - 45), color="#257de0", lw=2)
    loud.axhline(s.lufs, color=SOFT, lw=1, ls=":")
    loud.set_ylabel("loudness\nLUFS (0.4 s)")
    loud.set_ylim(s.lufs - 46, s.lufs + 10)
    loud.set_xlabel("time, minutes:seconds")
    if mark is not None:
        for ax in (wave, spec, loud):
            ax.axvline(mark, color=FAULT, lw=1.8)
    mark_joins([wave, spec, loud], s, a, b)
    from matplotlib.ticker import FuncFormatter, MultipleLocator
    loud.xaxis.set_major_locator(MultipleLocator(1 if b - a <= 14 else 5))
    loud.xaxis.set_major_formatter(FuncFormatter(lambda x, _: f"{int(x // 60)}:{x % 60:04.1f}"))
    loud.set_xlim(a, b)
    fig.subplots_adjust(left=0.07, right=0.985, top=0.92, bottom=0.06)
    fig.savefig(path, dpi=100)
    plt.close(fig)


def directions_chart(s, path):
    """Each direction's stretches against the rest of the story, one small panel per measure."""
    plt = setup()
    keys = [("wpm", "words a minute"), ("rate", "syllables a second\n(pauses left out)"), ("lufs", "loudness, LUFS"),
            ("f0_hz", "median pitch, Hz"), ("range", "pitch range, semitones"), ("voiced", "voiced share"),
            ("hnr", "harmonics-to-noise, dB"), ("cpps", "cepstral peak, dB")]
    tags = []
    for sp in s.spans:
        for t in sp["tags"]:
            if t not in tags:
                tags.append(t)
    tags.sort(key=lambda t: list(FAMILY).index(t) if t in FAMILY else 99)
    fig, axes = plt.subplots(2, 4, figsize=(20, 10.5), sharey=True)
    fig.suptitle(f"{s.id}: each direction's stretches (one dot each, bigger = longer) against the whole story (dotted line)",
                 x=0.045, ha="left", fontsize=16, y=0.985)
    for ax, (key, label) in zip(axes.flat, keys):
        for row, tag in enumerate(tags):
            for sp in s.spans:
                if tag in sp["tags"] and not math.isnan(sp[key]):
                    ax.scatter([sp[key]], [row], s=30 + 9 * min(sp["seconds"], 60), color=FAMILY.get(tag, "#9c9c9c"),
                               alpha=0.75, edgecolor=PAPER, lw=1.5, zorder=3)
        ax.axvline(s.whole[key], color=SOFT, lw=1.2, ls=":")
        ax.set_title(label, loc="left", fontsize=13)
        ax.set_yticks(range(len(tags)))
        ax.set_yticklabels(tags, fontsize=13, color=INK)
        ax.set_ylim(len(tags) - 0.5, -0.5)
        ax.grid(axis="y", visible=False)
    fig.subplots_adjust(left=0.085, right=0.985, top=0.9, bottom=0.05, hspace=0.3, wspace=0.08)
    fig.savefig(path, dpi=100)
    plt.close(fig)


# ---------------------------------------------------------------- report

def fmt(value, places=1, unit=""):
    return "–" if value is None or (isinstance(value, float) and math.isnan(value)) else f"{value:.{places}f}{unit}"


def write_report(s, folder, second_model):
    lines = []
    w = lines.append
    w(f"# Listening report: {s.id}")
    w("")
    w(f"`{s.m4a.relative_to(ROOT)}` — {clock(s.length)} ({s.length:.1f} s), {len(s.words)} words in {len(s.parts)} parts, "
      f"{s.voices}.")
    w("")
    w("These are measurements, not a listener's judgement. `scripts/README.md` says how far to trust each.")
    w("")
    w("![overview](overview.png)")
    w("")
    w("## Summary")
    w("")
    serious = [f for f in s.faults if f["serious"]]
    counts = {}
    for sp in s.spans:
        for tag, verdict, _ in sp["verdicts"]:
            counts.setdefault(tag, {}).setdefault(verdict, 0)
            counts[tag][verdict] += 1
    for ev in s.events:
        counts.setdefault(ev["tag"], {}).setdefault(ev["verdict"], 0)
        counts[ev["tag"]][ev["verdict"]] += 1
    w(f"- Words: {len(s.slips)} place(s) where the voice may not have said the story's words; {len(s.cleared)} more were the first "
      f"speech model's own mistakes, cleared by the second; {len(s.same)} were only spelling or sound-alikes.")
    w("- Directions: " + "; ".join(f"[{tag}] " + ", ".join(f"{n} {v}" for v, n in sorted(c.items())) for tag, c in counts.items()) + ".")
    w(f"- Faults: {len(serious)} to check, {len(s.faults) - len(serious)} minor notes. "
      + (" ".join(f"#{f['n']} {f['kind']} at {at(f['time'])}." for f in serious) if serious else ""))
    many = len(s.join_notes) > 6
    for note in s.join_notes:
        if many and not note["flags"]:
            continue
        w(f"- Join {note['n']} at {at(note['time'])}: " + ("; ".join(note["flags"]) if note["flags"] else "nothing stands out")
          + f" (silence {note['silence']:.2f} s, loudness {note['steps']['lufs']:+.1f} dB, pitch {note['steps']['f0']:+.1f} semitones).")
    if many:
        w(f"- Joins: {len(s.join_notes)} in all, {sum(1 for n in s.join_notes if not n['flags'])} with nothing standing out.")
    drifted = [m for m in s.part_notes if m["drift"]]
    if len(s.parts) > 1:
        w(f"- Parts: {len(drifted)} of {len(s.parts)} sit apart from their voice's usual. "
          + " ".join(f"Part {m['n']} at {at(m['start'])}: {'; '.join(m['drift'])}." for m in drifted))
    w("")
    w("## The whole story")
    w("")
    w("| Measure | Value |")
    w("|---|---|")
    w(f"| Loudness | {s.lufs:.1f} LUFS, peak {s.peak:+.1f} dBFS (true peak about {s.true_peak:+.1f} dBTP), {len(s.clips)} clipped runs |")
    spread = np.nanpercentile(s.short[s.short > -50], [10, 95])
    w(f"| Loudness range | {spread[1] - spread[0]:.1f} dB between the quiet tenth and the loud twentieth of 3 s windows |")
    w(f"| Pace | {s.whole['wpm']:.0f} words a minute with pauses, {s.whole['rate']:.2f} syllables a second without |")
    if len(s.narrators) == 1:
        w(f"| Pitch | median {s.whole['f0_hz']:.0f} Hz, range {s.whole['range']:.1f} semitones (5th to 95th percentile) |")
    for narrator in s.narrators if len(s.narrators) > 1 else []:
        mine = [sp for sp in s.spans if sp["narrator"] == narrator]
        w(f"| The {narrator} | {sum(sp['seconds'] for sp in mine):.0f} s in {sum(1 for q in s.parts if q['narrator'] == narrator)} parts: "
          f"{pooled(s, mine, 'lufs'):.1f} LUFS, {pooled(s, mine, 'wpm'):.0f} words a minute, pitch {pooled(s, mine, 'f0_hz'):.0f} Hz "
          f"with {pooled(s, mine, 'range'):.1f} semitones of range, {pooled(s, mine, 'voiced') * 100:.0f}% voiced, "
          f"harmonics-to-noise {pooled(s, mine, 'hnr'):.1f} dB |")
    w(f"| Voice quality | {s.whole['voiced'] * 100:.0f}% of speaking time voiced, harmonics-to-noise {s.whole['hnr']:.1f} dB, cepstral peak {s.whole['cpps']:.1f} dB, tilt {s.whole['tilt']:.1f} dB |")
    lengths = [q - p for p, q in s.pauses]
    w(f"| Pauses | {len(lengths)} silences of 0.15 s or more, {s.whole['pause_share'] * 100:.0f}% of the time; between sentences the median is "
      f"{s.sentence_gap:.2f} s; the longest is {max(lengths):.2f} s |")
    w(f"| Noise in the silences | {s.noise_floor:.0f} dBFS, {s.speech_level - s.noise_floor:.0f} dB under the speech |")
    w("")

    w("## Words")
    w("")
    w("The first transcript is the aligner's (`part-NN.words.json`, model `small.en`). "
      + (f"Each place it differed from the text was listened to again with `{second_model}`, which was shown nothing but the audio." if second_model
         else "The second pass was skipped, so these may be the speech model's mistakes and not the voice's."))
    w("")
    if s.slips:
        w("### Places to listen to")
        w("")
        w("| # | Time | Story says | First model heard | Second model heard | Reading |")
        w("|---|---|---|---|---|---|")
        for item in s.slips:
            n = next(f["n"] for f in s.faults if f["kind"] == "word" and abs(f["time"] - item["at"]) < 1e-6)
            second = "; ".join(f"“{a}” → “{b}”" for a, b in item.get("second_diff", [])) or "–"
            reading = ("both models hear the same wrong thing: likely the voice" if item.get("agree")
                       else "both models miss the story's word but disagree on what was said: likely slurred or swallowed" if second_model
                       else "unchecked")
            w(f"| {n} | {at(item['at'])} | {item['story']} | {item['first_heard']} | {second} | {reading} |")
        w("")
        for item in s.slips:
            w(f"- {at(item['at'])} in context: “{item['context']}”" + (f" — second model, whole clip: “{item['second_heard']}”" if "second_heard" in item else ""))
        w("")
    else:
        w("No place where two speech models both failed to hear the story's words.")
        w("")
    if s.cleared:
        w("### The first model's own mistakes")
        w("")
        w("The second model heard the story's words here, so the voice very probably said them.")
        w("")
        for item in s.cleared:
            w(f"- {at(item['at'])}: story “{item['story']}”, first model “{item['first_heard']}”, second model: “{item['second_heard']}”")
        w("")
    if s.same:
        w("### Spelling and sound-alikes (not differences)")
        w("")
        w(", ".join(f"{a}/{b} at {at(t)}" for t, a, b in s.same) + ".")
        w("")
    if s.name_hearings:
        w("### Names")
        w("")
        w("How the first model spelled each name each time. Steady spelling says the name is said the same way every time; it "
          "cannot say that way is right. A spelling in brackets is a place the models did not match the text.")
        w("")
        for name, hearings in s.name_hearings.items():
            kinds = {}
            for _, got in hearings:
                kinds[got] = kinds.get(got, 0) + 1
            odd = [f"{got} at {at(t)}" for t, got in hearings if normal(got) not in (normal(name), normal(name) + "s")]
            w(f"- {name}: {len(hearings)} times — " + ", ".join(f"“{k}” ×{v}" for k, v in sorted(kinds.items(), key=lambda kv: -kv[1]))
              + (". Odd ones: " + "; ".join(odd) if odd else ""))
        w("")

    w("## Directions")
    w("")
    w("![directions](directions.png)")
    w("")
    w("### By direction")
    w("")
    w("Every stretch under a direction, pooled, against every stretch not under it."
      + (" With two voices this table mixes them; the verdicts below compare each stretch with the same voice only." if len(s.narrators) > 1 else ""))
    w("")
    w("| Direction | Stretches | Seconds | Words/min | Syll/s | Loudness | Pitch | Pitch range | Voiced | HNR | Cepstral peak | Share paused |")
    w("|---|---|---|---|---|---|---|---|---|---|---|---|")
    tags = []
    for sp in s.spans:
        for t in sp["tags"]:
            if t not in tags:
                tags.append(t)
    def row(name, chosen):
        return (f"| {name} | {len(chosen)} | {sum(sp['seconds'] for sp in chosen):.0f} | {pooled(s, chosen, 'wpm'):.0f} | {pooled(s, chosen, 'rate'):.2f} | "
                f"{pooled(s, chosen, 'lufs'):.1f} | {pooled(s, chosen, 'f0_hz'):.0f} Hz | {pooled(s, chosen, 'range'):.1f} st | "
                f"{pooled(s, chosen, 'voiced') * 100:.0f}% | {pooled(s, chosen, 'hnr'):.1f} | {pooled(s, chosen, 'cpps'):.1f} | {pooled(s, chosen, 'pause_share') * 100:.0f}% |")
    w(row("whole story", s.spans))
    for tag in tags:
        w(row(f"[{tag}]", [sp for sp in s.spans if tag in sp["tags"]]))
        w(row(f"not [{tag}]", [sp for sp in s.spans if tag not in sp["tags"]]))
    w("")
    w("### Stretch by stretch")
    w("")
    w("“Performed” means the cues that define the direction moved the right way by an audible amount against the rest of the story; "
      "“partly” that some did; “not heard” that none did; “opposite” that they moved the wrong way.")
    w("")
    for sp in s.spans:
        opening = " ".join(s.words[sp["first"]:sp["first"] + 6])
        w(f"**{at(sp['start'])}–{at(sp['end'])} [{'] ['.join(sp['tags'])}]**" + (f" (after [{sp['after']}])" if sp.get("after") else "")
          + f" “{opening}…” ({sp['words']} words, part {sp['part'] + 1}"
          + (f", the {sp['narrator']}" if len(s.narrators) > 1 else "") + ")")
        w("")
        w(f"- {sp['wpm']:.0f} words/min, {sp['rate']:.2f} syll/s, {sp['lufs']:.1f} LUFS, pitch {fmt(sp['f0_hz'], 0)} Hz with {sp['range']:.1f} st range, "
          f"{sp['voiced'] * 100:.0f}% voiced, HNR {fmt(sp['hnr'])} dB, cepstral peak {fmt(sp['cpps'])} dB, tilt {fmt(sp['tilt'])} dB, "
          f"{sp['pause_share'] * 100:.0f}% paused (longest {max((q - p for p, q in sp['pauses']), default=0):.2f} s)")
        for tag, verdict, note in sp["verdicts"]:
            w(f"- [{tag}]: **{verdict}** — {note}")
        w("")
    if s.events:
        w("### Moments")
        w("")
        for ev in s.events:
            k = ev["word"]
            w(f"- {at(ev['time'])} [{ev['tag']}] before “{' '.join(s.words[k:k + 4])}”: **{ev['verdict']}** — {ev['note']}. Picture: `{ev.get('png', '')}`")
        w("")

    w("## Joins between parts")
    w("")
    w(f"The last and the first {JOIN_WINDOW:.0f} s on each side. A step at a join is only a fault if the directions on both sides are alike.")
    w("")
    w("Pitch is counted in semitones from each voice's own centre, so a step between two voices means one is reading higher in its range than the other.")
    w("")
    w("| Join | Time | Voice | Silence (asked) | Directions | Loudness | Pitch | Pace | Tilt | HNR | Cepstral peak |")
    w("|---|---|---|---|---|---|---|---|---|---|---|")
    for note in s.join_notes:
        b, a = note["before"], note["after"]
        w(f"| {note['n']} | {at(note['time'])} | {note['voices']} | {note['silence']:.2f} s ({note['asked']:.1f}) | [{'+'.join(note['tags_before'])}] → [{'+'.join(note['tags_after'])}] | "
          f"{b['lufs']:.1f} → {a['lufs']:.1f} LUFS ({note['steps']['lufs']:+.1f}) | {b['f0_hz']:.0f} → {a['f0_hz']:.0f} Hz ({note['steps']['f0']:+.1f} st) | "
          f"{b['rate']:.2f} → {a['rate']:.2f} syll/s ({note['steps']['rate'] * 100:+.0f}%) | {b['tilt']:.1f} → {a['tilt']:.1f} dB | "
          f"{b['hnr']:.1f} → {a['hnr']:.1f} dB | {b['cpps']:.1f} → {a['cpps']:.1f} dB |")
    w("")
    for note in s.join_notes:
        if note["flags"] or not many:
            w(f"- Join {note['n']}: " + ("; ".join(note["flags"]) if note["flags"] else "no step big enough to flag")
              + (f". Picture: `{note['png']}`" if note.get("png") else "."))
    w("")
    if len(s.parts) > 1:
        w("### Part by part")
        w("")
        w("Each part is a separate take. A voice should sound like itself in every one of its parts; parts under four seconds are too short to say.")
        w("")
        w("| Part | Time | Voice | Seconds | Loudness | Pitch | Words/min | Apart from its usual |")
        w("|---|---|---|---|---|---|---|---|")
        for m in s.part_notes:
            usual = m.get("usual")
            against = (f" ({m['lufs'] - usual['lufs']:+.1f})", f" ({m['f0'] - usual['f0']:+.1f} st)") if usual and m["seconds"] >= 4 else ("", "")
            w(f"| {m['n']} | {at(m['start'])} | {m['narrator']} | {m['seconds']:.1f} | {m['lufs']:.1f} LUFS{against[0]} | {fmt(m['f0_hz'], 0)} Hz{against[1]} | "
              f"{m['wpm']:.0f} | {'; '.join(m['drift']) or '–'} |")
        w("")
    w(f"For scale, from one sentence to the next inside a part the loudness wobbles by {s.step_spread[0]:.1f} dB and the pitch by {s.step_spread[1]:.1f} semitones (standard deviation).")
    w("")

    w("## Faults")
    w("")
    if not s.faults:
        w("None found.")
    else:
        w("| # | Time | Kind | What | Picture |")
        w("|---|---|---|---|---|")
        for f in s.faults:
            w(f"| {f['n']} | {at(f['time'])} | {f['kind']}{'' if f['serious'] else ' (minor)'} | {f['text']} | {('`' + f['png'] + '`') if f.get('png') else '–'} |")
    w("")
    w("Checked and clean unless listed: clipping, digital dropouts, silences no direction asked for, loudness or pitch jumps "
      "between sentences, voiced stretches more than an octave from the voice's centre, sound belonging to no word, repeated phrases, "
      "words the aligner had to stretch.")
    w("")
    if getattr(s, "opinions", None):
        w("## Second opinions from small models")
        w("")
        if "mood" in s.opinions:
            story = s.opinions["mood"]
            w(f"A speech-emotion model (`{EMOTION_MODEL}`) scores each stretch from 0 to 1 for how roused the voice sounds "
              "(calm to excited), how commanding (meek to forceful) and how pleasant (unhappy to happy). It was trained on acted and "
              "spoken American English, not on narration, so read the numbers against each other, not as absolutes. “Spread” is how "
              "much the score moves between ten-second pieces of the same stretch; a difference smaller than the spread means nothing. "
              "Roused and commanding are steady and follow the directions; pleasant is the weakest of the three.")
            w("")
            w(f"Whole story: roused {story[0]:.2f}, commanding {story[1]:.2f}, pleasant {story[2]:.2f}.")
            w("")
            w("| Time | Direction | Roused | Commanding | Pleasant | Spread (roused / pleasant) |")
            w("|---|---|---|---|---|---|")
            for sp in s.spans:
                m, sd = sp["mood"], sp["mood_spread"]
                w(f"| {at(sp['start'])} | [{'+'.join(sp['tags'])}]{' after [' + sp['after'] + ']' if sp.get('after') else ''} | {m[0]:.2f} ({m[0] - story[0]:+.2f}) | "
                  f"{m[1]:.2f} | {m[2]:.2f} ({m[2] - story[2]:+.2f}) | {sd[0]:.2f} / {sd[2]:.2f} |")
            w("")
            w("| Direction | Roused | Commanding | Pleasant |")
            w("|---|---|---|---|")
            seen = []
            for sp in s.spans:
                for tag in sp["tags"]:
                    if tag not in seen:
                        seen.append(tag)
            for tag in seen:
                chosen = [sp for sp in s.spans if tag in sp["tags"]]
                total = sum(sp["seconds"] for sp in chosen)
                m = sum(sp["mood"] * sp["seconds"] for sp in chosen) / total
                w(f"| [{tag}] ×{len(chosen)} | {m[0]:.2f} ({m[0] - story[0]:+.2f}) | {m[1]:.2f} | {m[2]:.2f} ({m[2] - story[2]:+.2f}) |")
            w("")
        else:
            w(f"The emotion model did not run: {s.opinions.get('mood_error')}")
            w("")
        if "names" in s.opinions:
            w(f"A phoneme recogniser (`{PHONE_MODEL}`) writes down the sounds it hears under each name, in phonetic letters, knowing "
              "nothing of the spelling. It drops and swaps single sounds often (th/f, n/m, a lost first syllable), so one odd reading is "
              "noise; the same reading several times is how the name is said. Look for a name whose stressed vowel changes between readings.")
            w("")
            for name, readings in s.opinions["names"].items():
                w(f"- {name} ×{len(readings)}: " + ", ".join(f"/{sounds}/ {at(a)}" for a, length, sounds in readings))
            w("")
        else:
            w(f"The phoneme recogniser did not run: {s.opinions.get('names_error')}")
            w("")
    w("## Pictures")
    w("")
    w("- `overview.png`: the whole story.")
    w("- `part-NN.png`: the same, for one part alone (parts of ten seconds or more).")
    w("- `directions.png`: each direction's stretches against the story.")
    w("- `join-N.png`: around a join" + (" (only the joins flagged above, and every voice change inside a scene)." if many else "."))
    w("- `fault-NN-….png`, `moment-….png`: close-ups, with the words, the spectrum and the pitch.")
    (folder / "report.md").write_text("\n".join(lines) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("story")
    parser.add_argument("--pack", default=DEFAULT_PACK)
    parser.add_argument("--no-second-pass", action="store_true")
    parser.add_argument("--second-model", default="turbo")
    parser.add_argument("--opinions", action="store_true")
    args = parser.parse_args()
    second = None if args.no_second_pass else args.second_model

    s = load(args.story, args.pack)
    folder = OUT / args.story if args.pack == DEFAULT_PACK else OUT / args.pack / args.story
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("*.png"):
        old.unlink()
    measure(s)
    spans(s)
    judge(s)
    word_check(s, second)
    find_faults(s)
    joins(s)
    if args.opinions:
        opinions(s)

    overview(s, folder / "overview.png")
    for n, part in enumerate(s.parts, 1):
        if part["length"] < 10 and len(s.parts) > 6:
            continue
        overview(s, folder / f"part-{n:02d}.png", part["offset"], min(part["offset"] + part["length"], s.length),
                 f"{s.id}: part {n}, {clock(part['offset'])} to {clock(part['offset'] + part['length'])}")
    directions_chart(s, folder / "directions.png")
    for note in s.join_notes:
        if len(s.join_notes) > 6 and not note["flags"] and note["asked"] >= JOIN_GAP:
            continue
        note["png"] = f"join-{note['n']}.png"
        zoom(s, note["time"] - 6, note["time"] + 6, folder / f"join-{note['n']}.png",
             f"{s.id}: join {note['n']} at {at(note['time'])} (dashed, {note['voices']}) — {note['silence']:.2f} s of silence, "
             f"loudness {note['steps']['lufs']:+.1f} dB, pitch {note['steps']['f0']:+.1f} semitones across it")
    for ev in s.events:
        ev["png"] = f"moment-{ev['tag'].replace(' ', '-')}-{int(ev['time']):04d}.png"
        zoom(s, ev["time"] - 5, ev["time"] + 5, folder / ev["png"], f"{s.id}: [{ev['tag']}] at {at(ev['time'])} — {ev['verdict']}: {ev['note']}", ev["time"])
    drawn = 0
    for f in s.faults:
        if f["serious"] or drawn < 12:
            f["png"] = f"fault-{f['n']:02d}-{f['kind'].replace(' ', '-')}.png"
            zoom(s, f["a"], f["b"], folder / f["png"], f"{s.id}: fault {f['n']}, {f['kind']} at {at(f['time'])} — {f['text'][:150]}", f["time"])
            drawn += 0 if f["serious"] else 1
    write_report(s, folder, second)

    serious = [f for f in s.faults if f["serious"]]
    print(f"{s.id}: {clock(s.length)}, {s.lufs:.1f} LUFS, peak {s.peak:+.1f} dBFS, {s.whole['wpm']:.0f} words/min, {s.voices}")
    print(f"  words: {len(s.slips)} to listen to, {len(s.cleared)} cleared by the second model, {len(s.same)} spelling or sound-alike")
    for item in s.slips:
        print(f"    {at(item['at'])}  story “{item['story']}”  heard “{item['first_heard']}”"
              + (" / “" + "; ".join(b for _, b in item["second_diff"]) + "”" if item.get("second_diff") else ""))
    tally = {}
    for sp in s.spans:
        for tag, verdict, _ in sp["verdicts"]:
            tally.setdefault(tag, []).append(verdict)
    for ev in s.events:
        tally.setdefault(ev["tag"], []).append(f"{ev['verdict']} ({ev['pause']:.1f} s)" if "pause" in ev["tag"] else ev["verdict"])
    for tag, verdicts in tally.items():
        print(f"  [{tag}]: " + ", ".join(f"{verdicts.count(v)} {v}" for v in dict.fromkeys(verdicts)))
    for m in s.part_notes:
        if m["drift"]:
            print(f"  part {m['n']} at {at(m['start'])} ({m['narrator']}): " + "; ".join(m["drift"]))
    for note in s.join_notes:
        if len(s.join_notes) > 6 and not note["flags"]:
            continue
        print(f"  join {note['n']} at {at(note['time'])} ({note['voices']}): silence {note['silence']:.2f} s, loudness {note['steps']['lufs']:+.1f} dB, "
              f"pitch {note['steps']['f0']:+.1f} st" + (" — " + "; ".join(note["flags"]) if note["flags"] else ""))
    print(f"  faults: {len(serious)} to check, {len(s.faults) - len(serious)} minor")
    for f in serious:
        print(f"    #{f['n']} {at(f['time'])} {f['kind']}: {f['text'][:110]}")
    print(f"  report: {folder / 'report.md'}")


if __name__ == "__main__":
    main()
