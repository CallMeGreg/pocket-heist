"""Small SVG drawing vocabulary. Artwork is in 256-unit, top-left-origin cells."""

from contextlib import contextmanager


INK = "#10112a"
CREAM = "#fff9e6"
ICE = "#cbf8ff"
STEEL = ("#f2ffff", "#9fc8ed", "#5277aa")
GOLD = ("#fff49b", "#ffbf39", "#e77721")
BOOT = ("#4f527b", "#282744", "#181831")
GLOVE = ("#51557a", "#302e4d", "#1f1c39")


class Art:
    """Tuples of colors are vertical gradients; paths default to dark ink."""

    def __init__(self):
        self.defs = []
        self.shapes = []
        self.gradients = {}

    def paint(self, color):
        if isinstance(color, str):
            return color
        if color is None:
            return "none"
        if color not in self.gradients:
            name = f"g{len(self.gradients)}"
            stops = "".join(
                f'<stop offset="{i/(len(color)-1):.3f}" stop-color="{c}"/>'
                for i, c in enumerate(color)
            )
            self.defs.append(f'<linearGradient id="{name}" x2="0" y2="1">{stops}</linearGradient>')
            self.gradients[color] = f"url(#{name})"
        return self.gradients[color]

    def shape(self, geom, fill, edge, width, opacity):
        stroke = f' stroke="{self.paint(edge)}" stroke-width="{width}"' if edge else ""
        self.shapes.append(f'<{geom} fill="{self.paint(fill)}"{stroke} opacity="{opacity}"/>')

    def path(self, d, fill, edge=INK, w=4, a=1):
        self.shape(f'path d="{d}"', fill, edge, w, a)

    def ink(self, d, fill, a=1):
        self.path(d, fill, None, a=a)

    def line(self, d, color=INK, w=3, a=1):
        self.path(d, None, color, w, a)

    def oval(self, x, y, rx, ry, fill, edge=None, w=4, a=1):
        self.shape(f'ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}"', fill, edge, w, a)

    def dot(self, x, y, r, fill, edge=None, w=4, a=1):
        self.oval(x, y, r, r, fill, edge, w, a)

    def box(self, x, y, width, height, r, fill, edge=INK, w=4, a=1):
        geom = f'rect x="{x}" y="{y}" width="{width}" height="{height}" rx="{r}"'
        self.shape(geom, fill, edge, w, a)

    @contextmanager
    def group(self, transform="", clip=None):
        attrs = f' transform="{transform}"' if transform else ""
        if clip:
            name = f"c{len(self.defs)}"
            self.defs.append(f'<clipPath id="{name}"><path d="{clip}"/></clipPath>')
            attrs += f' clip-path="url(#{name})"'
        self.shapes.append(f"<g{attrs}>")
        yield
        self.shapes.append("</g>")

    def svg(self):
        return (
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" '
            'stroke-linecap="round" stroke-linejoin="round">'
            f'<defs>{"".join(self.defs)}</defs>{"".join(self.shapes)}</svg>'
        ).encode()


def at(x, y, angle=0, sx=1, sy=None):
    return f"translate({x} {y}) rotate({angle}) scale({sx} {sx if sy is None else sy})"


def star(s, x, y, size, color=CREAM):
    with s.group(at(x, y, 0, size / 10)):
        s.ink("M0 -10 Q1 -1 8 0 Q1 1 0 10 Q-1 1 -8 0 Q-1 -1 0 -10Z", color)
