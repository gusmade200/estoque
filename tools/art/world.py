"""Inimigos, chefe, pet e cenário provisórios do marco A (criações próprias do jogo)."""
from __future__ import annotations

import math
import random

from PIL import Image, ImageDraw

from pixel import Sprite, rgb, shade, tint

WHITE = rgb("f4f1ea")


def guardian_abyss() -> Image.Image:
    """Guardião do Abismo (Terra): guardião de pedra escura, núcleo vermelho e grande cutelo.
    Quadro 192x192, voltado à direita (o cliente espelha para olhar à esquerda)."""
    s = Sprite(192, 192)
    stone = rgb("4a4450")
    stone2 = rgb("3a3540")
    moss = rgb("5f7a46")
    red = rgb("ff3a2a")
    # cutelo gigante atrás
    C = s.layer()
    C.poly([(120, 70), (176, 18), (188, 40), (134, 92)], rgb("6a6470"))
    C.poly([(176, 18), (188, 40), (190, 20)], rgb("8a8490"))
    C.line([(110, 100), (130, 80)], rgb("3a2a22"), 6)
    s.add(C, light=1.3)
    # pernas
    L = s.layer()
    L.rect(66, 140, 86, 182, stone2)
    L.rect(104, 140, 124, 182, stone)
    L.rect(60, 176, 90, 186, shade(stone2, 0.9))
    L.rect(100, 176, 132, 186, stone)
    s.add(L)
    # braço de trás
    A = s.layer()
    A.poly([(52, 70), (70, 66), (64, 130), (44, 128)], stone2)
    A.ell(38, 122, 64, 146, stone2)
    s.add(A)
    # tronco
    T = s.layer()
    T.poly([(56, 60), (136, 60), (130, 146), (62, 146)], stone)
    T.poly([(48, 54), (76, 48), (80, 70), (50, 74)], shade(stone, 1.1))
    T.poly([(116, 48), (144, 54), (142, 74), (112, 70)], shade(stone, 1.1))
    s.add(T)
    Cr = s.layer()  # rachaduras e alphonse
    for pts in ([(70, 80), (78, 96), (74, 110)], [(118, 84), (110, 100), (116, 120)], [(90, 130), (96, 142)]):
        Cr.line(pts, shade(stone, 0.55), 1)
    Cr.ell(58, 52, 74, 60, moss)
    Cr.ell(120, 50, 138, 58, moss)
    s.add(Cr, shading=False, outline=False)
    # núcleo vermelho
    N = s.layer()
    N.ell(84, 86, 108, 110, rgb("8a1a14"))
    N.ell(88, 90, 104, 106, red)
    N.ell(92, 93, 98, 99, rgb("ffd0a0"))
    s.add(N, shading=False)
    # cabeça (elmo de pedra)
    H = s.layer()
    H.poly([(78, 22), (114, 22), (122, 40), (116, 60), (76, 60), (70, 40)], stone)
    H.poly([(80, 22), (88, 6), (92, 22)], shade(stone, 1.15))
    H.poly([(102, 22), (108, 4), (114, 24)], shade(stone, 1.15))
    s.add(H)
    E = s.layer()
    E.rect(92, 36, 104, 40, rgb("ff5a3a"))
    E.rect(108, 36, 114, 40, rgb("ff5a3a"))
    s.add(E, shading=False, outline_color=rgb("8a1a14"))
    # braço da frente segurando o cabo
    F = s.layer()
    F.poly([(124, 66), (142, 70), (136, 108), (118, 104)], stone)
    F.ell(116, 96, 138, 116, stone)
    s.add(F)
    return s.finish()


def slime_tide() -> Image.Image:
    """Lodo das Marés (Água)."""
    s = Sprite()
    c = rgb("3aa6e6")
    L = s.layer()
    L.poly([(24, 88), (20, 76), (28, 60), (44, 50), (60, 52), (72, 64), (76, 80), (72, 88)], c)
    L.ell(40, 42, 54, 56, c)
    s.add(L, light=1.35)
    F = s.layer()
    F.rect(52, 64, 55, 70, rgb("102a40"))
    F.rect(62, 64, 65, 70, rgb("102a40"))
    F.px(52, 64, WHITE)
    F.px(62, 64, WHITE)
    F.line([(55, 76), (62, 76)], rgb("102a40"))
    F.ell(30, 60, 36, 66, tint(c, 0.6))
    s.flat(F)
    return s.finish()


def imp_ember() -> Image.Image:
    """Diabrete Ígneo (Fogo)."""
    s = Sprite()
    body = rgb("c8402a")
    flame = rgb("ffb03a")
    Fl = s.layer()
    Fl.poly([(36, 40), (42, 20), (48, 32), (54, 14), (60, 34), (66, 24), (68, 44)], flame)
    s.add(Fl, shading=False, outline_color=rgb("c8402a"))
    L = s.layer()
    L.ell(36, 36, 68, 66, body)
    L.poly([(42, 62), (62, 62), (60, 80), (44, 80)], body)
    L.rect(42, 80, 47, 89, shade(body, 0.8))
    L.rect(55, 80, 61, 89, body)
    L.poly([(64, 60), (76, 54), (74, 60), (64, 66)], body)
    L.poly([(40, 60), (30, 66), (40, 68)], shade(body, 0.85))
    s.add(L)
    F = s.layer()
    F.rect(52, 46, 55, 50, rgb("ffe27a"))
    F.rect(60, 46, 63, 50, rgb("ffe27a"))
    F.line([(52, 56), (63, 56)], rgb("3a0a0a"))
    F.px(54, 57, WHITE)
    F.px(60, 57, WHITE)
    s.flat(F)
    return s.finish()


def golem_rock() -> Image.Image:
    """Golem de Pedra (Terra)."""
    s = Sprite()
    st = rgb("8a7458")
    L = s.layer()
    L.rect(36, 76, 46, 89, shade(st, 0.85))
    L.rect(54, 76, 64, 89, st)
    L.poly([(30, 46), (68, 44), (72, 78), (28, 80)], st)
    L.ell(38, 22, 62, 48, st)
    L.ell(62, 50, 80, 70, st)
    L.ell(20, 50, 36, 70, shade(st, 0.85))
    s.add(L)
    F = s.layer()
    F.rect(50, 32, 54, 35, rgb("7af0a0"))
    F.rect(57, 32, 60, 35, rgb("7af0a0"))
    F.ell(36, 54, 44, 60, rgb("6a8a4a"))
    F.line([(46, 56), (52, 66)], shade(st, 0.55))
    s.flat(F)
    return s.finish()


def fox(tails: int = 1) -> Image.Image:
    """Raposa espiritual (família própria do jogo), quadro 48x48. A contagem de caudas é real."""
    s = Sprite(48, 48)
    fur = rgb("ffb24a")
    cream = rgb("fff0d6")
    T = s.layer()
    tails = max(1, min(10, tails))
    for i in range(tails):
        deg = 150 if tails == 1 else 115 + i * (110 / (tails - 1))
        a = math.radians(deg)
        x1 = 18 + round(math.cos(a) * 15)
        y1 = 31 - round(math.sin(a) * 15)
        T.line([(18, 32), (x1, y1)], fur if i % 2 == 0 else shade(fur, 0.9), 3)
        T.ell(x1 - 2, y1 - 2, x1 + 2, y1 + 2, cream)
    s.add(T)
    B = s.layer()
    B.ell(14, 26, 34, 40, fur)
    B.rect(17, 36, 20, 43, shade(fur, 0.85))
    B.rect(27, 36, 30, 43, fur)
    B.ell(26, 14, 42, 30, fur)
    B.poly([(28, 17), (30, 6), (34, 15)], fur)
    B.poly([(36, 15), (41, 6), (41, 18)], fur)
    B.poly([(38, 24), (46, 25), (40, 29)], cream)
    s.add(B)
    F = s.layer()
    F.rect(36, 20, 37, 22, rgb("2a1a10"))
    F.px(46, 25, rgb("2a1a10"))
    F.ell(28, 30, 34, 38, cream)
    s.flat(F)
    return s.finish()


def temple_background(w: int = 480, h: int = 270) -> Image.Image:
    """Templo em ruínas ao entardecer, torii vermelhos e montanhas (480x270, ampliar 4x)."""
    rnd = random.Random(7)
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    top, mid, low = (52, 40, 96), (214, 96, 92), (255, 186, 110)
    for y in range(h):
        t = y / (h * 0.62)
        if t < 0.5:
            a, b, k = top, mid, t / 0.5
        else:
            a, b, k = mid, low, min(1, (t - 0.5) / 0.5)
        c = tuple(int(a[i] + (b[i] - a[i]) * k) for i in range(3))
        # pontilhado em faixas para manter estética de pixel
        d.line([(0, y), (w, y)], fill=c + (255,))
    d.ellipse([300, 120, 360, 180], fill=(255, 226, 160, 255))
    for i in range(40):
        x, y = rnd.randrange(w), rnd.randrange(80)
        d.point((x, y), fill=(255, 240, 220, 255))

    def ridge(base, amp, col, seed, step=6):
        r = random.Random(seed)
        pts = [(0, h)]
        y = base
        for x in range(0, w + step, step):
            y = max(base - amp, min(base + amp // 3, y + r.randint(-5, 5)))
            pts.append((x, y))
        pts.append((w, h))
        d.polygon(pts, fill=col)

    ridge(150, 40, (110, 70, 120, 255), 1)
    ridge(168, 30, (84, 56, 98, 255), 2)
    ridge(186, 18, (62, 44, 74, 255), 3)
    # chão de pedra do templo
    d.rectangle([0, 200, w, h], fill=(96, 78, 70, 255))
    for y in range(204, h, 10):
        off = (y // 10) % 2 * 12
        for x in range(-off, w, 24):
            d.rectangle([x, y, x + 22, y + 8], fill=(112, 92, 80, 255))
            d.line([(x, y), (x + 22, y)], fill=(130, 108, 92, 255))
    d.rectangle([0, 198, w, 201], fill=(70, 56, 52, 255))

    def torii(x, y, s, col=(204, 50, 46, 255)):
        dk = (120, 26, 30, 255)
        d.rectangle([x, y, x + int(4 * s), y + int(60 * s)], fill=col)
        d.rectangle([x + int(40 * s), y, x + int(44 * s), y + int(60 * s)], fill=col)
        d.rectangle([x - int(8 * s), y - int(8 * s), x + int(52 * s), y - int(3 * s)], fill=col)
        d.rectangle([x - int(10 * s), y - int(13 * s), x + int(54 * s), y - int(9 * s)], fill=dk)
        d.rectangle([x - int(2 * s), y + int(6 * s), x + int(46 * s), y + int(9 * s)], fill=col)

    torii(60, 140, 1.0)
    torii(392, 150, 0.8)
    torii(236, 168, 0.5, (170, 46, 50, 255))
    # pilares quebrados e lanternas
    for x, hh in ((150, 50), (180, 30), (320, 44), (440, 26)):
        d.rectangle([x, 200 - hh, x + 10, 200], fill=(140, 122, 130, 255))
        d.rectangle([x - 2, 200 - hh, x + 12, 200 - hh + 3], fill=(160, 142, 150, 255))
        d.line([(x + 3, 200 - hh + 6), (x + 6, 200 - hh + 16)], fill=(100, 86, 96, 255))
    for x in (110, 350):
        d.rectangle([x, 182, x + 8, 200], fill=(120, 110, 112, 255))
        d.rectangle([x - 3, 176, x + 11, 182], fill=(150, 140, 142, 255))
        d.rectangle([x + 2, 184, x + 6, 188], fill=(255, 200, 110, 255))
    return im


def wisp_dawn() -> Image.Image:
    """Lampejo da Aurora (Luz): espírito-orbe com raios."""
    s = Sprite()
    gold = rgb("f6d35a")
    R = s.layer()
    for a in range(0, 360, 45):
        x = 48 + 26 * math.cos(math.radians(a))
        y = 52 + 26 * math.sin(math.radians(a))
        R.line([(48, 52), (round(x), round(y))], tint(gold, 0.4), 2)
    s.add(R, shading=False, outline=False)
    L = s.layer()
    L.ell(32, 36, 64, 68, gold)
    L.poly([(40, 66), (56, 66), (48, 86)], gold)
    s.add(L, light=1.4)
    F = s.layer()
    F.rect(42, 48, 45, 53, rgb("5a3a10"))
    F.rect(52, 48, 55, 53, rgb("5a3a10"))
    F.ell(38, 40, 44, 46, WHITE)
    s.flat(F)
    return s.finish()


def shade_hollow() -> Image.Image:
    """Sombra Oca (Escuridão): capuz vazio com olhos e garras."""
    s = Sprite()
    c = rgb("3a2a5a")
    L = s.layer()
    L.poly([(48, 20), (66, 36), (72, 70), (78, 88), (18, 88), (24, 70), (30, 36)], c)
    s.add(L, light=1.3)
    I = s.layer()
    I.ell(36, 34, 60, 58, rgb("120a20"))
    s.flat(I)
    E = s.layer()
    E.rect(41, 44, 45, 47, rgb("c07aff"))
    E.rect(51, 44, 55, 47, rgb("c07aff"))
    s.flat(E)
    C = s.layer()
    for x in (64, 70, 76):
        C.line([(x, 66), (x + 6, 60)], rgb("8a6ac0"))
    s.add(C, shading=False)
    return s.finish()


def hydra_tide() -> Image.Image:
    """Hidra das Profundezas (Água): serpente marinha de três cabeças. 192x192."""
    s = Sprite(192, 192)
    c = rgb("2a7ab8")
    belly = rgb("9ad8e8")
    B = s.layer()
    B.ell(40, 110, 160, 186, c)
    s.add(B, light=1.3)
    for (bx, hx, hy) in ((80, 60, 40), (100, 110, 24), (120, 150, 50)):
        N = s.layer()
        N.line([(bx, 130), ((bx + hx) // 2, (130 + hy) // 2 + 10), (hx, hy + 14)], c, 14)
        s.add(N, light=1.25)
        H = s.layer()
        H.ell(hx - 16, hy, hx + 18, hy + 26, c)
        H.poly([(hx + 10, hy + 8), (hx + 30, hy + 14), (hx + 10, hy + 22)], c)
        H.poly([(hx - 10, hy + 2), (hx - 4, hy - 12), (hx + 2, hy + 2)], belly)
        s.add(H, light=1.3)
        F = s.layer()
        F.rect(hx + 4, hy + 8, hx + 8, hy + 12, rgb("ffe05a"))
        F.line([(hx + 12, hy + 18), (hx + 28, hy + 16)], rgb("0a2030"))
        s.flat(F)
    Bl = s.layer()
    Bl.ell(70, 150, 130, 180, belly)
    s.add(Bl, outline=False)
    return s.finish()


def colossus_ember() -> Image.Image:
    """Colosso de Brasa (Fogo): o golem do templo tomado por magma. 192x192."""
    base = guardian_abyss()
    px = base.load()
    for y in range(base.height):
        for x in range(base.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            lum = (r + g + b) / 3
            if g > r and g > b:  # musgo vira magma
                px[x, y] = (255, 140, 40, a)
            elif abs(r - g) < 30 and abs(g - b) < 30 and lum > 20:  # pedra cinza vira rocha vulcânica
                k = lum / 255
                px[x, y] = (int(90 + 120 * k), int(40 + 60 * k), int(30 + 30 * k), a)
    return base


def recolor(im: Image.Image, tint, flip: bool = False) -> Image.Image:
    """Placeholder: mesmo formato com outra cor (até chegar a arte final do usuário)."""
    out = im.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            lum = (r * 0.3 + g * 0.59 + b * 0.11) / 255
            if lum < 0.12:
                continue  # mantém o contorno
            px[x, y] = (int(tint[0] * lum * 1.4) % 256 if tint[0] * lum * 1.4 < 256 else 255,
                        min(255, int(tint[1] * lum * 1.4)), min(255, int(tint[2] * lum * 1.4)), a)
    if flip:
        out = out.transpose(Image.FLIP_LEFT_RIGHT)
    return out


def build_all():
    gua = guardian_abyss()
    return {
        "crab_reef": recolor(golem_rock(), (230, 110, 90), True),
        "salamander_ash": recolor(slime_tide(), (240, 120, 50), True),
        "boar_moss": recolor(imp_ember(), (130, 170, 80), True),
        "sentinel_prism": recolor(shade_hollow(), (250, 230, 150), True),
        "bat_umbral": recolor(wisp_dawn(), (150, 90, 200), True),
        "seraph_dawn": recolor(gua, (255, 230, 160)),
        "eclipse_herald": recolor(gua, (140, 80, 200)),
        "guardian_abyss": guardian_abyss(),
        "slime_tide": slime_tide(),
        "imp_ember": imp_ember(),
        "golem_rock": golem_rock(),
        "wisp_dawn": wisp_dawn(),
        "shade_hollow": shade_hollow(),
        "hydra_tide": hydra_tide(),
        "colossus_ember": colossus_ember(),
        "fox_1": fox(1),
        "fox_9": fox(9),
        "bg_temple": temple_background(),
    }
