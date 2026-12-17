"""Gera o catálogo do jogo a partir de docs/PROMPT_MESTRE.md.

Saídas:
  src/shared/Config/Catalog.luau   (36 unidades, dados de referência e despertar)
  src/shared/Config/BondCatalog.luau (20 vínculos, textos e participantes)
  docs/ART_PROMPTS.md              (prompts de splash e sprite por unidade)
  docs/ASSET_MANIFEST.csv          (estado de cada asset)

Uso: python3 tools/catalog/gen_catalog.py
Executar de novo sempre que o prompt mestre mudar. Os arquivos gerados não devem
ser editados à mão.
"""
from __future__ import annotations

import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "docs" / "PROMPT_MESTRE.md"

ELEMENTS = {"Água": "agua", "Fogo": "fogo", "Terra": "terra", "Luz": "luz", "Escuridão": "escuridao"}
RARITIES = {"3 estrelas": "r3", "4 estrelas": "r4", "5 estrelas": "r5", "Mítico": "mitico",
            "Secreto": "secreto", "Divino": "divino"}

# Arte provisória gerada por código já existente (tools/art). Todo o resto começa pendente.
# Arte dos personagens é fornecida pelo usuário (assets/incoming -> tools/art/import_art.py).
# Sem arquivo, o jogo mostra uma silhueta neutra com nome e elemento.
PLACEHOLDER_SPRITES: set[str] = set()
PLACEHOLDER_AWAKENED: set[str] = set()

# Arma principal das unidades do marco A (as demais ficam descritas em visualAnchors).
WEAPONS = {
    "asta": "espada antimagia preta enorme",
    "noelle": "varinha (base); lança de água (despertada)",
    "naruto": "Rasengan e clones (sem arma fixa)",
    "sasuke": "espada reta e Chidori",
    "saitama": "punhos (luvas vermelhas)",
    "garou": "artes marciais de mãos abertas",
    "naofumi": "escudo lendário no braço",
    "wendy": "magia de ar nas mãos",
}


def lua_str(s: str) -> str:
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
    return f'"{s}"'


def parse() -> tuple[list[dict], list[dict]]:
    text = SRC.read_text(encoding="utf-8")
    lines = text.splitlines()

    # índice do elenco
    index: dict[str, dict] = {}
    in_index = False
    for ln in lines:
        if ln.startswith("| ID | Anime/franquia"):
            in_index = True
            continue
        if in_index:
            if not ln.startswith("|"):
                if index:
                    break
                continue
            cells = [c.strip() for c in ln.strip("|").split("|")]
            if cells[0].startswith("---"):
                continue
            uid, fr, ref, name, rar, el, role, awk = cells
            index[uid] = dict(id=uid, referenceFranchise=fr, referenceCharacter=ref, displayName=name,
                              rarity=RARITIES[rar], element=ELEMENTS[el], role=role, awakeningName=awk)

    # fichas individuais
    units: list[dict] = []
    sheet_re = re.compile(r"^#### (U\d\d) — (.+)$")
    i = 0
    while i < len(lines):
        m = sheet_re.match(lines[i])
        if not m:
            i += 1
            continue
        code, title = m.groups()
        j = i + 1
        block = []
        while j < len(lines) and not lines[j].startswith("#### ") and not lines[j].startswith("### "):
            block.append(lines[j])
            j += 1
        i = j
        fields = {}
        for ln in block:
            if ln.startswith("| ") and not ln.startswith("| Campo") and not ln.startswith("|---"):
                cells = [c.strip() for c in ln.strip("|").split("|")]
                if len(cells) == 2:
                    fields[cells[0]] = cells[1]

        def bold(label):
            for ln in block:
                if ln.startswith(f"**{label}:**"):
                    return ln.split(":**", 1)[1].strip()
            return ""

        abilities = []
        for ln in block:
            am = re.match(r"^- (Básico|Ativa|Ultimate|Passiva) — ([^:]+): (.+)$", ln)
            if am:
                abilities.append(dict(slot=am.group(1), name=am.group(2).strip(), description=am.group(3).strip()))
        prompts = [ln[2:].strip() for ln in block if ln.startswith("> ")]
        uid = fields["ID"]
        el_role = fields["Tipo elemental e papel"].split(";", 1)
        bonds = re.findall(r"(B\d\d)", fields.get("Vínculos", ""))
        idx = index[uid]
        unit = dict(
            code=code,
            id=uid,
            displayName=fields["Personagem de referência"],
            title=title.strip(),
            referenceCharacter=fields["Personagem de referência"],
            referenceFranchise=fields["Anime/franquia"],
            referenceVersion=fields["Versão base"],
            sheetRarity=RARITIES[fields["Raridade base"]],
            rarity=idx["rarity"],
            element=ELEMENTS[el_role[0].strip()],
            role=el_role[1].strip() if len(el_role) > 1 else idx["role"],
            visualAnchors=bold("Preservar na forma base"),
            costumeDescription=fields["Versão base"],
            weapon=WEAPONS.get(uid, "ver visualAnchors"),
            awakeningName=fields["Nome do despertar"],
            awakeningKind=fields["Natureza do despertar"],
            awakeningVisual=bold("Forma despertada"),
            awakeningEffects=bold("Mudança de gameplay no despertar"),
            composition=bold("Composição visual"),
            abilities=abilities,
            bondIds=bonds,
            splashPrompt=prompts[0] if prompts else "",
            awakeningPrompt=prompts[1] if len(prompts) > 1 else "",
        )
        # coerência índice × ficha
        assert unit["title"] == idx["displayName"], (uid, unit["title"], idx["displayName"])
        assert unit["element"] == idx["element"], (uid, "element")
        assert unit["referenceCharacter"] == idx["referenceCharacter"], (uid, "ref")
        units.append(unit)

    # vínculos
    bonds = []
    for ln in lines:
        bm = re.match(r"^\| (B\d\d) \| (.+?) \| (.+?) \| (.+?) \| (.+?) \| (.+?) \|$", ln)
        if bm:
            bid, pair, fr, name, conn, bonus = bm.groups()
            members = [u["id"] for u in units if bid in u["bondIds"]]
            bonds.append(dict(id=bid, pair=pair, referenceFranchise=fr, name=name, narrativeConnection=conn,
                              bonusText=bonus, unitIds=members))
    return units, bonds


def write_luau(units, bonds):
    out = ["--!strict", "-- GERADO por tools/catalog/gen_catalog.py a partir de docs/PROMPT_MESTRE.md. Não editar à mão.",
           "-- Dados de referência das 36 unidades. Números de combate ficam em Config/Kits.", "", "return {"]
    for u in units:
        sprite = "placeholder_code" if u["id"] in PLACEHOLDER_SPRITES else "pendente"
        awk = "placeholder_code" if u["id"] in PLACEHOLDER_AWAKENED else "pendente"
        out.append("\t{")
        for k in ("id", "displayName", "title", "referenceCharacter", "referenceFranchise", "referenceVersion", "rarity",
                  "sheetRarity", "element", "role", "visualAnchors", "costumeDescription", "weapon", "awakeningName",
                  "awakeningKind", "awakeningVisual", "awakeningEffects"):
            out.append(f"\t\t{k} = {lua_str(u[k])},")
        out.append("\t\tbondIds = { " + ", ".join(lua_str(b) for b in u["bondIds"]) + " },")
        out.append("\t\tabilities = {")
        for a in u["abilities"]:
            out.append(f"\t\t\t{{ slot = {lua_str(a['slot'])}, name = {lua_str(a['name'])}, description = {lua_str(a['description'])} }},")
        out.append("\t\t},")
        out.append(f"\t\tportrait = {lua_str(u['id'] + '_portrait')},")
        out.append(f"\t\tsplash = {lua_str(u['id'] + '_splash')},")
        out.append(f"\t\tbattleSpriteSheet = {lua_str(u['id'])},")
        out.append(f"\t\tawakeningSplash = {lua_str(u['id'] + '_awakened_splash')},")
        out.append(f"\t\tawakenedSpriteSheet = {lua_str(u['id'] + '_awakened')},")
        out.append(f"\t\tassetStatus = {{ sprite = {lua_str(sprite)}, awakenedSprite = {lua_str(awk)}, portrait = \"pendente\", splash = \"pendente\", awakeningSplash = \"pendente\" }},")
        prov = "gerado por código (tools/art), provisório" if sprite != "pendente" else "nenhum arquivo"
        out.append(f"\t\tassetProvenance = {lua_str(prov)},")
        out.append("\t\treleaseVersion = \"1.0.0\",")
        out.append("\t},")
    out.append("}")
    (ROOT / "src/shared/Config/Catalog.luau").write_text("\n".join(out) + "\n", encoding="utf-8")

    out = ["--!strict", "-- GERADO por tools/catalog/gen_catalog.py a partir de docs/PROMPT_MESTRE.md. Não editar à mão.",
           "-- Textos e participantes dos 20 vínculos. Efeitos numéricos ficam em Config/BondEffects.", "", "return {"]
    for b in bonds:
        out.append("\t{")
        for k in ("id", "name", "pair", "referenceFranchise", "narrativeConnection", "bonusText"):
            out.append(f"\t\t{k} = {lua_str(b[k])},")
        out.append("\t\tunitIds = { " + ", ".join(lua_str(x) for x in b["unitIds"]) + " },")
        out.append("\t},")
    out.append("}")
    (ROOT / "src/shared/Config/BondCatalog.luau").write_text("\n".join(out) + "\n", encoding="utf-8")


SPRITE_RECIPE = (
    "Sprite de batalha de {ref}, de {fr}, versão {ver}, para RPG em pixel art. Preservar integralmente os sinais de "
    "identidade da ficha: {anchors} Arma/assinatura: {weapon}. Corpo inteiro em quadros de 96×96, vista lateral de três "
    "quartos, voltado à direita, pivot fixo nos pés e fundo transparente. Produzir a animação {anim} com {n} quadros em "
    "ordem; mesma escala, roupa, rosto e arma em todos os quadros. Sem texto, moldura, sombras de chão incorporadas ou "
    "elementos cortados. Se a arma não couber, aumentar a área do quadro e padronizar o atlas, sem encolher só esse "
    "personagem a ponto de perder legibilidade."
)
ANIMS = [("idle", 4), ("ataque básico", 6), ("habilidade", 6), ("ultimate", 8), ("hit", 2), ("defeat", 4)]


def write_docs(units):
    md = ["# Prompts de arte — Pixel Bonds", "",
          "Gerado por `tools/catalog/gen_catalog.py` a partir das fichas de `docs/PROMPT_MESTRE.md`.",
          "Estes textos são especificação: nenhum asset final existe até haver arquivo verificável no manifesto.", ""]
    for u in units:
        md += [f"## {u['code']} — {u['displayName']} (`{u['id']}`)", "",
               f"- Referência: {u['referenceCharacter']} — {u['referenceFranchise']} — versão: {u['referenceVersion']}",
               f"- Composição: {u['composition']}", "", "### Splash base", "", "> " + u["splashPrompt"], "",
               "### Splash despertada", "", "> " + u["awakeningPrompt"], "", "### Sprites (base)", ""]
        for anim, n in ANIMS:
            md.append("- " + SPRITE_RECIPE.format(ref=u["referenceCharacter"], fr=u["referenceFranchise"],
                                                  ver=u["referenceVersion"], anchors=u["visualAnchors"],
                                                  weapon=u["weapon"], anim=anim, n=n))
        md += ["", "### Sprites (despertado)", "",
               f"Mesma receita, substituindo somente: {u['awakeningVisual']}", ""]
    (ROOT / "docs/ART_PROMPTS.md").write_text("\n".join(md) + "\n", encoding="utf-8")

    with open(ROOT / "docs/ASSET_MANIFEST.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["assetKey", "unitId", "tipo", "tamanho", "status", "origem", "permissao", "robloxAssetId", "arquivo"])
        for u in units:
            uid = u["id"]
            sp = uid in PLACEHOLDER_SPRITES
            aw = uid in PLACEHOLDER_AWAKENED
            rows = [
                (uid, "sprite_idle_base", "96x96", "provisorio" if sp else "pendente",
                 "gerado por código (tools/art/heroes.py)" if sp else "", "própria (placeholder)" if sp else "",
                 f"assets/sprites/{uid}.png" if sp else ""),
                (uid + "_awakened", "sprite_idle_despertado", "96x96", "provisorio" if aw else "pendente",
                 "gerado por código (tools/art/heroes.py)" if aw else "", "própria (placeholder)" if aw else "",
                 f"assets/sprites/{uid}_awakened.png" if aw else ""),
                (uid + "_portrait", "retrato", "256x256", "pendente", "", "", ""),
                (uid + "_splash", "splash_base", "1024x1536", "pendente", "", "", ""),
                (uid + "_awakened_splash", "splash_despertada", "1024x1536", "pendente", "", "", ""),
            ]
            for key, kind, size, status, origin, perm, path in rows:
                w.writerow([key, uid, kind, size, status, origin, perm, "", path])
        for key, kind, size, path in (("guardian_abyss", "boss", "192x192", "assets/sprites/guardian_abyss.png"),
                                      ("slime_tide", "inimigo", "96x96", "assets/sprites/slime_tide.png"),
                                      ("imp_ember", "inimigo", "96x96", "assets/sprites/imp_ember.png"),
                                      ("golem_rock", "inimigo", "96x96", "assets/sprites/golem_rock.png"),
                                      ("fox_1", "pet", "48x48", "assets/sprites/fox_1.png"),
                                      ("bg_temple", "cenario", "480x270", "assets/sprites/bg_temple.png")):
            w.writerow([key, "", kind, size, "provisorio", "gerado por código (tools/art/world.py)",
                        "própria (placeholder)", "", path])


def main():
    units, bonds = parse()
    assert len(units) == 36, len(units)
    assert len(bonds) == 20, len(bonds)
    for b in bonds:
        assert len(b["unitIds"]) == 2, (b["id"], b["unitIds"])
    covered = {u for b in bonds for u in b["unitIds"]}
    assert len(covered) == 36, "vínculos não cobrem as 36 unidades"
    write_luau(units, bonds)
    write_docs(units)
    mism = [(u["id"], u["sheetRarity"], u["rarity"]) for u in units if u["sheetRarity"] != u["rarity"]]
    print(f"ok: {len(units)} unidades, {len(bonds)} vínculos")
    if mism:
        print("raridade da ficha difere do índice (índice prevalece):", mism)


if __name__ == "__main__":
    sys.exit(main())
