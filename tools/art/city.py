"""The dusk skyline beyond the hideout. Run with python3 tools/art/city.py."""

from random import Random

from PIL import Image, ImageChops, ImageFilter

from render import TITLE, render

rng = Random(1859)
svg = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2160 900">
<defs>
  <linearGradient id="sky" x2="0" y2="1">
    <stop stop-color="#071442"/><stop offset=".23" stop-color="#203877"/>
    <stop offset=".46" stop-color="#5363b3"/><stop offset=".65" stop-color="#bb77ba"/>
    <stop offset=".78" stop-color="#fdb08e"/><stop offset="1" stop-color="#d16f9c"/>
  </linearGradient>
  <linearGradient id="moon" x1=".25" y1=".07" x2=".67" y2=".9">
    <stop stop-color="#fffdce"/><stop offset=".58" stop-color="#b5f4ff"/><stop offset="1" stop-color="#80bcfe"/>
  </linearGradient>
  <linearGradient id="mist" x2="0" y2="1">
    <stop stop-color="#ff8587" stop-opacity="0"/><stop offset="1" stop-color="#e65f98" stop-opacity=".4"/>
  </linearGradient>
  <radialGradient id="halo">
    <stop stop-color="#b9f7ff"/><stop offset=".45" stop-color="#7ed6ff" stop-opacity=".66"/>
    <stop offset="1" stop-color="#66b9ff" stop-opacity="0"/>
  </radialGradient>
  <linearGradient id="beam" x2=".6" y2="1">
    <stop stop-color="#ace5ff" stop-opacity="0"/><stop offset="1" stop-color="#ffeadd" stop-opacity=".36"/>
  </linearGradient>
  <linearGradient id="roof" x2=".15" y2="1">
    <stop stop-color="#394377"/><stop offset=".4" stop-color="#252c5a"/><stop offset="1" stop-color="#111736"/>
  </linearGradient>
  <path id="cloud" d="M0 0 Q31 -22 87 -20Q111 -53 167 -46Q230 -118 319 -51Q383 -70 410 -30Q480 -45 511 -18L673 0Z"/>
  <path id="spark" d="M0 -7Q1 -1 5 0Q1 1 0 7Q-1 1 -5 0Q-1 -1 0 -7"/>
</defs>
<path fill="url(#sky)" d="M0 0H2160V900H0Z"/>
<circle cx="1540" cy="332" r="605" fill="url(#halo)"/>
<circle cx="1540" cy="332" r="316" fill="#72bfee" opacity=".2"/>
<circle cx="1540" cy="332" r="278" fill="#8ddafd" opacity=".3"/>
<circle cx="1540" cy="332" r="246" fill="url(#moon)" stroke="#fffee6" stroke-width="7"/>
<g fill="#4facdf" opacity=".17">
  <circle cx="1634" cy="179" r="42"/><circle cx="1682" cy="214" r="18"/>
  <circle cx="1375" cy="330" r="49"/><circle cx="1390" cy="401" r="13"/>
  <circle cx="1503" cy="151" r="24"/><circle cx="1577" cy="130" r="10"/>
</g>
<path d="M0 136L13 0 379 741ZM794 0H1023L209 754ZM1790 700L1970 0H2137Z" fill="url(#beam)" opacity=".74"/>
''']
for _ in range(240):
    x, y = rng.randrange(2160), rng.randrange(520)
    if (x - 1540) ** 2 + (y - 332) ** 2 >= 253 ** 2:
        svg.append(f'<use href="#spark" transform="translate({x} {y}) scale({rng.uniform(.09, .8):.2f})" fill="#faecff" opacity="{rng.uniform(.36, .96):.2f}"/>')

for x, y, k, alpha in [(-160, 261, .91, .14), (1090, 211, .8, .20), (1610, 292, .95, .4),
                       (1749, 268, .95, .18), (50, 400, 1.14, .14), (700, 494, .9, .18),
                       (950, 356, 1.14, .23), (1590, 530, 1.12, .34), (170, 524, .9, .37)]:
    svg.append(f'<g transform="translate({x} {y}) scale({k})" fill="#d5d9ff" opacity="{alpha}">'
               '<use href="#cloud"/><path d="M29 9L381 17 403 26 194 23Z"/></g>')


def rect(x, y, w, h, color):
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#{color}"/>')


def tower(x, y, w, dark, light, edge, scale, lit):
    side = int(.25 * w)
    if rng.random() < .58:
        rect(x + 9, y - 18, w * .64, 19, dark)
        rect(x + 12, y - 20, w * .24, 4, edge)
        if rng.random() < .75:
            rect(x + w * .35, y - 55, 3, 43, dark)
            rect(x + w * .35, y - 56, 4, 6, "ff808e")
    rect(x, y, w, 900 - y, dark)
    rect(x + w - side, y, side, 900 - y, light)
    rect(x, y, w, scale * 3, edge)
    rect(x + w - 2, y, 2, rng.randrange(33, 95), edge)
    spacing = int(16 * scale)
    for wx in range(x + spacing // 2, x + w - side - 6, spacing):
        for wy in range(y + 12, 853, int(25 * scale)):
            if rng.random() < .53:
                color = rng.choice(lit) if rng.random() < .52 else light
                rect(wx, wy, int(scale * 8), int(scale * 14), color)


for i, (dark, light, edge, level) in enumerate([
        ("725ca1", "946cae", "f4a2b3", 493), ("453e84", "60549b", "ed92a3", 526),
        ("232959", "403b79", "a47ebd", 585), ("101739", "212656", "6266a4", 698)]):
    x = -12
    while x < 2160:
        width = rng.randint(42 + i * 12, 80 + i * 22)
        top = level + rng.randint(-62, 124) - (95 if x < 300 or x > 1850 else 0)
        colors = ["ffb47a", "ffebaf", "fd8272", "7395d9", "8376be"] if i > 0 else ["ffbfd3", "b293dd"]
        tower(x, top, width, dark, light, edge, .65 + .3 * i, colors)
        x += width + rng.randint(-12, 16)
    if i < 2:
        svg.append('<path d="M0 560H2160V776H0Z" fill="url(#mist)"/>')

# Needle towers and rooftop water tanks frame the title.
for x, y, k in [(338, 278, 1.2), (1810, 339, .95), (1012, 412, .68)]:
    svg.append(f'<g transform="translate({x} {y}) scale({k})">')
    svg.append('''<path fill="#151c4a" d="M-89 550V199H-64V156H-40V103H-23V65L0 -32 23 65V103H40V156H64V199H89V550Z"/>
      <path fill="#404485" d="M0 -32L23 65V103H40V156H64V199H89V550H56V230H32V172H23V127H10V77Z"/>
      <path d="M-17 78H21M-37 116H37M-60 167H61M-60 177H61M-85 209H85" fill="none" stroke="#cc819e" stroke-width="4"/>
      <path d="M-10 100V85M0 100V85M10 100V85M-24 149V129M-9 149V129M6 149V129M21 149V129" stroke="#ffcf7d" stroke-width="6"/>
      <circle cy="-32" r="6" fill="#ff6778"/><circle cy="-32" r="13" fill="#ff6375" opacity=".24"/>''')
    for row in range(10):
        for col in range(-4, 5):
            if rng.random() < .67:
                rect(col * 16 - 4, 226 + 26 * row, 8, 15, rng.choice(["ffc378", "f88377", "6367af"]))
    svg.append('</g>')

for x, y in [(138, 477), (495, 641), (1951, 425)]:
    svg.append(f'<g transform="translate({x} {y})" fill="#0e1535">')
    svg.append('''<path d="M-70 -23L0 -66 70 -23H59V82H-59V-23Z"/>
      <path d="M-48 80L-61 212 M48 80L61 212 M-45 81L57 177 M45 80L-55 175" stroke="#0e1535" stroke-width="11"/>
      <path d="M-48 -17H48V72H-48Z" fill="#232556"/>
      <path d="M-45 -15V36 M-32 -15V36 M-20 -15V36" stroke="#504881" stroke-width="5"/>
      <path d="M-61 6H58 M-62 44H58" stroke="#0e1535" stroke-width="8"/>
      <path d="M-68 -24L0 -65 53 -37" stroke="#8881ca" stroke-width="5" fill="none"/></g>''')
svg.append('''<path fill="#0b102b" d="M0 577H222V708H351V753H536V830H2160V900H0Z"/>
<path fill="#111635" d="M0 596H213V820H0Z"/><path fill="#252552" d="M0 593H219V619H0Z"/>
<path d="M0 588H222" stroke="#6868ab" stroke-width="6"/>
<path fill="#0a112c" d="M1855 660H2001V537H2160V859H1797Z"/>
<path d="M2001 544H2160M1855 666H2010" stroke="#394077" stroke-width="14"/>
<path d="M0 729L547 783 861 853 2160 742V900H0Z" fill="url(#roof)" stroke="#090e29" stroke-width="9"/>
<path fill="#0a1029" d="M0 789L693 872 928 870 2160 825V900H0Z"/>
<path d="M0 763L780 866M936 843L2160 774" fill="none" stroke="#4b5284" stroke-width="5"/>
<path d="M1120 825L1050 860M1378 804L1308 847M1741 783L1693 835M2060 756L2024 830" stroke="#141735" stroke-width="9"/>
</svg>''')
image = render("".join(svg), 3240).convert("RGB")
mask = image.convert("L").point(lambda v: max(0, (v-154)*2))
lights = Image.composite(image, Image.new("RGB", image.size), mask)
glow = lights.filter(ImageFilter.GaussianBlur(16)).point(lambda v: v * .35)
TITLE.mkdir(exist_ok=True, parents=True)
ImageChops.screen(image, glow).save(TITLE / "skyline.png", optimize=True)
