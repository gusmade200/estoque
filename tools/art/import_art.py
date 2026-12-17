"""Importa a arte dos personagens fornecida pelo usuário.

Coloque os arquivos em assets/incoming/ com o nome do ID ou do personagem, por exemplo:
    asta.png, Asta.png, noelle_awakened.png, "Noelle Silva despertada.png", naruto_portrait.png
Sufixos aceitos: _awakened / despertada / despertado (forma despertada), _portrait / retrato.

Para cada arquivo:
  1. remove o fundo: mantém transparência existente; se o fundo for chapado (cor dos cantos,
     ex. verde ou branco), recorta por distância de cor;
  2. recorta justo no personagem;
  3. encaixa num quadro SIZE x SIZE com pivô nos pés (sprites) ou centralizado (retratos),
     redimensionando com vizinho mais próximo se já for pixel art, ou reduzindo por blocos
     (sem borrar) se for imagem de alta resolução;
  4. grava em assets/final/<chave>.png e atualiza o manifesto (docs/ASSET_MANIFEST.csv).

Depois rode: python3 tools/art/build_assets.py   (embute os pixels no jogo)

Uso: python3 tools/art/import_art.py [--size 128] [--colors 48]
"""
from __future__ import annotations

import argparse
import os
import csv
import re
import sys
import unicodedata
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
from pixelize import block_mode, outline, quantize  # noqa: E402

INCOMING = ROOT / "assets" / "incoming"
FINAL = ROOT / "assets" / "final"
CATALOG = ROOT / "src" / "shared" / "Config" / "Catalog.luau"
MANIFEST = ROOT / "docs" / "ASSET_MANIFEST.csv"


def slug(s: str) -> str:
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "_", s).strip("_")


def catalog_names() -> dict[str, str]:
    """slug de id, nome e primeiro nome -> id."""
    text = CATALOG.read_text(encoding="utf-8")
    out: dict[str, str] = {}
    for uid, name in re.findall(r'id = "([a-z_]+)",\s*\n\s*displayName = "([^"]+)"', text):
        out[slug(uid)] = uid
        out[slug(name)] = uid
        out.setdefault(slug(name.split(" ")[0]), uid)
        for part in re.split(r"\s*/\s*", name):
            out.setdefault(slug(part), uid)
    return out


SUFFIXES = {
    "awakened": "_awakened", "despertada": "_awakened", "despertado": "_awakened", "desperto": "_awakened",
    "portrait": "_portrait", "retrato": "_portrait",
}


def resolve(stem: str, names: dict[str, str]) -> str | None:
    s = slug(stem)
    suffix = ""
    for word, suf in SUFFIXES.items():
        if s.endswith("_" + word) or s == word:
            s = s[: -(len(word) + 1)]
            suffix = suf
            break
    uid = names.get(s)
    return uid + suffix if uid else None


def remove_background(img: Image.Image) -> Image.Image:
    img = img.convert("RGBA")
    w, h = img.size
    px = img.load()
    corners = [px[0, 0], px[w - 1, 0], px[0, h - 1], px[w - 1, h - 1]]
    if sum(1 for c in corners if c[3] < 20) >= 3:
        return img  # já tem transparência
    bg = max(set(c[:3] for c in corners), key=lambda c: sum(1 for k in corners if k[:3] == c))

    def dist(c):
        return abs(c[0] - bg[0]) + abs(c[1] - bg[1]) + abs(c[2] - bg[2])

    # preenchimento a partir das bordas: só remove fundo conectado à borda
    from collections import deque
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append((x, 0)); q.append((x, h - 1))
    for y in range(h):
        q.append((0, y)); q.append((w - 1, y))
    while q:
        x, y = q.popleft()
        i = y * w + x
        if seen[i]:
            continue
        seen[i] = 1
        c = px[x, y]
        if dist(c) > 90:
            continue
        px[x, y] = (0, 0, 0, 0)
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                q.append((nx, ny))
    return img


def is_pixel_art(img: Image.Image) -> bool:
    return max(img.size) <= 256


def fit(img: Image.Image, size: int, colors: int, portrait: bool) -> Image.Image:
    bb = img.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()
    if bb:
        img = img.crop(bb)
    w, h = img.size
    inner = size - 4
    k = inner / max(w, h)
    ow, oh = max(1, round(w * k)), max(1, round(h * k))
    if is_pixel_art(img):
        small = img.resize((ow, oh), Image.NEAREST)
    else:
        small = quantize(block_mode(img, ow, oh), colors)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    y = (size - oh) // 2 if portrait else size - 2 - oh
    canvas.paste(small, ((size - ow) // 2, y), small)
    return canvas if is_pixel_art(img) else outline(canvas)


def update_manifest(done: dict[str, str]):
    if not MANIFEST.exists():
        return
    rows = list(csv.reader(MANIFEST.open(encoding="utf-8")))
    head, body = rows[0], rows[1:]
    keycol = head.index("assetKey")
    key_of = {"": ""}
    for r in body:
        k = r[keycol]
        if k in done:
            r[head.index("status")] = "final_usuario"
            r[head.index("origem")] = "fornecido pelo usuário"
            r[head.index("arquivo")] = done[k]
    with MANIFEST.open("w", newline="", encoding="utf-8") as f:
        csv.writer(f).writerows([head] + body)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--size", type=int, default=128)
    ap.add_argument("--colors", type=int, default=48)
    a = ap.parse_args()
    INCOMING.mkdir(parents=True, exist_ok=True)
    FINAL.mkdir(parents=True, exist_ok=True)
    names = catalog_names()
    done, skipped = {}, []
    for f in sorted(INCOMING.iterdir()):
        if f.suffix.lower() not in (".png", ".webp", ".jpg", ".jpeg"):
            continue
        key = resolve(f.stem, names)
        if not key:
            skipped.append(f.name)
            continue
        portrait = key.endswith("_portrait")
        img = fit(remove_background(Image.open(f)), a.size, a.colors, portrait)
        out = FINAL / f"{key}.png"
        img.save(out)
        done[key] = os.path.relpath(out, ROOT)
        print(f"ok  {f.name:40s} -> {done[key]}")
    for s in skipped:
        print(f"??  {s}: nome não corresponde a nenhuma unidade do catálogo")
    update_manifest(done)
    print(f"{len(done)} importados, {len(skipped)} ignorados. Agora rode: python3 tools/art/build_assets.py")


if __name__ == "__main__":
    main()
