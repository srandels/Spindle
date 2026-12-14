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
    segments, _ = model.transcribe(audio, word_timestamps=True, beam_size=5, condition_on_previous_text=True)
    words = [{"text": w.word.strip(), "type": "word", "start": round(w.start, 3), "end": round(w.end, 3)}
             for s in segments for w in s.words]
    mp3.with_suffix(".words.json").write_text(json.dumps(words))
    print(mp3, len(words), "words, last ends", words[-1]["end"], "of", round(len(audio) / 16000, 2))
