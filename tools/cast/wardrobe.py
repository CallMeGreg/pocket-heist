"""Clothing and carried props, grouped by back, torso, head and foreground."""

from typing import NamedTuple

import motion
from art import CREAM, GOLD, ICE, INK, STEEL, at, star


class Look(NamedTuple):
    fabric: tuple
    trim: tuple
    pants: tuple


NAVY = ("#494e7d", "#252750", "#171633")
IVORY = ("#fffae4", "#ede6d7", "#acb3d2")
TOMATO = ("#ff8546", "#ff443e", "#d3183b", "#94102d")
AMBER = ("#fff27c", "#ffc62b", "#ff861b", "#cf3a19")
VIOLET = ("#e693ff", "#a054ff", "#6931c1", "#341979")
ROSE = ("#ffa1c1", "#ff468d", "#be1965", "#761352")
GREEN = ("#b1fa57", "#21df85", "#05a67c", "#085a63")
CYAN = ("#b0fffb", "#24ebfc", "#169ae9", "#3a40b2")
LOOKS = {
    "rookie": Look(NAVY, IVORY, ("#40466a", "#242948")),
    "pickpocket": Look(("#34758c", "#154461", "#142b49"), AMBER, NAVY),
    "burglar": Look(("#915bea", "#503795", "#292153"), VIOLET, NAVY),
    "con": Look(("#8a3c75", "#481944", "#29183a"), ROSE, ("#63315d", "#3f2248")),
    "hacker": Look(GREEN, ("#23274a", "#15213b"), NAVY),
    "jewel": Look(("#4583d9", "#233277", "#171938"), CYAN, ("#2b3d82", "#171938")),
}


READY_ARMS = {
    "pickpocket": ("M98 172 Q63 184 86 202", 88, 200, 88),
    "burglar": ("M96 178 Q70 201 104 192", 109, 186, 38),
    "con": ("M95 175 Q85 207 127 194", 125, 186, 32),
    "hacker": ("M96 177 Q60 207 59 145", 58, 145, -17),
    "jewel": ("M100 173 Q66 198 93 204", 99, 208, 102),
}

SLEEVE_GLINTS = {
    "pickpocket": ("M77 191 Q80 175 98 170 L93 174 Q86 176 77 191Z", "#6ab8d0"),
    "burglar": ("M80 192 Q80 179 94 173 L88 181Z", "#ddaaff"),
    "con": ("M90 191 Q87 180 95 172 L99 174Z", "#ed83b7"),
    "hacker": ("M58 166 Q67 186 92 177 Q64 195 58 166Z", "#2cffad"),
    "jewel": ("M81 196 Q83 182 99 171 L104 175 Q90 174 81 196Z", "#8adfff"),
}


def sleeve(s, role, pose, near):
    outfit = LOOKS[role]
    ready = READY_ARMS.get(role) if near and not pose else None
    gloves = {"glove": IVORY, "glint": "#fff"} if role in ("con", "jewel") else {}
    motion.arm(s, pose, near, outfit.fabric, outfit.trim, custom=ready, **gloves)
    if ready:
        s.ink(*SLEEVE_GLINTS[role])


def diamond(s, x, y, size, angle=0):
    with s.group(at(x, y, angle, size / 20)):
        s.path("M-18 0 L-10 -10 L10 -10 L18 0 L0 18Z", GOLD, w=3)
        s.path("M-13 0 L-8 -7 L8 -7 L13 0 L0 13Z", ("#baffff", "#00d6ff", "#164ccb"),
               "#613469", 1.6)
        s.ink("M-13 0 L-6 0 L0 13Z M-6 0 L0 -7 L6 0Z", "#ecffff")
        s.ink("M0 13 L6 0 L13 0Z M-12 0 L-7 -7 L-6 0Z", "#0692dc")
        s.ink("M-6 0 L0 13 L6 0Z", "#64faff")
        s.line("M-12 0 L12 0", ICE, 1.3)
        star(s, 6, -4, 5, "#fff")


def body(s, role):
    outfit = LOOKS[role]
    shape = ("M101 153 Q120 146 170 155 Q184 172 185 194 Q188 215 159 217 "
             "Q105 220 92 203 Q85 186 101 153Z")
    s.ink(shape, outfit.fabric)
    with s.group(clip=shape):
        if role == "rookie":
            for y in (168, 186, 204):
                with s.group(at(0, y)):
                    s.ink("M88 -7 Q130 11 188 -5 L188 5 Q130 21 88 3Z", IVORY)
        elif role == "pickpocket":
            s.line("M167 169 Q148 196 102 207", INK, 19)
            s.line("M167 169 Q148 196 102 207", ("#e37d41", "#8c3a28"), 13)
            with s.group(at(137, 193, -24)):
                s.box(-9, -8, 18, 16, 3, GOLD, w=3)
                s.box(-5, -3, 10, 6, 1, "#722741", None)
                s.line("M1 0 L7 0", "#fff6a1", 3)
            s.line("M98 213 L188 204", "#5eeacf", 4)
        elif role == "burglar":
            s.line("M111 153 L128 212 M175 161 L169 212", NAVY, 14)
            s.line("M97 206 Q138 213 186 204", INK, 14)
            s.line("M82 156 Q111 160 130 193", INK, 18)
            s.line("M82 156 Q111 160 130 193", VIOLET, 11)
            for x in (130, 168):
                s.dot(x, 193, 4.5, GOLD, INK, 2)
            s.box(140, 200, 20, 13, 3, GOLD, w=3)
            s.box(145, 204, 10, 5, 1, "#431c53", None)
        elif role == "con":
            s.path("M113 166 L176 164 L152 216Z", IVORY)
            s.path("M108 167 L122 164 L148 214 L111 186 L120 182Z", ROSE)
            s.path("M172 160 L185 169 L178 181 L184 185 L154 213Z", ROSE)
            s.line("M116 171 L138 200 M177 174 L165 193", "#ff95ba", 2.8)
            s.dot(152, 198, 3, INK)
        elif role == "hacker":
            s.line("M148 175 L150 219", "#113b49", 6)
            s.line("M147 179 L149 216", "#a1fa89", 2)
            s.path("M110 214 L126 195 L168 194 L184 213Z", "#0a866f", "#075564", 3)
            s.line("M149 197 L149 217", "#163752", 4)
        elif role == "jewel":
            s.path("M110 159 Q110 196 152 209 Q181 193 186 172 L168 154Z", CYAN)
            s.path("M123 161 Q125 189 152 202 Q177 181 173 161Z", NAVY)
            s.dot(153, 211, 3.5, GOLD, INK, 2)
        s.ink("M86 147 L188 147 L188 168 Q151 192 117 181 Q114 198 133 225 L87 222Z",
              INK, .4)
        s.ink("M181 169 Q171 202 114 220 L191 228Z", "#242045", .24)
        s.line("M180 181 Q185 199 177 204", "#87b6ff", 3.8, .52)
    s.line(shape, INK, 5.5)
    if role == "pickpocket":
        s.path("M88 146 Q142 156 184 157 L188 177 Q170 194 125 187 Q96 181 88 170Z",
               AMBER, w=5)
        s.ink("M111 173 Q153 179 184 169 Q166 183 132 180Z", "#ffe24f")
        s.path("M75 150 Q93 147 103 164 L92 177 Q77 174 70 159Z", AMBER)
    elif role == "con":
        s.path("M150 173 C115 149 110 167 121 186 Q123 193 150 181 "
               "C181 194 181 183 180 167 Q179 158 150 173Z", ROSE)
        s.ink("M130 178 L149 175 L163 177 L153 178 L164 184 L149 179 L132 184Z", "#911046")
        s.dot(150, 177, 8, GOLD, INK, 3)
        s.dot(148, 175, 2.5, CREAM)
    elif role == "hacker":
        s.path("M87 144 Q107 167 149 168 Q176 165 186 155 L187 172 Q174 179 149 186 "
               "Q110 174 94 174Z", GREEN, w=5)
        s.line("M127 169 Q132 184 129 193 M171 170 Q166 179 169 191", INK, 5)
        s.line("M127 169 Q132 184 129 193 M171 170 Q166 179 169 191", "#d6ff66", 2.8)
        for x in (129, 169):
            s.box(x - 3.5, 188, 7, 10, 2, GOLD, w=2)
    elif role == "jewel":
        s.line("M107 155 Q151 213 184 155", INK, 8)
        s.line("M107 155 Q151 213 184 155", GOLD, 5)
        diamond(s, 150, 186, 15, -4)


def beanie(s):
    crown = "M75 63 C71 36 86 18 113 12 C143 4 183 14 196 28 Q207 40 206 58Z"
    s.ink(crown, TOMATO)
    with s.group(clip=crown):
        s.ink("M78 46 C115 25 167 27 185 28 L172 19 Q212 28 214 54 L80 68Z",
              "#b51139", .5)
        s.ink("M88 33 Q112 6 165 17 Q109 18 101 33 L99 28Z", "#ffb76a")
        s.line("M108 18 Q85 32 90 55 M127 12 Q108 21 105 47 M142 12 Q130 20 129 44 "
               "M157 14 Q158 28 155 45 M172 17 Q184 28 177 51 M188 24 Q199 40 195 49",
               "#b41734", 3.4, .78)
        s.line("M114 29 L121 22 M136 23 L139 18 M164 21 L166 25", "#ffd188", 3)
    s.line(crown, INK, 5.5)
    brim = ("M75 54 C103 38 159 29 198 40 Q212 42 215 56 L215 64 "
            "Q215 71 207 69 C169 59 118 63 87 80 Q77 84 74 76 L70 65 Q68 58 75 54Z")
    s.ink(brim, TOMATO)
    with s.group(clip=brim):
        s.ink("M69 63 C98 47 159 36 209 49 Q202 39 185 37 L118 32 L67 52Z", "#ff9259")
        s.ink("M71 74 C105 58 175 50 219 62 L222 75 L76 86Z", "#b40d39", .64)
        for x, y in ((77, 53), (88, 48), (99, 44), (111, 41), (123, 38), (135, 36),
                     (148, 35), (161, 35), (174, 36), (187, 37), (199, 40), (210, 44)):
            with s.group(at(x, y, (x - 168) * .22)):
                s.line("M0 2 Q-2 13 1 27", "#9e1331", 3, .75)
                s.line("M3 4 L3 10", "#ffb67b", 2.5)
        s.line("M79 56 Q104 43 138 41", "#ffe18b", 2.8)
    s.line(brim, INK, 5.3)
    with s.group(at(97, 63, -18)):
        s.box(-10, -9, 20, 18, 5, ("#631a33", "#3d1d39"), INK, 3)
        s.path("M-6 -1 L0 -6 L6 -1 L0 5Z", GOLD, None)


def snapback(s):
    cap = ("M70 65 Q66 33 94 21 Q137 1 176 19 Q207 31 210 61 "
           "Q210 68 203 66 Q131 55 82 77 Q71 80 70 65Z")
    s.ink(cap, AMBER)
    with s.group(clip=cap):
        s.ink("M70 66 Q77 24 145 13 Q107 30 116 75 L66 82Z", "#e56b1e", .72)
        s.ink("M78 56 Q78 27 116 20 Q90 33 89 61Z", "#ffcf38")
        s.ink("M118 29 Q140 8 176 24 Q133 16 124 40Z", "#fffbc2")
        s.line("M109 69 Q99 25 144 13 Q190 18 196 66", "#ba4b23", 3)
        s.ink("M63 57 L117 47 L112 65 L68 77Z", "#ca4818")
        s.path("M119 61 Q116 34 145 32 Q178 29 183 56Z", ("#0b0e26", "#31435b"))
        s.line("M129 47 Q134 40 144 40", "#506584", 3)
        s.path("M106 58 Q128 47 183 49 L187 68 L110 72Z", ("#ffcc38", "#ff7a19"), w=3)
        for x, y in ((130, 58), (142, 56), (154, 56), (166, 56)):
            s.dot(x, y, 2.8, INK)
        s.line("M75 70 L99 62 M188 55 L208 58", "#fff081", 3)
        s.dot(91, 45, 4, INK, "#ffa51e", 2)
    s.line(cap, INK, 5.5)
    with s.group(at(115, 62, -9)):
        s.box(-7, -10, 15, 20, 3, "#276779", w=3)
        s.line("M-1 -5 L-1 5", "#83ffe7", 3)
    s.path("M123 16 Q122 8 135 8 Q145 9 146 14Z", AMBER, w=4)
    with s.group(at(53, 76, -16)):
        s.oval(0, 0, 5, 8, GOLD, INK, 2.5)
        s.dot(-1, -2, 1.8, CREAM)


def bandana(s):
    kerchief = ("M69 88 Q55 87 61 63 Q61 26 110 20 Q180 4 208 49 L215 66 "
                "Q165 53 99 77Z")
    s.ink(kerchief, VIOLET)
    with s.group(clip=kerchief):
        s.ink("M54 89 Q72 29 153 20 Q108 29 89 51 L118 42 Q76 56 76 91Z", "#6830c5")
        s.ink("M91 37 Q136 10 178 25 Q156 22 91 37Z", "#ffd3ff")
        s.path("M52 71 Q100 30 219 42 L220 69 L76 95 L53 89Z", VIOLET, "#3e175b", 3)
        s.ink("M73 69 Q113 43 171 43 Q135 47 119 54 L138 53Z", "#ffc2ff")
        s.line("M74 79 L128 59 M172 53 L210 57", "#632881", 3.2)
        s.line("M171 41 L193 43", "#f7b4ff", 3)
    s.line(kerchief, INK, 5.5)
    s.path("M139 51 L148 36 L165 37 L176 48 L160 65 L154 65Z", GOLD, w=3.5)
    s.ink("M150 48 L156 42 L165 48 L158 57Z", "#4b206d")
    s.line("M144 50 L150 40", CREAM, 2.4)
    with s.group(at(101, 143, 18)):
        s.box(-13, -5, 26, 10, 3, ("#ffe1ae", "#e4906b"), INK, 2.3)
        s.box(-3.8, -4, 8, 8, 1, "#ffeacc", None)
        s.dot(-9, 0, 1.3, "#a4595d")
        s.dot(9, 0, 1.3, "#a4595d")


def top_hat(s):
    silk = ("#783d78", "#381d50", "#21132c")
    s.path("M58 68 Q92 43 191 42 C223 42 222 58 206 63 L79 86 Q52 89 58 68Z",
           ("#982d6b", "#321636"), w=5)
    s.path("M75 28 Q58 16 87 12 Q149 3 185 13 Q196 16 188 29 L181 56 L97 70Z",
           silk, w=5.5)
    s.ink("M84 28 L93 27 L107 56 L95 56Z M99 28 L106 26 L114 46 L108 49Z",
          "#b267a2")
    s.ink("M166 21 L184 19 L176 48 L155 45Z", "#101022", .55)
    s.path("M73 22 Q73 8 139 8 Q183 7 190 16 Q180 23 132 25 Q78 30 73 22Z",
           ("#9f5390", "#56275f"), w=3.5)
    s.line("M82 19 Q98 12 134 12", "#ffb2db", 2.8)
    s.path("M86 47 Q132 29 185 33 L182 52 Q144 49 94 67Z", ROSE, w=3.5)
    s.line("M120 49 Q142 41 175 41", "#ff9dbd", 3)
    brim = ("M58 67 Q78 68 102 61 Q163 42 212 50 Q221 53 213 61 "
            "Q168 57 116 73 Q68 94 57 79 Q54 76 58 67Z")
    s.path(brim, silk, w=5.2)
    s.line("M109 65 Q151 50 199 53", "#e46498", 3.5)
    s.ink("M61 72 L87 74 L73 79 Q64 80 61 72Z", "#ff9acb")
    with s.group(at(94, 57, -15)):
        s.path("M0 0 Q5 -25 34 -23 Q31 -6 0 0Z M-3 -3 Q-9 -26 -28 -24 "
               "Q-30 -10 -3 -3Z", GOLD, w=3.5)
        s.line("M16 -13 L25 -18 M-18 -15 L-23 -19", CREAM, 2.5)
        s.path("M-17 -9 Q-15 -19 -4 -16 Q6 -23 16 -11 Q26 -7 18 6 "
               "Q19 17 3 16 Q-5 20 -11 13 Q-25 11 -20 -3Z", ROSE, w=4)
        s.path("M-10 -9 Q-6 7 6 10 Q21 3 14 -9 Q5 -4 0 -4Z", "#ce1b69", "#70114c", 2)
        s.path("M-12 -7 Q-8 -13 2 -12 Q11 -11 11 -4 Q5 8 -4 4 Q-10 3 -6 -4 "
               "Q-4 -7 3 -5", ROSE, "#801647", 2.8)
        s.line("M-13 -10 L-8 -13 M-16 1 Q-15 7 -10 8", "#ffcae1", 3)


def headphones(s):
    hood = ("M35 120 Q22 91 61 49 C75 7 141 -3 176 16 Q206 26 217 68 "
            "Q216 77 211 73 Q191 55 154 60 Q94 58 79 111 L58 144 L41 130Z")
    s.ink(hood, GREEN)
    with s.group(clip=hood):
        s.ink("M51 97 Q65 32 123 27 Q96 50 96 86 L50 147Z", "#008865")
        s.ink("M68 47 Q100 4 161 15 Q117 15 95 36 L101 28Z", "#ddff84")
        s.ink("M77 98 C81 55 151 14 219 55 L215 84 L122 109Z", "#075461")
        s.path("M61 108 Q87 44 144 42 Q200 39 220 78 L185 56 L97 95Z",
               ("#028470", "#1c2b4c"), w=3.5)
        s.ink("M74 64 Q121 21 193 36 Q145 33 117 42Z", "#5efa83")
        s.line("M152 14 Q176 22 186 40", "#077360", 3.5)
        s.line("M166 24 L173 31", "#c5ff4c", 3)
        s.line("M50 86 Q46 90 43 104", "#e9ff7b", 3)
    s.line(hood, INK, 5.5)
    with s.group(at(61, 105, -10)):
        s.box(-23, -27, 46, 54, 17, NAVY, w=5.5)
        s.box(-22, -25, 38, 48, 15, ("#95ff95", "#11b78e", "#085b6d"), w=4)
        s.box(-17, -19, 27, 38, 11, ("#293d5a", "#1a1933"), w=3)
        s.ink("M-2 -13 L5 -13 L-1 -3 L5 -3 L-6 12 L-4 2 L-11 2Z",
              ("#fbff88", "#69ff69"))
        s.line("M-16 -18 Q-12 -22 -5 -22", "#efffa0", 3)
        s.line("M-14 16 L-8 20", "#52ffbb", 2.5)


def beret(s):
    beret_shape = (
        "M63 75 C47 47 79 17 127 13 C154 6 173 19 196 29 "
        "Q220 40 211 62 Q207 71 197 67 Q133 52 85 79 Q69 86 63 75Z"
    )
    s.path("M88 23 Q77 13 88 11 Q99 8 104 19Z", CYAN)
    s.ink(beret_shape, CYAN)
    with s.group(clip=beret_shape):
        s.ink("M63 73 Q75 31 138 20 Q94 31 87 59 Q103 44 143 39 L109 53 "
              "Q169 26 206 49 Q196 37 188 31 Q225 39 216 70 L77 90Z",
              "#1875cc", .72)
        s.ink("M66 51 Q87 14 139 16 Q112 23 101 29 L104 24 Q80 35 66 51Z",
              "#e8ffec")
        s.line("M71 56 L68 65 M137 22 L148 19", "#bcffff", 3.4)
        s.path("M67 84 Q122 32 219 51 L213 73 L83 87Z", ("#287ee2", "#242577"), w=4)
        s.line("M88 72 Q126 48 199 54", "#71f7ff", 3)
    s.line(beret_shape, INK, 5.5)
    s.path("M138 48 C113 48 111 66 84 67 Q108 75 123 65 L118 71 "
           "Q142 70 149 51Z", ("#f3ffff", "#beddf7", "#6a93db"), w=3.5)
    s.ink("M107 65 Q124 51 135 52 L117 63Z", "#fff")
    with s.group(at(166, 43, 8)):
        s.path("M-13 -8 L-38 -13 Q-37 -4 -27 -1 L-35 0 Q-31 9 -20 8 "
               "L-26 10 Q-23 16 -9 14 L0 20 L22 13 Q26 8 15 8 L27 7 "
               "Q32 4 32 -1 L26 -2 Q36 -3 37 -14 L14 -8Z", GOLD, w=4)
        s.line("M-33 -9 L-26 -7 M24 -7 L31 -9", CREAM, 2.4)
        diamond(s, 0, -2, 29)
    for x, y, r in ((73, 149, 8), (219, 148, 6)):
        s.dot(x, y, r, GOLD, INK, 3.6)
        s.dot(x + 1, y, r * .68, ("#fff", "#c1f8ff", "#778dd7"))
        s.dot(x - 1, y - 2, r * .32, "#fff")


def behind_ears(s, role, pose):
    if role == "pickpocket":
        s.path("M106 66 Q70 88 18 63 Q6 56 14 49 Q40 27 102 39Z", AMBER, w=5.5)
        s.ink("M16 56 Q43 41 84 58 L85 71 L60 70 Q22 63 16 56Z", "#583147")
        s.line("M15 53 Q26 45 38 44", "#fff8b1", 3.5)
    elif role == "burglar":
        with s.group(f"translate(0 4) rotate({(-4, 3, 0, 1)[pose]} 82 46)"):
            s.path("M93 57 Q82 15 48 12 L54 24 L28 23 Q43 52 64 54 L33 52 "
                   "L18 72 Q59 81 93 57Z", VIOLET, w=5.5)
            s.ink("M43 29 L70 39 L57 22 Q78 29 85 54Z", "#f9aaff")
            s.ink("M29 68 L62 57 L43 70Z", "#f8acff")
    elif role == "hacker":
        s.path("M71 177 C19 148 24 75 68 41 L166 23 Q210 15 226 79 "
               "Q247 136 192 169 Q127 199 71 177Z", GREEN, w=5)


def hat(s, role, pose):
    if role == "rookie":
        with s.group("translate(4 1) scale(.95 1)"):
            beanie(s)
    elif role == "pickpocket":
        snapback(s)
    elif role == "burglar":
        bandana(s)
    elif role == "con":
        with s.group("translate(0 1)"):
            top_hat(s)
        s.dot(106, 144, 2.4, INK)
    elif role == "hacker":
        with s.group("translate(0 2)"):
            headphones(s)
    elif role == "jewel":
        beret(s)


def back(s, role, pose):
    if role == "pickpocket":
        with s.group(f"translate(4 2) rotate({(-2, 17, 5, 14)[pose]} 89 164)"):
            s.path("M103 178 C54 188 47 146 8 147 L22 132 L11 117 "
                   "Q48 112 89 153Z", AMBER, w=5.5)
            s.ink("M14 121 Q48 117 76 153 Q54 135 35 132 L44 130Z", "#fff594")
            s.ink("M17 143 Q45 137 70 165 Q42 149 17 143Z", "#cc481f")
    elif role == "burglar":
        with s.group(f"translate(4 0) rotate({(0, 5, -4, 4)[pose]} 73 166)"):
            loot_bag(s)
    elif role == "con":
        with s.group(f"rotate({(0, 14, 6, 13)[pose]} 118 189)"):
            s.path("M103 169 Q84 203 46 215 Q50 226 80 218 L73 229 Q104 228 129 203Z",
                   ROSE, w=5)
            s.ink("M56 215 Q72 215 96 199 Q78 217 56 215Z", "#ff92bc")
    elif role == "jewel":
        with s.group(f"rotate({(0, 12, 7, 9)[pose]} 108 179)"):
            s.path("M115 156 Q73 184 27 165 Q48 200 94 208 L86 212 L133 212Z",
                   CYAN, w=5)
            s.ink("M40 174 Q67 192 98 190 L77 192 L94 201 Q58 193 40 174Z", "#2951c0")
            s.line("M43 172 Q54 181 73 182", ICE, 3)


def eyewear(s, role):
    if role == "con":
        s.oval(196, 104, 25, 29, "#ffbb55", a=.12)
        s.oval(196, 104, 25, 29, None, INK, 7.5)
        s.oval(196, 104, 25, 29, None, GOLD, 4.5)
        s.ink("M180 88 Q193 73 208 83 L179 111 L177 103 L197 83Z", "#fff", .45)
        star(s, 214, 85, 7.7, "#fff")
        s.line("M218 116 Q244 150 204 166", INK, 5)
        s.line("M218 116 Q244 150 204 166", "#fcbb39", 2.5)
        for x, y in ((218, 116), (224, 127), (227, 140), (222, 153), (210, 162)):
            s.dot(x, y, 3.2, GOLD, INK, 1.6)
    else:
        glasses = (
            "M92 89 L101 79 L151 77 L163 87 L165 119 L152 136 L112 138 L97 125Z",
            "M174 87 L184 76 L212 76 L221 84 L220 112 L210 129 L184 129 L175 117Z",
        )
        s.line("M74 94 L101 99 M154 99 L181 98", INK, 12)
        s.line("M74 94 L101 99 M154 99 L181 98", "#43ebbd", 5)
        for d in glasses:
            s.ink(d, ("#42d8ff", "#2bffca"), .13)
            s.line(d, INK, 9)
            s.line(d, ("#b4ff6d", "#21ffd8", "#1593cb"), 4)
        s.ink("M100 93 L106 83 L132 82 L103 113Z M105 116 L137 83 L143 82 L106 122Z "
              "M180 89 L188 81 L200 81 L181 106Z", "#f1ffff", .38)
        s.line("M95 95 L99 105 M182 80 L206 79", "#faffb9", 2.4)


def front(s, role, pose):
    if role == "burglar":
        x, y, a = ((211, 194, 15), (220, 190, 2), (212, 190, 11), (190, 198, 24))[pose]
        s.line(f"M172 181 Q186 213 {x} {y}", INK, 34)
        s.line(f"M172 181 Q186 213 {x} {y}", "#4c3188", 23)
        s.ink("M166 180 Q167 198 192 203 Q171 192 175 175Z", "#9356ee")
        s.line(f"M{x-15} {y-3} l4 13", "#ac62ff", 7)
        with s.group(at(x, y, a)):
            s.path("M-6 37 L-6 -24 Q-6 -43 10 -43 Q27 -43 27 -26 L27 -18 "
                   "L17 -16 L15 -26 Q14 -33 10 -31 Q6 -31 6 -24 L6 34 L2 41Z",
                   STEEL, w=5)
            s.ink("M-4 -16 L-4 -25 Q-3 -39 10 -40 Q3 -35 1 -27 L1 -19Z", "#fff")
            s.line("M20 -22 L23 -23", "#4765a3", 2.4)
            s.line("M-2 19 L-2 34", ICE, 2.4)
            with s.group("scale(-1 1)"):
                motion.fist(s)


def loot_bag(s):
    s.path("M31 107 L13 91 L10 77 L24 79 L30 66 L44 72 L55 66 L58 94 L47 107Z",
           VIOLET, w=5)
    s.ink("M17 81 L34 96 L27 85 L33 73 L40 94 L46 87 L45 101Z", "#562582")
    sack = ("M34 104 Q0 133 10 166 Q21 199 69 192 L115 184 L101 128 L55 102Z")
    s.ink(sack, VIOLET)
    with s.group(clip=sack):
        s.ink("M43 103 Q8 145 23 169 Q35 194 99 170 L106 200 L11 205 L-1 130Z",
              "#50249a", .72)
        s.ink("M36 112 L23 142 L29 139 Q17 148 19 158 Q8 140 36 112Z", "#f0aaff")
        s.ink("M46 104 Q38 131 26 136 L34 121 L27 128 L39 106Z", "#782cb2")
        s.line("M18 171 Q29 190 58 187", "#b889ff", 3)
    s.line(sack, INK, 5.5)
    with s.group(at(39, 102, -14)):
        s.box(-17, -6, 35, 12, 6, GOLD, w=4)
        s.line("M-10 -2 L0 -2", CREAM, 2.5)
    with s.group(at(42, 156, -20)):
        s.path("M-14 -3 L-7 -10 L8 -10 L15 -3 L1 13Z", GOLD, "#3a1960", 3)
        s.ink("M-5 -3 L0 -7 L5 -3 L0 4Z", "#70228b")
