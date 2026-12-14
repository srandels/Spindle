"""python3 -m unittest scripts/test_narration.py"""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import narration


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


if __name__ == "__main__":
    unittest.main()
