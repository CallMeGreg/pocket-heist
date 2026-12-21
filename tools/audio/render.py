"""Rebuild Pocket Heist's original score and cues: python3 tools/audio/render.py (needs FFmpeg)."""

from array import array
from math import exp, pi, sin, sqrt, tanh, tau
from pathlib import Path
from random import Random
from subprocess import run
import wave

OUT = Path(__file__).resolve().parents[2] / "assets" / "audio"
RNG = Random(462)
jitter = RNG.uniform


def hz(note):
    pitch = "C D EF G A B".index(note[0]) + ("#" in note) - ("b" in note)
    return 440 * 2 ** ((int(note[-1]) - 4) + (pitch - 9) / 12)


class Tape:
    def __init__(self, seconds=1, rate=32000):
        self.rate, self.end = rate, 0
        self.mix = array("f", [0]) * (2 * round(seconds * rate))

    def add(self, start, length, gain, pan, osc, attack=.001, release=.012):
        n = round(length * self.rate)
        j = round(start * self.rate) * 2
        self.end = max(self.end, j + 2 * n)
        up, down = 1 / (self.rate * attack), 1 / (self.rate * release)
        for i in range(n):
            e = min(1, i * up, (n - i - 1) * down)
            x = gain * osc(i / self.rate) * e * e * (3 - 2 * e)
            self.mix[j] += x * (1 - pan)
            self.mix[j + 1] += x * (1 + pan)
            j += 2

    def brush(self, t, d, v, pan=0, swell=False):
        low = high = 0
        a, b = (1 - exp(-tau * f / self.rate) for f in (8100, 1700))

        def noise(u):
            nonlocal low, high
            low += a * (jitter(-1, 1) - low)
            high += b * (low - high)
            return (low - high) * (sin(pi * u / d) ** 2 if swell else exp(-5 * u / d))

        self.add(t, d, v, pan, noise)

    def pop(self, t, d, v, start, end, pan=0):
        def bend(u):
            p = tau * (end * u + (start - end) * d / 6 * (1 - exp(-6 * u / d)))
            return (sin(p) + .26 * sin(2.01 * p) + .08 * sin(3 * p)) * exp(-3.4 * u / d)

        self.add(t, d, v, pan, bend, .0018, .018)

    def snap(self, t, v, pan):
        self.brush(t, .048, .63 * v, pan)
        self.brush(t + .007, .092, v, pan)
        self.pop(t + .003, .066, .34 * v, 1530, 840, pan)
        self.pop(t + .009, .037, .19 * v, 2300, 1420, pan)

    def note(self, kind, t, note, d, v, pan=0, octave=0):
        w = tau * hz(note) * 2 ** octave * jitter(.9985, 1.0015)
        if kind in ("bass", "pizz"):
            bass = kind == "bass"
            decay, damp, bend = (2.3, 4.2, .00055) if bass else (5.1, 8.2, .00018)
            fundamental, third = (.84, .38) if bass else (1, .29)
            second = jitter(.57, .73) if bass else jitter(.28, .48)
            body = tau * jitter(135, 178) if bass else tau * jitter(260, 320)

            def string(u):
                pick = exp(-33 * u)
                p = w * (u + bend * (1 - pick))
                h = exp(-damp * u)
                y = second * sin(2.0007 * p) + h * (third * sin(3.003 * p) + .13 * sin(4.008 * p))
                y += pick * (.11 * sin(5.016 * p) + .07 * sin(7.04 * p) + .19 * sin(body * u))
                return exp(-decay * u) * (fundamental * sin(p) + h * y)

            self.add(t, d, v, pan, string, .004 if bass else .0023, .056)
            self.brush(t, .038, v * .14, pan)
        elif kind == "keys":
            def tine(u):
                p = w * u
                return exp(-2 * u) * (.76 * sin(p + .22 * sin(2.01 * p) * exp(-7 * u))
                                      + .24 * sin(1.003 * p) + .14 * sin(2.001 * p))

            self.add(t, d, v, pan, tine, .012, .12)
        else:
            # The bar's fourth and ninth modes become inharmonic for cut glass.
            glass = kind == "glass"
            a, b, decay = (2.68, 4.17, 3 / d) if glass else (3.987, 9.12, 3.5)

            def mallet(u):
                p = w * u
                strike = exp(-18 * u) * (.17 * sin(a * p) + .054 * sin(b * p))
                return exp(-decay * u) * (.79 * sin(p) + .21 * sin(1.003 * p) + strike)

            self.add(t, d, v, pan, mallet, .002, min(.13, d * .3))

    def room(self):
        # Four coupled delays. Feed the end through first to prime the room across the seam.
        a, b, c, d = (array("f", [0]) * n for n in (1201, 1663, 2213, 2729))
        l = r = p = q = bass = 0
        for i in range(-self.rate, len(self.mix) // 2):
            j = 2 * i
            x = .5 * (self.mix[j] + self.mix[j + 1])
            bass += .021 * (x - bass)
            ia, ib, ic, id_ = i % len(a), i % len(b), i % len(c), i % len(d)
            l += .44 * (a[ia] - l)
            r += .44 * (b[ib] - r)
            p += .44 * (c[ic] - p)
            q += .44 * (d[id_] - q)
            s = x - bass + .315 * (l + r + p + q)
            a[ia], b[ib], c[ic], d[id_] = s - .63 * l, s - .63 * r, s - .63 * p, s - .63 * q
            if i >= 0:
                self.mix[j] += .091 * (l + p)
                self.mix[j + 1] += .091 * (r + q)


# "Velvet Paws" — 32 bars, 112.5 bpm. Each cell is a swung eighth; '-' ties, '.' rests.
# Rootless comping voicings, then bass and the separate lead part.
CHORDS = {
    "Dm6": "F3 B3 E4 A4",   "Eb9": "G3 Db4 F4 A4",   "D7": "F#3 C4 Eb4 A4",
    "Gm9": "F3 Bb3 D4 A4",  "Em7b5": "G3 Bb3 D4 E4", "A7": "G3 Bb3 C#4 E4",
    "Bb13": "Ab3 C4 D4 G4", "Dm9": "F3 A3 C4 E4",    "Fmaj": "A3 C4 E4 G4",
    "F#dim": "A3 C4 Eb4 F#4", "C13": "E3 Bb3 D4 A4", "Bbmaj": "A3 C4 D4 F4",
}
SCORE = [
    ("Dm6",   "D2 - . A2 - . B2 D2",   ". A4 D5 . F5 - E5 D5"),
    ("Eb9",   "Eb2 - Bb2 . . G2 E2 .", ". A4 Eb5 . G5 - F5 ."),
    ("Dm6",   "D2 . A2 - . B2 - C3",   "E5 - D5 . B4 A4 . ."),
    ("D7",    "D2 - . A2 C3 . F#2 .",  ". . A4 C5 . Eb5 D5 C5"),
    ("Gm9",   "G2 - . D2 F2 - G2 .",   "Bb4 - D5 . G5 - A5 ."),
    ("Em7b5", "E2 . Bb2 - . G2 - G#2", "G5 - F5 D5 . Bb4 . G4"),
    ("A7",    "A1 - . E2 G2 . Bb2 A2", ". A4 C#5 . E5 D5 C#5 ."),
    ("Dm6",   "D2 - - . . A1 C2 C#2",  "D5 - - . . . . ."),

    ("Dm6",   "D2 - . A2 D3 . A2 D2",  ". A4 D5 . F5 - E5 D5"),
    ("Eb9",   "Eb2 . G2 . Bb2 - E2 .", ". A4 Eb5 . G5 F5 Eb5 ."),
    ("Dm6",   "D2 - . A2 . B2 C3 C#3", "D5 - A4 . . B4 D5 E5"),
    ("D7",    "D3 . A2 . C3 . F#2 .",  "F#5 - . Eb5 . D5 C5 ."),
    ("Gm9",   "G2 - D2 . . F2 G2 A2",  ". Bb4 D5 G5 . A5 - ."),
    ("Bb13",  "Bb2 . F2 - . D2 C2 Bb1", "Ab5 G5 . F5 . D5 C5 ."),
    ("A7",    "A1 - E2 . G2 . E2 C#2", ". E5 C#5 . Bb4 - A4 ."),
    ("Dm9",   "D2 - - . A2 . . E2",    "D5 - . . . C5 D5 E5"),

    ("Fmaj",  "F2 - - . C3 - . .",     "F5 - - . C5 . A4 ."),
    ("F#dim", "F#2 - . A2 C3 . F#2 .", ". C5 Eb5 . C5 A4 . ."),
    ("Gm9",   "G2 - - . D2 . . Db2",   "D5 - - . . A4 Bb4 D5"),
    ("C13",   "C2 - . G2 Bb2 . G2 E2", "E5 - . D5 . C5 Bb4 ."),
    ("Fmaj",  "F2 - A2 . . C3 - B2",   "A4 - C5 . E5 - G5 ."),
    ("Bbmaj", "Bb2 . . F2 - . D2 Eb2", "F5 - D5 . A4 C5 . ."),
    ("Em7b5", "E2 - . Bb2 D3 . G2 G#2", ". G4 Bb4 . D5 - F5 E5"),
    ("A7",    "A1 - E2 . A2 . C2 C#2", "C#5 - - . . . . A4"),

    ("Dm6",   "D2 - . A2 . B2 A2 D2",  "D5 . A4 D5 . F5 E5 D5"),
    ("Eb9",   "Eb2 - Bb2 . . G2 E2 .", ". A4 Eb5 . G5 - F5 ."),
    ("Dm6",   "D2 . A2 . . B2 - C3",   "E5 D5 . B4 A4 . . ."),
    ("D7",    "D3 - A2 . C3 . A2 F#2", ". . C5 D5 F#5 - Eb5 D5"),
    ("Gm9",   "G2 - . D2 . F2 G2 A2",  "Bb4 - D5 . G5 - A5 G5"),
    ("Bb13",  "Bb2 . F2 - . D2 C2 Bb1", "F5 . D5 . C5 - Ab4 ."),
    ("A7",    "A1 - . E2 G2 . E2 Bb1", ". A4 C#5 E5 . G5 F5 E5"),
    ("A7",    "A1 - E2 . A2 . C#2 .",  ". D5 C#5 . A4 . . ."),
]


def music():
    RNG.seed(462)
    beat = 25600 / 48000
    s = Tape(len(SCORE) * 4 * beat, 48000)

    def tick(i):
        return (i / 2 + .083 * (i % 2)) * beat

    def line(part):
        cells = part.split()
        assert len(cells) == 8
        for i, note in enumerate(cells):
            if note in (".", "-"):
                continue
            end = i + 1
            while end < 8 and cells[end] == "-":
                end += 1
            yield i, note, tick(end) - tick(i)

    for bar, (harmony, bass, melody) in enumerate(SCORE):
        base = bar * 4 * beat + .018
        section, pos = divmod(bar, 8)
        bridge = section == 2
        touch = .78 + .03 * pos if bridge else 1
        for i, note, span in line(bass):
            s.note("bass", base + tick(i) + jitter(-.005, .006), note, .82 * span,
                   (.32 if i % 2 else .38) * jitter(.92, 1.06) * touch)
        chops = ((3, 6), (1, 4), (0, 5), (2, 5, 7))[bar % 4]
        if bridge or pos == 7:
            chops = (0,) if pos == 7 else (0, 5)
        for i in chops:
            length = (.82 if bridge else .51) if i == 0 else (.26 if i % 2 else .41)
            for j, note in enumerate(CHORDS[harmony].split()):
                s.note("keys", base + tick(i) + j * .005, note, length, jitter(.087, .11) * touch, -.34 + .055 * j)
        for i, note, span in line(melody):
            t = base + tick(i) + jitter(-.005, .01)
            v = jitter(.23, .27) * (.88 if i % 2 else 1) * touch
            if not bridge:
                s.note("pizz", t, note, span * .87 + .04, v, .26)
                s.note("pizz", t + .009, note, span * .72, v * .35, -.29, -1 if section == 3 else 0)
            if section in (1, 2) or span > .4:
                # Offset unison mallets by a quarter cycle so the two attacks don't cancel in mono.
                lag = (round(.004 * hz(note)) + .25) / hz(note)
                s.note("bar", t + lag, note, span + .21, v * (1.18 if bridge else .49), -.19)
        for i in range(4):
            if pos == 7 and i >= 2:
                break
            t = base + beat * i
            if not i % 2:
                if not bridge or i == 0:
                    s.pop(t, .195, (.174 if i == 0 else .12) * touch, 137, 61)
            elif not bridge or i == 3:
                s.snap(t + jitter(.009, .021), jitter(.207, .245) * touch, .24 if i == 1 else -.18)
            s.brush(t + tick(1), jitter(.085, .15), jitter(.061, .091), -.38)
            if i == 3 or (bridge and i == 1):
                s.brush(t - .236, .39, .066, .38, True)

    s.room()
    rms = sqrt(sum(x * x for x in s.mix) / len(s.mix))
    pcm = array("f", (.78 * tanh(x * .14 / rms) for x in s.mix))
    run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(s.rate), "-ac", "2",
         "-i", "-", "-bitexact", "-c:a", "vorbis", "-strict", "experimental", "-q:a", "6",
         str(OUT / "caper.ogg")], input=pcm.tobytes(), check=True)


def cue(name, peak, notes=(), pops=(), brushes=()):
    s = Tape()
    for note in notes:
        s.note(*note)
    for bend in pops:
        s.pop(*bend)
    for brush in brushes:
        s.brush(*brush)
    mono = s.mix[:s.end:2]
    scale = 32767 * peak / max(map(abs, mono))
    with wave.open(str(OUT / (name + ".wav")), "wb") as wav:
        wav.setparams((1, 2, s.rate, 0, "NONE", ""))
        wav.writeframes(array("h", (round(x * scale) for x in mono)).tobytes())


def effects():
    cue("tap", .29, pops=[(0, .074, 1, 790, 407), (.003, .038, .29, 1210, 986)],
        brushes=[(0, .032, .43)])
    cue("coin", .34, [("glass", 0, "E5", .109, .62), ("glass", .036, "A5", .167, 1)],
        brushes=[(0, .022, .32)])
    cue("gem", .38, [("glass", t, n, .31, v) for t, n, v in
                     [(0, "D6", .85), (.059, "A6", .58), (.103, "F#6", .45), (.153, "D7", .19)]])
    cue("combo", .43, [("bar", i * .066, n, .25, 1) for i, n in enumerate(("A4", "D5", "F5", "B5"))]
        + [("glass", .281, "E6", .255, .85)], pops=[(0, .116, .8, 380, 165)])
    cue("supply", .4, [("pizz", .108, "A3", .164, 1), ("pizz", .176, "D4", .164, .75)],
        pops=[(.018 * i, .042, .35, 810 + i * 70, 581 + i * 70) for i in range(6)],
        brushes=[(0, .169, .77, 0, True)])
    cue("hire", .38, [("bar", .183, "A5", .203, .55)],
        pops=[(0, .09, .41, 417, 223), (.035, .126, .78, 397, 607), (.154, .201, 1, 534, 881)])
    cue("promote", .51, [("pizz", 0, "D4", .23, 1), ("bar", .093, "A4", .24, 1),
                         ("glass", .168, "D5", .31, 1), ("bar", .268, "F#5", .376, .85),
                         ("bar", .268, "A5", .401, .77), ("pizz", .268, "D4", .29, .81)])
    cue("warning", .39, pops=[(0, .169, 1, 616, 524), (.194, .222, 1, 567, 392)],
        brushes=[(0, .041, .49), (.194, .041, .49)])
    cue("bonk", .48, pops=[(0, .194, 1, 398, 84), (.003, .117, .67, 814, 191)],
        brushes=[(0, .071, .94)])
    cue("rescue", .42, [("glass", .127, "A5", .194, .6), ("glass", .21, "D6", .282, .69)],
        pops=[(0, .17, 1, 181, 612)], brushes=[(0, .214, .36, 0, True)])
    cue("vault", .51, [("glass", .315, "A4", .41, .63), ("glass", .342, "E5", .32, .41)],
        pops=[(t, .067, .55, 1590, 620) for t in [0, .076, .139, .187, .223]]
        + [(.28, .346, 1, 229, 71), (.292, .174, .74, 463, 145)],
        brushes=[(.237, .215, .67), (.276, .128, .87)])
    cue("escape", .48, [("pizz", .058 * i, n, .184, .87) for i, n in enumerate(("D4", "F#4", "A4", "D5"))]
        + [("bar", .328, n, .461, v) for n, v in [("D4", 1), ("F#4", .62), ("B4", .53), ("E5", .61)]]
        + [("glass", .336, "A5", .42, .71)], brushes=[(0, .352, .27, 0, True), (.328, .125, .72)])
    cue("busted", .46, [("pizz", t, n, .26, .83) for t, n in [(0, "F4"), (.139, "E4"), (.28, "Eb4")]]
        + [("keys", .46, n, .453, .46) for n in ["D3", "F3", "A3"]],
        pops=[(.45, .47, 1, 181, 116), (.45, .417, .48, 359, 232)])


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    effects()
    music()
