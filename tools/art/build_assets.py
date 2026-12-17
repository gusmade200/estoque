"""Gera os PNGs provisórios e o módulo Luau com os pixels embutidos.

Saídas:
  assets/sprites/<chave>.png              (fonte de verdade da arte provisória)
  src/client/Assets/SpriteData.luau       (paleta + RLE em base64, decodificado em EditableImage)

PNGs finais (ex.: gerados e limpos em assets/final/<chave>.png) têm prioridade sobre os provisórios.
Uso: python3 tools/art/build_assets.py
"""
from __future__ import annotations

import base64
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import heroes  # noqa: E402
import icons  # noqa: E402
import ui_frames  # noqa: E402
import world  # noqa: E402


def encode(im: Image.Image) -> str:
    im = im.convert("RGBA")
    px = list(im.getdata())
    # transparente sempre índice 0
    px = [(0, 0, 0, 0) if p[3] < 16 else (p[0], p[1], p[2], 255) for p in px]
    colors = sorted(set(px) - {(0, 0, 0, 0)})
    if len(colors) > 255:
        rgb = im.convert("RGB").quantize(colors=255, method=Image.Quantize.MEDIANCUT).convert("RGB")
        alpha = [p[3] for p in px]
        q = list(rgb.getdata())
        px = [(0, 0, 0, 0) if a == 0 else (c[0], c[1], c[2], 255) for c, a in zip(q, alpha)]
        colors = sorted(set(px) - {(0, 0, 0, 0)})
    palette = [(0, 0, 0, 0)] + colors
    index = {c: i for i, c in enumerate(palette)}
    out = bytearray()
    out += im.width.to_bytes(2, "little") + im.height.to_bytes(2, "little")
    out.append(len(palette) - 1)
    for c in palette[1:]:
        out += bytes(c[:3])
    run_c, run_n = None, 0
    for p in px:
        i = index[p]
        if i == run_c and run_n < 255:
            run_n += 1
        else:
            if run_c is not None:
                out += bytes((run_n, run_c))
            run_c, run_n = i, 1
    out += bytes((run_n, run_c))
    return base64.b64encode(bytes(out)).decode()


def collect() -> dict[str, Image.Image]:
    sprites: dict[str, Image.Image] = {}
    sprites.update(heroes.build_all())
    sprites.update(world.build_all())
    sprites.update(icons.build_all())
    sprites.update(ui_frames.build_all())
    final_dir = ROOT / "assets" / "final"
    if final_dir.is_dir():
        for f in sorted(final_dir.glob("*.png")):
            sprites[f.stem] = Image.open(f).convert("RGBA")
    return sprites


CHUNK = 180_000  # bytes por ModuleScript (scripts gigantes pesam no Studio)


def write_sheets(dst_dir: Path):
    import json
    src = ROOT / "assets" / "final" / "sheets.json"
    meta = json.loads(src.read_text(encoding="utf-8")) if src.exists() else {}
    lines = [
        "--!strict",
        "-- GERADO por tools/art/build_assets.py a partir de assets/final/sheets.json. Não editar à mão.",
        "-- Folhas de animação dos personagens: quadro w×h, cols colunas; idle/power = índices (base 0);",
        "-- pivot = pés no quadro; face/bust = recortes {x, y, w, h} para retratos.",
        "return {",
    ]
    def arr(v):
        return "{ " + ", ".join(str(x) for x in v) + " }"
    for key, m in meta.items():
        lines.append(
            f'\t["{key}"] = {{ w = {m["w"]}, h = {m["h"]}, cols = {m["cols"]}, pivot = {arr(m["pivot"])}, '
            f'face = {arr(m["face"])}, bust = {arr(m["bust"])}, idle = {arr(m["idle"])}, power = {arr(m["power"])}, '
            f'idleMs = {m["idleMs"]}, powerMs = {m["powerMs"]} }},'
        )
    lines.append("}")
    (dst_dir / "SpriteSheets.luau").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return len(meta)


def main():
    sprites = collect()
    out_dir = ROOT / "assets" / "sprites"
    out_dir.mkdir(parents=True, exist_ok=True)
    assets_dir = ROOT / "src" / "client" / "Assets"
    data_dir = assets_dir / "SpriteData"
    old = assets_dir / "SpriteData.luau"
    if old.exists():
        old.unlink()
    if data_dir.exists():
        for f in data_dir.glob("*.luau"):
            f.unlink()
    data_dir.mkdir(parents=True, exist_ok=True)
    head = ["--!strict", "-- GERADO por tools/art/build_assets.py. Não editar à mão.", "return {"]
    parts: list[list[str]] = [[]]
    size = 0
    total = 0
    for key, im in sprites.items():
        if not (ROOT / "assets" / "final" / f"{key}.png").exists():
            im.save(out_dir / f"{key}.png")
        data = encode(im)
        total += len(data)
        line = f'\t["{key}"] = "{data}",'
        if size + len(line) > CHUNK and parts[-1]:
            parts.append([])
            size = 0
        parts[-1].append(line)
        size += len(line)
    for i, body in enumerate(parts, 1):
        (data_dir / f"Part{i}.luau").write_text("\n".join(head + body + ["}"]) + "\n", encoding="utf-8")
    init = [
        "--!strict",
        "-- GERADO por tools/art/build_assets.py. Não editar à mão.",
        "-- Pixels embutidos (paleta + RLE em base64) dos sprites, divididos em partes. Quando houver asset",
        "-- enviado ao Roblox, Assets/AssetIds tem prioridade e estes dados viram apenas reserva.",
        "local all: { [string]: string } = {}",
        f"for i = 1, {len(parts)} do",
        "\tfor k, v in require((script :: any)[\"Part\" .. i]) do",
        "\t\tall[k] = v",
        "\tend",
        "end",
        "return all",
    ]
    (data_dir / "init.luau").write_text("\n".join(init) + "\n", encoding="utf-8")
    n = write_sheets(assets_dir)
    print(f"{len(sprites)} sprites, {total / 1024:.0f} KiB em base64, {len(parts)} partes; {n} folhas animadas")


if __name__ == "__main__":
    main()
