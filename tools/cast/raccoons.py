"""The thieves share a family resemblance, not a uniform."""

from typing import NamedTuple

import motion
import wardrobe
from art import CREAM, GOLD, ICE, INK, at


class Coat(NamedTuple):
    fur: tuple
    light: str
    shadow: str
    ruff: tuple


COATS = {
    "rookie": Coat(("#b6d2e5", "#748eaf", "#495686"), "#c8edff", "#47527e",
                   ("#fffde9", "#e8f4ff", "#a7c3e7")),
    "pickpocket": Coat(("#b3d4d2", "#718ea0", "#354771"), "#cbffff", "#424877",
                       ("#fff9da", "#f0eeda", "#9bb6da")),
    "burglar": Coat(("#969fc6", "#5c628c", "#333564"), "#bbceff", "#3e3868",
                    ("#fff9f1", "#dce2ff", "#968ec6")),
    "con": Coat(("#dccbe2", "#907fa6", "#594175"), "#ffedf6", "#57436f",
                ("#fffbdb", "#fff2ee", "#dbb4d6")),
    "hacker": Coat(("#97c8c7", "#548595", "#31416a"), "#baf7ff", "#33476f",
                   ("#fcffdc", "#d9ffff", "#88bed7")),
    "jewel": Coat(("#e2fbff", "#99bcdd", "#596599"), "#f5ffff", "#57588b",
                  ("#ffffea", "#f0ffff", "#b4cbe8")),
}
MASK = ("#313557", "#17182f", "#252442")
RINGS = ("#383b64", "#232542", "#1b1a39")
MOUTH = "#511936"
TONGUE = ("#ffaf8b", "#ff5072")


def tail(s, coat, pose):
    sway = (
        "", "matrix(1 .35 0 .62 0 29)", "matrix(1 .22 0 .8 0 10)",
        "matrix(1 .18 0 .72 0 32)",
    )[pose]
    brush = (
        "M122 184 C86 178 88 149 72 121 Q57 96 23 90 L28 100 L12 96 L15 111 "
        "Q4 132 11 163 L16 157 Q16 190 48 207 Q81 228 118 209Z"
    )
    with s.group(sway):
        s.ink(brush, RINGS)
        with s.group(clip=brush):
            s.ink("M4 154 Q31 129 70 143 L63 132 L78 137 L66 91 L5 79Z", coat.fur)
            s.ink("M1 137 Q20 110 57 124 L50 115 L67 117 L45 87 L1 80Z", coat.ruff)
            s.ink("M12 191 Q39 149 91 155 L97 172 Q44 176 43 216Z", coat.fur)
            s.ink("M68 225 Q71 188 102 175 L119 180 L102 220Z", coat.fur)
            s.ink("M7 114 Q27 210 118 181 L120 229 L4 224Z", "#1f2050", .26)
            s.ink("M73 118 L100 154 L121 171 L109 195 Q66 181 50 132Z", INK, .24)
            s.line("M13 151 Q18 144 28 142 M21 176 Q24 184 34 193 M46 201 L54 206",
                   coat.light, 4, .72)
            s.ink("M23 116 L22 105 L42 111 Q29 111 23 116Z", CREAM)
        s.line(brush, INK, 6)


def ears(s, coat):
    pink = ("#e46085", "#ff9fa2", "#ffd6a0")
    s.path("M166 58 Q186 28 215 18 Q224 15 224 28 Q227 60 215 82Z", coat.fur, w=6)
    s.path("M183 57 Q197 38 214 30 Q217 46 208 69Z", pink, w=3.5)
    s.line("M204 29 L217 23", coat.light, 3)
    s.path("M67 104 Q42 80 40 34 Q39 23 49 25 Q80 29 111 64 L96 92Z", coat.fur, w=6)
    s.ink("M46 44 Q42 31 49 30 Q70 34 88 50 Q52 33 46 44Z", coat.light)
    s.path("M67 90 Q51 68 52 39 Q79 47 98 71Z", pink, w=4)
    s.ink("M54 43 Q63 63 83 71 Q77 61 94 70 Q76 51 54 43Z", "#c64d74")
    s.ink("M58 59 Q64 71 76 77 L70 83Z", "#ffe1b6")


def face(s, coat):
    outline = (
        "M61 103 C69 61 102 41 152 41 Q215 40 224 99 Q226 111 237 118 L230 121 "
        "Q237 127 239 135 L227 137 L232 145 Q220 156 202 159 "
        "C178 175 132 179 96 165 L91 169 Q76 162 67 154 L54 153 L61 146 "
        "Q49 142 40 131 L53 129 L45 118 Q57 116 61 103Z"
    )
    s.ink(outline, coat.fur)
    with s.group(clip=outline):
        s.ink("M64 74 Q89 120 160 88 Q199 82 224 88 L210 29 L56 23Z", coat.shadow)
        s.ink("M38 110 L80 125 L71 110 Q94 128 129 131 Q154 139 182 126 "
              "Q220 137 233 119 L252 173 L123 189 L35 166Z", coat.ruff)
        s.ink("M41 126 L66 134 L60 138 Q78 145 95 145 L88 150 Q121 161 156 156 "
              "Q209 154 234 133 L244 151 L157 190 L66 176Z", coat.shadow, .38)
        s.ink("M48 118 L87 130 L70 129 L77 135 L46 127Z", CREAM)
        s.ink("M216 148 L227 141 L224 146 L240 138 L230 148Z", CREAM)
        s.ink("M68 146 Q84 154 104 155 L98 159 Q123 165 150 167 Q113 171 68 146Z",
              "#e8fdff")
        s.path("M68 111 Q74 89 98 77 Q109 71 121 72 L98 103Z", coat.light, None)
        s.ink("M134 106 Q154 94 161 68 Q176 70 181 96 L170 135Z", coat.ruff)
    s.line(outline, INK, 6)
    s.path("M59 98 L57 80 L71 86 L74 74 L90 84 L90 93", coat.fur, w=4)
    s.ink("M60 84 L71 89 L75 81 L82 88 L76 88 L73 95Z", coat.light)


def patches(s):
    s.path(
        "M61 109 Q75 106 87 94 C107 74 143 66 158 94 Q165 104 173 91 "
        "C189 65 211 72 221 96 Q225 107 232 110 L223 113 L229 119 "
        "Q215 141 195 138 Q183 137 173 127 L156 127 C139 148 111 148 84 134 "
        "L90 131 Q74 128 64 118 L75 117Z", MASK, w=3.5,
    )
    s.ink("M80 111 Q102 88 120 85 Q106 98 100 113 L98 106 L88 115 L92 109Z",
          "#555d8b")
    s.ink("M77 120 Q85 126 104 126 L99 130 L120 137 Q101 137 92 133 L96 130Z",
          "#414975")
    s.ink("M220 106 L224 110 L218 111 L222 115 L213 120Z", "#5b6697")


def eye(s, x, y, rx, ry, iris, angle=-7):
    with s.group(at(x, y, angle, rx / 26, ry / 28)):
        s.oval(0, 0, 26, 28, ("#fff8d5", "#fffef0", "#ffedc2"), INK, 4.5)
        s.ink("M-23 -5 Q-18 -28 4 -25 Q16 -24 22 -11 Q-3 -24 -23 -5Z",
              "#deb69c", .55)
        with s.group(at(7, 2, -angle)):
            s.oval(0, 0, 16, 21, ("#272643", INK, iris), INK, 3)
            s.oval(1, -1, 13, 16, "#0b0c21")
            s.ink("M-11 10 Q-1 22 12 9 Q2 27 -11 10Z", iris)
            s.oval(-6, -10, 6.4, 7, "#fff")
            s.dot(8, 7, 3, ICE)


def expression(s, role, pose):
    iris = {
        "hacker": "#19dcb8", "jewel": "#37c8fe", "con": "#ff7297",
        "pickpocket": "#ffab41", "burglar": "#b080fa",
    }.get(role, "#5f8dea")
    if role == "burglar":
        eye(s, 132, 109, 28, 25, iris)
        eye(s, 196, 105, 20, 23, iris)
    else:
        eye(s, 132, 107, 27, 27.8, iris)
        eye(s, 196, 103, 20, 25, iris, -8)
    if role in ("con", "jewel"):
        s.ink("M103 109 Q107 97 113 88 L104 85 L95 77 L95 86 L86 80 "
              "Q88 89 94 93 L89 93 L96 98 L91 98Z", INK)
        s.ink("M209 86 L221 78 L220 85 L226 81 L223 91 L216 96Z", INK)
    if role == "burglar":
        s.path("M88 77 Q98 63 119 69 L155 88 Q158 97 149 96 Q119 77 94 82Z", CREAM)
        s.path("M174 83 Q196 64 204 67 Q213 69 215 78 Q200 76 179 90Z", CREAM)
    elif role == "con":
        s.path("M99 88 Q132 64 148 85 L157 99 Q135 87 102 103Z",
               ("#c57099", "#683364"), w=3.8)
        s.line("M100 99 Q119 91 136 93", INK, 5)
        s.path("M173 84 Q199 70 212 72 L209 80 Q198 77 180 90Z", CREAM)
    elif role == "jewel":
        s.ink("M99 95 Q124 65 146 84 Q123 74 107 104Z", "#443063")
        s.line("M98 97 Q123 65 150 85", INK, 4.5)
        s.path("M98 82 Q107 67 129 71 L132 78 Q114 75 107 84Z", CREAM)
        s.path("M174 75 Q190 60 211 72 L207 79 Q193 71 178 80Z", CREAM)
    elif role == "pickpocket":
        s.path("M92 78 Q108 57 135 68 Q139 71 134 77 Q112 71 99 82Z", CREAM)
        s.path("M173 84 Q199 70 212 72 L209 80 Q198 77 180 90Z", CREAM)
    else:
        s.path("M90 84 Q106 65 125 70 L142 76 Q146 82 140 84 Q116 74 97 87Z", CREAM)
        s.path("M172 76 C183 64 200 62 211 73 L208 78 Q192 72 179 81Z", CREAM)
    if role in ("hacker", "con"):
        wardrobe.eyewear(s, role)
    muzzle = (
        "M108 149 Q125 146 142 134 Q148 128 156 127 Q163 115 177 120 "
        "Q186 128 198 131 Q213 132 218 143 Q216 153 199 157 "
        "Q174 170 144 165 Q126 164 108 149Z"
    )
    s.ink(muzzle, ("#fffde8", "#ffefd4", "#f5dad3"))
    s.ink("M117 148 Q127 147 144 135 Q155 127 166 128 Q146 136 144 143Z", "#fffef0")
    if role in ("con", "jewel"):
        s.oval(110, 145, 11, 4, "#ff8d93", a=.72)
        s.oval(214, 135, 6, 3.2, "#ff8d93", a=.72)
    else:
        s.oval(102, 145, 8, 2.8, "#fb989b", a=.67)
        s.dot(119, 148, 2.2, "#775975")
        s.dot(127, 144, 1.7, "#775975")
        s.dot(201, 138, 1.7, "#775975")
    if role == "burglar":
        s.path("M135 141 Q158 151 193 137 Q176 164 147 153Z", CREAM, w=3.8)
        s.path("M149 146 L160 147 L159 155 L151 154Z", GOLD, "#532940", 1.8)
    elif role == "con" or (role == "hacker" and pose == 0):
        s.path("M137 141 Q153 151 191 137 Q171 161 150 153 Q142 150 137 141Z",
               CREAM, w=3.6)
        s.line("M154 148 L153 152", "#b98388", 2.2)
    else:
        if role == "jewel":
            mouth = "M139 141 Q157 150 192 137 Q166 173 139 141Z"
        elif role == "pickpocket":
            mouth = "M138 140 Q160 151 193 137 Q186 162 165 162 Q147 162 138 140Z"
        else:
            mouth = "M139 141 Q163 152 192 137 Q183 166 162 161 Q149 159 139 141Z"
        s.ink(mouth, MOUTH)
        with s.group(clip=mouth):
            s.ink("M150 164 Q151 151 167 155 Q179 150 184 160 L173 169Z", TONGUE)
            s.ink("M140 144 L155 152 L158 142 L145 136 L141 135Z", CREAM)
            if role in ("pickpocket", "hacker"):
                s.ink("M176 140 L182 149 L189 136Z", CREAM)
        s.line(mouth, INK, 3.8)
    s.line("M136 145 Q136 140 142 139", INK, 3.3)
    s.ink("M155 130 Q172 151 189 127Z", "#d59689", .5)
    s.path("M155 122 C158 116 181 114 187 120 C193 126 181 136 172 137 "
           "Q161 136 155 127Z", ("#4f5175", "#1d1d38", "#0f0e22"), w=4)
    s.oval(166, 122, 6, 2.6, "#dce4fa")
    s.dot(176, 121, 1.6, "#99afe3")


def head(s, role, pose):
    coat = COATS[role]
    move = (
        "rotate(-4 143 103)", "translate(7 3) rotate(4 143 103)",
        "translate(4 -1) rotate(1 143 103)", "translate(6 1) rotate(6 143 103)",
    )
    with s.group(move[pose]):
        wardrobe.behind_ears(s, role, pose)
        ears(s, coat)
        face(s, coat)
        patches(s)
        expression(s, role, pose)
        wardrobe.hat(s, role, pose)


def draw_thief(s, role, pose):
    outfit = wardrobe.LOOKS[role]
    tail(s, COATS[role], pose)
    wardrobe.back(s, role, pose)
    motion.legs(s, pose, outfit.pants, outfit.trim, spats=role == "con")
    if role != "burglar":
        wardrobe.sleeve(s, role, pose, False)
    with s.group(("", "rotate(9 137 207)", "translate(0 -4) rotate(5 137 207)",
                  "rotate(10 137 207)")[pose]):
        wardrobe.body(s, role)
    head(s, role, pose)
    wardrobe.sleeve(s, role, pose, True)
    wardrobe.front(s, role, pose)
