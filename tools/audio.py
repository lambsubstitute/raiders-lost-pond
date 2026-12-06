"""Make the game's music and sound effects from scratch: a tiny synth in plain Python.

    python3 tools/audio.py            everything
    python3 tools/audio.py theme boom only these (music or sound names)

Writes 22.05 kHz mono WAVs to game/audio/music/<name>.wav and game/audio/sfx/<name>.wav. Godot
imports them compressed (QOA). All tunes are original: one adventure theme in C major (title,
pond, finale, ending) plus a tune each for the crisis room, the museum, Iceland and the lair.
game/sound.gd plays them.
"""
import math
import random
import struct
import sys
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SR = 22050
NOTE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
rng = random.Random(7)


def freq(name):
    """'C4', 'F#3', 'Bb2' -> Hz."""
    n = NOTE[name[0]]
    rest = name[1:]
    while rest and rest[0] in "#b":
        n += 1 if rest[0] == "#" else -1
        rest = rest[1:]
    return 440.0 * 2 ** ((n + 12 * (int(rest) + 1) - 69) / 12)


def shift(name, semis):
    """Transpose a note name by semitones (returns a sharp-spelled name)."""
    names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    n = NOTE[name[0]]
    rest = name[1:]
    while rest and rest[0] in "#b":
        n += 1 if rest[0] == "#" else -1
        rest = rest[1:]
    m = n + 12 * (int(rest) + 1) + semis
    return f"{names[m % 12]}{m // 12 - 1}"


# ------------------------------------------------------------- the synth ----
def adsr(i, n, a, d, s, r):
    """Envelope value at sample i of a note held n samples (release after)."""
    t = i / SR
    if i < n:
        if t < a:
            return t / a
        if t < a + d:
            return 1 - (1 - s) * (t - a) / d
        return s
    return s * max(0.0, 1 - (i - n) / (r * SR))


def voice(kind, f, dur, vol=1.0):
    """One note as a list of samples."""
    n = int(dur * SR)
    two_pi = 2 * math.pi
    out = []
    if kind == "brass":  # bright saw, softened, slow-ish attack
        a, d, s, r = 0.03, 0.15, 0.75, 0.12
        lp, ph = 0.0, 0.0
        for i in range(n + int(r * SR)):
            ph = (ph + f * (1 + 0.004 * math.sin(two_pi * 5.5 * i / SR)) / SR) % 1
            lp += 0.22 * ((2 * ph - 1) - lp)
            out.append(lp * adsr(i, n, a, d, s, r))
    elif kind == "lead":  # pulse wave with vibrato
        a, d, s, r = 0.01, 0.1, 0.7, 0.08
        ph, lp = 0.0, 0.0
        for i in range(n + int(r * SR)):
            vib = 1 + (0.006 * math.sin(two_pi * 6 * i / SR) if i > SR * 0.15 else 0)
            ph = (ph + f * vib / SR) % 1
            lp += 0.35 * ((0.8 if ph < 0.3 else -0.8) - lp)
            out.append(lp * adsr(i, n, a, d, s, r))
    elif kind == "flute":  # sine with a breathy edge
        a, d, s, r = 0.06, 0.1, 0.85, 0.15
        for i in range(n + int(r * SR)):
            t = i / SR
            vib = 0.005 * math.sin(two_pi * 5 * t) if t > 0.2 else 0
            x = math.sin(two_pi * f * t * (1 + vib)) + 0.15 * math.sin(two_pi * 2 * f * t)
            out.append((x + rng.uniform(-0.04, 0.04)) * adsr(i, n, a, d, s, r))
    elif kind == "pluck":  # plucked string (Karplus-Strong)
        period = max(2, int(SR / f))
        buf = [rng.uniform(-1, 1) for _ in range(period)]
        total = int(min(dur, 1.2) * SR) + int(0.05 * SR)
        for i in range(total):
            j = i % period
            x = buf[j]
            buf[j] = 0.497 * (x + buf[(j + 1) % period])
            out.append(x * (1 if i < n else max(0.0, 1 - (i - n) / (0.05 * SR))))
    elif kind == "bell":  # sine partials, long ring
        total = n + int(1.2 * SR)
        for i in range(total):
            t = i / SR
            e = math.exp(-3.2 * t)
            x = (math.sin(two_pi * f * t) + 0.4 * math.sin(two_pi * 2.76 * f * t) * math.exp(-6 * t)
                 + 0.2 * math.sin(two_pi * 5.4 * f * t) * math.exp(-9 * t))
            out.append(x * e * 0.8)
    elif kind == "pad":  # detuned saws, slow attack
        a, d, s, r = 0.4, 0.3, 0.8, 0.6
        phs = [0.0, 0.33, 0.66]
        lp = 0.0
        for i in range(n + int(r * SR)):
            x = 0.0
            for k, det in enumerate((0.997, 1.0, 1.004)):
                phs[k] = (phs[k] + f * det / SR) % 1
                x += 2 * phs[k] - 1
            lp += 0.08 * (x / 3 - lp)
            out.append(lp * adsr(i, n, a, d, s, r))
    elif kind == "bass":  # round triangle bass
        a, d, s, r = 0.005, 0.12, 0.7, 0.06
        ph = 0.0
        for i in range(n + int(r * SR)):
            ph = (ph + f / SR) % 1
            x = 4 * abs(ph - 0.5) - 1
            out.append(x * adsr(i, n, a, d, s, r))
    elif kind == "pizz":  # pizzicato bass: quick decay
        for i in range(int(0.45 * SR)):
            t = i / SR
            x = math.sin(two_pi * f * t) + 0.3 * math.sin(two_pi * 2 * f * t)
            out.append(x * math.exp(-9 * t))
    return [v * vol for v in out]


def drum(kind):
    out = []
    if kind == "kick":
        ph = 0.0
        for i in range(int(0.3 * SR)):
            t = i / SR
            ph += (45 + 110 * math.exp(-28 * t)) / SR
            out.append(math.sin(2 * math.pi * ph) * math.exp(-11 * t))
    elif kind == "snare":
        lp = 0.0
        for i in range(int(0.22 * SR)):
            t = i / SR
            lp += 0.5 * (rng.uniform(-1, 1) - lp)
            out.append((0.7 * lp + 0.3 * math.sin(2 * math.pi * 190 * t)) * math.exp(-18 * t))
    elif kind == "ghost":
        out = [v * 0.3 for v in drum("snare")[: int(0.08 * SR)]]
    elif kind == "hat":
        prev = 0.0
        for i in range(int(0.06 * SR)):
            x = rng.uniform(-1, 1)
            out.append((x - prev) * 0.5 * math.exp(-60 * i / SR))
            prev = x
    elif kind == "tom":
        ph = 0.0
        for i in range(int(0.4 * SR)):
            t = i / SR
            ph += (80 + 40 * math.exp(-10 * t)) / SR
            out.append(math.sin(2 * math.pi * ph) * math.exp(-7 * t))
    return out


DRUMS = {}


def mix(buf, samples, start, vol=1.0):
    i0 = int(start * SR)
    end = min(len(buf), i0 + len(samples))
    for k in range(i0, end):
        buf[k] += samples[k - i0] * vol


# ------------------------------------------------------------- the score ----
CHORDS = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "dim": (0, 3, 6)}


def chord_notes(sym, octave):
    root = sym[0] + (sym[1] if len(sym) > 1 and sym[1] in "#b" else "")
    q = sym[len(root):]
    return [shift(f"{root}{octave}", s) for s in CHORDS[q]]


THEME_A = [  # the adventure theme (8 bars)
    ("G4", 1), ("C5", 1.5), ("D5", 0.5), ("E5", 1),
    ("G5", 2), ("E5", 1), ("C5", 1),
    ("D5", 1), ("E5", 0.5), ("F5", 0.5), ("D5", 1), ("B4", 1),
    ("G4", 3), (None, 1),
    ("A4", 1), ("C5", 1.5), ("D5", 0.5), ("E5", 1),
    ("A5", 2), ("G5", 1), ("E5", 1),
    ("F5", 1), ("E5", 0.5), ("D5", 0.5), ("C5", 1), ("D5", 1),
    ("C5", 3), (None, 1),
]
THEME_A_CHORDS = ["C", "C", "G", "G", "F", "Am", "G", "C"]
THEME_B = [
    ("E5", 1), ("F5", 1), ("G5", 2),
    ("A5", 1), ("G5", 1), ("E5", 2),
    ("F5", 1), ("E5", 1), ("D5", 2),
    ("G4", 1), ("A4", 1), ("B4", 1), ("D5", 1),
    ("E5", 1), ("F5", 1), ("G5", 2),
    ("A5", 1), ("B5", 1), ("C6", 2),
    ("B5", 1), ("A5", 1), ("G5", 1), ("D5", 1),
    ("C5", 4),
]
THEME_B_CHORDS = ["F", "C", "Dm", "G", "F", "Am", "G", "C"]

TRACKS = {
    "theme": dict(bpm=116, lead="brass", melody=THEME_A + THEME_B, chords=THEME_A_CHORDS + THEME_B_CHORDS,
                  bass="march", harmony="pad", drums="march"),
    "pond": dict(bpm=96, lead="flute", melody=THEME_A + [(None, 32)], chords=THEME_A_CHORDS * 2, bass="soft", harmony="arp", drums="light"),
    "crisis": dict(bpm=132, lead="brass", chords=["Am", "Am", "F", "E"] * 4, bass="pulse", harmony="stabs",
                   drums="tense", melody=[
                       (None, 16),
                       ("A4", 1), ("C5", 1), ("E5", 2), ("D5", 1), ("C5", 1), ("B4", 2),
                       ("C5", 1), ("A4", 1), ("F4", 2), ("E4", 2), ("G#4", 2),
                       ("A4", 1), ("C5", 1), ("E5", 2), ("F5", 1), ("E5", 1), ("D5", 2),
                       ("C5", 1), ("B4", 1), ("A4", 2), ("G#4", 4),
                       ("A5", 2), ("E5", 2), ("F5", 2), ("C5", 2), ("D5", 2), ("A4", 2), ("B4", 2), ("G#4", 2)]),
    "museum": dict(bpm=100, lead="bell", chords=["Dm", "Dm", "Gm", "A", "Dm", "Bb", "A", "Dm"] * 2, bass="walk",
                   harmony="none", drums="brush", melody=[
                       ("D5", .5), (None, .5), ("F5", .5), (None, .5), ("A5", 1), (None, 1),
                       ("G5", .5), ("F5", .5), ("E5", .5), ("F5", .5), ("D5", 1), (None, 1),
                       ("Bb4", .5), (None, .5), ("D5", .5), (None, .5), ("G5", 1), ("F5", .5), ("E5", .5),
                       ("E5", 1), ("C#5", 1), ("A4", 1), (None, 1),
                       ("D5", .5), (None, .5), ("F5", .5), (None, .5), ("A5", 1), ("D6", 1),
                       ("C6", .5), ("Bb5", .5), ("A5", .5), ("G5", .5), ("F5", 1), ("D5", 1),
                       ("E5", .5), ("F5", .5), ("G5", .5), ("E5", .5), ("C#5", 1), ("E5", 1),
                       ("D5", 2), (None, 2)] + [(None, 32)]),
    "ice": dict(bpm=76, lead="bell", chords=["Em", "C", "G", "D", "Em", "C", "Am", "B"] * 2, bass="drone",
                harmony="pad", drums="none", melody=[
                    ("B4", 2), ("G4", 2), ("E5", 3), ("D5", 1), ("B4", 2), ("A4", 1), ("G4", 1), ("F#4", 4),
                    ("B4", 2), ("G4", 2), ("E5", 2), ("G5", 2), ("F#5", 2), ("E5", 1), ("C5", 1), ("B4", 4)]
                + [(None, 32)]),
    "lair": dict(bpm=104, lead="brass", transpose=-12, chords=["Cm", "Cm", "Ab", "G", "Cm", "Cm", "Db", "G"] * 2,
                 bass="ostinato", harmony="pad", drums="heavy", melody=[(None, 32)] + [
                     ("C5", 1.5), ("Eb5", .5), ("G5", 2), ("F#5", 1), ("G5", 1), ("Eb5", 2),
                     ("Ab4", 1.5), ("C5", .5), ("Eb5", 2), ("D5", 2), ("B4", 2),
                     ("C5", 1.5), ("Eb5", .5), ("G5", 2), ("Ab5", 1), ("G5", 1), ("Eb5", 2),
                     ("Db5", 2), ("C5", 1), ("Bb4", 1), ("B4", 4)]),
    "finale": dict(bpm=144, lead="brass", melody=THEME_A + THEME_B, chords=THEME_A_CHORDS + THEME_B_CHORDS,
                   bass="drive", harmony="stabs", drums="rock"),
    "ending": dict(bpm=108, lead="brass", melody=THEME_A + THEME_B[:-1] + [("C5", 2), ("G4", 1), ("C5", 1)],
                   chords=THEME_A_CHORDS + THEME_B_CHORDS, bass="march", harmony="pad", drums="march"),
}


def render_track(name, spec):
    beat = 60 / spec["bpm"]
    bars = len(spec["chords"])
    length = bars * 4 * beat
    buf = [0.0] * int((length + 0.01) * SR)
    tp = spec.get("transpose", 0)  # melody only

    def put(samples, t, vol=1.0):  # wraps round the loop so the tail of the last bar rings into bar one
        i0 = int(t * SR) % len(buf)
        for k, v in enumerate(samples):
            buf[(i0 + k) % len(buf)] += v * vol

    for b, sym in enumerate(spec["chords"]):
        t0 = b * 4 * beat
        notes = chord_notes(sym, 3)
        root = shift(notes[0], -12)
        fifth = shift(root, 7)
        bs = spec["bass"]
        if bs == "march":
            for k, nn in enumerate((root, root, fifth, root)):
                put(voice("bass", freq(nn), beat * 0.8), t0 + k * beat, 0.5)
        elif bs == "soft":
            put(voice("bass", freq(root), beat * 1.8), t0, 0.35)
            put(voice("bass", freq(fifth), beat * 1.8), t0 + 2 * beat, 0.35)
        elif bs == "pulse":
            for k in range(8):
                put(voice("bass", freq(root), beat * 0.4), t0 + k * beat / 2, 0.45)
        elif bs == "walk":
            third = shift(root, 3 if "m" in sym else 4)
            for k, nn in enumerate((root, third, fifth, shift(root, 12 - 1))):
                put(voice("pizz", freq(nn), beat), t0 + k * beat, 0.6)
        elif bs == "drone":
            put(voice("pad", freq(shift(root, -12)), beat * 3.8), t0, 0.5)
        elif bs == "ostinato":
            pat = [0, 0, 3, 0, -5, 0, -2, 0]
            for k, s in enumerate(pat):
                put(voice("bass", freq(shift(root, s)), beat * 0.42), t0 + k * beat / 2, 0.55)
        elif bs == "drive":
            for k in range(8):
                put(voice("bass", freq(root if k % 4 != 3 else fifth), beat * 0.45), t0 + k * beat / 2, 0.5)
        hm = spec["harmony"]
        if hm == "pad":
            for nn in notes:
                put(voice("pad", freq(nn), beat * 3.9), t0, 0.22)
        elif hm == "arp":
            seq = notes + [shift(notes[0], 12)] + notes[1:][::-1] + [notes[0]]
            for k in range(8):
                put(voice("pluck", freq(shift(seq[k % len(seq)], 12)), beat * 0.5), t0 + k * beat / 2, 0.3)
        elif hm == "stabs":
            for k in (1, 3):
                for nn in notes:
                    put(voice("brass", freq(shift(nn, 12)), beat * 0.3), t0 + k * beat, 0.16)
        dr = spec["drums"]
        hits = []
        if dr == "march":
            hits = [("kick", 0), ("snare", 1), ("kick", 2), ("snare", 3), ("ghost", 3.5), ("ghost", 3.75)]
        elif dr == "light":
            hits = [("hat", k / 2) for k in range(8)] + [("kick", 0), ("kick", 2)]
        elif dr == "tense":
            hits = [("tom", k / 2) for k in range(8)] + [("snare", 3.5)]
        elif dr == "brush":
            hits = [("hat", k / 2) for k in range(8)] + [("ghost", 1), ("ghost", 3)]
        elif dr == "heavy":
            hits = [("kick", 0), ("kick", 1.5), ("snare", 2), ("tom", 3), ("tom", 3.5)]
        elif dr == "rock":
            hits = ([("hat", k / 2) for k in range(8)] + [("kick", 0), ("kick", 1.5), ("snare", 1), ("kick", 2),
                                                          ("snare", 3)])
        for kind, at in hits:
            if kind not in DRUMS:
                DRUMS[kind] = drum(kind)
            put(DRUMS[kind], t0 + at * beat, {"hat": 0.25, "ghost": 0.6, "tom": 0.5}.get(kind, 0.7))

    t = 0.0
    lead_vol = {"brass": 0.42, "lead": 0.3, "flute": 0.35, "bell": 0.45}[spec["lead"]]
    for nn, beats in spec["melody"]:
        if t >= length:
            break
        if nn:
            put(voice(spec["lead"], freq(shift(nn, tp)), beats * beat * 0.92), t, lead_vol)
        t += beats * beat
    return buf


# --------------------------------------------------------------- sounds ----
def tone(f0, f1, dur, wave_="sine", vol=1.0, decay=0.0):
    out, ph = [], 0.0
    n = int(dur * SR)
    for i in range(n):
        f = f0 + (f1 - f0) * i / n
        ph = (ph + f / SR) % 1
        x = math.sin(2 * math.pi * ph) if wave_ == "sine" else (1.0 if ph < 0.5 else -1.0)
        e = math.exp(-decay * i / SR) if decay else min(1, i / (0.005 * SR), (n - i) / (0.01 * SR))
        out.append(x * e * vol)
    return out


def noise(dur, cutoff=0.2, decay=0.0, vol=1.0, swell=False):
    out, lp = [], 0.0
    n = int(dur * SR)
    for i in range(n):
        lp += cutoff * (rng.uniform(-1, 1) - lp)
        e = math.exp(-decay * i / SR) if decay else 1.0
        if swell:
            e *= math.sin(math.pi * i / n)
        out.append(lp * e * vol)
    return out


def cat(*parts):
    out = []
    for p in parts:
        out += p
    return out


def silence(dur):
    return [0.0] * int(dur * SR)


def layered(*parts):
    n = max(len(p) for p in parts)
    out = [0.0] * n
    for p in parts:
        for i, v in enumerate(p):
            out[i] += v
    return out


def clang(f, dur=0.5):
    return [sum(math.sin(2 * math.pi * f * r * i / SR) * w for r, w in ((1, 1), (2.4, 0.5), (3.9, 0.3)))
            * math.exp(-8 * i / SR) * 0.5 for i in range(int(dur * SR))]


def thud(vol=1.0):
    return [v * vol for v in layered(drum("kick"), noise(0.25, 0.05, 14, 0.8))]


SOUNDS = {
    "tick": lambda: tone(1400, 1400, 0.04, vol=0.5, decay=60),
    "pickup": lambda: cat(tone(1318, 1318, 0.08, vol=0.5, decay=20), tone(1976, 1976, 0.18, vol=0.5, decay=14)),
    "hop": lambda: [v * (1 + 0.3 * math.sin(2 * math.pi * 30 * i / SR)) for i, v in
                    enumerate(tone(180, 700, 0.3, vol=0.6, decay=6))],
    "splash": lambda: layered(noise(0.7, 0.35, 6, 0.8), cat(silence(0.1), tone(500, 900, 0.06, vol=0.3, decay=30),
                                                           silence(0.08), tone(650, 1100, 0.05, vol=0.25, decay=30))),
    "buzz": lambda: [v * (0.6 + 0.4 * math.sin(2 * math.pi * 12 * i / SR)) for i, v in
                     enumerate(tone(110, 105, 0.5, "square", 0.35))],
    "click": lambda: cat(noise(0.015, 0.9, 200, 0.8), tone(2000, 2000, 0.05, vol=0.4, decay=60), silence(0.05),
                         tone(880, 880, 0.12, vol=0.4, decay=18), tone(1320, 1320, 0.25, vol=0.4, decay=10)),
    "clunk": lambda: layered(thud(0.9), clang(220, 0.6)),
    "core": lambda: cat(clang(330, 0.3), clang(300, 0.4), layered(noise(0.9, 0.1, 3, 0.6), tone(500, 80, 0.9, vol=0.4))),
    "rumble": lambda: [v * 3 for v in noise(2.6, 0.015, 0, 0.9, swell=True)],
    "creak_thud": lambda: cat([v * (1 + 0.5 * math.sin(2 * math.pi * 7 * i / SR)) for i, v in
                               enumerate(tone(320, 180, 0.9, "square", 0.12))],
                              thud(1.0), silence(0.25), thud(0.7), silence(0.35), thud(0.35)),
    "thwock": lambda: cat(layered(noise(0.06, 0.6, 60, 0.9), tone(420, 300, 0.12, vol=0.6, decay=30)),
                          tone(600, 1800, 0.6, vol=0.25)),
    "boom": lambda: layered([v * 1.6 for v in noise(2.2, 0.04, 2.2)], [v * 1.2 for v in tone(70, 28, 1.2, vol=1, decay=3)]),
    "phone": lambda: cat(*[cat(layered(tone(400, 400, 0.4, vol=0.25), tone(450, 450, 0.4, vol=0.25)), silence(0.2))
                           for _ in range(2)], silence(0.5)),
    "helicopter": lambda: [v * (0.5 + 0.5 * math.sin(2 * math.pi * 13 * i / SR)) ** 2
                           for i, v in enumerate(noise(2.6, 0.06, 0, 2.2, swell=True))],
    "beep": lambda: cat(*[cat(tone(1000, 1000, 0.12, vol=0.35), silence(0.12)) for _ in range(3)]),
    "beep_long": lambda: tone(1000, 1000, 1.0, vol=0.35),
    "whirr": lambda: cat(tone(150, 700, 0.7, "square", 0.12), silence(0.1),
                         *[cat(tone(1000, 1000, 0.12, vol=0.35), silence(0.15)) for _ in range(3)]),
    "static": lambda: [v * (1 if rng.random() < 0.3 else 0.3) for v in noise(0.8, 0.8, 0, 0.3)],
    "sparkle": lambda: layered(*[cat(silence(0.06 * k), tone(f, f, 0.5, vol=0.3, decay=9))
                                 for k, f in enumerate((1568, 2093, 2637, 3136))]),
    "charge": lambda: [v * (0.7 + 0.3 * math.sin(2 * math.pi * 18 * i / SR)) for i, v in
                       enumerate(layered(tone(160, 520, 0.9, "square", 0.12), tone(320, 1040, 0.9, vol=0.2)))],
    "clink": lambda: [sum(math.sin(2 * math.pi * f * i / SR) for f in (2093, 3136, 4400)) / 3 * math.exp(-7 * i / SR)
                      * 0.5 for i in range(int(0.8 * SR))],
}


# ---------------------------------------------------------------- write ----
def write(path, samples, peak=0.8):
    m = max(1e-6, max(abs(v) for v in samples))
    g = peak / m
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * g)) * 32767)) for v in samples))
    print("wrote", path.relative_to(ROOT), f"{len(samples) / SR:.1f}s")


if __name__ == "__main__":
    want = set(sys.argv[1:])
    for name, spec in TRACKS.items():
        if not want or name in want:
            write(ROOT / f"game/audio/music/{name}.wav", render_track(name, spec), 0.7)
    for name, fn in SOUNDS.items():
        if not want or name in want:
            write(ROOT / f"game/audio/sfx/{name}.wav", fn(), 0.8)
