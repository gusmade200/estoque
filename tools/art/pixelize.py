"""Converte uma imagem gerada (fundo verde chapado) em sprite de pixel art de verdade.

Passos: recorte do fundo verde por distância de cor -> recorte justo do personagem ->
redução por "moda" de blocos (preserva cores sólidas, sem borrar) para caber em SIZE x SIZE
com pivô nos pés -> quantização para paleta limitada -> contorno escuro de 1 px.

Uso: python3 tools/art/pixelize.py entrada.png assets/final/<id>.png [tamanho=96] [cores=32]
"""
from __future__ import annotations

import sys
from collections import Counter

from PIL import Image


def key_green(img: Image.Image) -> Image.Image:
    img = img.convert("RGBA")
    px = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            # verde dominante = fundo; borda esverdeada recebe "despill"
            if g > 120 and g > r * 1.35 and g > b * 1.35:
                px[x, y] = (0, 0, 0, 0)
            elif g > r and g > b and g - max(r, b) > 25:
                px[x, y] = (r, max(r, b), b, a)
    return img


def bbox_alpha(img: Image.Image):
    return img.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()


def block_mode(img: Image.Image, out_w: int, out_h: int) -> Image.Image:
    """Cada pixel de saída = cor mais comum (opaca) do bloco correspondente."""
    w, h = img.size
    src = img.load()
    out = Image.new("RGBA", (out_w, out_h), (0, 0, 0, 0))
    dst = out.load()
    for oy in range(out_h):
        y0, y1 = int(oy * h / out_h), max(int((oy + 1) * h / out_h), int(oy * h / out_h) + 1)
        for ox in range(out_w):
            x0, x1 = int(ox * w / out_w), max(int((ox + 1) * w / out_w), int(ox * w / out_w) + 1)
            cnt = Counter()
            total = 0
            for y in range(y0, y1):
                for x in range(x0, x1):
                    r, g, b, a = src[x, y]
                    total += 1
                    if a > 128:
                        cnt[(r >> 3 << 3, g >> 3 << 3, b >> 3 << 3)] += 1
            if cnt and sum(cnt.values()) * 2 >= total:
                c = cnt.most_common(1)[0][0]
                dst[ox, oy] = (*c, 255)
    return out


def quantize(img: Image.Image, colors: int) -> Image.Image:
    alpha = img.getchannel("A")
    rgb = img.convert("RGB").quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    out = rgb.convert("RGBA")
    out.putalpha(alpha)
    return out


def outline(img: Image.Image) -> Image.Image:
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3]:
                    dst[x, y] = (24, 18, 30, 255)
                    break
    return out


def pixelize(path_in: str, path_out: str, size: int = 96, colors: int = 32) -> None:
    img = key_green(Image.open(path_in))
    bb = bbox_alpha(img)
    img = img.crop(bb)
    w, h = img.size
    inner = size - 4  # margem para o contorno
    scale = inner / max(w, h)
    ow, oh = max(1, round(w * scale)), max(1, round(h * scale))
    small = quantize(block_mode(img, ow, oh), colors)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(small, ((size - ow) // 2, size - 2 - oh), small)  # pivô nos pés
    outline(canvas).save(path_out)


if __name__ == "__main__":
    a = sys.argv[1:]
    pixelize(a[0], a[1], int(a[2]) if len(a) > 2 else 96, int(a[3]) if len(a) > 3 else 32)
    print("ok", a[1])
