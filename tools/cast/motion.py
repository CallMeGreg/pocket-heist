"""Common lower-body and arm poses. Order: ready, reach, pass, drive."""

from art import BOOT, GLOVE, INK, at


# Each leg goes from hip through knee to ankle. Boot rotation is about the ankle.
FAR_LEG = (
    ("M149 205 Q162 211 164 231", 164, 231, 0),
    ("M149 205 Q133 235 79 204", 79, 204, 64),
    ("M149 201 Q177 226 111 211", 111, 211, 38),
    ("M144 203 Q179 179 183 218", 183, 218, -15),
)
NEAR_LEG = (
    ("M116 205 Q103 214 108 231", 108, 231, 0),
    ("M114 203 Q152 186 178 227", 178, 227, -19),
    ("M116 196 Q117 210 139 231", 139, 231, 0),
    ("M116 206 Q109 224 81 220", 81, 220, 35),
)


def boot(s, color, trim, armored, spats):
    upper = "M-15 -12 Q-2 -17 11 -12 L12 -6 C24 -6 29 1 28 9 Q27 14 20 14 L-13 14 Q-19 14 -18 5Z"
    s.path(upper, color, w=5.5)
    s.ink("M-14 -7 Q-5 2 8 -4 Q1 1 3 10 L-15 10Z", "#13122d", .55)
    s.ink("M8 1 Q14 -8 24 2 Q17 0 8 6Z", "#99acde", .72)
    s.oval(18, .5, 3.7, 1.7, "#d2e8ff")
    s.ink("M-14 -4 L-12 5 L-6 7 L-14 6Z", "#7883ba")
    s.path("M-17 7 Q5 11 28 6 Q29 14 20 14 L-14 14 Q-19 14 -17 7Z", "#171632", w=3)
    s.line("M8 10 L21 9", "#7a83ab", 1.8)
    if spats:
        s.path("M-15 -13 L10 -15 Q6 -4 12 7 L-3 7 L-12 -3Z", ("#fff9f1", "#c3d8ee"), w=3)
        s.dot(3, .5, 2.3, INK)
    elif armored:
        s.path("M-18 -14 L9 -16 L14 -9 L9 -3 L-14 -2Z", trim, w=3)
        s.line("M-10 -9 L5 -11", "#b3d7ff", 2.5)
    else:
        s.path("M-16 -13 Q-6 -9 10 -14 L10 -8 Q-1 -3 -16 -6Z", trim, w=3)


def legs(s, pose, pants, trim, *, shoe=BOOT, armored=False, spats=False):
    for near, poses in ((False, FAR_LEG), (True, NEAR_LEG)):
        d, x, y, angle = poses[pose]
        s.line(d, INK, 33 if armored else 30)
        s.line(d, pants if near else "#323558", 23 if armored else 19)
        flip = -1 if near and pose == 0 else 1
        width = 1.12 if armored else 1
        if armored:
            y -= (0, .5, 0, 2)[pose]
        with s.group(at(x, y, angle, width * flip, 1)):
            boot(s, shoe, trim, armored, spats)


# Draw the fist in a local coordinate system so the thumb follows the swing.
def fist(s, color=GLOVE, light="#8a9dd6"):
    s.path(
        "M-13 10 C-20 4 -18 -9 -10 -12 Q-6 -18 1 -15 Q9 -17 12 -11 "
        "Q18 -9 17 -3 C21 11 6 18 -5 14Z", color, w=5,
    )
    s.ink("M-13 -5 Q-10 11 10 7 Q5 15 -5 12 Q-16 10 -13 -5Z", INK, .36)
    s.line("M-8 -10 Q-3 -15 1 -12 M6 -12 L9 -10", light, 3)
    s.ink("M14 -5 Q18 5 8 9 Q14 9 14 -5Z", light)
    s.line("M-2 -6 L0 -10 M8 -4 L10 -8", INK, 2.5)
    s.path("M-12 7 C-17 0 -11 -8 -4 -6 Q5 -4 3 2 Q2 6 -4 5", color, w=3.5)
    s.line("M-10 0 Q-9 -3 -5 -3", light, 2.3)


FAR_ARM = (
    ("M174 176 Q192 214 207 181", 206, 181, 4),
    ("M178 178 Q205 224 222 180", 222, 180, 21),
    ("M175 170 Q198 182 201 193", 202, 194, 52),
    ("M167 176 Q153 206 136 197", 136, 197, -80),
)
NEAR_ARM = (
    ("M98 172 Q73 202 105 199", 108, 196, 52),
    ("M106 170 Q81 162 55 180", 55, 180, -97),
    ("M103 164 Q92 193 119 205", 119, 205, 96),
    ("M103 171 Q122 215 171 187", 171, 187, 62),
)


def arm(s, pose, near, fabric, trim, *, glove=GLOVE, glint="#8a9dd6",
        large=False, custom=None):
    d, x, y, angle = custom or (NEAR_ARM if near else FAR_ARM)[pose]
    size = 1.15 if large else 1
    s.line(d, INK, 32 * size)
    s.line(d, fabric, 21 * size)
    if near and not custom:
        fold = (
            "M83 178 Q92 179 101 186", "M86 158 Q82 168 87 178",
            "M90 184 Q98 187 110 179", "M105 194 Q116 188 121 182",
        )[pose]
        s.line(fold, trim, 7)
    with s.group(at(x, y, angle, size if near else -size, size)):
        s.path("M-13 9 Q1 5 12 10 L12 20 Q-1 25 -13 19Z", trim, w=3.5)
        fist(s, glove, glint)
