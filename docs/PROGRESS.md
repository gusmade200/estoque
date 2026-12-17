# Progresso — Pixel Bonds

## Estado atual (marco A em andamento)
- Feito: projeto Rojo, catálogo 36/20 gerado do prompt, regras (elementos, RNG, atributos, vínculos,
  invocação, perfil, aprimoramento +0..+5), simulador de batalha + automático, servidor (DataStore com
  trava de sessão, remotes validados, batalha autoritativa com 1×/2×, recompensas únicas).
- Testes: `lune run tests/run` → 43 passando (regras puras, fora do Studio).
- Falta no marco A: interface do cliente (seção 12), sprites no jogo (EditableImage), arte final.

## Arte
- Sprites atuais em `tools/art` são provisórios (feitos por código) e foram reprovados pelo usuário.
- Decisão do usuário: gerar a arte com o conector ElevenLabs (créditos autorizados; ~164 por imagem,
  ~8.500 disponíveis no plano grátis). Começar por 1 personagem e mostrar antes de seguir.
- Primeira tentativa: serviço gratuito ocupado, nada cobrado.

## Próximo passo
1. Gerar o teste de sprite (Asta) no ElevenLabs e converter para pixel art 96×96.
2. Implementar a UI do cliente (menu lateral, topo, arena, vínculos, cartões, INVOCAR, formação).
3. Render headless da UI e enviar imagem ao usuário.

## Como rodar
- Testes: instalar Lune e rodar `lune run tests/run` na raiz.
- Jogo: `rojo build -o build/PixelBonds.rbxl` e abrir no Studio, ou `rojo serve` + plugin Rojo.
