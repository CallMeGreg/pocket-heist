"""From the project root: python3 -B tools/cast/render.py [rookie ...] [--proof]

Needs rsvg-convert and Pillow. --proof also writes a game-size contact sheet
alongside this script. Every frame is rasterized in isolation for safe sampling.
"""

import argparse
import io
from pathlib import Path
import subprocess

from PIL import Image

from art import Art


THIEVES = ("rookie", "pickpocket", "burglar", "con", "hacker", "jewel")
SECURITY = ("guard", "riot", "drone")
OUTPUT = Path("assets/cast")
CELL = 256
SCALE = 4
FILTER = Image.Resampling.LANCZOS


def draw(role, pose):
    if role in THIEVES:
        from raccoons import draw_thief as draw_actor
    else:
        from security import draw_security as draw_actor

    canvas = Art()
    draw_actor(canvas, role, pose)
    data = subprocess.run(
        ["rsvg-convert", "-w", str(CELL * SCALE), "-h", str(CELL * SCALE)],
        input=canvas.svg(), stdout=subprocess.PIPE, check=True,
    ).stdout
    image = Image.open(io.BytesIO(data)).convert("RGBA").resize((CELL, CELL), FILTER)
    # Remove isolated, nearly transparent ringing from the reduction filter.
    image.putalpha(image.getchannel("A").point(lambda v: 0 if v <= 4 else v))
    return image


def render(role):
    frames = [draw(role, i) for i in range(4)]
    bounds = [frame.getbbox() for frame in frames]
    print(f"{role:11}", *bounds, flush=True)
    for i, (left, top, right, bottom) in enumerate(bounds):
        if min(left, top, CELL - right) < 2 or abs(bottom - 248) > 1:
            raise ValueError(f"{role} pose {i} exceeds safe margins or misses the baseline")
    if len({frame.tobytes() for frame in frames}) != 4:
        raise ValueError(f"{role} has duplicate poses")
    strip = Image.new("RGBA", (CELL * 4, CELL))
    for i, frame in enumerate(frames):
        strip.paste(frame, (CELL * i, 0))
    strip.save(OUTPUT / f"{role}.png", optimize=True)
    return strip


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("roles", nargs="*", metavar="role")
    cli.add_argument("--proof", action="store_true")
    args = cli.parse_args()
    roles = args.roles or THIEVES + SECURITY
    if set(roles) - set(THIEVES + SECURITY):
        cli.error("valid roles: " + ", ".join(THIEVES + SECURITY))
    OUTPUT.mkdir(parents=True, exist_ok=True)
    if args.proof:
        proof = Image.new("RGB", (4 * 100 + 4 * 75, 100 * len(roles)), "#16254a")
    for row, role in enumerate(roles):
        strip = render(role)
        if args.proof:
            for size, left in ((100, 0), (75, 400)):
                line = strip.resize((size * 4, size), FILTER)
                proof.paste(line, (left, (row + 1) * 100 - size), line)
    if args.proof:
        proof.save("tools/cast/proof.png")


if __name__ == "__main__":
    main()
