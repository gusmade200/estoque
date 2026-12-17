"""Silhuetas neutras para unidades ainda sem arte.

A arte dos personagens é fornecida pelo usuário (assets/incoming -> tools/art/import_art.py).
Enquanto não houver arquivo, o jogo mostra esta silhueta genérica na cor do elemento, junto com o
nome da unidade. Ela não representa nenhum personagem.
"""
from __future__ import annotations

from pixel import Sprite, rgb, shade

ELEMENT_COLORS = {
    "agua": rgb("3a8ee8"),
    "fogo": rgb("e8582a"),
    "terra": rgb("b07a3a"),
    "luz": rgb("e8c83a"),
    "escuridao": rgb("7a4ad0"),
}


def silhouette(color) -> Sprite:
    s = Sprite()
    body = shade(color, 0.55)
    L = s.layer()
    L.ell(34, 14, 62, 44, body)                                  # cabeça
    L.poly([(36, 46), (60, 46), (66, 86), (30, 86)], body)       # corpo
    L.rect(32, 84, 46, 89, shade(body, 0.8))
    L.rect(50, 84, 64, 89, shade(body, 0.8))
    s.add(L, light=1.3)
    Q = s.layer()                                                # "?" no peito
    q = shade(color, 1.35)
    Q.rect(44, 54, 52, 56, q)
    Q.rect(51, 56, 53, 62, q)
    Q.rect(46, 62, 51, 64, q)
    Q.rect(46, 64, 48, 68, q)
    Q.rect(46, 72, 48, 74, q)
    s.flat(Q)
    return s


def build_all():
    return {f"sil_{el}": silhouette(c).finish() for el, c in ELEMENT_COLORS.items()}
