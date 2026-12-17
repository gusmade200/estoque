"""Pequeno kit de pixel art usado para gerar os sprites provisórios do Pixel Bonds.

Cada parte do corpo é desenhada numa camada própria. A camada recebe sombreamento
automático (luz vindo de cima/direita) e contorno seletivo (sel-out) antes de ser
composta, o que separa visualmente braços, cabelo, roupa e armas.
"""
from __future__ import annotations

from PIL import Image, ImageDraw

Color = tuple


def rgb(hexstr: str) -> Color:
    hexstr = hexstr.lstrip("#")
    return tuple(int(hexstr[i : i + 2], 16) for i in (0, 2, 4)) + (255,)


def shade(c: Color, f: float) -> Color:
    return tuple(max(0, min(255, int(v * f))) for v in c[:3]) + (c[3] if len(c) > 3 else 255,)


def tint(c: Color, f: float) -> Color:
    """Clareia em direção ao branco (f entre 0 e 1)."""
    return tuple(int(v + (255 - v) * f) for v in c[:3]) + (c[3] if len(c) > 3 else 255,)


class Layer:
    def __init__(self, w: int, h: int):
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    # primitivas -----------------------------------------------------------
    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle([x0, y0, x1, y1], fill=c)

    def ell(self, x0, y0, x1, y1, c):
        self.d.ellipse([x0, y0, x1, y1], fill=c)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=c)

    def line(self, pts, c, w=1):
        self.d.line(pts, fill=c, width=w)

    def px(self, x, y, c):
        if 0 <= x < self.im.width and 0 <= y < self.im.height:
            self.im.putpixel((x, y), c)

    def erase(self, x0, y0, x1, y1):
        self.d.rectangle([x0, y0, x1, y1], fill=(0, 0, 0, 0))


class Sprite:
    """Sprite composto por camadas sombreadas e contornadas."""

    OUTLINE = (22, 14, 30, 255)

    def __init__(self, w: int = 96, h: int = 96):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    def layer(self) -> Layer:
        return Layer(self.w, self.h)

    def add(self, layer: Layer, shading: bool = True, outline: bool = True, light: float = 1.18,
            dark: float = 0.70, outline_color: Color | None = None):
        src = layer.im
        px = src.load()
        w, h = self.w, self.h
        out = src.copy()
        opx = out.load()

        def solid(x, y):
            return 0 <= x < w and 0 <= y < h and px[x, y][3] > 0

        if shading:
            for y in range(h):
                for x in range(w):
                    c = px[x, y]
                    if c[3] == 0:
                        continue
                    lit = not solid(x + 1, y - 1) or not solid(x, y - 1)
                    shadow = not solid(x - 2, y + 2) or not solid(x - 1, y + 2)
                    if shadow and not lit:
                        opx[x, y] = shade(c, dark)
                    elif lit and not shadow:
                        opx[x, y] = tint(c, light - 1.0)
        if outline:
            ring = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            rpx = ring.load()
            for y in range(h):
                for x in range(w):
                    if px[x, y][3] != 0:
                        continue
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        if solid(x + dx, y + dy):
                            n = px[x + dx, y + dy]
                            rpx[x, y] = outline_color or shade(n, 0.32)
                            break
            self.im.alpha_composite(ring)
        self.im.alpha_composite(out)

    def flat(self, layer: Layer):
        """Detalhes (olhos, marcas, brilhos) sem sombreamento nem contorno."""
        self.im.alpha_composite(layer.im)

    def finish(self, outline: bool = True) -> Image.Image:
        """Contorno externo escuro para leitura sobre qualquer cenário."""
        if not outline:
            return self.im
        src = self.im
        px = src.load()
        ring = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        rpx = ring.load()
        for y in range(self.h):
            for x in range(self.w):
                if px[x, y][3] != 0:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < self.w and 0 <= ny < self.h and px[nx, ny][3] > 200:
                        rpx[x, y] = self.OUTLINE
                        break
        ring.alpha_composite(src)
        self.im = ring
        return ring
