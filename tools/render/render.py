"""Desenha a lista de elementos gerada por render_ui.luau (código real da UI) num PNG.

Uso: python3 tools/render/render.py build/ui.json build/ui.png
Emula o suficiente do Roblox para prévias: Frame/Text/Image, UICorner, UIStroke (fora da borda),
alinhamento de texto com contorno, recorte e espelhamento de ImageRect, ScaleType Fit.
"""
from __future__ import annotations

import json
import sys
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FONT = ROOT / "tools/render/fonts/Fredoka.ttf"  # equivalente local da Fredoka One do Roblox
FONT_TITLE = ROOT / "tools/render/fonts/LuckiestGuy.ttf"  # Luckiest Guy (nativa do Roblox)


@lru_cache(maxsize=None)
def font(size: int, bold: bool = True):
    if bold:
        return ImageFont.truetype(str(FONT_TITLE), max(6, int(size)))
    f = ImageFont.truetype(str(FONT), max(6, int(size)))
    try:
        f.set_variation_by_name("Bold")
    except Exception:
        pass
    return f


def nine_slice(im: Image.Image, center, scale: float, w: int, h: int) -> Image.Image:
    """Emula ScaleType.Slice do Roblox: cantos fixos (×scale), bordas e miolo esticados."""
    l, t, r, b = center
    W, H = im.size
    rr, bb = W - r, H - b
    L, T, R, B = [max(0, int(round(v * scale))) for v in (l, t, rr, bb)]
    if L + R > w:
        k = w / max(1, L + R)
        L, R = int(L * k), int(R * k)
    if T + B > h:
        k = h / max(1, T + B)
        T, B = int(T * k), int(B * k)
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    xs_src = [(0, l), (l, r), (r, W)]
    ys_src = [(0, t), (t, b), (b, H)]
    xs_dst = [(0, L), (L, w - R), (w - R, w)]
    ys_dst = [(0, T), (T, h - B), (h - B, h)]
    for (sy0, sy1), (dy0, dy1) in zip(ys_src, ys_dst):
        for (sx0, sx1), (dx0, dx1) in zip(xs_src, xs_dst):
            if sx1 <= sx0 or sy1 <= sy0 or dx1 <= dx0 or dy1 <= dy0:
                continue
            piece = im.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.NEAREST)
            out.paste(piece, (dx0, dy0))
    return out


def tint(im: Image.Image, c) -> Image.Image:
    if not c or tuple(c) == (255, 255, 255):
        return im
    r, g, b, a = im.split()
    r = r.point(lambda v: v * c[0] // 255)
    g = g.point(lambda v: v * c[1] // 255)
    b = b.point(lambda v: v * c[2] // 255)
    return Image.merge("RGBA", (r, g, b, a))


def gradient_fill(size, box, top, bottom, alpha):
    """Imagem RGBA com degradê vertical dentro de box."""
    x0, y0, x1, y1 = box
    h = max(1, y1 - y0 + 1)
    g = Image.new("RGBA", (max(1, x1 - x0 + 1), h))
    gd = ImageDraw.Draw(g)
    for i in range(h):
        t = i / max(1, h - 1)
        c = tuple(int(top[k] + (bottom[k] - top[k]) * t) for k in range(3))
        gd.line([(0, i), (g.width, i)], fill=(*c, alpha))
    return g


@lru_cache(maxsize=None)
def sprite(key: str):
    for d in ("assets/final", "assets/sprites"):
        p = ROOT / d / f"{key}.png"
        if p.exists():
            return Image.open(p).convert("RGBA")
    return None


def rgba(c, t=0.0):
    return (c[0], c[1], c[2], int(round(255 * (1 - t))))


def wrap_lines(text: str, f, width: float):
    words = text.split(" ")
    lines, cur = [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if f.getlength(t) <= width or not cur:
            cur = t
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def draw_op(canvas: Image.Image, op):
    x, y, w, h = op["x"], op["y"], op["w"], op["h"]
    if w <= 0 or h <= 0:
        if not op.get("text"):
            return
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r = int(op.get("corner") or 0)
    box = [round(x), round(y), round(x + w) - 1, round(y + h) - 1]
    if box[2] < box[0] or box[3] < box[1]:
        box = None
    st = op.get("stroke")
    if st and box and st["t"] < 1:
        t = int(st["thickness"])
        d.rounded_rectangle([box[0] - t, box[1] - t, box[2] + t, box[3] + t], radius=r + t, fill=rgba(st["color"], st["t"]))
    if op["bgT"] < 1 and box:
        if st and st["t"] < 1:
            # limpa o miolo do traço antes de pintar o fundo translúcido
            d.rounded_rectangle(box, radius=r, fill=(0, 0, 0, 0))
        gr = op.get("gradient")
        if gr:
            mask = Image.new("L", canvas.size, 0)
            ImageDraw.Draw(mask).rounded_rectangle(box, radius=r, fill=255)
            g = gradient_fill(canvas.size, box, gr["top"], gr["bottom"], int(round(255 * (1 - op["bgT"]))))
            full = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
            full.paste(g, (box[0], box[1]))
            layer.paste(full, (0, 0), Image.composite(mask, Image.new("L", canvas.size, 0), mask))
        else:
            d.rounded_rectangle(box, radius=r, fill=rgba(op["bg"], op["bgT"]))
    elif st and box:
        d.rounded_rectangle(box, radius=r, fill=(0, 0, 0, 0))
    if op.get("sprite") and box:
        im = sprite(op["sprite"])
        if im is not None:
            ox, oy = op["rectOffset"]
            sx, sy = op["rectSize"]
            flip = False
            if sx < 0:
                flip = True
                sx = -sx
                ox = ox - sx
            if sx > 0 and sy > 0:
                im = im.crop((int(ox), int(oy), int(ox + sx), int(oy + sy)))
            if flip:
                im = im.transpose(Image.FLIP_LEFT_RIGHT)
            tw, th = int(round(w)), int(round(h))
            px, py = round(x), round(y)
            im = tint(im, op.get("tint"))
            if op.get("scaleType") == "Slice" and tw > 0 and th > 0:
                im = nine_slice(im, op["sliceCenter"], op.get("sliceScale", 1), tw, th)
            elif op.get("scaleType") == "Fit":
                k = min(w / im.width, h / im.height)
                tw, th = max(1, int(im.width * k)), max(1, int(im.height * k))
                px, py = round(x + (w - tw) / 2), round(y + (h - th) / 2)
            if tw > 0 and th > 0:
                im = im.resize((tw, th), Image.NEAREST)
                if op.get("imageT", 0) > 0:
                    a = im.getchannel("A").point(lambda v: int(v * (1 - op["imageT"])))
                    im.putalpha(a)
                layer.alpha_composite(im, (px, py)) if px >= 0 and py >= 0 else layer.paste(im, (px, py), im)
    text = op.get("text")
    if text:
        if op.get("scaled"):
            size = int(min(op.get("maxSize") or 100, h * 0.8))
            while size > 6 and font(size, op.get("bold", True)).getlength(text) > w:
                size -= 1
            op = dict(op, textSize=size)
        f = font(op["textSize"], op.get("bold", True))
        lines = wrap_lines(text, f, w) if op.get("wrap") else [text]
        lh = int(op["textSize"] * 1.25)
        total = lh * len(lines)
        ay = op.get("alignY", "Center")
        ty = y + (h - total) / 2 if ay == "Center" else (y if ay == "Top" else y + h - total)
        for i, line in enumerate(lines):
            lw = f.getlength(line)
            ax = op.get("alignX", "Center")
            tx = x + (w - lw) / 2 if ax == "Center" else (x if ax == "Left" else x + w - lw)
            ts = op.get("textStrokeUi")
            if ts and ts["t"] < 1:
                sw, sc = max(1, int(round(ts["thickness"]))), tuple(ts["color"]) + (255,)
            elif op.get("textStroke"):
                sw, sc = 1, (12, 10, 24, 255)
            else:
                sw, sc = 0, (0, 0, 0, 0)
            # compensa a linha de base de cada fonte para centralizar como no Roblox
            base = 0.02 if op.get("bold", True) else 0.12
            d.text((round(tx), round(ty + i * lh + (lh - op["textSize"]) / 2 - op["textSize"] * base)), line, font=f,
                    fill=rgba(op["textColor"]), stroke_width=sw, stroke_fill=sc)
    clip = op.get("clip")
    if clip:
        mask = Image.new("L", canvas.size, 0)
        ImageDraw.Draw(mask).rectangle([clip[0], clip[1], clip[0] + clip[2], clip[1] + clip[3]], fill=255)
        layer.putalpha(Image.composite(layer.getchannel("A"), Image.new("L", canvas.size, 0), mask))
    canvas.alpha_composite(layer)


def main():
    src, dst = sys.argv[1], sys.argv[2]
    data = json.loads(Path(src).read_text())
    canvas = Image.new("RGBA", (data["width"], data["height"]), (12, 10, 24, 255))
    for op in data["ops"]:
        draw_op(canvas, op)
    canvas.convert("RGB").save(dst)
    print("ok", dst)


if __name__ == "__main__":
    main()
