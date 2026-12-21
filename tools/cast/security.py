"""The boutique's uniformed bulldogs and flying sentry."""

import motion
from art import CREAM, GLOVE, GOLD, ICE, INK, STEEL, at, star


UNIFORM = ("#638fff", "#375ed4", "#293381", "#202151")
PLATE = ("#7090c6", "#35497d", "#222b59")
CARBON = ("#343b69", "#211e43", "#11132d")
BRASS = ("#fffccc", "#ffe667", "#ffbb26", "#d77517")
TAN = ("#ffdf95", "#ffb45f", "#d07446")
RUSSET = ("#df8340", "#a34331", "#6c2930")
IVORY = ("#fffbe6", "#ffe4b6", "#de9670")
NOSE = ("#46436a", "#201c37", "#0e1024")


def insignia(s, x, y, width):
    with s.group(at(x, y, 0, width / 44)):
        s.path("M-22 -14 L-12 -23 L0 -19 L12 -23 L22 -14 "
               "Q23 15 0 23 Q-23 15 -22 -14Z", BRASS, w=4.5)
        s.path("M-15 -10 L-11 -15 L0 -12 L11 -15 L15 -10 Q15 10 0 16 Q-15 9 -15 -10Z",
               ("#202455", "#4350a4"), "#c4661f", 1.7)
        s.ink("M0 -11 L3 -4 L12 -3 L5 2 L7 10 L0 5 L-7 10 L-5 2 L-12 -3 L-3 -4Z", BRASS)
        s.line("M-18 -12 L-12 -18", "#fff", 2.5)


def dress_cap(s):
    cap = ("M48 68 L31 54 Q19 43 34 34 Q83 -1 150 15 Q196 23 224 39 "
           "Q239 49 221 57 L197 72Z")
    s.ink(cap, UNIFORM)
    with s.group(clip=cap):
        s.ink("M27 37 Q68 25 109 43 Q89 47 71 68 L34 66Z", "#1b2b69")
        s.ink("M122 10 Q130 33 98 44 Q144 37 174 57 L216 35Z", "#3859ca")
        s.ink("M39 36 Q73 11 118 16 Q78 19 61 33Z", "#8de5ff")
        s.line("M120 16 Q197 26 229 45", "#8ebeff", 4.2)
        s.line("M38 42 Q65 40 83 48 M190 50 L223 51", "#5c77bf", 3.2)
        s.line("M41 50 Q66 50 82 58 M183 55 L225 55", "#ffb635", 3)
        s.ink("M101 42 Q119 18 164 30 L168 49 L142 61Z", "#1d2465", .58)
    s.line(cap, INK, 6)
    band = "M45 58 Q117 26 206 52 L213 71 L52 87Z"
    s.path(band, CARBON, w=5)
    s.line("M52 62 Q114 35 201 54", "#5878b3", 2.8)
    brim = ("M55 78 Q122 50 205 63 Q226 66 236 77 Q240 84 228 86 "
            "Q153 68 87 82 Q70 86 55 78Z")
    s.path(brim, ("#5369a2", "#212140", "#13172e"), w=5)
    s.ink("M87 76 Q144 60 192 65 L169 70 Q126 68 87 76Z", "#91a9d9")
    s.ink("M201 67 Q226 72 231 81 L213 76Z", "#5470ac")
    s.line("M61 69 Q123 41 206 61", INK, 10)
    s.line("M61 69 Q123 41 206 61", BRASS, 6)
    s.dot(62, 69, 8, GOLD, INK, 4)
    s.dot(60, 66, 2.6, CREAM)
    s.dot(206, 61, 6.5, GOLD, INK, 3.5)
    with s.group(at(143, 43, 0)):
        s.path("M-8 9 Q-37 9 -45 -8 L-22 -6 L-17 -1 L17 -1 L22 -6 L45 -8 Q37 9 8 9Z",
               GOLD, w=3.5)
        s.line("M-34 -2 L-25 0 M35 -2 L25 0", "#fff4a2", 2.3)
        insignia(s, 0, 0, 47)


def ears(s):
    s.path("M183 63 Q216 50 232 76 Q243 94 232 113 Q221 121 205 105Z",
           RUSSET, w=6)
    s.ink("M211 74 Q239 90 228 109Z", "#642239")
    s.path("M84 72 Q47 47 22 84 Q12 98 24 120 Q32 135 58 110 L77 95Z",
           RUSSET, w=6)
    s.path("M31 120 Q51 116 69 77 Q39 81 34 104 Q30 115 31 120Z",
           ("#723040", "#ef7377"), w=3.6)
    s.ink("M25 103 Q17 85 48 72 Q30 85 25 103Z", "#ffbd72")
    s.line("M43 82 L53 77", "#ffad5d", 3)


def bulldog_eyes(s, riot):
    s.ink("M81 82 Q109 57 146 82 L152 107 Q138 137 97 128 Q71 119 81 82Z",
          "#ab5037" if not riot else "#653043")
    s.ink("M167 86 L207 77 Q222 99 209 120 L187 123 L170 107Z", "#bc6247")
    s.path("M93 89 Q121 89 153 105 Q149 128 116 124 Q94 122 93 89Z", CREAM, w=4.5)
    s.path("M171 103 Q193 87 209 87 Q214 118 193 122 Q173 123 171 103Z",
           CREAM, w=4.5)
    for x, y, r in ((128, 106, 12), (196, 105, 10)):
        s.oval(x, y, r, 15, ("#20162c", "#25172b", "#cf6735"), INK, 3.7)
        s.oval(x + 1, y - 1, r - 2, 12, "#100d22")
        s.dot(x - 4, y - 1, 4.1, "#fff")
        s.dot(x + 4, y + 5, 1.9, "#ffc06c")
    s.path("M80 84 Q99 72 116 77 L149 92 Q155 94 154 102 "
           "Q153 105 145 103 Q116 90 84 93Z", ("#693241", "#2e1931"), w=4)
    s.path("M171 93 Q193 70 216 79 L218 89 Q200 88 176 103 Q165 102 171 93Z",
           ("#532d3b", "#2e1931"), w=4)
    s.line("M95 84 Q105 81 116 84 M194 84 L203 82", "#945151", 2.8)


def muzzle(s):
    s.path("M111 132 Q123 114 177 122 Q209 123 218 149 "
           "Q219 174 162 176 Q118 178 110 153Z", IVORY, w=5.5)
    s.ink("M124 150 Q158 132 203 148 Q189 165 155 162 Q130 161 124 150Z", "#bd6556")
    s.line("M135 150 Q160 142 192 151", "#6e2936", 8)
    s.ink("M128 160 Q154 177 194 160 Q181 173 154 172Z", "#fffbe2")
    s.path("M160 112 Q183 100 213 116 Q233 130 216 147 Q206 159 187 151 "
           "Q176 147 165 141 Q135 162 111 151 Q85 143 99 123 "
           "Q114 102 160 112Z", IVORY, w=4.5)
    s.ink("M101 132 Q110 111 140 115 Q113 118 113 136 Q107 126 101 132Z", "#fffdf0")
    s.ink("M188 117 Q216 118 217 135 Q205 123 188 126Z", "#fffdf0")
    s.ink("M104 141 Q124 149 158 133 L167 128 Q188 147 215 143 "
          "Q205 155 188 148 L165 138 Q121 161 104 141Z", "#cc7456", .68)
    s.line("M167 126 L165 141", "#531e34", 3.5)
    for x, y in ((120, 130), (131, 135), (122, 139), (201, 128), (210, 131), (202, 136)):
        s.dot(x, y, 2.5, "#ae624f")
    s.path("M135 115 Q136 107 152 106 L177 106 Q197 106 194 117 L182 129 "
           "Q163 137 148 128Z", NOSE, w=5)
    s.ink("M143 114 Q149 105 178 110 Q167 111 164 116Z", "#989ac1")
    s.oval(151, 112, 5.7, 2.4, ICE)
    s.oval(149, 121, 4, 3.2, INK)
    s.oval(182, 120, 4, 3.2, INK)
    s.line("M154 127 Q165 132 177 126", "#434769", 2.8)
    s.path("M119 153 Q118 143 125 137 Q133 142 135 152 Q129 157 119 153Z", CREAM, w=3.2)
    s.path("M196 152 Q198 143 205 139 Q210 144 210 151 Q205 155 196 152Z", CREAM, w=3.2)


def dog(s, riot):
    base = ("M53 85 Q72 43 137 43 Q196 46 209 75 Q218 87 220 108 "
            "C242 119 239 151 209 158 L198 166 Q125 181 77 164 L78 160 "
            "Q41 156 39 131 Q37 111 53 85Z")
    if riot:
        s.ink("M180 63 L222 68 Q240 97 228 131 L204 137Z", "#273252")
    else:
        ears(s)
    s.ink(base, ("#e7a167", "#b35b4a", "#71364d") if riot else TAN)
    with s.group(clip=base):
        s.ink("M44 107 Q92 101 129 89 L103 48 L61 41Z", RUSSET, .35)
        s.ink("M41 139 Q88 164 113 122 L155 120 L155 178 L48 176Z", "#9e4340", .52)
        s.ink("M131 67 Q151 88 144 117 L182 119 Q172 89 187 69Z", IVORY)
        s.ink("M45 124 Q57 103 78 110 Q61 107 57 125 L55 118Z", "#ffe799", .92)
        s.ink("M65 115 Q80 120 88 113 Q88 127 64 123Z", "#c57651")
        s.ink("M57 143 Q77 145 82 138 L80 146 L101 149 Q71 153 57 143Z", "#ffbf71")
        s.ink("M220 113 Q233 120 232 137 L225 126Z", "#ffc571")
    s.line(base, INK, 6)
    bulldog_eyes(s, riot)
    muzzle(s)
    if riot:
        helmet(s)
    else:
        dress_cap(s)


def uniform(s, riot):
    chest = "M81 152 L171 147 Q197 168 189 207 Q148 228 74 211 Q68 173 81 152Z"
    s.path(chest, PLATE if riot else UNIFORM, w=6)
    s.ink("M80 160 Q161 157 187 167 Q164 188 80 190Z", INK, .38)
    s.ink("M80 172 L95 197 L139 210 L78 210Z", INK, .38)
    s.path("M73 197 Q127 208 189 197 L190 211 Q135 225 73 212Z", CARBON, w=4.5)
    s.box(126, 201, 29, 18, 3, BRASS, w=3.5)
    s.box(132, 205, 17, 10, 2, "#2d2650", None)
    s.line("M144 210 L151 210", "#fac746", 3.4)
    s.box(84, 197, 21, 20, 3, CARBON, w=3)
    s.dot(95, 204, 3, GOLD)
    if riot:
        s.path("M84 158 L148 155 L183 169 L164 203 L108 200 L86 191Z", CARBON)
        s.path("M85 184 L136 175 L155 197 L107 198Z", PLATE)
        s.line("M100 190 L135 186 M117 195 L143 192", "#8ca5c9", 2.6)
        insignia(s, 105, 182, 25)
    else:
        s.path("M113 157 L168 157 L148 202Z", ("#fbfff9", "#b0d9ff"))
        s.path("M121 159 L144 169 L128 189 L105 167Z", ("#a8ddff", "#407bd4"))
        s.path("M151 168 L178 159 L166 188Z", ("#9bd9ff", "#3977da"))
        s.path("M141 168 L157 168 L152 182 L157 198 L147 202 L137 197 L144 182Z",
               CARBON, w=3)
        s.line("M144 177 L151 177 M143 188 L141 194", "#7183b7", 2.8)
        insignia(s, 106, 185, 25)
        s.box(163, 187, 18, 6, 1, GOLD, w=2)


NEAR_ARM = (
    ("M90 170 Q56 167 58 193", 57, 191, -152),
    ("M89 169 Q57 154 34 183", 34, 182, -118),
    ("M89 166 Q52 194 90 205", 90, 205, 102),
    ("M90 168 Q99 215 138 184", 138, 184, 56),
)
FAR_ARM = (
    ("M170 172 Q208 170 212 190", 212, 191, 143),
    ("M174 172 Q203 217 222 181", 222, 181, 24),
    ("M177 167 Q206 168 205 202", 205, 202, 165),
    ("M173 165 Q170 197 147 185", 147, 185, -70),
)


def arm(s, pose, riot, near):
    swing = (NEAR_ARM if near else FAR_ARM)[pose]
    motion.arm(s, pose, near, PLATE if riot else UNIFORM, CARBON, large=True,
               glove=GLOVE if riot else TAN, glint="#92acd9" if riot else "#fff0a7", custom=swing)
    if near:
        x, y, a = ((75, 166, -15), (66, 165, -10), (74, 169, -27), (91, 181, -38))[pose]
        with s.group(at(x, y, a)):
            if riot:
                s.path("M-23 1 Q-15 -17 9 -16 L21 -5 L13 10 L-15 14Z", PLATE, w=5)
                s.line("M-14 -3 L5 -9 L12 -5", "#a0cbe6", 3.5)
                s.line("M-12 6 L10 1", "#1f3050", 4.5)
            else:
                s.box(-16, -6, 33, 14, 5, BRASS, w=4)
                s.line("M-10 -2 L-3 -2", CREAM, 2)
                s.dot(9, 1, 2.5, "#9e3f28")


def helmet(s):
    shell = ("M26 111 Q19 68 46 38 Q80 3 146 11 Q212 17 226 64 "
             "L218 87 L170 69 Q101 67 75 97 L79 142 L49 148Z")
    s.ink(shell, PLATE)
    with s.group(clip=shell):
        s.ink("M34 78 Q39 20 124 15 Q74 22 64 48 L71 42 Q53 70 53 87Z", "#91b9e7")
        s.ink("M40 60 Q57 28 96 22 Q62 32 53 57Z", "#cff5ff")
        s.ink("M95 14 Q116 41 98 63 L169 63 L142 12Z", "#4a63a5")
        s.path("M110 9 L153 9 Q190 33 196 67 L144 68 Q143 31 110 9Z", CARBON)
        s.ink("M133 16 L149 17 L169 37 L161 34Z", "#6b7aad")
        s.line("M195 31 Q213 45 218 62", "#90b4e4", 3.8)
        s.path("M23 83 Q73 48 127 50 L86 146 L16 144Z", CARBON)
        s.line("M32 87 L67 70", "#627fae", 4)
    s.line(shell, INK, 6)
    with s.group(at(160, 39, 4)):
        insignia(s, 0, 0, 37)
    s.path("M32 91 Q31 70 52 70 Q75 67 81 89 L90 135 Q88 148 73 154 L53 150 "
           "Q29 142 32 91Z", CARBON, w=5)
    s.path("M42 105 L67 113 L77 144 L56 142 L41 130Z", PLATE, w=3.5)
    s.line("M51 122 L62 126 M54 130 L65 134", INK, 3.5)
    visor = ("M59 83 Q112 52 219 64 Q231 67 234 80 Q244 130 220 139 "
             "Q139 131 82 141 Q69 143 64 129Z")
    s.ink(visor, ("#1756a4", "#0c92df", "#5feaff"), .26)
    with s.group(clip=visor):
        s.ink("M69 112 L95 70 L121 64 L80 133Z M86 135 L133 63 L141 63 L98 135Z "
              "M182 133 L228 64 L239 78 L206 136Z M211 135 L236 95 L236 105 L217 137Z",
              "#bdffff", .32)
        s.ink("M64 102 Q106 68 232 77 L235 61 L63 52Z", "#0e2a5b", .64)
        s.ink("M65 106 Q108 75 165 69 Q103 76 66 88Z", "#69c9fa", .48)
    s.line(visor, INK, 9)
    s.line(visor, ("#bff8ff", "#4cc6ff", "#3670b7"), 4)
    s.line("M81 76 Q110 64 154 64 M222 67 Q229 69 230 76", "#e2ffff", 3)
    s.dot(54, 94, 22, PLATE, INK, 5)
    s.dot(54, 94, 15, CARBON, INK, 3.2)
    s.dot(54, 94, 9, STEEL, INK, 3)
    s.line("M50 98 L58 91", "#29335d", 3)
    s.line("M38 89 Q41 81 51 78", ICE, 3.2)


def shield(s, pose):
    x, y, angle = ((199, 192, 6), (200, 188, 10), (197, 188, 3), (178, 193, -6))[pose]
    with s.group(at(x, y, angle)):
        shape = ("M-43 -32 L-32 -46 L30 -46 L43 -33 L40 23 Q35 38 0 51 "
                 "Q-34 39 -40 23Z")
        s.path(shape, STEEL, w=6)
        s.ink("M-38 -29 L-30 -43 L14 -43 L-25 -38 L-36 -15Z", "#fff")
        s.ink("M39 -27 L32 22 L7 43 L37 24Z", "#a6eaff")
        inner = "M-34 -28 L-27 -37 L26 -37 L34 -28 L31 20 Q24 32 0 41 Q-25 31 -31 20Z"
        s.path(inner, ("#6168b1", "#315294", "#1b2450"), w=3.5)
        with s.group(clip=inner):
            s.ink("M-42 1 L-4 -39 L15 -39 L-33 18Z M33 -18 L-9 41 L4 40 L37 -3Z",
                  "#5ad6ff", .36)
            s.line("M-29 -22 L-20 -32 L20 -32", "#85c6fb", 3)
            s.ink("M-34 -12 L-34 -22 L0 -10 L33 -22 L33 -13 L0 1Z", "#171f4c")
            s.ink("M-34 -19 L-20 -14 L-16 -7 L-34 -13Z M34 -19 L20 -14 L16 -7 L34 -13Z",
                  GOLD)
        insignia(s, 0, -1, 41)
        for xx, yy in ((-36, -32), (35, -31), (-33, 23), (33, 23), (0, 46)):
            s.dot(xx, yy, 2.7, "#2b385f")
            s.dot(xx, yy - 1, 1.4, ICE)


def rotor(s, pose):
    s.path("M-43 -3 L-34 24 Q-30 34 -16 35 L16 35 Q33 34 36 20 L43 -3Z",
           PLATE, w=5)
    s.path("M-38 15 L38 12 L33 25 Q24 37 -12 34 L-31 29Z", CARBON)
    s.ink("M-27 21 L-17 23 L-14 30 L-22 29Z M-12 23 L-2 23 L0 31 L-9 30Z "
          "M4 23 L14 23 L13 30 L4 31Z", GOLD)
    s.path("M-44 -2 Q-39 22 0 20 Q41 21 44 -2 L40 10 Q36 27 0 27 Q-36 27 -41 11Z",
           STEEL, w=3.5)
    s.oval(0, -1, 44, 19, STEEL, INK, 5)
    s.oval(0, -1, 36, 14, ("#15142d", "#293968"), INK, 3.6)
    with s.group(f"translate(0 -1) scale(1 .38) rotate({(0, 48, 93, 144)[pose]})"):
        for angle in (0, 120, 240):
            with s.group(f"rotate({angle})"):
                s.path("M-4 6 L-7 -31 Q3 -37 17 -28 L5 6Z", ("#89f1ff", "#4674af", "#242952"),
                       w=2.8)
                s.line("M-3 -27 L11 -26", "#e2ffff", 3)
    s.oval(0, -3, 10, 6, GOLD, INK, 3.2)
    s.oval(-2, -5, 4, 1.8, CREAM)
    s.line("M-35 -9 Q-24 -16 -7 -17 M18 -15 L24 -13", "#fff", 3)
    s.line("M-33 10 Q-23 16 -11 16", "#7badde", 2.8)


def beacon(s, pose):
    glass = "M106 48 L110 22 Q112 8 134 9 Q155 8 158 23 L162 48Z"
    s.ink(glass, ("#ff8880", "#ff224c", "#a40c36"))
    with s.group(clip=glass):
        s.ink("M142 9 Q171 38 130 39 L128 47 L167 48 L166 21Z", "#be0742")
        with s.group(at((132, 141, 149, 125)[pose], 31)):
            s.box(-9, -7, 18, 20, 5, ("#ffd996", "#ff7e24", "#ec1631"), None)
            s.oval(0, -2, 4, 6, "#fff6af")
        s.ink("M114 33 Q115 14 131 14 Q121 21 120 35Z", "#ffe6d0")
        s.oval(139, 15, 6, 2.5, "#ffbfab")
    s.line(glass, INK, 5.5)
    s.path("M101 53 L102 42 Q133 36 164 42 L167 51 L139 64Z", CARBON)
    s.line("M109 46 Q131 42 155 46", "#80b4eb", 3.5)


def led(s, x, y, scale, tilt=0):
    with s.group(at(x, y, tilt, scale, 1)):
        aperture = ("M-25 -21 Q-5 -13 23 -6 Q30 -2 23 13 Q15 25 -5 20 "
                    "Q-25 14 -27 -15 Q-27 -20 -25 -21Z")
        s.path(aperture, ("#ff1049", "#ff1635", "#ff6641"), "#7b163d", 7)
        s.line(aperture, "#ff4371", 2.5)
        s.ink("M-21 -7 Q-13 10 13 1 L21 -2 Q20 18 0 16 Q-16 14 -21 -7Z",
              ("#ff7d44", "#ffc054"))
        s.oval(9 if scale > 0 else -7, 6, 6.3, 8, "#fff5b7")
        s.ink("M-23 -17 L15 -6 L-5 -8 L-21 -9Z", "#ffbeb2")


def sensor(s, pose):
    shell = ("M51 97 Q56 53 109 49 L156 49 Q195 50 215 82 "
             "Q231 108 223 153 Q221 189 178 202 Q135 216 92 194 Q47 173 51 97Z")
    s.ink(shell, PLATE)
    with s.group(clip=shell):
        s.ink("M57 74 L115 48 L180 45 Q199 61 214 86 Q170 68 85 93Z",
              ("#9dc4f5", "#4574cb", "#244294"))
        s.ink("M61 106 Q69 72 113 62 L103 82 L89 93 L91 151 L126 195 L169 205 "
              "L117 233 L26 151Z", "#182045", .87)
        s.ink("M87 64 Q111 48 163 54 Q132 57 116 64Z", "#c6f5ff")
        s.path("M111 43 L166 43 L200 89 L135 93Z", UNIFORM)
        s.line("M151 55 L164 56 L179 74", "#8cbcff", 3)
        s.ink("M199 61 L221 105 L206 87 L192 84Z", "#9eddf5")
        s.path("M76 138 L111 131 L221 146 L216 184 L176 208 L112 202 L85 178Z", STEEL)
        s.ink("M88 158 L129 182 L106 181 L126 198 L109 198Z", "#5179b7")
        s.ink("M113 176 L139 184 L144 197Z M209 168 L200 186 L190 191Z", "#f4fffa")
        s.path("M139 176 L193 171 L180 195 L154 198Z", CARBON, w=3.6)
        s.line("M150 181 L156 191 M162 180 L165 191 M176 180 L174 190", "#6c8dd2", 3.6)
        s.line("M74 151 L94 176 M201 181 L214 166", "#327bc7", 3.4)
    s.line(shell, INK, 6)
    glass = ("M87 101 Q104 81 163 85 Q223 81 226 107 L224 142 "
             "Q220 163 198 167 Q157 176 112 163 Q91 157 88 141Z")
    s.path(glass, ("#474269", "#151431", "#0c1127"), w=6)
    s.ink("M97 109 Q104 90 168 90 Q132 94 123 98 L130 99Z", "#768bbb")
    s.ink("M207 94 Q218 96 221 112 L215 103 L192 96Z", "#a2bbe4")
    s.line("M106 155 Q127 167 163 165 M198 162 L210 157", "#304c79", 3)
    led(s, 131, 129, 1, 4)
    led(s, 196, 127, -.72, -4)
    s.path("M152 77 L97 87 L90 75 L127 75 L104 68 L113 62 L166 71Z", BRASS, w=3.5)
    s.path("M162 72 L194 63 L202 70 L185 77 L208 76 L214 85 L164 80Z", BRASS, w=3.5)
    insignia(s, 157, 72, 35)
    s.oval(67, 136, 24, 29, PLATE, INK, 5)
    s.oval(65, 136, 17, 22, CARBON, INK, 3.5)
    s.oval(63, 136, 10, 15, ("#a8e8ff", "#5582bf"), INK, 3)
    s.line("M61 128 L62 144", INK, 3.8)
    s.line("M47 135 L50 125", ICE, 3.2)


def claw(s, x, y, angle, near):
    s.line(f"M{113 if near else 174} 176 L{x} {y}", INK, 24)
    s.line(f"M{113 if near else 174} 176 L{x} {y}", "#566fa5", 13)
    with s.group(at(x, y, angle, 1 if near else -.95, 1)):
        s.path("M-18 -3 L-24 10 Q-27 19 -9 28 L-5 19 Q-11 14 -9 11 L-4 5Z",
               STEEL, w=4.7)
        s.path("M17 -3 L25 10 Q28 17 12 27 L7 19 Q14 15 11 11 L4 6Z",
               PLATE, w=4.7)
        s.path("M-18 -8 Q-4 -17 16 -8 L19 2 L9 11 L-14 9 L-20 2Z", CARBON, w=4.7)
        s.line("M-15 -1 L-9 5 M-5 -4 L3 5 M7 -4 L13 2", GOLD, 4.4)
        s.line("M-21 10 L-21 15 M19 10 L20 14", ICE, 2.8)


def drone(s, pose):
    # The paired ducted fans counterpitch while the pincers reach alternately.
    far = ((204, 68, 7), (202, 81, 11), (203, 70, 4), (201, 83, 9))[pose]
    near = ((52, 74, -7), (53, 53, -12), (52, 64, -8), (53, 57, -15))[pose]
    with s.group(at(*far, .95)):
        rotor(s, pose)
    claw(s, *((170, 216, 0), (185, 204, -24), (167, 217.4, 0), (155, 217, 4))[pose], False)
    claw(s, *((96, 217.4, 0), (77, 216, 21), (91, 206, 7), (107, 201, -11))[pose], True)
    with s.group(f"rotate({(-3, 6, 1, 7)[pose]} 137 117)"):
        beacon(s, pose)
        sensor(s, pose)
    with s.group(at(*near)):
        rotor(s, pose)


def draw_security(s, role, pose):
    if role == "drone":
        drone(s, pose)
        return
    riot = role == "riot"
    if riot:
        s.path("M42 141 Q26 62 72 32 Q154 3 203 39 Q236 68 220 145 L168 170 L62 165Z",
               CARBON, w=6)
    else:
        with s.group(f"rotate({(0, 15, -7, 9)[pose]} 70 199)"):
            s.path("M80 194 Q36 199 41 175 Q16 202 58 211 L83 211Z", TAN, w=5.5)
    motion.legs(s, pose, ("#475480", "#202244"), PLATE, armored=True)
    arm(s, pose, riot, False)
    with s.group(("", "rotate(7 137 207)", "translate(0 -5) rotate(3 137 207)",
                  "rotate(7 137 207)")[pose]):
        uniform(s, riot)
    arm(s, pose, riot, True)
    move = ("rotate(-3 137 100)", "translate(7 2) rotate(3 137 100)",
            "translate(4 -2) rotate(1 137 100)", "translate(6 1) rotate(5 137 100)")
    with s.group(move[pose]):
        dog(s, riot)
    if riot:
        shield(s, pose)
