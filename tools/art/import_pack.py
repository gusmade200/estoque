"""Importa os pacotes de sprites animados dos personagens fornecidos pelo usuário.

Cada pacote (pasta extraída do ZIP) tem catalogo_arquivos.csv com as colunas
id, nome_catalogo, forma, arquivo_sprite, arquivo_sheet, pivot_x, pivot_y
e spritesheets/<nome>.png com 384x192 px: 4 colunas x 2 linhas de quadros 96x96
(quadros 0-3 = espera, 4-7 = poder).

Para cada forma presente grava:
  assets/final/<id>.png            (forma base, folha inteira)
  assets/final/<id>_awakened.png   (forma despertada)
e atualiza assets/final/sheets.json com tamanho do quadro, pivô dos pés, recorte do rosto
(ícones pequenos) e recorte do busto (cartões), calculados a partir do quadro 0.

Uso: python3 tools/art/import_pack.py <pasta_do_pacote> [<pasta> ...]
Depois: python3 tools/art/build_assets.py
"""
from __future__ import annotations

import csv
import json
import os
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FINAL = ROOT / "assets" / "final"
SHEETS = FINAL / "sheets.json"
FW, FH, COLS, FRAMES = 96, 96, 4, 8
IDLE_MS, POWER_MS = 180, 120


def crops(frame: Image.Image) -> tuple[list[int], list[int]]:
    """Rosto (quadrado) e busto (proporção 136x160 do cartão) a partir da silhueta do quadro 0."""
    a = frame.getchannel("A").point(lambda v: 255 if v > 100 else 0)
    bb = a.getbbox() or (0, 0, FW, FH)
    x0, y0, x1, y1 = bb
    h = y1 - y0
    # centro horizontal da cabeça: média das colunas opacas no topo (primeiros 22% da altura)
    px = a.load()
    top_rows = max(4, int(h * 0.22))
    xs = [x for y in range(y0, min(FH, y0 + top_rows)) for x in range(x0, x1) if px[x, y]]
    cx = sum(xs) / len(xs) if xs else (x0 + x1) / 2
    face_s = max(24, min(48, int(h * 0.42)))
    fx = int(round(cx - face_s / 2))
    fy = max(0, y0 - 1)
    fx = max(0, min(FW - face_s, fx))
    fy = max(0, min(FH - face_s, fy))
    bust_h = max(40, min(FH, int(h * 0.62)))
    bust_w = int(round(bust_h * 136 / 160))
    bx = max(0, min(FW - bust_w, int(round(cx - bust_w / 2))))
    by = max(0, min(FH - bust_h, y0 - 2))
    return [fx, fy, face_s, face_s], [bx, by, bust_w, bust_h]


def main(dirs: list[str]):
    FINAL.mkdir(parents=True, exist_ok=True)
    meta = json.loads(SHEETS.read_text(encoding="utf-8")) if SHEETS.exists() else {}
    done, missing = 0, []
    for d in dirs:
        d = Path(d)
        csv_path = d / "catalogo_arquivos.csv"
        if not csv_path.exists():
            print(f"??  {d}: sem catalogo_arquivos.csv")
            continue
        for r in csv.DictReader(csv_path.open(encoding="utf-8-sig")):
            sheet_path = d / r["arquivo_sheet"]
            if not sheet_path.exists():
                missing.append((r["id"], r["forma"]))
                continue
            key = r["id"] if r["forma"] == "base" else f"{r['id']}_awakened"
            sheet = Image.open(sheet_path).convert("RGBA")
            if sheet.size != (FW * COLS, FH * (FRAMES // COLS)):
                print(f"!!  {sheet_path.name}: tamanho {sheet.size} inesperado, ignorado")
                continue
            sheet.save(FINAL / f"{key}.png")
            face, bust = crops(sheet.crop((0, 0, FW, FH)))
            meta[key] = {
                "w": FW, "h": FH, "cols": COLS, "frames": FRAMES,
                "pivot": [round(float(r["pivot_x"]), 1), round(float(r["pivot_y"]), 1)],
                "face": face, "bust": bust,
                "idle": [0, 1, 2, 3], "power": [4, 5, 6, 7], "idleMs": IDLE_MS, "powerMs": POWER_MS,
                "source": os.path.join(d.name, r["arquivo_sheet"]),
            }
            done += 1
    have = set(meta)
    still = sorted({f"{i}{'' if f == 'base' else '_awakened'}" for i, f in missing} - have)
    SHEETS.write_text(json.dumps(dict(sorted(meta.items())), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{done} folhas importadas; {len(meta)} no total em {os.path.relpath(SHEETS, ROOT)}")
    if still:
        print("ainda sem arquivo:", ", ".join(still))


if __name__ == "__main__":
    main(sys.argv[1:])
