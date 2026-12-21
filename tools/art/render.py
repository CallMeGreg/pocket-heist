"""Rasterize the game artwork with librsvg and Pillow. Run from the repo root."""

from io import BytesIO
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFont

SOURCE = Path(__file__).parent
ASSETS = Path("assets")
TITLE = ASSETS / "title"


def render(svg, width):
    xml = svg.encode() if isinstance(svg, str) else ET.tostring(svg)
    png = subprocess.run(["rsvg-convert", "-w", str(width)], input=xml,
                         capture_output=True, check=True).stdout
    return Image.open(BytesIO(png)).convert("RGBA")


def write(image, path, size):
    image.resize(size, Image.Resampling.LANCZOS).save(path, optimize=True)


def atlas():
    doc = ET.parse(SOURCE / "icons.svg").getroot()
    for i, icon in enumerate(doc[1]):
        offset = f"translate({i % 8 * 100 + 5} {i // 8 * 100 + 5}) scale(.9)"
        icon.set("transform", offset + " " + icon.get("transform", ""))
    write(render(doc, 3072), ASSETS / "icons.png", (1536, 960))


def mascot():
    gem = (SOURCE / "diamond.svg").read_text()
    write(render(gem, 1720), ASSETS / "diamond.png", (645, 540))
    svg = (SOURCE / "mascot.svg").read_text()
    nested = gem.replace('viewBox="0 0 430 360"', 'width="430" height="360"')
    doc = ET.fromstring(svg.replace("<!-- jewel -->", nested))
    for part, region in [("outfit", (50, 250, 910, 850)), ("face", (50, 0, 710, 570)),
                         ("paws", (0, 430, 710, 860))]:
        for layer in doc[1:]:
            layer.set("display", "inline" if layer.get("id") == part else "none")
        crop = render(doc, 2730).crop(tuple(n * 3 for n in region))
        box = crop.getchannel("A").getbbox()
        assert min(box[0], box[1], crop.width-box[2], crop.height-box[3]) > 1, (part, box)
        write(crop, TITLE / (part + ".png"), (crop.width // 2, crop.height // 2))
    for layer in doc[1:]:
        layer.set("display", "inline")
    portrait = render(doc, 2730).crop((286, 0, 1996, 1710))
    canvas = Image.new("RGB", portrait.size, "#263091")
    pen = ImageDraw.Draw(canvas)
    for i in range(24):
        pen.pieslice((-560, -560, 2270, 2270), i * 15, i * 15 + 7, fill="#3856c4")
    write(canvas, ASSETS / "sky.png", (432, 432))
    avatar = Image.new("RGBA", (432, 432))
    avatar.alpha_composite(portrait.resize((280, 280), Image.Resampling.LANCZOS), (76, 68))
    avatar.save(ASSETS / "avatar.png", optimize=True)
    pen_lab = ImageDraw.Draw(avatar)
    pen_lab.rounded_rectangle((118, 284, 314, 339), fill="#ffcd38", radius=17, outline="#141332", width=4)
    pen_lab.text((216, 310), "PLAYTEST", font=ImageFont.truetype(str(ASSETS / "fonts/LilitaOne.ttf"), 37),
                 fill="#151439", anchor="mm")
    avatar.save(ASSETS / "avatar_lab.png", optimize=True)
    canvas.paste(portrait, (0, 0), portrait)
    write(canvas, ASSETS / "icon.png", (1024, 1024))
    pen.polygon([(0, 1440), (1710, 1270), (1710, 1710), (0, 1710)], "#ffc532")
    font = ImageFont.truetype(str(ASSETS / "fonts/LilitaOne.ttf"), 294)
    pen.text((855, 1516), "PLAYTEST", fill="#10132c", font=font, anchor="mm")
    write(canvas, ASSETS / "icon_lab.png", (1024, 1024))


if __name__ == "__main__":
    TITLE.mkdir(parents=True, exist_ok=True)
    write(render((SOURCE / "logo.svg").read_text(), 3040), TITLE / "logo.png", (1520, 976))
    write(render((SOURCE / "slots.svg").read_text(), 1720), ASSETS / "slots.png", (645, 540))
    write(render((SOURCE / "chip.svg").read_text(), 768), ASSETS / "chip.png", (192, 192))
    write(render((SOURCE / "getaway.svg").read_text(), 1620), ASSETS / "getaway.png", (810, 483))
    atlas()
    mascot()
    mono = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 432 432">
      <path fill="white" fill-rule="evenodd"
       d="M94 181L153 124H279L338 181 216 319Z M120 184L182 184 210 292Z
       M312 184L251 184 222 292Z M192 174L216 138 240 174Z
       M163 134H203L180 170Z M269 134H229L252 170Z M154 142L168 174H121Z
       M278 142L264 174H311Z M203 220A15 15 0 1 1 229 220L233 243H199Z"/>
    </svg>'''
    write(render(mono, 864), ASSETS / "mono.png", (432, 432))
