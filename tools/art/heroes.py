"""Poses provisórias (idle, quadro 0) das 8 unidades do marco A + Noelle despertada.

Quadro 96x96, pivot nos pés (y=89), vista lateral de três quartos voltada à direita.
Arte provisória gerada por código para validar estilo, escala e identidade; registrar
como placeholder no ASSET_MANIFEST até a arte final ser aprovada.
"""
from __future__ import annotations

from pixel import Sprite, Layer, rgb, shade, tint

SKIN = rgb("f5c9a0")
SKIN_TAN = rgb("e8b088")
WHITE = rgb("f4f1ea")
BLACK = rgb("1c1a24")
GOLD = rgb("e3b13c")

# ---------------------------------------------------------------------------
# blocos do corpo
# ---------------------------------------------------------------------------

def legs(s: Sprite, pants, shoes, stance: int = 0, wide: bool = False):
    L = s.layer()
    bx, fx = 41 - stance, 49 + stance
    lw = 6 if wide else 5
    L.rect(bx, 68, bx + lw - 1, 85, shade(pants, 0.82))  # perna de trás
    L.rect(fx, 68, fx + lw - 1, 85, pants)
    s.add(L)
    S = s.layer()
    S.rect(bx - 1, 84, bx + lw, 89, shade(shoes, 0.85))
    S.rect(fx, 84, fx + lw + 2, 89, shoes)
    s.add(S)


def torso(s: Sprite, color, top=50, bottom=70, widen=0):
    L = s.layer()
    L.poly([(40 - widen, top), (56 + widen, top), (57 + widen, bottom), (39 - widen, bottom)], color)
    s.add(L)
    return L


def arm(s: Sprite, x, y0, y1, sleeve, skin, hand_len=4, back=False, width=5):
    L = s.layer()
    c = shade(sleeve, 0.85) if back else sleeve
    L.rect(x, y0, x + width - 1, y1, c)
    if hand_len > 0:
        L.rect(x, y1 + 1, x + width - 1, y1 + hand_len, shade(skin, 0.9) if back else skin)
    s.add(L)


def arm_poly(s: Sprite, pts, sleeve, hand_box, skin, back=False):
    L = s.layer()
    L.poly(pts, shade(sleeve, 0.85) if back else sleeve)
    x0, y0, x1, y1 = hand_box
    L.ell(x0, y0, x1, y1, skin)
    s.add(L)


def neck(s: Sprite, skin):
    L = s.layer()
    L.rect(45, 44, 50, 51, shade(skin, 0.85))
    s.add(L, shading=False)


def head(s: Sprite, skin):
    L = s.layer()
    L.ell(35, 20, 61, 47, skin)
    L.rect(52, 40, 58, 46, skin)  # queixo em 3/4
    s.add(L)
    E = s.layer()
    E.ell(37, 33, 41, 39, shade(skin, 0.9))  # orelha
    E.px(39, 35, shade(skin, 0.68))
    E.px(39, 36, shade(skin, 0.68))
    s.add(E, shading=False, outline=False)


def eyes(s: Sprite, iris, kind: str = "anime", lash=BLACK, y=33):
    F = s.layer()
    if kind == "dot":  # Saitama
        F.rect(50, y + 2, 51, y + 3, lash)
        F.rect(57, y + 2, 57, y + 3, lash)
        F.line([(49, y), (52, y)], shade(SKIN, 0.75))
        F.line([(56, y), (58, y)], shade(SKIN, 0.75))
    elif kind == "sharp":
        F.line([(48, y), (53, y + 1)], lash)
        F.rect(49, y + 1, 52, y + 4, WHITE)
        F.rect(50, y + 1, 52, y + 4, iris)
        F.rect(51, y + 2, 51, y + 3, shade(iris, 0.4))
        F.line([(55, y + 1), (58, y)], lash)
        F.rect(56, y + 2, 58, y + 4, iris)
        F.px(57, y + 3, shade(iris, 0.4))
    else:
        F.line([(48, y), (53, y)], lash)
        F.rect(48, y + 1, 48, y + 5, lash)
        F.rect(49, y + 1, 52, y + 5, iris)
        F.rect(50, y + 3, 51, y + 5, shade(iris, 0.45))
        F.px(49, y + 1, WHITE)
        F.px(50, y + 1, WHITE)
        F.line([(55, y), (58, y)], lash)
        F.rect(56, y + 1, 58, y + 5, iris)
        F.rect(57, y + 3, 57, y + 5, shade(iris, 0.45))
        F.px(56, y + 1, WHITE)
    s.flat(F)


def mouth(s: Sprite, kind="neutral", y=43):
    F = s.layer()
    if kind == "grin":
        F.rect(53, y - 1, 57, y, rgb("7a2a2a"))
        F.line([(53, y - 1), (57, y - 1)], WHITE)
    elif kind == "smirk":
        F.line([(54, y), (57, y - 1)], rgb("8a4a40"))
    elif kind == "open":
        F.rect(54, y - 1, 56, y + 1, rgb("7a2a2a"))
    else:
        F.line([(54, y), (56, y)], rgb("8a4a40"))
    s.flat(F)


def brows(s: Sprite, color, angry=False, y=31):
    F = s.layer()
    if angry:
        F.line([(48, y - 1), (53, y + 1)], color)
        F.line([(55, y + 1), (58, y - 1)], color)
    else:
        F.line([(48, y), (52, y)], color)
        F.line([(55, y), (58, y)], color)
    s.flat(F)


def glow(s: Sprite, cx, cy, r, core, edge):
    L = s.layer()
    L.ell(cx - r, cy - r, cx + r, cy + r, edge)
    L.ell(cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2, core)
    L.ell(cx - 1, cy - 2, cx + 1, cy, WHITE)
    s.add(L, shading=False, outline=False)


# ---------------------------------------------------------------------------
# personagens
# ---------------------------------------------------------------------------

def asta() -> Sprite:
    s = Sprite()
    hair = rgb("b9bcc4")
    shirt = rgb("e9e1cf")
    cloak = rgb("25222c")
    # espada antimagia apoiada no ombro (lâmina atrás da cabeça)
    W = s.layer()
    blade = rgb("2a2730")
    W.poly([(46, 52), (55, 46), (18, 4), (8, 12)], blade)
    W.poly([(8, 12), (18, 4), (12, 1), (4, 7)], shade(blade, 1.2))
    for (x, y) in ((24, 22), (32, 30), (16, 14), (38, 38)):
        W.px(x, y, rgb("4a4652"))
        W.px(x + 1, y, rgb("4a4652"))
    W.line([(12, 9), (48, 48)], rgb("3c3844"))
    s.add(W, light=1.25)
    # manto curto às costas
    C = s.layer()
    C.poly([(38, 49), (49, 49), (46, 72), (31, 70)], cloak)
    C.line([(31, 70), (46, 72)], GOLD, 2)
    C.line([(31, 70), (38, 49)], GOLD)
    s.add(C)
    arm(s, 36, 51, 63, cloak, SKIN, back=True)
    legs(s, rgb("3a3442"), rgb("5a3a28"), stance=1)
    T = torso(s, shirt)
    B = s.layer()
    B.rect(39, 64, 57, 66, rgb("4a3a2a"))
    B.rect(46, 64, 48, 66, GOLD)
    s.add(B, shading=False)
    # gola do manto sobre o ombro
    C2 = s.layer()
    C2.poly([(40, 49), (56, 49), (52, 55), (42, 55)], cloak)
    C2.line([(42, 55), (52, 55)], GOLD)
    s.add(C2)
    neck(s, SKIN)
    head(s, SKIN)
    # cabelo curto e espetado
    H = s.layer()
    H.poly([(33, 34), (34, 22), (38, 16), (46, 13), (55, 14), (61, 19), (63, 27), (58, 26),
            (52, 24), (44, 26), (40, 30), (38, 38)], hair)
    for spike in ([(38, 18), (34, 8), (44, 15)], [(45, 14), (46, 4), (52, 13)], [(52, 14), (60, 6), (58, 17)],
                  [(58, 17), (67, 15), (62, 23)], [(36, 24), (27, 22), (35, 30)], [(35, 31), (28, 36), (37, 36)]):
        H.poly(spike, hair)
    s.add(H)
    # bandana preta com emblema dos Touros Negros
    D = s.layer()
    D.poly([(36, 27), (61, 24), (62, 28), (37, 31)], BLACK)
    D.poly([(33, 28), (37, 27), (36, 34), (31, 35)], BLACK)  # pontas
    s.add(D, light=1.35)
    F = s.layer()
    F.rect(53, 25, 56, 27, WHITE)
    F.px(52, 24, WHITE)
    F.px(57, 24, WHITE)
    F.px(54, 26, BLACK)
    s.flat(F)
    eyes(s, rgb("3fae4a"))
    brows(s, shade(hair, 0.55), angry=True)
    mouth(s, "grin")
    # guarda e cabo da espada à frente do ombro
    G = s.layer()
    G.poly([(47, 47), (57, 53), (55, 56), (45, 50)], rgb("3c3844"))
    G.line([(53, 55), (60, 61)], rgb("5a3a28"), 3)
    s.add(G)
    # braço da frente segurando o cabo
    arm_poly(s, [(53, 51), (58, 51), (60, 58), (55, 59)], cloak, (55, 55, 61, 61), SKIN)
    return s


def noelle(awakened=False) -> Sprite:
    s = Sprite()
    hair = rgb("e8ecf3")
    dress = rgb("efe9f4")
    purple = rgb("8a5bc4")
    cloak = rgb("24212b")
    water = rgb("5cc6f2")
    eye = rgb("e47aa8")
    if awakened:
        armor = rgb("bfe3f7")
        armor2 = rgb("7fc4ea")
        # asas de água às costas
        A = s.layer()
        A.poly([(40, 52), (14, 36), (22, 50), (10, 54), (26, 60), (18, 68), (40, 62)], tint(water, 0.25))
        s.add(A, light=1.3, dark=0.8)
        # lança de água apontada à frente
        Sp = s.layer()
        Sp.line([(30, 70), (86, 52)], armor2, 3)
        Sp.poly([(84, 48), (95, 51), (86, 57)], tint(water, 0.4))
        s.add(Sp)
    else:
        C = s.layer()
        C.poly([(38, 49), (50, 49), (47, 78), (30, 76)], cloak)
        C.line([(30, 76), (47, 78)], GOLD)
        s.add(C)
    # caudas de cabelo atrás
    H0 = s.layer()
    H0.poly([(36, 30), (30, 42), (27, 62), (30, 74), (35, 60), (38, 44)], shade(hair, 0.9))
    H0.ell(31, 24, 39, 32, hair)
    s.add(H0)
    arm(s, 36, 51, 63, armor if awakened else dress, SKIN, back=True)
    if awakened:
        legs(s, armor2, armor, stance=1)
        T = s.layer()
        T.poly([(40, 49), (56, 49), (60, 76), (36, 76)], armor)
        T.poly([(36, 76), (60, 76), (58, 80), (38, 80)], armor2)
        s.add(T)
        P = s.layer()
        P.rect(46, 52, 50, 60, armor2)
        P.poly([(39, 49), (44, 47), (45, 54), (38, 55)], armor2)
        s.add(P)
    else:
        legs(s, rgb("e6e0ea"), rgb("4a3a5a"), stance=0)
        T = s.layer()
        T.poly([(40, 49), (56, 49), (61, 78), (35, 78)], dress)
        s.add(T)
        P = s.layer()
        P.line([(35, 77), (61, 77)], purple, 2)
        P.rect(46, 50, 50, 53, purple)
        P.line([(48, 54), (48, 70)], shade(purple, 1.1))
        s.add(P, shading=False)
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 36), (34, 24), (40, 17), (50, 15), (58, 17), (62, 23), (62, 30), (57, 27), (54, 30),
            (51, 26), (46, 29), (42, 27), (39, 33), (38, 42)], hair)
    H.poly([(56, 22), (63, 28), (64, 42), (60, 40), (59, 30)], hair)
    s.add(H)
    # presilhas das caudas
    Fz = s.layer()
    Fz.rect(33, 26, 36, 28, purple)
    s.flat(Fz)
    eyes(s, eye)
    brows(s, shade(hair, 0.7))
    mouth(s, "smirk")
    if awakened:
        Hm = s.layer()
        Hm.poly([(36, 22), (44, 14), (54, 13), (60, 17), (52, 18), (42, 22)], armor2)
        s.add(Hm)
        arm(s, 54, 51, 60, armor, SKIN)
    else:
        arm(s, 54, 51, 61, dress, SKIN)
        Wd = s.layer()
        Wd.line([(57, 66), (66, 56)], rgb("6a4a8a"), 2)
        Wd.px(67, 55, GOLD)
        s.add(Wd)
        # espiral de água na mão
        Wt = s.layer()
        for (x, y) in ((61, 70), (64, 68), (66, 64), (65, 60), (62, 58), (59, 61)):
            Wt.ell(x - 1, y - 1, x + 1, y + 1, water)
        s.add(Wt, shading=False)
    return s


def naruto() -> Sprite:
    s = Sprite()
    hair = rgb("f7d34a")
    orange = rgb("f2862a")
    black = rgb("2a2a34")
    arm(s, 36, 51, 63, orange, SKIN, back=True)
    legs(s, orange, rgb("3a3a46"), stance=1)
    T = s.layer()
    T.poly([(39, 49), (57, 49), (58, 71), (38, 71)], orange)
    s.add(T)
    B = s.layer()
    B.poly([(39, 49), (57, 49), (55, 56), (41, 56)], black)  # ombros pretos
    B.line([(48, 56), (48, 70)], shade(orange, 0.75))
    B.rect(47, 56, 49, 58, rgb("c03a2a"))
    s.add(B)
    neck(s, SKIN)
    head(s, SKIN)
    # cabelo loiro espetado
    H = s.layer()
    H.poly([(34, 34), (34, 22), (40, 16), (50, 14), (59, 17), (63, 24), (60, 26), (54, 25), (46, 27), (40, 31), (38, 38)], hair)
    for spike in ([(35, 22), (26, 18), (34, 28)], [(38, 17), (34, 7), (45, 15)], [(45, 15), (50, 4), (53, 14)],
                  [(53, 15), (62, 8), (60, 19)], [(59, 19), (69, 18), (63, 25)], [(34, 28), (27, 32), (35, 33)],
                  [(35, 33), (29, 40), (37, 38)]):
        H.poly(spike, hair)
    s.add(H)
    # protetor de testa de Konoha
    D = s.layer()
    D.poly([(37, 27), (62, 25), (62, 30), (38, 32)], rgb("23406e"))
    D.poly([(33, 29), (37, 28), (36, 36), (30, 38)], rgb("23406e"))
    s.add(D)
    M = s.layer()
    M.poly([(49, 25), (62, 24), (62, 29), (49, 30)], rgb("b9c2cc"))
    s.add(M, light=1.3)
    F = s.layer()
    F.line([(53, 27), (57, 26)], rgb("5a6470"))
    F.px(55, 28, rgb("5a6470"))
    s.flat(F)
    eyes(s, rgb("3a8ee6"), y=34)
    W = s.layer()  # marcas nas bochechas
    for dy in (0, 2, 4):
        W.line([(47, 39 + dy), (50, 39 + dy)], shade(SKIN, 0.6))
        W.line([(58, 39 + dy), (60, 39 + dy)], shade(SKIN, 0.6))
    s.flat(W)
    mouth(s, "grin", y=44)
    # braço da frente com Rasengan
    arm_poly(s, [(53, 51), (58, 51), (66, 58), (62, 61)], orange, (61, 56, 67, 62), SKIN)
    glow(s, 69, 55, 6, rgb("8fd8ff"), rgb("2f7ae6"))
    return s


def sasuke() -> Sprite:
    s = Sprite()
    hair = rgb("232338")
    shirt = rgb("e9e6ee")
    pants = rgb("2c2c40")
    rope = rgb("7a4ab8")
    # espada (bainha atrás)
    W = s.layer()
    W.line([(30, 76), (44, 58)], rgb("3a3a4a"), 3)
    s.add(W)
    arm(s, 36, 51, 63, shirt, SKIN, back=True)
    legs(s, pants, rgb("2a2a36"), stance=1)
    T = s.layer()
    T.poly([(39, 49), (57, 49), (58, 70), (38, 70)], shirt)
    s.add(T)
    O = s.layer()  # abertura no peito
    O.poly([(48, 49), (55, 49), (52, 60)], SKIN)
    s.add(O, outline=False)
    R = s.layer()  # corda roxa grossa
    R.rect(37, 65, 59, 69, rope)
    R.ell(54, 66, 60, 72, rope)
    s.add(R)
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 38), (33, 24), (39, 16), (50, 13), (59, 16), (63, 23), (62, 30), (58, 26), (55, 29),
            (52, 24), (47, 29), (44, 24), (40, 32), (40, 42)], hair)
    for spike in ([(34, 20), (22, 14), (30, 24)], [(33, 25), (20, 26), (33, 30)], [(36, 16), (28, 6), (42, 14)],
                  [(34, 31), (25, 36), (35, 36)]):
        H.poly(spike, hair)
    H.poly([(56, 24), (62, 30), (61, 40), (58, 36)], hair)  # franja
    s.add(H, light=1.45)
    eyes(s, rgb("d8282e"), kind="sharp", y=34)
    F = s.layer()
    F.px(51, 36, BLACK)
    F.px(57, 36, BLACK)
    s.flat(F)
    brows(s, hair, angry=True, y=32)
    mouth(s)
    # braço da frente com Chidori
    arm_poly(s, [(53, 51), (58, 51), (65, 60), (61, 63)], shirt, (60, 58, 66, 64), SKIN)
    L = s.layer()
    bolt = rgb("9fe0ff")
    for pts in ([(63, 60), (68, 54), (66, 52), (72, 47)], [(64, 61), (71, 60), (70, 57), (77, 58)],
                [(63, 62), (66, 68), (64, 70), (69, 74)], [(62, 59), (60, 52), (63, 50)]):
        L.line(pts, bolt, 1)
    s.add(L, shading=False, outline_color=rgb("2a6ae6"))
    glow(s, 64, 60, 3, rgb("dff6ff"), rgb("6ac8ff"))
    return s


def saitama() -> Sprite:
    s = Sprite()
    yellow = rgb("f4d23c")
    cape = rgb("f6f4f0")
    red = rgb("d8323a")
    C = s.layer()
    C.poly([(39, 48), (50, 48), (40, 82), (26, 80), (30, 66)], cape)
    s.add(C)
    arm(s, 36, 51, 62, yellow, red, back=True)
    legs(s, yellow, red, stance=1)
    torso(s, yellow)
    B = s.layer()
    B.rect(39, 64, 57, 66, rgb("2a2a30"))
    B.rect(46, 63, 49, 67, GOLD)
    s.add(B, shading=False)
    CC = s.layer()  # fecho da capa
    CC.ell(41, 47, 45, 51, cape)
    CC.ell(51, 47, 55, 51, cape)
    s.add(CC)
    neck(s, SKIN)
    head(s, SKIN)
    Sh = s.layer()  # brilho da careca
    Sh.line([(44, 23), (50, 22)], tint(SKIN, 0.6))
    s.flat(Sh)
    eyes(s, BLACK, kind="dot", y=33)
    mouth(s, "neutral", y=43)
    arm(s, 54, 51, 61, yellow, red, hand_len=5, width=5)
    return s


def garou() -> Sprite:
    s = Sprite()
    hair = rgb("c7cdd6")
    shirt = rgb("26242e")
    pants = rgb("e6dcc4")
    # mão de trás aberta, guarda marcial
    arm_poly(s, [(38, 51), (43, 51), (32, 60), (29, 57)], shirt, (25, 54, 31, 60), SKIN, back=True)
    legs(s, pants, rgb("3a3640"), stance=3, wide=True)
    P = s.layer()  # calça larga
    P.poly([(37, 68), (59, 68), (61, 80), (35, 80)], pants)
    s.add(P)
    T = s.layer()
    T.poly([(40, 49), (56, 49), (57, 69), (39, 69)], shirt)
    s.add(T, light=1.35)
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 36), (34, 22), (40, 15), (50, 13), (59, 16), (63, 24), (59, 25), (52, 23), (45, 26), (40, 31), (39, 40)], hair)
    for spike in ([(35, 26), (21, 22), (33, 31)], [(36, 18), (24, 12), (38, 22)], [(40, 15), (38, 4), (47, 13)],
                  [(34, 32), (24, 34), (35, 37)], [(58, 16), (66, 10), (63, 22)]):
        H.poly(spike, hair)
    s.add(H)
    eyes(s, rgb("e0c040"), kind="sharp", y=33)
    brows(s, shade(hair, 0.5), angry=True, y=31)
    mouth(s, "smirk")
    # mão da frente aberta à frente
    arm_poly(s, [(53, 51), (58, 51), (66, 56), (63, 59)], shirt, (63, 53, 69, 59), SKIN)
    Fg = s.layer()
    for i in range(3):
        Fg.line([(68, 53 + i * 2), (71, 52 + i * 2)], SKIN)
    s.add(Fg, shading=False)
    return s


def naofumi() -> Sprite:
    s = Sprite()
    hair = rgb("22222c")
    armor = rgb("4a4a56")
    cloak = rgb("3f8a4a")
    fur = rgb("e8e2d0")
    C = s.layer()
    C.poly([(37, 49), (51, 49), (46, 80), (28, 78)], cloak)
    s.add(C)
    arm(s, 36, 51, 63, armor, SKIN, back=True)
    legs(s, rgb("3a3a44"), rgb("5a4030"), stance=1)
    T = s.layer()
    T.poly([(39, 49), (57, 49), (58, 71), (38, 71)], armor)
    T.rect(38, 64, 58, 66, rgb("5a4030"))
    s.add(T)
    Fur = s.layer()
    Fur.ell(37, 45, 57, 53, fur)
    s.add(Fur)
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 38), (33, 24), (39, 16), (49, 13), (58, 15), (63, 22), (63, 30), (59, 26), (56, 30), (53, 25),
            (49, 30), (46, 25), (41, 31), (39, 42)], hair)
    for spike in ([(36, 18), (28, 12), (38, 22)], [(45, 14), (44, 7), (51, 13)], [(34, 30), (27, 33), (35, 35)]):
        H.poly(spike, hair)
    s.add(H, light=1.4)
    eyes(s, rgb("4ab05a"), y=34)
    brows(s, hair, angry=True, y=32)
    mouth(s)
    # escudo lendário no braço da frente, sempre visível
    arm(s, 53, 51, 60, armor, SKIN)
    Sh = s.layer()
    Sh.poly([(57, 50), (69, 50), (70, 64), (63, 73), (56, 64)], rgb("6fb86a"))
    s.add(Sh, light=1.3)
    Rim = s.layer()
    Rim.poly([(59, 52), (67, 52), (68, 63), (63, 70), (58, 63)], rgb("3c8a48"))
    s.add(Rim, outline=False)
    Gm = s.layer()
    Gm.ell(60, 56, 66, 62, rgb("4ae07a"))
    Gm.px(62, 57, WHITE)
    s.add(Gm, shading=False)
    return s


def wendy() -> Sprite:
    s = Sprite()
    hair = rgb("3a62d8")
    dress = rgb("4a7ae0")
    light = rgb("eaf2ff")
    H0 = s.layer()  # caudas atrás
    H0.poly([(36, 30), (28, 44), (24, 64), (27, 76), (33, 62), (38, 44)], shade(hair, 0.92))
    s.add(H0)
    arm(s, 37, 51, 62, light, SKIN, back=True, width=4)
    legs(s, SKIN, rgb("e8eef8"), stance=0)
    BootL = s.layer()
    BootL.rect(41, 76, 45, 85, light)
    BootL.rect(49, 76, 53, 85, light)
    s.add(BootL)
    T = s.layer()
    T.poly([(41, 50), (55, 50), (60, 72), (36, 72)], dress)
    s.add(T)
    Tr = s.layer()
    Tr.line([(36, 71), (60, 71)], light, 2)
    Tr.rect(42, 50, 54, 53, light)
    s.add(Tr, shading=False)
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 38), (34, 24), (40, 17), (50, 14), (58, 16), (62, 22), (62, 30), (58, 27), (55, 31), (52, 26),
            (48, 31), (44, 27), (40, 33), (39, 44)], hair)
    H.poly([(58, 22), (64, 28), (65, 44), (61, 42), (60, 30)], hair)
    H.poly([(61, 34), (66, 46), (68, 62), (64, 70), (62, 56), (60, 44)], hair)  # cauda da frente
    s.add(H)
    Bw = s.layer()
    Bw.rect(32, 26, 36, 29, WHITE)
    Bw.rect(60, 31, 63, 33, WHITE)
    s.add(Bw)
    eyes(s, rgb("8a5a3a"), y=34)
    mouth(s, "open", y=44)
    arm_poly(s, [(53, 51), (57, 51), (63, 59), (60, 61)], light, (59, 57, 64, 62), SKIN)
    Wd = s.layer()  # círculo de vento nas mãos
    Wd.ell(62, 50, 78, 66, (0, 0, 0, 0))
    wind = rgb("bff3ff")
    for (a, b) in (((64, 54), (70, 50)), ((72, 51), (77, 56)), ((77, 60), (72, 65)), ((68, 66), (63, 62))):
        Wd.line([a, b], wind, 1)
    s.add(Wd, shading=False, outline_color=rgb("4aa8d8"))
    return s


ROSTER = {
    "asta": asta,
    "noelle": noelle,
    "naruto": naruto,
    "sasuke": sasuke,
    "saitama": saitama,
    "garou": garou,
    "naofumi": naofumi,
    "wendy": wendy,
}


def build_all():
    out = {}
    for uid, fn in ROSTER.items():
        out[uid] = fn().finish()
    out["noelle_awakened"] = noelle(awakened=True).finish()
    return out
