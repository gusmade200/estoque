"""Molduras da interface em pixel art (9-slice), desenhadas pixel a pixel.

Cada moldura tem 24x24 px com cantos de 8 px (SliceCenter = 8,8,16,16) e é ampliada sem
suavização no jogo (cada pixel da moldura vira PX pixels na tela). Assim os painéis, botões e
cartões ficam com cara de jogo em pixel art, combinando com os sprites.

Chaves geradas:
  ui_panel        painel principal (azul-noite com friso dourado)
  ui_panel_dark   painel interno (mais escuro, friso discreto)
  ui_inset        área rebaixada (barras, slots vazios)
  ui_btn          botão em tons de cinza: o jogo pinta com ImageColor3 (multiplica a cor)
  ui_tab          aba/etiqueta pequena, também tingível
  ui_card_<r>     cartão com friso na cor da raridade (r3, r4, r5, mitico, secreto, divino)
  ui_title        placa de título (madeira e ouro)
"""
from __future__ import annotations

from PIL import Image

SIZE = 24
CORNER = 8

OUT = (14, 10, 24, 255)


def hexc(h: str, a: int = 255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def notch_mask(x: int, y: int, size: int = SIZE, depth: int = 2) -> bool:
    """Cantos em degrau (pixel art): remove um triângulo de 'depth' pixels em cada canto."""
    for cx, cy in ((0, 0), (size - 1, 0), (0, size - 1), (size - 1, size - 1)):
        dx, dy = abs(x - cx), abs(y - cy)
        if dx + dy < depth:
            return True
    return False


def ring(x: int, y: int, size: int = SIZE) -> int:
    """Distância (em anéis) até a borda, respeitando os degraus do canto."""
    d = min(x, y, size - 1 - x, size - 1 - y)
    # nos cantos, o degrau empurra o anel para dentro
    for cx, cy in ((0, 0), (size - 1, 0), (0, size - 1), (size - 1, size - 1)):
        dx, dy = abs(x - cx), abs(y - cy)
        if dx < 4 and dy < 4:
            d = min(d, (dx + dy) - 2)
    return d


def frame(fill, trim, trim_hi, trim_lo, inner_line, fill_hi=None, trim_w=2) -> Image.Image:
    im = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    px = im.load()
    for y in range(SIZE):
        for x in range(SIZE):
            if notch_mask(x, y):
                continue
            r = ring(x, y)
            if r < 0:
                continue
            if r == 0:
                c = OUT
            elif r <= trim_w:
                # friso com luz no topo/esquerda e sombra embaixo/direita
                if y <= x and y < SIZE - 1 - x:
                    c = trim_hi if r == 1 else trim
                elif y > x and y >= SIZE - 1 - x:
                    c = trim_lo
                else:
                    c = trim
            elif r == trim_w + 1:
                c = inner_line
            else:
                c = fill
                if fill_hi and r == trim_w + 2 and y < SIZE // 2:
                    c = fill_hi
            px[x, y] = c
    return im


def button() -> Image.Image:
    """Botão tingível: base cinza-claro, luz branca em cima, sombra embaixo (efeito de tecla)."""
    im = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    px = im.load()
    base, hi, lo, lo2 = (205, 205, 205, 255), (255, 255, 255, 255), (130, 130, 130, 255), (95, 95, 95, 255)
    for y in range(SIZE):
        for x in range(SIZE):
            if notch_mask(x, y):
                continue
            r = ring(x, y)
            if r < 0:
                continue
            if r == 0:
                c = OUT
            elif y >= SIZE - 4:  # chanfro inferior (tecla)
                c = lo2 if y >= SIZE - 3 else lo
            elif r == 1 and y < SIZE // 2:
                c = hi
            elif y in (2, 3) and r >= 1:
                c = (235, 235, 235, 255)
            else:
                c = base
            px[x, y] = c
    return im


def build_all():
    out = {
        "ui_panel": frame(hexc("2b2350"), hexc("c8923a"), hexc("f2cf73"), hexc("7a4f1c"), hexc("17112c"), hexc("372e66")),
        "ui_panel_dark": frame(hexc("1d1838"), hexc("4a3f86"), hexc("6a5cb0"), hexc("2a2350"), hexc("120d24"), hexc("241e44"), trim_w=1),
        "ui_inset": frame(hexc("120e22"), hexc("0c0918"), hexc("0c0918"), hexc("3a3360"), hexc("161230"), None, trim_w=1),
        "ui_btn": button(),
        "ui_title": frame(hexc("7a4a24"), hexc("e0a83a"), hexc("ffe08a"), hexc("8a5a1c"), hexc("4a2a12"), hexc("8e5a2e")),
    }
    rar = {
        "r3": ("9aa4b0", "dfe4ea", "5a6470"),
        "r4": ("4a98e8", "a6d4ff", "1f4f8a"),
        "r5": ("e8b23a", "ffe48a", "8a5a10"),
        "mitico": ("ff5a8a", "ffb0c8", "8a1a3a"),
        "secreto": ("2ad8c8", "aafff4", "0f6a62"),
        "divino": ("fff2a8", "ffffff", "b8a048"),
    }
    for k, (c, hi, lo) in rar.items():
        out[f"ui_card_{k}"] = frame(hexc("221c40"), hexc(c), hexc(hi), hexc(lo), hexc("120d24"), hexc("2c2552"))
    return out


if __name__ == "__main__":
    import sys
    sheet = Image.new("RGBA", (SIZE * 12 * 4, SIZE * 4), (60, 60, 60, 255))
    for i, (k, im) in enumerate(build_all().items()):
        sheet.paste(im.resize((SIZE * 4, SIZE * 4), Image.NEAREST), (i * SIZE * 4, 0))
    sheet.save(sys.argv[1] if len(sys.argv) > 1 else "ui_frames.png")
