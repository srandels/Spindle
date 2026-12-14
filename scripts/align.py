#!/usr/bin/env python3
"""Finds when each word of a generated part is spoken.

  python3 scripts/align.py scratch/narration/theseus/part-*.mp3

writes part-NN.words.json beside each part-NN.mp3, using a small speech model
that runs on this machine (pip install faster-whisper). Needs ffmpeg.
"""
import json, pathlib, subprocess, sys
import numpy as np
from faster_whisper import WhisperModel

model = WhisperModel("small.en", device="cpu", compute_type="int8")
for name in sys.argv[1:]:
    mp3 = pathlib.Path(name)
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(mp3), "-f", "f32le", "-ac", "1", "-ar", "16000", "-"],
                         check=True, capture_output=True).stdout
    audio = np.frombuffer(raw, dtype=np.float32)
    def hear(lo, hi):
        clip = audio[int(lo * 16000):int(hi * 16000)]
        segments, _ = model.transcribe(clip, word_timestamps=True, beam_size=5)
        return [{"text": w.word.strip(), "type": "word", "start": round(w.start + lo, 3), "end": round(w.end + lo, 3)}
                for s in segments for w in s.words]

    words = hear(0, len(audio) / 16000)
    # The model sometimes skips a sentence and leaves a hole. Listen again to any long silence
    # between words; if it was a real pause, nothing more is found there.
    filled = []
    for k, word in enumerate(words):
        filled.append(word)
        if k + 1 < len(words) and words[k + 1]["start"] - word["end"] >= 2.0:
            extra = hear(word["end"] + 0.05, words[k + 1]["start"] - 0.05)
            if extra:
                print(f"  heard again at {word['end']:.1f} s:", " ".join(w["text"] for w in extra))
            filled += extra
    words = filled
    mp3.with_suffix(".words.json").write_text(json.dumps(words))
    print(mp3, len(words), "words, last ends", words[-1]["end"], "of", round(len(audio) / 16000, 2))
