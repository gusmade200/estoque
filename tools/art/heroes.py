"""Sprites provisórios (idle, quadro 0) dos heróis originais do marco A que ainda não têm arte final.

Quadro 96x96, pivot nos pés (y=89), vista lateral de três quartos voltada à direita.
Quando existir assets/final/<id>.png (arte gerada e convertida por tools/art/pixelize.py), ela
substitui o provisório. Todos os personagens são originais do Pixel Bonds.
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
    if kind == "dot":  # Orin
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
# ---------------------------------------------------------------------------
# personagens originais (provisórios até a arte final)
# ---------------------------------------------------------------------------
SKIN_BROWN = rgb("a86a45")


def lira(awakened=False) -> Sprite:
    """Aquamante da Corte: pele morena, coque trançado azul-marinho, túnica branca e verde-água, cajado de coral."""
    s = Sprite()
    hair = rgb("2a3f86")
    tunic = rgb("f1efe8")
    teal = rgb("3cb8a8")
    coral = rgb("ee6f5c")
    water = rgb("5cc6f2")
    skin = SKIN_BROWN
    if awakened:
        foam = rgb("dff3fb")
        A = s.layer()  # aletas de espuma às costas
        A.poly([(40, 52), (18, 40), (24, 52), (14, 58), (28, 62), (22, 70), (40, 64)], tint(water, 0.35))
        s.add(A, light=1.3, dark=0.8)
    arm(s, 36, 51, 63, tunic, skin, back=True)
    legs(s, rgb("2d6f78"), rgb("7a4a30"), stance=0)
    T = s.layer()
    T.poly([(40, 49), (56, 49), (60, 78), (36, 78)], foam if awakened else tunic)
    s.add(T)
    P = s.layer()
    P.line([(36, 76), (60, 76)], teal, 2)
    P.line([(44, 50), (40, 76)], teal, 2)
    P.rect(39, 63, 57, 65, GOLD)
    s.add(P, shading=False)
    Sh = s.layer()  # ombreira de concha
    Sh.ell(50, 47, 60, 55, rgb("f6d8c6"))
    Sh.line([(52, 50), (58, 50)], rgb("d9a48a"))
    Sh.line([(52, 52), (58, 52)], rgb("d9a48a"))
    s.add(Sh)
    neck(s, skin)
    head(s, skin)
    H = s.layer()  # cabelo + coque trançado
    H.poly([(34, 36), (34, 24), (40, 17), (50, 15), (58, 17), (62, 23), (62, 29), (56, 26), (50, 28),
            (44, 26), (40, 31), (38, 40)], hair)
    H.ell(33, 10, 47, 22, hair)
    s.add(H, light=1.4)
    Br = s.layer()
    for y in (12, 15, 18):
        Br.line([(36, y), (44, y + 1)], shade(hair, 0.7))
    Br.rect(38, 21, 44, 22, GOLD)
    s.flat(Br)
    eyes(s, rgb("2fc4c0"))
    brows(s, shade(hair, 0.8))
    mouth(s, "smirk")
    if awakened:
        Cr = s.layer()  # coroa de espuma
        for x in (40, 44, 48):
            Cr.ell(x - 2, 6, x + 2, 10, foam)
        s.add(Cr, shading=False, outline_color=rgb("4aa8d8"))
    arm(s, 54, 51, 61, foam if awakened else tunic, skin)
    St = s.layer()  # cajado de coral / tridente
    if awakened:
        St.line([(58, 80), (70, 40)], rgb("7fc4ea"), 2)
        for dx in (-3, 0, 3):
            St.line([(70 + dx, 40), (71 + dx, 33)], tint(water, 0.3), 1)
    else:
        St.line([(58, 80), (68, 46)], coral, 2)
        St.line([(66, 52), (62, 48)], coral)
        St.line([(67, 50), (71, 47)], coral)
    s.add(St)
    if not awakened:
        glow(s, 69, 41, 4, tint(water, 0.5), water)
    return s


def brasa() -> Sprite:
    """Duelista das Cinzas: rabo de cavalo cinza, casaco carmesim de gola preta, sabre curvo incandescente."""
    s = Sprite()
    hair = rgb("b8b4b0")
    coat = rgb("b52a2e")
    collar = rgb("1f1c26")
    blade = rgb("ff8a2a")
    H0 = s.layer()  # rabo de cavalo alto
    H0.poly([(37, 18), (28, 16), (22, 24), (24, 36), (30, 30), (36, 26)], shade(hair, 0.9))
    s.add(H0)
    C = s.layer()  # aba longa do casaco
    C.poly([(38, 50), (50, 50), (48, 84), (30, 82)], shade(coat, 0.9))
    s.add(C)
    arm(s, 36, 51, 63, coat, SKIN, back=True)
    legs(s, collar, rgb("2a2230"), stance=2)
    T = s.layer()
    T.poly([(39, 49), (57, 49), (59, 76), (37, 76)], coat)
    s.add(T)
    G = s.layer()  # gola alta preta e cinto
    G.poly([(40, 44), (56, 44), (57, 52), (39, 52)], collar)
    G.rect(38, 64, 58, 66, collar)
    G.rect(46, 64, 49, 66, GOLD)
    s.add(G)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 34), (34, 22), (40, 16), (50, 14), (59, 16), (63, 23), (62, 29), (57, 25), (51, 27),
            (46, 24), (41, 29), (38, 36)], hair)
    H.poly([(57, 23), (63, 27), (62, 36), (59, 31)], hair)
    s.add(H, light=1.3)
    eyes(s, rgb("f0a020"), kind="sharp", y=34)
    brows(s, shade(hair, 0.55), angry=True, y=32)
    mouth(s)
    arm_poly(s, [(53, 51), (58, 51), (64, 59), (60, 62)], coat, (59, 58, 65, 64), SKIN)
    W = s.layer()  # sabre curvo
    W.line([(62, 60), (70, 54), (78, 46), (84, 36)], blade, 2)
    W.line([(60, 63), (63, 60)], rgb("3a2a20"), 2)
    s.add(W, light=1.4, outline_color=rgb("7a1a10"))
    E = s.layer()  # faíscas
    for (x, y) in ((86, 32), (80, 40), (88, 40), (74, 46)):
        E.px(x, y, rgb("ffe07a"))
    s.flat(E)
    return s


def varg() -> Sprite:
    """Fera Insone: cabelo prateado com orelhas de lobo, máscara de focinho, tatuagens azuis, faixas vermelhas."""
    s = Sprite()
    hair = rgb("d6dae2")
    pants = rgb("22202a")
    tattoo = rgb("2a4aa0")
    red = rgb("c8282e")
    arm_poly(s, [(38, 51), (43, 51), (32, 60), (29, 57)], SKIN, (25, 54, 31, 60), SKIN, back=True)
    legs(s, pants, SKIN, stance=3, wide=True)
    P = s.layer()  # calça larga
    P.poly([(37, 66), (59, 66), (62, 82), (34, 82)], pants)
    s.add(P)
    T = s.layer()  # peito nu
    T.poly([(40, 49), (56, 49), (57, 67), (39, 67)], SKIN)
    s.add(T)
    Tt = s.layer()
    Tt.line([(42, 53), (46, 58), (43, 62)], tattoo)
    Tt.line([(54, 52), (50, 57), (53, 62)], tattoo)
    Tt.rect(38, 64, 58, 66, red)
    s.flat(Tt)
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 36), (34, 22), (40, 15), (50, 13), (59, 16), (63, 24), (59, 25), (52, 23), (45, 26), (40, 31), (39, 40)], hair)
    for spike in ([(35, 26), (24, 24), (33, 31)], [(34, 32), (26, 36), (35, 37)], [(58, 16), (64, 12), (62, 22)]):
        H.poly(spike, hair)
    H.poly([(38, 17), (36, 4), (46, 14)], hair)  # orelha de lobo
    H.poly([(48, 13), (52, 2), (57, 14)], hair)
    s.add(H)
    Ei = s.layer()
    Ei.poly([(39, 14), (38, 8), (44, 14)], rgb("e6a0a8"))
    Ei.poly([(50, 13), (52, 6), (55, 13)], rgb("e6a0a8"))
    s.flat(Ei)
    eyes(s, rgb("e0c040"), kind="sharp", y=32)
    brows(s, shade(hair, 0.5), angry=True, y=30)
    M = s.layer()  # máscara de focinho cinza
    M.poly([(46, 38), (60, 37), (64, 41), (60, 46), (47, 46)], rgb("7c808c"))
    s.add(M)
    Mn = s.layer()
    Mn.rect(62, 40, 63, 41, BLACK)
    s.flat(Mn)
    arm_poly(s, [(53, 51), (58, 51), (66, 56), (63, 59)], SKIN, (63, 53, 69, 59), SKIN)
    Wr = s.layer()  # faixas nos punhos e garras
    Wr.rect(61, 55, 64, 59, red)
    for i in range(3):
        Wr.line([(68, 53 + i * 2), (72, 51 + i * 2)], WHITE)
    s.add(Wr, shading=False)
    return s


def brom() -> Sprite:
    """Muralha Anã: barba ruiva trançada, capacete com chifres curtos, escudo-muralha maior que o corpo."""
    s = Sprite()
    beard = rgb("c8602a")
    iron = rgb("7c8290")
    leather = rgb("7a5030")
    wood = rgb("8a5a32")
    arm(s, 37, 58, 68, leather, SKIN, back=True, width=6)
    # anão: pernas curtas, tronco largo
    L = s.layer()
    L.rect(40, 76, 46, 85, rgb("4a3a30"))
    L.rect(50, 76, 56, 85, rgb("5a4636"))
    s.add(L)
    B = s.layer()
    B.rect(38, 84, 47, 89, rgb("3a2a22"))
    B.rect(49, 84, 59, 89, rgb("3a2a22"))
    s.add(B)
    T = s.layer()
    T.poly([(37, 54), (59, 54), (61, 78), (35, 78)], iron)
    T.rect(35, 70, 61, 72, leather)
    s.add(T)
    Hd = s.layer()  # cabeça mais baixa
    Hd.ell(36, 28, 60, 54, SKIN)
    s.add(Hd)
    Bd = s.layer()  # barba trançada
    Bd.poly([(40, 44), (60, 43), (58, 56), (52, 70), (48, 70), (44, 56)], beard)
    s.add(Bd)
    Bt = s.layer()
    Bt.rect(48, 60, 52, 61, GOLD)
    Bt.rect(48, 66, 52, 67, GOLD)
    s.flat(Bt)
    Hm = s.layer()  # capacete com chifres curtos
    Hm.ell(35, 22, 61, 40, iron)
    Hm.rect(35, 34, 61, 37, shade(iron, 0.8))
    Hm.poly([(36, 28), (28, 20), (32, 30)], rgb("efe6d0"))
    Hm.poly([(60, 28), (66, 18), (63, 30)], rgb("efe6d0"))
    s.add(Hm, light=1.35)
    F = s.layer()
    F.rect(50, 40, 52, 42, BLACK)
    F.rect(56, 40, 57, 42, BLACK)
    F.line([(49, 38), (53, 39)], beard)
    F.line([(55, 39), (58, 38)], beard)
    s.flat(F)
    Sh = s.layer()  # escudo-muralha à frente
    Sh.rect(56, 30, 76, 88, wood)
    s.add(Sh, light=1.2)
    Rim = s.layer()
    Rim.rect(56, 30, 76, 32, iron)
    Rim.rect(56, 86, 76, 88, iron)
    Rim.rect(56, 30, 57, 88, iron)
    Rim.rect(75, 30, 76, 88, iron)
    Rim.rect(56, 58, 76, 60, iron)
    s.add(Rim, outline=False)
    Rn = s.layer()  # runa de pedra
    Rn.ell(61, 47, 71, 57, rgb("9aa0a8"))
    Rn.line([(66, 48), (66, 56)], rgb("4ae0c0"))
    Rn.line([(63, 51), (69, 53)], rgb("4ae0c0"))
    s.flat(Rn)
    return s


def brisa() -> Sprite:
    """Tecelã de Nuvens: tranças azul-céu com laços brancos, vestido branco e lilás, pipa de pano."""
    s = Sprite()
    hair = rgb("7cc8f0")
    dress = rgb("f4f2fa")
    lilac = rgb("b49ae6")
    cloud = rgb("ffffff")
    H0 = s.layer()  # trança de trás
    H0.poly([(36, 30), (30, 44), (28, 62), (32, 66), (36, 50), (39, 40)], shade(hair, 0.9))
    s.add(H0)
    arm(s, 37, 51, 62, dress, SKIN, back=True, width=4)
    legs(s, SKIN, lilac, stance=0)
    T = s.layer()
    T.poly([(41, 50), (55, 50), (60, 74), (36, 74)], dress)
    s.add(T)
    Tr = s.layer()
    Tr.line([(36, 73), (60, 73)], lilac, 2)
    Tr.rect(41, 58, 55, 60, lilac)
    s.add(Tr, shading=False)
    Cl = s.layer()  # nuvenzinhas aos pés
    for (x, y) in ((34, 86), (40, 88), (56, 88), (62, 86)):
        Cl.ell(x - 3, y - 2, x + 3, y + 2, cloud)
    s.add(Cl, shading=False, outline_color=rgb("9ad0f0"))
    neck(s, SKIN)
    head(s, SKIN)
    H = s.layer()
    H.poly([(34, 38), (34, 24), (40, 17), (50, 14), (58, 16), (62, 22), (62, 30), (58, 27), (55, 31), (52, 26),
            (48, 31), (44, 27), (40, 33), (39, 44)], hair)
    H.poly([(60, 30), (64, 40), (65, 58), (62, 62), (60, 46)], hair)  # trança da frente
    s.add(H)
    Bw = s.layer()
    Bw.poly([(31, 26), (36, 28), (31, 31)], WHITE)
    Bw.poly([(60, 60), (66, 62), (62, 66)], WHITE)
    s.add(Bw)
    eyes(s, rgb("6a5ac8"), y=34)
    mouth(s, "open", y=44)
    arm_poly(s, [(53, 51), (57, 51), (62, 57), (59, 59)], dress, (58, 55, 63, 60), SKIN)
    St = s.layer()  # linha e pipa
    St.line([(62, 56), (70, 44), (76, 30)], rgb("8a8a9a"))
    s.flat(St)
    K = s.layer()
    K.poly([(76, 18), (84, 26), (76, 34), (68, 26)], rgb("ffb0c8"))
    K.poly([(76, 18), (84, 26), (76, 26)], rgb("ffe08a"))
    s.add(K)
    Wd = s.layer()
    for (a, b) in (((80, 36), (86, 40)), ((70, 38), (66, 44)), ((84, 30), (90, 30))):
        Wd.line([a, b], rgb("bff3ff"))
    s.add(Wd, shading=False, outline_color=rgb("4aa8d8"))
    return s


# Kael, Ryo e Orin já têm arte final em assets/final (geradas e convertidas para pixel art).
ROSTER = {
    "lira": lira,
    "brasa": brasa,
    "varg": varg,
    "brom": brom,
    "brisa": brisa,
}


def build_all():
    out = {}
    for uid, fn in ROSTER.items():
        out[uid] = fn().finish()
    out["lira_awakened"] = lira(awakened=True).finish()
    return out
