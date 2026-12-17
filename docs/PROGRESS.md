# Progresso — Pixel Bonds

## Estado atual (marco A em andamento)
- Feito: projeto Rojo, catálogo 36/20, regras (elementos, RNG, atributos, vínculos, invocação, perfil,
  aprimoramento +0..+5), simulador de batalha + automático, servidor (DataStore com trava de sessão,
  remotes validados, batalha autoritativa com 1×/2×, recompensas únicas), HUD de batalha (seção 12)
  com sprites via EditableImage e render headless (`tools/render`).
- Testes: `lune run tests/run` → 43 passando (regras puras, fora do Studio).

## Elenco original (decisão)
- O prompt usa personagens de anime de terceiros como referência de vaga. O jogo não usa esses
  personagens: cada vaga virou um herói original (nome, visual, cores, habilidades e vínculos próprios),
  mantendo raridade, elemento, papel e mecânica. Fonte: `tools/catalog/roster.py`.
- Marco A: Kael, Lira, Ryo, Brasa, Orin, Varg, Brom, Brisa.

## Arte
- Gerada no ElevenLabs (seedream-5.5, fundo verde) e convertida para pixel art 96×96 por
  `tools/art/pixelize.py`. Fontes em `assets/source`, sprites finais em `assets/final`.
- Prontos: Kael, Ryo, Orin. Cota diária gratuita esgotada em 17/12.
- Pendentes (provisórios por código em `tools/art/heroes.py`): Lira (+ despertada), Brasa, Varg, Brom, Brisa.

## Próximo passo
1. Quando a cota renovar: gerar Lira, Brasa, Varg, Brom, Brisa e Lira despertada; rodar pixelize + build_assets.
2. Telas: formação (Frente/Trás), heróis, invocação, resultado; cliente real ligado aos remotes.
3. Balanceamento: dupla Varg+Orin domina até cenário elemental desfavorável (ver teste de registro).

## Como rodar
- Testes: instalar Lune e rodar `lune run tests/run` na raiz.
- Jogo: `rojo build -o build/PixelBonds.rbxl` e abrir no Studio, ou `rojo serve` + plugin Rojo.
- Imagens da UI: `lune run tools/render/render_ui battle build/ui_battle.json` e
  `python3 tools/render/render.py build/ui_battle.json build/ui_battle.png`.
- Arte: `python3 tools/art/pixelize.py <gerada.png> assets/final/<id>.png 96 40` e `python3 tools/art/build_assets.py`.
