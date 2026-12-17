# Progresso — Pixel Bonds

## Estado atual (marco A)
- Projeto Rojo, catálogo 36 unidades / 20 vínculos com os nomes do prompt mestre.
- Regras: elementos, RNG, atributos, vínculos, invocação com garantia, perfil, aprimoramento +0..+5.
- Batalha por turnos autoritativa no servidor (manual/automático, 1×/2×, 3× só com passe).
- Servidor: DataStore com trava de sessão, remotes validados com limite de frequência, recompensa única.
- Cliente: HUD de batalha, janelas JOGAR, HERÓIS/Formação, INVOCAR e Resultado, ligadas aos remotes.
- Modos (JOGAR): Infinito (principal: ondas sem fim, chefe a cada 5, sair = levar tudo, marcos de
  gemas), História (3 capítulos × 5 fases, estrelas, chefe na fase 5), Incursão de Chefe (10 rodadas,
  3 tentativas/dia, nota C–SS por dano) e Torre Elemental (100 andares, elemento por andar).
  Regras em `Config/Modes` + `Rules/Modes`; o servidor monta cada batalha e paga uma única vez.
- Visual em pixel art: molduras 9-slice próprias (`tools/art/ui_frames.py`), botões em tecla
  tingível, barras chapadas com faixa de luz, fonte Luckiest Guy (títulos) + Fredoka One (textos).
- Testes: `lune run tests/run` → 52 passando.

## Arte dos personagens
- Fornecida pelo usuário. Coloque os arquivos em `assets/incoming/` (lista de nomes no LEIA-ME.txt)
  e rode `python3 tools/art/import_art.py` e `python3 tools/art/build_assets.py`.
- Sem arquivo, a unidade aparece como silhueta neutra na cor do elemento.
- Inimigos (10), chefes (5, um por elemento), pet, cenários (8) e ícones: provisórios por código até chegar a
  arte do usuário. Lista e prompts em `docs/PEDIDOS_DE_ARTE.md`; o importador aceita o nome da chave.

## Próximo passo
1. Importar os sprites do usuário assim que chegarem; ajustar o recorte do rosto dos cartões.
2. Animações de ataque/dano (avanço, números flutuantes) no cliente.
3. Balanceamento: dupla Garou + Saitama domina até cenário elemental desfavorável (teste de registro).
4. Marcos B–I do prompt (despertar, pets, loja com IDs reais, etc.).
5. Seleção de capítulo da História e animação de troca de onda no Infinito.

## Como rodar
- Testes: instalar Lune e rodar `lune run tests/run` na raiz.
- Jogo: `rojo build -o build/PixelBonds.rbxl` e abrir no Studio (Game Settings → Security →
  Enable Studio Access to API Services para salvar perfil), ou `rojo serve` + plugin Rojo.
- Prévias da UI: `lune run tools/render/render_ui <battle|herois|invocar|jogar|infinito> build/ui.json` e
  `python3 tools/render/render.py build/ui.json build/ui.png`.
