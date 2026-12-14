"""python3 -m unittest scripts/test_narration.py

Calls no service and spends nothing. Tests that work on sound need numpy and
scipy, and one needs ffmpeg as well; without them they are skipped.
"""
import contextlib
import importlib.util
import io
import json
import pathlib
import shutil
import sys
import tempfile
import types
import unittest
from unittest import mock

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import narration

HAS_NUMPY = all(importlib.util.find_spec(m) for m in ("numpy", "scipy"))
HAS_FFMPEG = all(shutil.which(m) for m in ("ffmpeg", "ffprobe"))


class SettleTests(unittest.TestCase):
    def after(self, levels, usual=-24.0):
        return [level + gain for level, gain in zip(levels, narration.settle(levels, usual))]

    def test_ordinary_sentences_are_left_alone(self):
        self.assertEqual(narration.settle([-24.0, -25.5, -22.0, -24.8], -24.0), [0.0, 0.0, 0.0, 0.0])

    def test_a_whisper_then_full_voice_no_longer_jumps(self):
        # Theseus at 2:40 and Persephone at 7:51: a whisper, then the voice back 7 to 10 dB louder.
        for whisper, voice in ((-31.0, -23.7), (-32.0, -22.1)):
            out = self.after([-24.0, whisper, whisper, voice, -24.0])
            self.assertLessEqual(out[3] - out[2], 4.0)
            self.assertLess(out[2], out[3], "a whisper stays quieter than the voice")

    def test_a_dramatic_passage_keeps_its_lift(self):
        out = self.after([-24.0, -24.5, -19.8, -20.0, -24.0])
        self.assertGreaterEqual(out[2] - out[1], 3.5)

    def test_no_sentence_is_moved_more_than_six_decibels(self):
        for gain in narration.settle([-24.0, -45.0, -10.0, -24.0], -24.0):
            self.assertLessEqual(abs(gain), 6.0)

    def test_a_sentence_with_no_sound_is_left_alone(self):
        self.assertEqual(narration.settle([-24.0, float("-inf"), -24.0], -24.0), [0.0, 0.0, 0.0])


@unittest.skipUnless(HAS_NUMPY, "needs numpy and scipy")
class HoldPeaksTests(unittest.TestCase):
    def test_one_loud_moment_is_held_and_the_rest_is_untouched(self):
        import numpy as np
        rate = 44100
        track = 0.2 * np.sin(np.arange(rate * 2) * 2 * np.pi * 200 / rate).astype(np.float32)
        track[rate:rate + 200] *= 6.0  # a 5 ms burst to 1.2, as in Psyche's "Hans"
        ceiling = 10 ** (-1.0 / 20)
        out = narration.hold_peaks(track, rate, ceiling)
        self.assertLessEqual(float(np.max(np.abs(out))), ceiling + 1e-6)
        self.assertTrue(np.array_equal(out[: rate // 2], track[: rate // 2]), "speech away from the peak keeps its level")
        self.assertTrue(np.array_equal(out[-rate // 2:], track[-rate // 2:]))

    def test_a_track_under_the_ceiling_is_returned_as_it_was(self):
        import numpy as np
        track = 0.3 * np.ones(1000, dtype=np.float32)
        self.assertTrue(np.array_equal(narration.hold_peaks(track, 44100, 0.89), track))


class PackTests(unittest.TestCase):
    def test_paths_follow_the_pack(self):
        self.assertEqual(narration.out_dir("greek").parts[-3:], ("Packs", "Greek", "Narration"))
        self.assertEqual(narration.out_dir("hindu").parts[-3:], ("Packs", "Hindu", "Narration"))

    def test_a_folder_named_in_its_own_way_is_found(self):
        with tempfile.TemporaryDirectory() as tmp, mock.patch.object(narration, "ROOT", pathlib.Path(tmp)):
            (pathlib.Path(tmp) / "Packs" / "WestAfrican").mkdir(parents=True)
            self.assertEqual(narration.out_dir("westafrican").parts[-2:], ("WestAfrican", "Narration"))

    def test_a_pack_is_named_by_its_id_and_nothing_else(self):
        for name in ("../elsewhere", "Greek", "", "a/b"):
            with self.assertRaises(SystemExit):
                narration.out_dir(name)

    def test_two_packs_with_a_story_of_one_name_are_worked_on_apart(self):
        self.assertNotEqual(narration.work_dir("greek", "flood"), narration.work_dir("norse", "flood"))
        self.assertEqual(narration.work_dir("greek", "theseus"), narration.SCRATCH / "theseus", "takes already paid for stay where they are")

    def test_the_story_is_asked_of_its_own_pack(self):
        with tempfile.TemporaryDirectory() as tmp, mock.patch.object(narration, "SCRATCH", pathlib.Path(tmp)):
            def run(command, **_):
                self.assertEqual(command[:5], ["swift", "run", "--package-path", str(narration.ROOT / "Packs"), "loom-preview"])
                self.assertEqual(command[5:9], ["--pack", "norse", "words", "flood"])
                pathlib.Path(command[9]).write_text('{"words": ["One"]}')
            with mock.patch.object(narration.subprocess, "run", run):
                self.assertEqual(narration.story("norse", "flood"), {"words": ["One"]})


class SingleTests(unittest.TestCase):
    """One recording of a whole story, in a person's own voice."""
    data = {"words": ["Once", "there", "was", "a", "ship."], "narrators": {"0": "man", "3": "woman"},
            "voiceDirections": {"0": ["softly"]}, "scenes": [{"firstWord": 0, "wordCount": 5}]}

    def setUp(self):
        self.tmp = pathlib.Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.tmp)
        (self.tmp / "Packs" / "Norse").mkdir(parents=True)
        for name, value in (("ROOT", self.tmp), ("SCRATCH", self.tmp / "scratch"), ("story", lambda pack, story_id: self.data)):
            patch = mock.patch.object(narration, name, value)
            patch.start()
            self.addCleanup(patch.stop)
        self.sound = self.tmp / "mine.m4a"
        self.sound.write_bytes(b"sound")
        self.out = self.tmp / "Packs" / "Norse" / "Narration"

    def args(self, **more):
        return types.SimpleNamespace(**{"story": "flood", "audio": str(self.sound), "pack": "norse", "replace": False,
                                        "as_recorded": False, "gap": 0.6, "answer_gap": 0.3, **more})

    def hear(self, audio):
        words = [{"text": w, "start": k * 0.5, "end": k * 0.5 + 0.4} for k, w in enumerate(self.data["words"])]
        audio.with_suffix(".words.json").write_text(json.dumps(words))

    def test_the_whole_story_is_one_part(self):
        built = []
        with mock.patch.object(narration, "to_wav", lambda source, target: target.write_bytes(source.read_bytes())), \
                mock.patch.object(narration, "hear", self.hear), \
                mock.patch.object(narration, "assemble", lambda data, folder, args: built.append((folder, args.story))), \
                contextlib.redirect_stdout(io.StringIO()) as said:
            narration.cmd_single(self.args())
        folder = built[0][0]
        self.assertEqual((folder / "part-01.txt").read_text().split(), self.data["words"])
        self.assertEqual((folder / "part-01.wav").read_bytes(), b"sound")
        self.assertEqual([m["part"] for m in json.loads((folder / "parts.json").read_text())], ["part-01"])
        self.assertNotEqual(folder, narration.work_dir("norse", "flood"), "never among the parts of a generated telling")
        printed = said.getvalue()
        credits = json.loads(printed[printed.index("{"):printed.rindex("}") + 1])
        self.assertEqual(credits["licence"], "CC-BY-4.0")
        self.assertEqual(set(credits["narrators"]), {"man", "woman"})
        self.assertFalse(credits["narrators"]["man"]["generated"])

    def test_a_story_without_named_narrators_has_one(self):
        self.assertEqual(set(narration.credits_skeleton({"words": ["One"]})["narrators"]), {"narrator"})

    def test_a_recording_already_there_is_not_written_over(self):
        self.out.mkdir()
        (self.out / "flood.m4a").write_bytes(b"theirs")
        with mock.patch.object(narration, "assemble") as assemble, self.assertRaises(SystemExit):
            narration.cmd_single(self.args())
        assemble.assert_not_called()

    def test_a_file_that_is_not_there_is_said_plainly(self):
        with self.assertRaises(SystemExit) as stop:
            narration.cmd_single(self.args(audio=str(self.tmp / "none.wav")))
        self.assertIn("none.wav", str(stop.exception))

    @unittest.skipUnless(HAS_NUMPY and HAS_FFMPEG, "needs numpy, scipy and ffmpeg")
    def test_from_a_recording_to_the_files_the_app_reads(self):
        import wave
        import numpy as np
        rate = 22050
        tone = 0.1 * np.sin(np.arange(rate * 3) * 2 * np.pi * 220 / rate)
        self.sound = self.tmp / "mine.wav"
        with wave.open(str(self.sound), "wb") as f:
            f.setnchannels(1), f.setsampwidth(2), f.setframerate(rate)
            f.writeframes((tone * 32767).astype("<i2").tobytes())
        with mock.patch.object(narration, "hear", self.hear), contextlib.redirect_stdout(io.StringIO()):
            narration.cmd_single(self.args())
        timings = json.loads((self.out / "flood.timings.json").read_text())
        self.assertEqual(len(timings["starts"]), 5)
        self.assertEqual(timings["ends"][-1], 2.4)
        self.assertAlmostEqual(narration.duration(self.out / "flood.m4a"), 3.6, delta=0.1)


if __name__ == "__main__":
    unittest.main()
