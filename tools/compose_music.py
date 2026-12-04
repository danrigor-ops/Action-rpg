#!/usr/bin/env python3
"""Render Grimhollow's original cartridge-style soundtrack (Python 3 + FFmpeg).

A score is tempo, chords, eighth-note melody, and arrangement. A dot is a
rest, an underscore holds the previous note. No samples or external music.
"""
from array import array
from math import ceil, exp, pi, sin, tanh
from pathlib import Path
from random import Random
from tempfile import TemporaryDirectory
import re
import sys
import subprocess
import wave

RATE = 22050
MUSIC = Path(__file__).resolve().parents[1] / "audio" / "music"
# Bass MIDI note and the upper three voices. Slash chords get their own bass.
CHORDS = {
    "Dm": (38, (62, 65, 69)), "Dm/A": (33, (62, 65, 69)),
    "Bb": (34, (62, 65, 70)), "Bbmaj7": (34, (57, 62, 65)),
    "F": (41, (60, 65, 69)), "F/A": (33, (60, 65, 69)),
    "C": (36, (60, 64, 67)), "C/E": (40, (60, 64, 67)),
    "A": (33, (61, 64, 69)), "A7": (33, (61, 64, 67)),
    "Gm": (43, (58, 62, 67)), "Eb": (39, (58, 63, 67)),
}
SCORE = {
    # Ray's four-note call (D F A G) recurs in the film and boss music.
    "title": (104, "Dm Bb F C Dm Gm Bb A7", [
        "D5 . F5 A5 G5 _ F5 E5", "F5 _ . D5 C5 . D5 F5",
        "A5 _ G5 F5 E5 . F5 A5", "G5 _ _ . E5 D5 C5 .",
        "D5 . F5 A5 C6 _ A5 G5", "Bb5 _ A5 G5 D5 _ F5 G5",
        "A5 _ F5 D5 F5 _ D5 C5", "E5 . C#5 E5 G5 _ E5 .",
    ], "march"),
    "opening": (96, "Dm Bbmaj7 F/A A7", [
        ". . D5 _ F5 . A5 G5", "F5 _ . D5 . . C5 .",
        ". F5 A5 _ . G5 F5 .", "E5 _ C#5 _ E5 . D5 _",
    ], "film"),
    "transfer": (112, "Dm A7", [
        ". D5 . F5 A5 G5 _ .", "E5 . C#5 E5 G5 A5 C#6 D6",
    ], "film"),
    "melaka": (88, "F C/E Dm Bb F/A Gm C F", [
        ". A4 C5 . F5 _ E5 D5", "C5 _ G4 . E5 _ D5 .",
        "A4 D5 F5 _ A5 . G5 F5", "D5 _ F5 . C5 _ Bb4 .",
        ". C5 F5 . A5 _ G5 E5", "D5 G5 _ F5 D5 _ Bb4 .",
        "C5 . D5 E5 G5 _ E5 G5", "F5 _ C5 . A4 _ _ .",
    ], "shop"),
    "cinder": (114, "Dm F Bb C Dm Gm A7 Dm", [
        "A4 . D5 F5 A5 . G5 F5", "E5 . F5 A5 C6 _ A5 .",
        "Bb5 A5 F5 . D5 F5 D5 .", "E5 G5 _ E5 D5 . C5 E5",
        "D5 F5 A5 _ C6 A5 G5 F5", "G5 _ D5 F5 G5 A5 Bb5 .",
        "A5 G5 E5 C#5 E5 G5 Bb5 A5", "D5 _ . F5 D5 _ A4 .",
    ], "travel"),
    "furnace": (110, "Dm Dm/A Eb Dm Bb Gm Eb A7", [
        "D5 . . A4 . F5 _ .", "E5 . . D5 . A4 Bb4 .",
        "G4 _ . Bb4 Eb5 . D5 C5", "A4 . D5 _ . F5 E5 .",
        "F5 _ D5 . Bb4 . F5 .", "G5 . D5 . G4 _ Bb4 .",
        "Eb5 G5 _ . Bb4 . C5 D5", "C#5 E5 _ . G5 E5 C#5 .",
    ], "machine"),
    "boss": (150, "Dm Eb Dm/A A7 Bb Gm Eb A7", [
        "D5 D5 F5 A5 G5 F5 D5 .", "Eb5 G5 Bb5 . A5 G5 Eb5 G5",
        "D5 F5 A5 C6 D6 C6 A5 G5", "E5 G5 A5 Bb5 A5 G5 E5 C#5",
        "F5 . Bb5 A5 F5 D5 F5 Bb5", "G5 . D6 Bb5 G5 A5 Bb5 G5",
        "Eb5 F5 G5 Bb5 D6 Bb5 G5 Eb5", "A5 _ Bb5 A5 G5 E5 C#5 E5",
    ], "battle"),
    "coda": (82, "F Bb Dm C Gm Bb C F", [
        "A4 _ C5 F5 _ A5 G5 F5", "D5 _ F5 . Bb5 _ A5 F5",
        "A5 _ F5 E5 D5 _ C5 A4", "G4 C5 _ G5 E5 . D5 C5",
        "Bb4 D5 _ G5 _ F5 D5 .", "F5 _ Bb5 A5 F5 _ D5 .",
        "E5 _ G5 A5 G5 . E5 C5", "F5 _ _ . C5 _ F4 _",
    ], "shop"),
}

def midi(token):
    match = re.fullmatch(r"([A-G])([b#]?)([0-9])", token)
    key, accidental, octave = match.groups()
    return 12 * (int(octave) + 1) + "C D EF G A B".index(key) + {"b": -1, "#": 1, "": 0}[accidental]

def render(tag):
    bpm, chords, melody, style = SCORE[tag]
    chords = chords.split()
    assert len(chords) == len(melody)
    eighth = 30 / bpm
    length = len(chords) * 8 * eighth
    n = round({"opening": 11.5, "transfer": 5.65}.get(tag, length) * RATE)
    left, right = [0.0] * n, [0.0] * n
    rng = Random(97)

    def note(at, duration, key, amp, pan, voice):
        hz = 440 * 2 ** ((key - 69) / 12)
        start = round(at * RATE)
        frames = min(n - start, ceil(duration * RATE))
        gains = amp * (1 - max(pan, 0)), amp * (1 + min(pan, 0))
        for i in range(frames):
            t = i / RATE
            p = (hz * t) % 1
            if voice == "bass":
                signal = 1 - 4 * abs(p - 0.5)
            else:
                width = 0.25 if voice == "lead" else 0.125
                # Pulse with a small triangle component to soften upper notes.
                signal = 0.73 * (1 - width if p < width else -width) + 0.27 * (1 - 4 * abs(p - 0.5))
            env = min(1, t / 0.008, (duration - t) / 0.018) * exp(-t * (3 if voice != "lead" else 1.6))
            sample = signal * env
            left[start + i] += sample * gains[0]
            right[start + i] += sample * gains[1]

    def drum(at, kind, amp):
        duration = {"kick": 0.115, "snare": 0.085, "hat": 0.038, "click": 0.056}[kind]
        start = round(at * RATE)
        held = 0
        for i in range(min(n - start, round(duration * RATE))):
            t = i / RATE
            if i % 3 == 0:
                held = rng.choice((-1.0, 1.0))
            signal = sin(2 * pi * (47 * t + 2.6 * (1 - exp(-24 * t)))) if kind == "kick" else held
            sample = signal * amp * min(t / 0.002, 1) * exp(-4 * t / duration) * (1 - t / duration)
            left[start + i] += sample * (0.86 if kind == "hat" else 1)
            right[start + i] += sample

    for bar, (chord, line) in enumerate(zip(chords, melody)):
        bass, triad = CHORDS[chord]
        tokens = line.split()
        assert len(tokens) == 8, (tag, bar, tokens)
        for step, token in enumerate(tokens):
            t = (bar * 8 + step) * eighth
            if token not in ("_", "."):
                hold = 1
                while step + hold < 8 and tokens[step + hold] == "_":
                    hold += 1
                pitch = midi(token)
                note(t, (hold - 0.12) * eighth, pitch, 0.48, -0.12, "lead")
                if style in ("film", "shop"):
                    note(t + 1.5 * eighth, 0.58 * eighth, pitch - 12, 0.075, 0.48, "echo")
            bass_steps = (0, 4) if style == "film" else (0, 3, 4, 6) if style in ("battle", "machine", "travel") else (0, 2, 4, 6)
            if step in bass_steps:
                key = bass + (7 if step == 3 else 12 if step == 6 else 0)
                note(t, (1.58 if step % 2 == 0 else 0.72) * eighth, key, 0.28, 0.0, "bass")
            if style != "film" or step % 2 == 0:
                arp = triad[(0, 2, 1, 2, 0, 1, 2, 1)[step]]
                note(t + 0.1 * eighth, 0.64 * eighth, arp, 0.16, 0.46, "echo")
            if style in ("battle", "machine", "travel", "march"):
                if step in (0, 4) or (style == "battle" and step == 3):
                    drum(t, "kick", 0.24)
                if step in (2, 6):
                    drum(t, "snare" if style != "machine" else "click", 0.22)
                if step % 2 == 1:
                    drum(t, "hat", 0.12)
                if bar % 4 == 3 and step == 7:
                    drum(t + 0.5 * eighth, "snare", 0.13)
            elif style == "shop" and step in (2, 6):
                drum(t, "click", 0.08)
    if tag == "opening":
        # Three opening shots cut at 4.1s and 7.8s; a small tape hiss answers the last cut.
        for t in (4.10, 7.80, 8.05, 8.45, 9.15):
            drum(t, "hat", 0.14)
        for i in range(round(7.9 * RATE), round(10.6 * RATE)):
            t = i / RATE - 7.9
            static = rng.uniform(-1, 1) * 0.025 * min(t * 3, 1, (2.7 - t) * 2)
            left[i] += static
            right[i] += static
    if tag == "transfer":
        drum(0.74, "click", 0.25)
        drum(4.61, "kick", 0.42)
        for i in range(round(1.40 * RATE), round(4.05 * RATE)):
            t = i / RATE - 1.40
            sweep = sin(2 * pi * (53 * t + 39 * t * t))
            grit = rng.uniform(-1, 1) * 0.083 + sweep * 0.071
            grit *= max(0.0, min(t * 2.6, 1.0, (2.65 - t) * 3.0))
            left[i] += grit
            right[i] += grit
        note(4.61, 0.81, 38, 0.32, 0.0, "bass")
    samples = array("h")
    edge = round(RATE * 0.024)
    for i in range(n):
        gain = min(1, i / edge, (n - 1 - i) / edge)
        samples.append(round(32767 * 0.74 * gain * tanh(left[i])))
        samples.append(round(32767 * 0.74 * gain * tanh(right[i])))
    return samples

def main():
    MUSIC.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory() as tmp:
        raw = Path(tmp) / "track.wav"
        for tag in sys.argv[1:] or SCORE:
            samples = render(tag)
            with wave.open(str(raw), "wb") as stream:
                stream.setparams((2, 2, RATE, 0, "NONE", "not compressed"))
                stream.writeframes(samples.tobytes())
            subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
                            "-i", str(raw), "-map_metadata", "-1", "-c:a", "libvorbis",
                            "-q:a", "3", str(MUSIC / (tag + ".ogg"))], check=True)

if __name__ == "__main__":
    main()
