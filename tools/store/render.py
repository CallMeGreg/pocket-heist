"""Run `python3 tools/store/render.py [venue]` from the repo root with librsvg and Pillow."""

from argparse import ArgumentParser
from io import BytesIO
from pathlib import Path
from subprocess import run

from PIL import Image, ImageChops, ImageFilter


def render(venue="jewelry"):
    target = (3240, 1350)
    png = run(
        ["rsvg-convert", "-w", str(target[0] * 2), f"tools/store/{venue}.svg"],
        check=True, capture_output=True,
    ).stdout
    with Image.open(BytesIO(png)) as source:
        if source.size != (target[0] * 2, target[1] * 2) or source.mode != "RGB":
            raise ValueError("Expected a full-bleed opaque 12:5 illustration")
        scene = source.resize(target, Image.Resampling.LANCZOS)

    # Diffuse only bright highlights, keeping ink and the play lane crisp.
    mask = scene.convert("L").point(lambda value: max(0, (value - 130) * 2))
    lights = Image.composite(scene, Image.new("RGB", target), mask)
    inner = lights.filter(ImageFilter.GaussianBlur(13))
    outer = lights.filter(ImageFilter.GaussianBlur(45))
    glow = Image.blend(inner, outer, 0.5).point(lambda value: value * 0.52)
    return ImageChops.screen(scene, glow)


if __name__ == "__main__":
    venues = ("jewelry", "casino", "hideout")
    parser = ArgumentParser(description="Render one venue or all of them.")
    parser.add_argument("venue", nargs="?", choices=venues)
    venue = parser.parse_args().venue
    output = Path("assets/store")
    output.mkdir(exist_ok=True, parents=True)
    for name in (venue,) if venue else venues:
        image = render(name)
        if name == "hideout":
            image = image.resize((2160, 900), Image.Resampling.LANCZOS)
        image.save(output / f"{name}.png", optimize=True)
