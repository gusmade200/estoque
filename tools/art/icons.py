"""Ícones de interface em pixel art (24x24), próprios do Pixel Bonds."""
from __future__ import annotations

from pixel import Sprite, rgb, shade, tint

W = rgb("f4f1ea")


def _s():
    return Sprite(24, 24)


def sword_cross():
    s = _s()
    L = s.layer()
    for flip in (False, True):
        pts = [(3, 19), (17, 5)] if not flip else [(20, 19), (6, 5)]
        L.line(pts, rgb("dfe6f0"), 3)
    s.add(L)
    H = s.layer()
    H.line([(2, 21), (6, 17)], rgb("8a5a2a"), 3)
    H.line([(21, 21), (17, 17)], rgb("8a5a2a"), 3)
    H.line([(4, 15), (9, 20)], rgb("e3b13c"), 2)
    H.line([(19, 15), (14, 20)], rgb("e3b13c"), 2)
    s.add(H)
    return s.finish()


def heroes():
    s = _s()
    for dx, hair, shirt in ((-4, rgb("3a3a5a"), rgb("7a5ad0")), (5, rgb("f7d34a"), rgb("f2862a"))):
        L = s.layer()
        L.ell(6 + dx, 14, 17 + dx, 24, shirt)
        L.ell(7 + dx, 4, 16 + dx, 14, rgb("f5c9a0"))
        L.poly([(6 + dx, 9), (8 + dx, 2), (12 + dx, 4), (16 + dx, 1), (17 + dx, 9), (14 + dx, 6), (9 + dx, 7)], hair)
        s.add(L)
    return s.finish()


def bag():
    s = _s()
    L = s.layer()
    L.ell(4, 6, 20, 23, rgb("c8742a"))
    L.rect(8, 2, 16, 7, rgb("a85a20"))
    L.rect(6, 12, 18, 15, rgb("8a4a1a"))
    L.rect(11, 12, 13, 16, rgb("e3b13c"))
    s.add(L)
    return s.finish()


def egg():
    s = _s()
    L = s.layer()
    L.ell(5, 3, 19, 23, rgb("f6efe0"))
    s.add(L)
    F = s.layer()
    F.poly([(5, 13), (8, 11), (11, 14), (14, 11), (17, 14), (19, 12), (19, 16), (5, 16)], rgb("ffb24a"))
    F.ell(9, 6, 11, 8, rgb("ff8ac0"))
    F.ell(14, 18, 16, 20, rgb("8ad0ff"))
    s.flat(F)
    return s.finish()


def banner():
    s = _s()
    L = s.layer()
    L.rect(3, 2, 20, 4, rgb("8a5a2a"))
    L.poly([(5, 4), (18, 4), (18, 21), (11, 17), (5, 21)], rgb("3a9a5a"))
    s.add(L)
    F = s.layer()
    F.poly([(11, 7), (14, 11), (11, 15), (8, 11)], rgb("e3b13c"))
    s.flat(F)
    return s.finish()


def scroll():
    s = _s()
    L = s.layer()
    L.rect(5, 4, 18, 20, rgb("f0e0b8"))
    L.ell(3, 2, 8, 7, rgb("c8a870"))
    L.ell(15, 17, 20, 22, rgb("c8a870"))
    s.add(L)
    F = s.layer()
    for y in (8, 11, 14):
        F.line([(8, y), (15, y)], rgb("8a6a4a"))
    s.flat(F)
    return s.finish()


def gem(color=rgb("ff4aa8")):
    s = _s()
    L = s.layer()
    L.poly([(4, 9), (8, 4), (16, 4), (20, 9), (12, 21)], color)
    s.add(L, light=1.4)
    F = s.layer()
    F.line([(4, 9), (20, 9)], tint(color, 0.5))
    F.line([(8, 4), (10, 9), (12, 21)], shade(color, 0.7))
    F.line([(16, 4), (14, 9), (12, 21)], tint(color, 0.3))
    s.flat(F)
    return s.finish()


def coin():
    s = _s()
    L = s.layer()
    L.ell(3, 3, 20, 20, rgb("f0c040"))
    s.add(L, light=1.35)
    F = s.layer()
    F.ell(7, 7, 16, 16, rgb("d8a020"))
    F.rect(11, 8, 12, 15, rgb("fff0a0"))
    s.flat(F)
    return s.finish()


def element(kind: str):
    s = _s()
    L = s.layer()
    if kind == "agua":
        L.poly([(12, 2), (19, 13), (12, 21), (5, 13)], rgb("3a8ee6"))
        L.ell(5, 9, 19, 21, rgb("3a8ee6"))
    elif kind == "fogo":
        L.poly([(12, 1), (18, 10), (19, 16), (12, 22), (5, 16), (6, 9), (9, 12)], rgb("e8562a"))
        L.poly([(12, 9), (15, 15), (12, 20), (9, 15)], rgb("ffb03a"))
    elif kind == "terra":
        L.poly([(3, 18), (7, 7), (13, 4), (20, 9), (21, 18), (12, 21)], rgb("9a6a3a"))
        L.line([(8, 12), (13, 15), (17, 11)], rgb("6a4520"))
    elif kind == "luz":
        L.poly([(12, 1), (15, 9), (23, 9), (16, 14), (19, 22), (12, 17), (5, 22), (8, 14), (1, 9), (9, 9)], rgb("f0c040"))
    elif kind == "escuridao":
        L.ell(3, 3, 21, 21, rgb("8a5ad0"))
        L.ell(9, 1, 25, 17, (0, 0, 0, 0))
    s.add(L, light=1.35)
    return s.finish()


def star(color=rgb("f0c040")):
    s = Sprite(16, 16)
    L = s.layer()
    L.poly([(8, 0), (10, 5), (15, 6), (11, 10), (12, 15), (8, 12), (4, 15), (5, 10), (1, 6), (6, 5)], color)
    s.add(L, light=1.4)
    return s.finish()


def lock():
    s = Sprite(16, 16)
    L = s.layer()
    L.rect(3, 7, 12, 14, rgb("e3b13c"))
    L.d.arc([4, 1, 11, 10], 180, 360, fill=rgb("c8c8d0"), width=2)
    s.add(L)
    return s.finish()


def orb():
    s = Sprite(32, 32)
    L = s.layer()
    L.ell(3, 3, 28, 28, rgb("7a3ae0"))
    s.add(L, light=1.4)
    F = s.layer()
    F.poly([(16, 7), (18, 14), (25, 16), (18, 18), (16, 25), (14, 18), (7, 16), (14, 14)], rgb("fff0a0"))
    s.flat(F)
    return s.finish()


def build_all():
    out = {
        "icon_jogar": sword_cross(),
        "icon_herois": heroes(),
        "icon_mochila": bag(),
        "icon_pets": egg(),
        "icon_guilda": banner(),
        "icon_missoes": scroll(),
        "icon_loja": gem(),
        "icon_gema": gem(),
        "icon_ouro": coin(),
        "icon_star": star(),
        "icon_star_red": star(rgb("ff5a8a")),
        "icon_lock": lock(),
        "icon_orb": orb(),
    }
    for k in ("agua", "fogo", "terra", "luz", "escuridao"):
        out["el_" + k] = element(k)
    return out
