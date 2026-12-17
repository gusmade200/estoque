# Prompt mestre — RPG de anime em pixel art para Roblox

Cole este documento no Claude Code aberto na pasta do projeto. Nome provisório: **Pixel Bonds**. O nome é substituível por configuração.

## 1. Missão e modo de trabalho

Você é responsável por implementar um RPG de equipe para Roblox em Luau, com apresentação 2D em pixel art, combate por turnos, coleção de personagens, despertar, pets e múltiplos modos. Trabalhe no projeto real: crie arquivos, implemente sistemas e valide o que conseguir executar. Não entregue apenas um plano ou um site HTML simulando um jogo.

Referências de experiência: a estrutura de equipe, dungeons e progressão descrita neste documento; Anime Pixel Legends é uma referência de gênero. Construa código, interface, textos e conteúdo próprios. Não extraia scripts, sprites, áudio ou arquivos de outro jogo.

Meu ambiente principal é Windows, Roblox Studio e Rojo. Primeiro leia as instruções existentes do repositório, examine a estrutura e descubra as ferramentas e conexões realmente disponíveis. Verifique versões e documentação oficial antes de escolher APIs ou dependências. Preserve trabalho existente.

Se houver MCP do Roblox Studio conectado, use as capacidades disponíveis para importar, executar e inspecionar. Se não houver, produza um projeto Rojo funcional e instruções exatas para abrir e testar no Studio. Não invente uma conexão, capturas, IDs de assets ou resultados de teste. Blender é opcional e desnecessário para a base 2D.

Registre decisões em docs/GAME_DESIGN.md, tarefas em docs/TASKS.md e o próximo passo em docs/PROGRESS.md. Documente o estado para retomar outra sessão sem recomeçar. Avance sem pedir confirmação para decisões reversíveis. Pergunte apenas por bloqueios reais, como credenciais, orçamento de serviços ou decisões incompatíveis. Não publique, compre assets ou gaste créditos de serviços pagos sem autorização de orçamento. Não exponha chaves.

Trabalhe por marcos completos e jogáveis. No primeiro ciclo, entregue invocação, montagem de equipe, batalha, recompensa e salvamento conectados. Depois avance nos demais marcos deste documento; não considere o projeto completo enquanto os requisitos obrigatórios estiverem apenas descritos. Se a sessão acabar, deixe o estado e o próximo comando claros.

## 2. Experiência desejada

O jogador recruta personagens, escolhe quatro para a equipe, equipa um pet e enfrenta batalhas. As recompensas financiam novas invocações, equipamentos, níveis e despertar. Cópias repetidas melhoram uma unidade até +5 ou podem ser negociadas conforme a elegibilidade. Vínculos e vantagens elementais ajudam personagens anteriores a continuar úteis. O ciclo inclui farmar, invocar, montar equipes por elemento, aprimorar e participar do mercado interno em gemas.

Apresentação:
- Interface 2D de jogo, usando ScreenGui, ImageLabel/ImageButton e componentes Roblox adequados.
- Sprites de batalha em arenas com cenários pixelados. Não é necessário mundo caminhável nem avatar Roblox na experiência principal.
- Equipe à esquerda e inimigos à direita, com organização visual de frente e retaguarda.
- Arte de invocação e retratos mais detalhados que os sprites de batalha.
- Pixel art consistente, contornos legíveis, cores fortes e efeitos que comuniquem ataques sem esconder a ação.
- PT-BR inicial, strings preparadas para localização.
- PC e celular: áreas seguras, toque confortável, escala responsiva, nenhuma ação dependente de hover.
- Feedback bom de dano, cura, escudo, crítico, invocação rara, vitória e despertar. Opções para reduzir flashes, tremor e efeitos.
- Personagens devem ter ataques distintos, não apenas o mesmo projétil com outra cor.

## 3. Personagens de anime, direção de arte e catálogo completo

Este catálogo está incorporado ao prompt e é a fonte principal do elenco: **36 unidades de 15 franquias, todas com forma base e despertar, e 20 vínculos**. No lançamento, são 6 unidades de três estrelas, 10 de quatro estrelas, 15 de cinco estrelas, 2 míticas, **2 secretas e 1 divina**. Ordem dos tiers: 3 estrelas < 4 estrelas < 5 estrelas < Mítico < Secreto < Divino. As formas despertadas não são novas unidades de gacha e não mudam automaticamente a raridade.

### Direção visual e fidelidade

Representar os personagens de referência em uma adaptação para pixel art, preservando sua identidade. O jogador deve reconhecer cabelo, rosto, roupa, arma, silhueta e poderes. Usar títulos ligados à história como nomes exibidos; manter os nomes verdadeiros em referenceCharacter e referenceFranchise. Apelidos não tornam a referência original nem substituem permissões aplicáveis.

Mudanças permitidas: pose, composição, proporção estilizada, simplificação de detalhes pequenos e efeitos para legibilidade. Preserve o figurino escolhido na forma base. As alterações descritas no despertar têm prioridade apenas para as características que mudam expressamente: por exemplo, armadura de água de Noelle, cabelo dourado de Goku e corpo adulto de Gon. Não aplique a todos a mesma armadura ou a mesma aura.

Cada ficha fixa uma versão. Não misture roupa, arma e poder de épocas diferentes por iniciativa própria. Evoluções do jogo que não representam transformações da obra estão identificadas como aprimoramentos de gameplay. As funções, elementos, bônus e nomes de técnicas adaptados aqui são decisões deste RPG, sem pretensão de retratar uma escala canônica de poder.

Os únicos tipos elementais do jogo são **Água, Fogo, Terra, Luz e Escuridão**. Cada unidade tem exatamente um tipo, registrado em element; forma base e despertar compartilham o mesmo tipo. Não criar Vento, Raio ou Natureza como tipos adicionais. Os tipos são categorias de balanceamento: Shanks de Fogo continua usando espada e Haki; Naruto de Água continua usando Rasengan e clones; Killua de Luz continua usando eletricidade; Wendy de Água continua usando magia celeste. Preservar as habilidades e a identidade visual das fichas, sem inventar poderes literais para justificar a categoria. A matriz obrigatória está na seção 4.

Quando houver referência visual fornecida pelo usuário, preservar sua aparência. Antes da arte final, conferir uma referência oficial da versão e um quadro da transformação escolhida. Os links de consulta ao final orientam essa conferência; uma página geral não valida automaticamente todos os detalhes de um figurino. Corrigir discrepâncias com a versão definida, registrando a decisão. Não substituir silenciosamente o personagem por uma criação genérica.

### Produção de assets

O Claude Code deve descobrir as ferramentas disponíveis; não presumir que gera ilustrações nativamente. Produzir com ferramenta de imagem apropriada e autorizada, quando disponível, ou preparar e importar arquivos de um artista/gerador escolhido pelo usuário. Não inventar geração, IDs de upload, permissões ou resultados. Se algum pedido não puder ser executado, marcar o asset como pendente e continuar tarefas de código independentes com arte provisória claramente identificada.

Não extrair assets de jogos terceiros nem tratar imagem encontrada na internet como livre para publicação. Registrar origem e estado de permissão dos arquivos. Essas verificações não impedem a implementação do motor e do catálogo.

Campos mínimos da definição de unidade: id, displayName, referenceCharacter, referenceFranchise, referenceVersion, rarity, element, role, visualAnchors, costumeDescription, weapon, signatureAbilities, awakeningKind, awakeningVisual, awakeningEffects, bondIds, portrait, splash, battleSpriteSheet, awakeningSplash, assetStatus, assetProvenance, releaseVersion, acquisitionSources e tradeRules. A propriedade element aceita somente agua, fogo, terra, luz ou escuridao, com os nomes acentuados na interface. Separar a definição do personagem das instâncias possuídas: cada cópia tem instanceId único, unitId, ownerUserId, level, xp, awakeningState, enhancementLevel (0–5), locked, equipped, transactionState, provenance e revision. Nunca confundir unitId, usado por vínculos, com instanceId, usado para consumo e transferência.

Entregar no projeto docs/ART_BIBLE.md, docs/ASSET_MANIFEST.csv e docs/ART_PROMPTS.md a partir deste catálogo. Todos os assets começam como não produzidos até haver arquivos verificáveis; o texto abaixo é especificação e prompt, não imagem pronta.

Arte base e despertada:
- Splash vertical 1024×1536, sem letras, moldura ou marca-d'água; nome e tier são elementos da interface.
- Retrato 256×256 com rosto e principal sinal de identidade.
- Sprite de batalha com quadros 96×96, pivot nos pés, corpo inteiro e orientação lateral de três quartos voltada à direita. Espelhar somente se isso não inverter marcas, membros ausentes ou assimetrias relevantes.
- Animações iniciais: idle 4 quadros, ataque básico 6, habilidade 6, ultimate 8, hit 2 e defeat 4. Separar VFX pesados do corpo e padronizar o atlas antes do lote.
- Manter fundo transparente onde necessário, alinhamento entre quadros, borda de segurança para arma/cabelo e o mesmo desenho entre sprite e splash.
- Para personagens jovens, enquadramento e roupa de aventura adequados; valorizar ação e personalidade.
- Mais raridade permite mais detalhes legíveis, animações e efeitos. Não medir qualidade apenas por brilho ou partículas.

Não comprimir uma splash detalhada e chamar isso de sprite. Fazer duas produções próprias, coerentes na identidade.

### Índice do elenco

| ID | Anime/franquia | Referência | Nome no jogo | Raridade | Tipo elemental | Função | Despertar |
|---|---|---|---|---|---|---|---|
| asta | Black Clover | Asta | Mago sem Magia | 5 estrelas | Escuridão | DPS e quebra de buffs | Antimagia Desperta |
| noelle | Black Clover | Noelle Silva | Valquíria das Marés | 5 estrelas | Água | DPS e proteção | Armadura da Valquíria |
| naruto | Naruto | Naruto Uzumaki | Criança da Profecia | 5 estrelas | Água | DPS e clones | Sábio da Profecia |
| sasuke | Naruto | Sasuke Uchiha | Herdeiro do Relâmpago | 5 estrelas | Fogo | DPS e queimadura | Olhar do Vingador |
| itachi | Naruto | Itachi Uchiha | Corvo Carmesim | 5 estrelas | Escuridão | Controle e debuffs | Ilusão Carmesim |
| rock_lee | Naruto | Rock Lee | Fera da Folha | 3 estrelas | Terra | DPS rápido | Portões da Determinação |
| temari | Naruto | Temari | Senhora dos Ventos | 4 estrelas | Terra | Área e controle | Tempestade da Areia |
| gaara | Naruto | Gaara | Guardião das Areias | 4 estrelas | Terra | Tanque e escudos | Defesa do Deserto |
| saitama | One Punch Man | Saitama | Herói de Um Golpe | 5 estrelas | Luz | DPS concentrado | Expressão Séria |
| garou | One Punch Man | Garou | Caçador de Heróis | Mítico | Escuridão | Carry e adaptação | Adaptação Extrema |
| goku | Dragon Ball | Son Goku | Guerreiro Saiyajin | Divino | Luz | DPS escalável | Super Guerreiro |
| vegeta | Dragon Ball | Vegeta | Príncipe Saiyajin | 5 estrelas | Luz | DPS e crítico | Orgulho Dourado |
| jinwoo | Solo Leveling | Sung Jin-Woo | Soberano das Sombras | Secreto | Escuridão | Carry e invocações | Domínio das Sombras |
| igris | Solo Leveling | Igris | Cavaleiro do Trono Vazio | 5 estrelas | Escuridão | DPS e proteção do carry | Juramento Sombrio |
| gon | Hunter x Hunter | Gon Freecss | Promessa Selvagem | Mítico | Terra | Carry de explosão | Pacto da Promessa |
| killua | Hunter x Hunter | Killua Zoldyck | Herdeiro do Trovão | 5 estrelas | Luz | DPS veloz e controle | Velocidade Divina |
| kurapika | Hunter x Hunter | Kurapika | Guardião das Correntes | 5 estrelas | Luz | Controle e suporte | Olhos Escarlates |
| luffy | One Piece | Monkey D. Luffy | Capitão do Chapéu de Palha | 5 estrelas | Terra | DPS de múltiplos golpes | Punho do Capitão |
| usopp | One Piece | Usopp | Atirador dos Mares | 3 estrelas | Terra | Debuff e precisão | Olhar do Atirador |
| shanks | One Piece | Shanks | Imperador Ruivo | Secreto | Fogo | Carry e liderança | Presença do Imperador |
| deku | My Hero Academia | Izuku Midoriya / Deku | Herdeiro Esmeralda | 3 estrelas | Terra | DPS em preparação | Corpo em Movimento |
| bakugo | My Hero Academia | Katsuki Bakugo | Detonador Explosivo | 5 estrelas | Fogo | DPS em área | Explosão Concentrada |
| cu_chulainn | Fate/stay night | Cú Chulainn / Lancer | Lanceiro Azul | 3 estrelas | Água | DPS e perfuração | Lança do Destino |
| artoria | Fate/stay night | Artoria Pendragon / Saber | Rei dos Cavaleiros | 5 estrelas | Luz | DPS e defesa | Luz da Espada Sagrada |
| kazuma | KonoSuba | Kazuma Satou | Aventureiro da Sorte | 3 estrelas | Água | Utilidade e debuff | Sorte de Aventureiro |
| aqua | KonoSuba | Aqua | Deusa das Águas | 4 estrelas | Água | Cura e purificação | Benção da Deusa |
| naofumi | The Rising of the Shield Hero | Naofumi Iwatani | Guardião do Escudo | 3 estrelas | Terra | Tanque | Escudo da Ira |
| raphtalia | The Rising of the Shield Hero | Raphtalia | Lâmina do Escudo | 4 estrelas | Luz | DPS e evasão | Espada de Luz |
| ichigo | Bleach | Ichigo Kurosaki | Ceifador Substituto | 5 estrelas | Escuridão | DPS concentrado | Lua Negra |
| rukia | Bleach | Rukia Kuchiki | Espadachim da Geada | 4 estrelas | Água | Controle e proteção | Geada Absoluta |
| edward | Fullmetal Alchemist | Edward Elric | Alquimista de Aço | 4 estrelas | Terra | Utilidade e ruptura | Transmutação de Combate |
| alphonse | Fullmetal Alchemist | Alphonse Elric | Alma de Armadura | 4 estrelas | Terra | Tanque e suporte | Proteção Fraterna |
| shinobu | Demon Slayer | Shinobu Kocho | Dançarina da Borboleta | 4 estrelas | Escuridão | Veneno e debuff | Dança dos Insetos |
| tengen | Demon Slayer | Tengen Uzui | Pilar do Som | 4 estrelas | Luz | Área e suporte | Partitura de Batalha |
| wendy | Fairy Tail | Wendy Marvell | Curandeira Celeste | 4 estrelas | Água | Cura e buffs | Força do Céu |
| natsu | Fairy Tail | Natsu Dragneel | Matador de Dragões de Fogo | 5 estrelas | Fogo | DPS e queimadura | Fúria do Dragão |

Prioridade do marco A: Asta, Noelle, Naruto, Sasuke, Garou, Saitama, Naofumi e Wendy. Essas oito unidades servem para validar a base jogável; o lançamento só fica completo com as 36 e o trio de topo abaixo implementados. Uma entrada só com nome e atributos não é uma unidade finalizada.

### Dois secretos e um divino no lançamento

Promover três unidades já existentes no catálogo, preservando seus IDs, versões visuais, despertar e vínculos. Não adicionar cópias com outro tier como novas entradas de gacha.

| ID | Nome no jogo | Referência | Tier inicial | Tipo | Papel no topo |
|---|---|---|---|---|---|
| jinwoo | Soberano das Sombras | Sung Jin-Woo | Secreto | Escuridão | Dano sustentado e invocações; sinergia com Igris |
| shanks | Imperador Ruivo | Shanks | Secreto | Fogo | Explosão de dano e liderança; sinergia com Luffy |
| goku | Guerreiro Saiyajin | Son Goku | Divino | Luz | Maior potencial de dano individual inicial em condições neutras comparáveis; sinergia com Vegeta |

Garou e Gon permanecem míticos. Asta e Noelle permanecem cinco estrelas; Saitama permanece cinco estrelas para preservar a composição Garou/Saitama. Secreto e Divino também usam cópias até +5; despertar não promove automaticamente a raridade. No lançamento público, exatamente esses dois secretos e esse divino devem estar disponíveis por caminhos de obtenção reais e exibidos. Outras entradas desses tiers só entram nas atualizações da seção 7.4.

### Fichas individuais: base, despertar e prompts

#### U01 — Mago sem Magia

| Campo | Definição |
|---|---|
| ID | asta |
| Personagem de referência | Asta |
| Anime/franquia | Black Clover |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Escuridão; DPS e quebra de buffs |
| Versão base | uniforme inicial dos Touros Negros |
| Nome do despertar | Antimagia Desperta |
| Natureza do despertar | transformação da obra: Black Asta |
| Vínculos | B01 — Coragem dos Touros Negros |

**Preservar na forma base:** Cabelo cinza-prateado curto e espetado, olhos verdes, bandana preta com o emblema dos Touros Negros, manto preto curto com bordas douradas sobre roupa clara, calça escura e botas robustas. Espada antimagia preta enorme, larga e desgastada, visível.

**Forma despertada:** Preservar rosto, cabelo, faixa e espada; acrescentar manifestação negra assimétrica no lado direito, uma asa negra e chifre característicos da forma, com energia preta e vermelha. Não misturar com Devil Union completo.

**Mudança de gameplay no despertar:** Habilidade ativa passa a remover um buff adicional; ultimate ganha bônus contra escudos. Preservar os vínculos.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte de Antimagia: golpe de espada em um alvo.
- Ativa — Ruptura Negra: golpe que remove um buff e danifica escudo.
- Ultimate — Investida Negra: avanço com a espada, dano concentrado.
- Passiva — Sem Magia: resistência a debuffs de origem mágica, com limite.

**Composição visual:** Espada apoiada no ombro na splash base; investida diagonal com a asa aberta no despertar.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Asta, de Black Clover, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Mago sem Magia; não escrever o nome na imagem. Versão: uniforme inicial dos Touros Negros. Preserve: Cabelo cinza-prateado curto e espetado, olhos verdes, bandana preta com o emblema dos Touros Negros, manto preto curto com bordas douradas sobre roupa clara, calça escura e botas robustas. Espada antimagia preta enorme, larga e desgastada, visível. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Asta, de Black Clover, intitulada Antimagia Desperta no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar rosto, cabelo, faixa e espada; acrescentar manifestação negra assimétrica no lado direito, uma asa negra e chifre característicos da forma, com energia preta e vermelha. Não misturar com Devil Union completo. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Black Asta. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U02 — Valquíria das Marés

| Campo | Definição |
|---|---|
| ID | noelle |
| Personagem de referência | Noelle Silva |
| Anime/franquia | Black Clover |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Água; DPS e proteção |
| Versão base | uniforme dos Touros Negros anterior à Valkyrie Dress |
| Nome do despertar | Armadura da Valquíria |
| Natureza do despertar | transformação da obra: Valkyrie Dress |
| Vínculos | B01 — Coragem dos Touros Negros |

**Preservar na forma base:** Cabelo longo branco-prateado preso em duas caudas laterais, olhos rosados, expressão orgulhosa, vestido claro de detalhes roxos e manto preto dos Touros Negros. Manter a silhueta do penteado, a varinha de referência e água ao redor das mãos.

**Forma despertada:** Preservar cabelo branco-prateado e rosto. Formar armadura de água prateada e azul-clara, com peças aladas e lança de água, conforme a Valkyrie Dress. A lança substitui a varinha durante essa forma. Não substituir por armadura metálica genérica.

**Mudança de gameplay no despertar:** Ativa concede escudo ao aliado mais ferido; ultimate perfura parte da defesa e aplica proteção própria por dois turnos.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Disparo Aquático: projétil em um alvo.
- Ativa — Berço das Marés: escudo em aliado.
- Ultimate — Rugido do Dragão Marinho: rajada de água em linha.
- Passiva — Orgulho Real: bônus ao proteger um aliado.

**Composição visual:** Base com varinha e espiral de água; despertar com lança apontada à frente e armadura totalmente legível.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Noelle Silva, de Black Clover, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Valquíria das Marés; não escrever o nome na imagem. Versão: uniforme dos Touros Negros anterior à Valkyrie Dress. Preserve: Cabelo longo branco-prateado preso em duas caudas laterais, olhos rosados, expressão orgulhosa, vestido claro de detalhes roxos e manto preto dos Touros Negros. Manter a silhueta do penteado, a varinha de referência e água ao redor das mãos. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Noelle Silva, de Black Clover, intitulada Armadura da Valquíria no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo branco-prateado e rosto. Formar armadura de água prateada e azul-clara, com peças aladas e lança de água, conforme a Valkyrie Dress. A lança substitui a varinha durante essa forma. Não substituir por armadura metálica genérica. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Valkyrie Dress. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U03 — Criança da Profecia

| Campo | Definição |
|---|---|
| ID | naruto |
| Personagem de referência | Naruto Uzumaki |
| Anime/franquia | Naruto |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Água; DPS e clones |
| Versão base | Naruto Shippuden, uniforme laranja e preto |
| Nome do despertar | Sábio da Profecia |
| Natureza do despertar | transformação da obra: Modo Sábio |
| Vínculos | B02 — Laço de Rivais; B05 — Esforço da Folha |

**Preservar na forma base:** Cabelo loiro espetado, olhos azuis, três marcas em cada bochecha, protetor de testa de Konoha e roupa laranja e preta. Manter clones como efeito e esfera azul de energia como assinatura.

**Forma despertada:** Manter roupa laranja e preta sob o manto vermelho-alaranjado com acabamento escuro; olhos com pupilas horizontais e pigmentação alaranjada ao redor. Não misturar com o manto de chakra da Kurama.

**Mudança de gameplay no despertar:** Clones ampliam o ataque básico e Rasenshuriken acrescenta redução de defesa; limite de clones visuais para desempenho.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Golpe de Clone: ataque com um clone.
- Ativa — Rasengan: dano concentrado.
- Ultimate — Rasenshuriken: dano em área e redução de defesa.
- Passiva — Persistência: recupera parte da energia ao resistir a um golpe forte.

**Composição visual:** Rasengan em uma mão e dois clones ao fundo; despertar em postura de sábio com manto aberto.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Naruto Uzumaki, de Naruto, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Criança da Profecia; não escrever o nome na imagem. Versão: Naruto Shippuden, uniforme laranja e preto. Preserve: Cabelo loiro espetado, olhos azuis, três marcas em cada bochecha, protetor de testa de Konoha e roupa laranja e preta. Manter clones como efeito e esfera azul de energia como assinatura. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Naruto Uzumaki, de Naruto, intitulada Sábio da Profecia no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Manter roupa laranja e preta sob o manto vermelho-alaranjado com acabamento escuro; olhos com pupilas horizontais e pigmentação alaranjada ao redor. Não misturar com o manto de chakra da Kurama. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Modo Sábio. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U04 — Herdeiro do Relâmpago

| Campo | Definição |
|---|---|
| ID | sasuke |
| Personagem de referência | Sasuke Uchiha |
| Anime/franquia | Naruto |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Fogo; DPS e queimadura |
| Versão base | Shippuden, camisa clara aberta e corda roxa |
| Nome do despertar | Olhar do Vingador |
| Natureza do despertar | estado da obra: Mangekyou Sharingan |
| Vínculos | B02 — Laço de Rivais; B03 — Irmãos Uchiha |

**Preservar na forma base:** Cabelo preto angular, olhos Sharingan quando ativados, camisa clara aberta no peito, calça escura e corda roxa grossa na cintura. Espada reta visível e relâmpago azul na mão.

**Forma despertada:** Preservar o figurino escolhido, ativar o desenho correto do Mangekyou de Sasuke e usar manifestação parcial violeta de Susanoo como efeito. Sem Rinnegan ou troca para o visual adulto.

**Mudança de gameplay no despertar:** Ultimate aplica queimadura e ignora parte da defesa; Susanoo parcial protege Sasuke com escudo limitado.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte da Espada: dano em um alvo.
- Ativa — Chidori: perfuração de defesa.
- Ultimate — Chamas Negras: dano e queimadura.
- Passiva — Olhar Analítico: precisão adicional após atingir o mesmo alvo.

**Composição visual:** Espada em diagonal e mão com Chidori; despertar com costelas de Susanoo ao fundo, sem esconder o corpo.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Sasuke Uchiha, de Naruto, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Herdeiro do Relâmpago; não escrever o nome na imagem. Versão: Shippuden, camisa clara aberta e corda roxa. Preserve: Cabelo preto angular, olhos Sharingan quando ativados, camisa clara aberta no peito, calça escura e corda roxa grossa na cintura. Espada reta visível e relâmpago azul na mão. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Sasuke Uchiha, de Naruto, intitulada Olhar do Vingador no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar o figurino escolhido, ativar o desenho correto do Mangekyou de Sasuke e usar manifestação parcial violeta de Susanoo como efeito. Sem Rinnegan ou troca para o visual adulto. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Mangekyou Sharingan. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U05 — Corvo Carmesim

| Campo | Definição |
|---|---|
| ID | itachi |
| Personagem de referência | Itachi Uchiha |
| Anime/franquia | Naruto |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Escuridão; Controle e debuffs |
| Versão base | manto da Akatsuki |
| Nome do despertar | Ilusão Carmesim |
| Natureza do despertar | estado da obra: Mangekyou Sharingan |
| Vínculos | B03 — Irmãos Uchiha |

**Preservar na forma base:** Cabelo preto liso de comprimento médio, mechas enquadrando o rosto, olhos Sharingan, marcas sob os olhos, protetor de testa riscado e manto preto com nuvens vermelhas. Corvos e shuriken como elementos visuais.

**Forma despertada:** Manter rosto e manto; ativar o Mangekyou de Itachi, corvos em dispersão e manifestação parcial de Susanoo em tons quentes. Não usar a paleta violeta de Sasuke como identidade principal.

**Mudança de gameplay no despertar:** Controle ganha efeito reduzido e permitido em boss imune a stun; a ultimate também reduz ataque por duração limitada.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Shuriken Sombria: ataque básico à distância.
- Ativa — Ilusão dos Corvos: controle ou redução de ataque em boss.
- Ultimate — Chamas do Olhar: dano e queimadura.
- Passiva — Leitura do Inimigo: chance limitada de evitar o primeiro debuff.

**Composição visual:** Uma mão saindo do manto, olhar visível e corvos acompanhando a silhueta.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Itachi Uchiha, de Naruto, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Corvo Carmesim; não escrever o nome na imagem. Versão: manto da Akatsuki. Preserve: Cabelo preto liso de comprimento médio, mechas enquadrando o rosto, olhos Sharingan, marcas sob os olhos, protetor de testa riscado e manto preto com nuvens vermelhas. Corvos e shuriken como elementos visuais. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Itachi Uchiha, de Naruto, intitulada Ilusão Carmesim no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Manter rosto e manto; ativar o Mangekyou de Itachi, corvos em dispersão e manifestação parcial de Susanoo em tons quentes. Não usar a paleta violeta de Sasuke como identidade principal. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Mangekyou Sharingan. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U06 — Fera da Folha

| Campo | Definição |
|---|---|
| ID | rock_lee |
| Personagem de referência | Rock Lee |
| Anime/franquia | Naruto |
| Raridade base | 3 estrelas |
| Tipo elemental e papel | Terra; DPS rápido |
| Versão base | macacão verde clássico |
| Nome do despertar | Portões da Determinação |
| Natureza do despertar | estado da obra: abertura dos portões internos |
| Vínculos | B05 — Esforço da Folha |

**Preservar na forma base:** Cabelo preto em corte arredondado, sobrancelhas grossas, macacão verde, colete verde, mãos enfaixadas e polainas laranja. Combate desarmado; preservar postura de taijutsu.

**Forma despertada:** Manter macacão, corte de cabelo e sobrancelhas. Pele mais avermelhada e aura verde intensa, com faixas soltas e movimento de taijutsu. Não representar Oitavo Portão como forma de Lee.

**Mudança de gameplay no despertar:** Ganha velocidade e ataque por turnos limitados, com custo de HP que não pode matá-lo sozinho.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Chute Ascendente: dano físico.
- Ativa — Vendaval da Folha: múltiplos golpes.
- Ultimate — Lótus da Determinação: combo concentrado.
- Passiva — Treino Incansável: bônus de velocidade ao longo da luta, com teto.

**Composição visual:** Guarda de taijutsu, uma mão à frente e perna preparada para chute.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Rock Lee, de Naruto, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Fera da Folha; não escrever o nome na imagem. Versão: macacão verde clássico. Preserve: Cabelo preto em corte arredondado, sobrancelhas grossas, macacão verde, colete verde, mãos enfaixadas e polainas laranja. Combate desarmado; preservar postura de taijutsu. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Rock Lee, de Naruto, intitulada Portões da Determinação no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Manter macacão, corte de cabelo e sobrancelhas. Pele mais avermelhada e aura verde intensa, com faixas soltas e movimento de taijutsu. Não representar Oitavo Portão como forma de Lee. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: abertura dos portões internos. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U07 — Senhora dos Ventos

| Campo | Definição |
|---|---|
| ID | temari |
| Personagem de referência | Temari |
| Anime/franquia | Naruto |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Terra; Área e controle |
| Versão base | Shippuden, figurino de combate escuro |
| Nome do despertar | Tempestade da Areia |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B04 — Irmãos da Areia |

**Preservar na forma base:** Cabelo loiro preso em quatro mechas, olhos esverdeados, roupa escura de combate da versão Shippuden e enorme leque dobrável com círculos roxos. O leque deve ser maior que o torso e ficar visível.

**Forma despertada:** Preservar cabelo, roupa e leque; abrir totalmente o leque e acrescentar vento em arcos e poeira de arena. Não criar transformação corporal ou poder de areia próprio para Temari.

**Mudança de gameplay no despertar:** Ativa ganha redução de velocidade; ultimate atinge todos com dano menor nos alvos secundários.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Rajada de Leque: vento em um alvo.
- Ativa — Corte de Vento: dano em linha.
- Ultimate — Vendaval Cortante: dano em área.
- Passiva — Distância Segura: menos dano recebido de ataques à distância.

**Composição visual:** Leque aberto lateralmente, corpo à vista e correntes de vento acompanhando sua borda.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Temari, de Naruto, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Senhora dos Ventos; não escrever o nome na imagem. Versão: Shippuden, figurino de combate escuro. Preserve: Cabelo loiro preso em quatro mechas, olhos esverdeados, roupa escura de combate da versão Shippuden e enorme leque dobrável com círculos roxos. O leque deve ser maior que o torso e ficar visível. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Temari, de Naruto, intitulada Tempestade da Areia no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo, roupa e leque; abrir totalmente o leque e acrescentar vento em arcos e poeira de arena. Não criar transformação corporal ou poder de areia próprio para Temari. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U08 — Guardião das Areias

| Campo | Definição |
|---|---|
| ID | gaara |
| Personagem de referência | Gaara |
| Anime/franquia | Naruto |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Terra; Tanque e escudos |
| Versão base | Kazekage em traje de combate, sem chapéu cerimonial |
| Nome do despertar | Defesa do Deserto |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B04 — Irmãos da Areia |

**Preservar na forma base:** Cabelo curto vermelho, olhos verde-claros com contorno escuro, marca na testa, roupa vinho e cabaça grande nas costas, presa por faixa. Areia dourada como assinatura. É Gaara de Naruto, personagem separado de Garou.

**Forma despertada:** Preservar cabaça, cabelo, marca e roupa; acrescentar braços e placas de areia em movimento. Não trocar por Shukaku ou dar cabelo prateado de Garou.

**Mudança de gameplay no despertar:** Escudo passa a proteger dois aliados e a passiva reage uma vez por rodada ao dano recebido pela retaguarda.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Punho de Areia: ataque em um alvo.
- Ativa — Muralha do Deserto: escudo.
- Ultimate — Prisão de Areia: controle limitado.
- Passiva — Defesa Automática: proteção reativa com recarga.

**Composição visual:** Uma mão erguida controlando areia; cabaça visível sobre o ombro.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Gaara, de Naruto, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Guardião das Areias; não escrever o nome na imagem. Versão: Kazekage em traje de combate, sem chapéu cerimonial. Preserve: Cabelo curto vermelho, olhos verde-claros com contorno escuro, marca na testa, roupa vinho e cabaça grande nas costas, presa por faixa. Areia dourada como assinatura. É Gaara de Naruto, personagem separado de Garou. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Gaara, de Naruto, intitulada Defesa do Deserto no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabaça, cabelo, marca e roupa; acrescentar braços e placas de areia em movimento. Não trocar por Shukaku ou dar cabelo prateado de Garou. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U09 — Herói de Um Golpe

| Campo | Definição |
|---|---|
| ID | saitama |
| Personagem de referência | Saitama |
| Anime/franquia | One Punch Man |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Luz; DPS concentrado |
| Versão base | uniforme clássico de herói |
| Nome do despertar | Expressão Séria |
| Natureza do despertar | estado da obra; aprimoramento numérico criado para o jogo |
| Vínculos | B06 — Limites Superados |

**Preservar na forma base:** Cabeça careca, expressão simples, uniforme amarelo, capa branca, cinto escuro, luvas e botas vermelhas. Combate de punhos. Não inventar cabelo ou armadura.

**Forma despertada:** Mesmo uniforme e corpo, expressão séria, capa ao vento e onda de choque branca. O despertar não cria cabelo, modo divino ou aura dourada permanente.

**Mudança de gameplay no despertar:** Ultimate ganha maior dano contra boss; o nome Herói de Um Golpe não significa vitória automática contra todo inimigo.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Soco Normal: golpe em um alvo.
- Ativa — Série de Socos: múltiplos acertos.
- Ultimate — Soco Sério: dano concentrado alto.
- Passiva — Calma Absoluta: resistência parcial a controle.

**Composição visual:** Base com expressão neutra; despertar com punho avançado e enquadramento que preserve a cabeça.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Saitama, de One Punch Man, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Herói de Um Golpe; não escrever o nome na imagem. Versão: uniforme clássico de herói. Preserve: Cabeça careca, expressão simples, uniforme amarelo, capa branca, cinto escuro, luvas e botas vermelhas. Combate de punhos. Não inventar cabelo ou armadura. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Saitama, de One Punch Man, intitulada Expressão Séria no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmo uniforme e corpo, expressão séria, capa ao vento e onda de choque branca. O despertar não cria cabelo, modo divino ou aura dourada permanente. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra; aprimoramento numérico criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U10 — Caçador de Heróis

| Campo | Definição |
|---|---|
| ID | garou |
| Personagem de referência | Garou |
| Anime/franquia | One Punch Man |
| Raridade base | Mítico |
| Tipo elemental e papel | Escuridão; Carry e adaptação |
| Versão base | aparência humana de artista marcial |
| Nome do despertar | Adaptação Extrema |
| Natureza do despertar | aprimoramento criado para o jogo, mantendo forma humana |
| Vínculos | B06 — Limites Superados |

**Preservar na forma base:** Cabelo prateado em pontas laterais características, olhos intensos, camisa preta justa, calça clara larga e postura marcial com mãos abertas. Sem cabaça, areia ou marca na testa de Gaara.

**Forma despertada:** Preservar cabelo, roupa e postura. Acrescentar desgaste de combate, rastros vermelhos e brancos e sobreposições de movimentos. Não chamar esse estado de Garou Cósmico ou criar armadura espacial.

**Mudança de gameplay no despertar:** Acumula adaptação limitada por rodada; contra-ataque fica mais forte contra um alvo que já o atingiu. Não concede invulnerabilidade.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Sequência Marcial: golpes em um alvo.
- Ativa — Punho de Fluxo: dano e redução de ataque.
- Ultimate — Caçada Implacável: combo com dano crescente.
- Passiva — Adaptação: bônus defensivo limitado conforme ataques recebidos.

**Composição visual:** Mãos abertas, tronco inclinado e linhas de movimento mostrando um contra-ataque.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Garou, de One Punch Man, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Caçador de Heróis; não escrever o nome na imagem. Versão: aparência humana de artista marcial. Preserve: Cabelo prateado em pontas laterais características, olhos intensos, camisa preta justa, calça clara larga e postura marcial com mãos abertas. Sem cabaça, areia ou marca na testa de Gaara. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Garou, de One Punch Man, intitulada Adaptação Extrema no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo, roupa e postura. Acrescentar desgaste de combate, rastros vermelhos e brancos e sobreposições de movimentos. Não chamar esse estado de Garou Cósmico ou criar armadura espacial. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo, mantendo forma humana. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U11 — Guerreiro Saiyajin

| Campo | Definição |
|---|---|
| ID | goku |
| Personagem de referência | Son Goku |
| Anime/franquia | Dragon Ball |
| Raridade base | Divino |
| Tipo elemental e papel | Luz; DPS escalável |
| Versão base | Dragon Ball Z, gi laranja |
| Nome do despertar | Super Guerreiro |
| Natureza do despertar | transformação da obra: Super Saiyajin |
| Vínculos | B07 — Orgulho dos Saiyajins |

**Preservar na forma base:** Cabelo preto espetado, gi laranja com camisa azul, faixa azul, munhequeiras e botas azuis. Combate de punhos e rajadas de ki; sem espada.

**Forma despertada:** Cabelo dourado espetado com a silhueta de Goku, olhos verde-azulados e aura dourada; preservar gi laranja. Não misturar cabelo azul, cauda ou aparência de Super Saiyajin 4.

**Mudança de gameplay no despertar:** Aumenta ataque e geração de energia; Kamehameha ganha dano em linha.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Golpe Saiyajin: ataque físico.
- Ativa — Rajada de Ki: projéteis.
- Ultimate — Kamehameha: feixe em linha.
- Passiva — Espírito de Luta: bônus limitado a cada ultimate utilizada.

**Composição visual:** Mãos preparando Kamehameha de lado, rosto e gi claramente visíveis.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Son Goku, de Dragon Ball, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Guerreiro Saiyajin; não escrever o nome na imagem. Versão: Dragon Ball Z, gi laranja. Preserve: Cabelo preto espetado, gi laranja com camisa azul, faixa azul, munhequeiras e botas azuis. Combate de punhos e rajadas de ki; sem espada. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Son Goku, de Dragon Ball, intitulada Super Guerreiro no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Cabelo dourado espetado com a silhueta de Goku, olhos verde-azulados e aura dourada; preservar gi laranja. Não misturar cabelo azul, cauda ou aparência de Super Saiyajin 4. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Super Saiyajin. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U12 — Príncipe Saiyajin

| Campo | Definição |
|---|---|
| ID | vegeta |
| Personagem de referência | Vegeta |
| Anime/franquia | Dragon Ball |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Luz; DPS e crítico |
| Versão base | Dragon Ball Z, armadura branca sobre traje azul |
| Nome do despertar | Orgulho Dourado |
| Natureza do despertar | transformação da obra: Super Saiyajin |
| Vínculos | B07 — Orgulho dos Saiyajins |

**Preservar na forma base:** Cabelo preto erguido e linha frontal em V, expressão orgulhosa, traje azul, armadura peitoral branca de detalhes amarelos, luvas e botas brancas. Preservar a silhueta menor e mais compacta que Goku.

**Forma despertada:** Manter armadura, luvas e botas; cabelo dourado, olhos verde-azulados e aura dourada. Sem marca Majin ou cabelo azul nessa variante.

**Mudança de gameplay no despertar:** Ultimate ganha bônus crítico e mais dano em alvo com defesa reduzida.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Golpe do Príncipe: ataque em um alvo.
- Ativa — Big Bang Attack: explosão concentrada.
- Ultimate — Final Flash: feixe com preparação.
- Passiva — Orgulho Saiyajin: aumenta dano após usar habilidade, com teto.

**Composição visual:** Braços estendidos para Final Flash, armadura e linha de cabelo visíveis.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Vegeta, de Dragon Ball, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Príncipe Saiyajin; não escrever o nome na imagem. Versão: Dragon Ball Z, armadura branca sobre traje azul. Preserve: Cabelo preto erguido e linha frontal em V, expressão orgulhosa, traje azul, armadura peitoral branca de detalhes amarelos, luvas e botas brancas. Preservar a silhueta menor e mais compacta que Goku. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Vegeta, de Dragon Ball, intitulada Orgulho Dourado no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Manter armadura, luvas e botas; cabelo dourado, olhos verde-azulados e aura dourada. Sem marca Majin ou cabelo azul nessa variante. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Super Saiyajin. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U13 — Soberano das Sombras

| Campo | Definição |
|---|---|
| ID | jinwoo |
| Personagem de referência | Sung Jin-Woo |
| Anime/franquia | Solo Leveling |
| Raridade base | Secreto |
| Tipo elemental e papel | Escuridão; Carry e invocações |
| Versão base | caçador após mudança de classe, visual de sobretudo escuro |
| Nome do despertar | Domínio das Sombras |
| Natureza do despertar | aprimoramento de jogo baseado no papel de Monarca das Sombras |
| Vínculos | B08 — Soberano e Cavaleiro |

**Preservar na forma base:** Cabelo preto, olhar azul-violeta, sobretudo escuro sobre roupa escura e duas adagas. Silhueta humana esguia e sombras no chão, sem armadura genérica cobrindo o rosto.

**Forma despertada:** Preservar rosto, cabelo, sobretudo e adagas; aumentar chamas sombrias violeta e soldados de sombra no fundo. Não tratar toda melhoria de VFX como nova forma canônica.

**Mudança de gameplay no despertar:** Pode manter até duas invocações auxiliares de combate. Elas não ocupam slots de herói nem ativam vínculos por conta própria.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Duplo: adagas em um alvo.
- Ativa — Extração Sombria: gera auxiliar após condição válida.
- Ultimate — Exército das Sombras: ataque coordenado.
- Passiva — Comando do Soberano: bônus aos auxiliares com limite.

**Composição visual:** Uma adaga em cada mão e sombras ajoelhadas atrás, deixando o protagonista à frente.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Sung Jin-Woo, de Solo Leveling, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Soberano das Sombras; não escrever o nome na imagem. Versão: caçador após mudança de classe, visual de sobretudo escuro. Preserve: Cabelo preto, olhar azul-violeta, sobretudo escuro sobre roupa escura e duas adagas. Silhueta humana esguia e sombras no chão, sem armadura genérica cobrindo o rosto. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Sung Jin-Woo, de Solo Leveling, intitulada Domínio das Sombras no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar rosto, cabelo, sobretudo e adagas; aumentar chamas sombrias violeta e soldados de sombra no fundo. Não tratar toda melhoria de VFX como nova forma canônica. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento de jogo baseado no papel de Monarca das Sombras. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U14 — Cavaleiro do Trono Vazio

| Campo | Definição |
|---|---|
| ID | igris |
| Personagem de referência | Igris |
| Anime/franquia | Solo Leveling |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Escuridão; DPS e proteção do carry |
| Versão base | cavaleiro de sombra sob comando de Jin-Woo |
| Nome do despertar | Juramento Sombrio |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B08 — Soberano e Cavaleiro |

**Preservar na forma base:** Armadura fechada de placas escuras com tons rubros e violeta, elmo com longa pluma vermelha, olhos luminosos no visor e espada longa. Manter silhueta de cavaleiro alto, rosto oculto.

**Forma despertada:** Mesma armadura, pluma e espada; energia de sombra violeta saindo das juntas e lâmina em arco. Não transformar em humano sem capacete.

**Mudança de gameplay no despertar:** Protege Jin-Woo ou o aliado de maior ATK uma vez por rodada; ultimate acrescenta ruptura de defesa.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte do Cavaleiro: ataque de espada.
- Ativa — Guarda Leal: intercepta dano limitado.
- Ultimate — Execução Sombria: combo de espada.
- Passiva — Juramento: aumenta proteção do aliado escolhido.

**Composição visual:** Espada erguida e pluma ao vento, armadura completamente legível.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Igris, de Solo Leveling, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Cavaleiro do Trono Vazio; não escrever o nome na imagem. Versão: cavaleiro de sombra sob comando de Jin-Woo. Preserve: Armadura fechada de placas escuras com tons rubros e violeta, elmo com longa pluma vermelha, olhos luminosos no visor e espada longa. Manter silhueta de cavaleiro alto, rosto oculto. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Igris, de Solo Leveling, intitulada Juramento Sombrio no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesma armadura, pluma e espada; energia de sombra violeta saindo das juntas e lâmina em arco. Não transformar em humano sem capacete. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U15 — Promessa Selvagem

| Campo | Definição |
|---|---|
| ID | gon |
| Personagem de referência | Gon Freecss |
| Anime/franquia | Hunter x Hunter |
| Raridade base | Mítico |
| Tipo elemental e papel | Terra; Carry de explosão |
| Versão base | Gon jovem, uniforme verde clássico |
| Nome do despertar | Pacto da Promessa |
| Natureza do despertar | transformação da obra: aparência adulta decorrente do pacto |
| Vínculos | B09 — Amizade de Caçadores; B10 — Companheiros do Exame |

**Preservar na forma base:** Cabelo preto erguido com bordas esverdeadas, olhos castanhos, casaco verde de bordas vermelhas, shorts verdes e botas verdes. Mãos livres e punho carregando Nen.

**Forma despertada:** Corpo adulto alto e musculoso, cabelo preto extremamente longo erguido verticalmente, roupa da cena adaptada coerentemente ao corpo e aura intensa. Não manter proporções infantis nesse despertar. A conversão em melhoria permanente é uma regra do jogo, não a consequência narrativa da obra.

**Mudança de gameplay no despertar:** Ultimate ganha explosão forte e custo real de energia; passiva tem limite para evitar escalada sem fim.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Pedra: soco em um alvo.
- Ativa — Tesoura: golpe cortante de Nen.
- Ultimate — Jajanken: preparação seguida de alto dano.
- Passiva — Determinação: aumenta potência ao completar preparação.

**Composição visual:** Base preparando Jajanken; despertar com corpo adulto e cabelo vertical inteiro no enquadramento.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Gon Freecss, de Hunter x Hunter, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Promessa Selvagem; não escrever o nome na imagem. Versão: Gon jovem, uniforme verde clássico. Preserve: Cabelo preto erguido com bordas esverdeadas, olhos castanhos, casaco verde de bordas vermelhas, shorts verdes e botas verdes. Mãos livres e punho carregando Nen. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Gon Freecss, de Hunter x Hunter, intitulada Pacto da Promessa no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Corpo adulto alto e musculoso, cabelo preto extremamente longo erguido verticalmente, roupa da cena adaptada coerentemente ao corpo e aura intensa. Não manter proporções infantis nesse despertar. A conversão em melhoria permanente é uma regra do jogo, não a consequência narrativa da obra. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: aparência adulta decorrente do pacto. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U16 — Herdeiro do Trovão

| Campo | Definição |
|---|---|
| ID | killua |
| Personagem de referência | Killua Zoldyck |
| Anime/franquia | Hunter x Hunter |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Luz; DPS veloz e controle |
| Versão base | camiseta clara sobre gola alta azul e shorts |
| Nome do despertar | Velocidade Divina |
| Natureza do despertar | estado da obra: Godspeed |
| Vínculos | B09 — Amizade de Caçadores |

**Preservar na forma base:** Cabelo branco-prateado bagunçado, olhos azuis, camiseta clara sobre blusa azul de gola alta, shorts escuros e calçados de referência. Combate com mãos e eletricidade, sem espada.

**Forma despertada:** Preservar cabelo, rosto e roupas; eletricidade azul-branca envolvendo o corpo, cabelo iluminado e postura de arrancada. Evitar aura dourada de Super Saiyajin.

**Mudança de gameplay no despertar:** Recebe bônus temporário de SPD e reage com ataque adicional limitado; boss sofre redução de velocidade no lugar de stun total.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Golpe Preciso: ataque em um alvo.
- Ativa — Palma Elétrica: dano e controle.
- Ultimate — Arrancada Relâmpago: combo rápido.
- Passiva — Reflexos: chance limitada de contra-ataque.

**Composição visual:** Corpo baixo preparando arrancada, raios acompanhando braços e pernas.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Killua Zoldyck, de Hunter x Hunter, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Herdeiro do Trovão; não escrever o nome na imagem. Versão: camiseta clara sobre gola alta azul e shorts. Preserve: Cabelo branco-prateado bagunçado, olhos azuis, camiseta clara sobre blusa azul de gola alta, shorts escuros e calçados de referência. Combate com mãos e eletricidade, sem espada. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Killua Zoldyck, de Hunter x Hunter, intitulada Velocidade Divina no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo, rosto e roupas; eletricidade azul-branca envolvendo o corpo, cabelo iluminado e postura de arrancada. Evitar aura dourada de Super Saiyajin. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Godspeed. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U17 — Guardião das Correntes

| Campo | Definição |
|---|---|
| ID | kurapika |
| Personagem de referência | Kurapika |
| Anime/franquia | Hunter x Hunter |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Luz; Controle e suporte |
| Versão base | traje azul com detalhes dourados do Exame Hunter |
| Nome do despertar | Olhos Escarlates |
| Natureza do despertar | estado da obra: olhos escarlates e Emperor Time |
| Vínculos | B10 — Companheiros do Exame |

**Preservar na forma base:** Cabelo loiro curto em corte reto, traje azul de acabamento dourado, roupa clara sob o traje e correntes ligadas aos dedos. Priorizar a mão e a corrente; não substituir por espada.

**Forma despertada:** Preservar cabelo, traje e correntes; olhos vermelhos vivos e correntes luminosas em composição circular. Sem armadura nova ou mudança de cor do cabelo.

**Mudança de gameplay no despertar:** Controle recebe versão própria para bosses e há cura limitada. Restrições de habilidades contra a Trupe não devem virar fatos inventados sobre todos os alvos; documentar adaptações.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corrente Rápida: ataque em um alvo.
- Ativa — Prisão de Correntes: controle ou debuff em boss.
- Ultimate — Julgamento Escarlate: dano e enfraquecimento.
- Passiva — Proteção dos Companheiros: auxílio defensivo limitado.

**Composição visual:** Uma mão à frente exibindo correntes e olhos escarlates legíveis.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Kurapika, de Hunter x Hunter, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Guardião das Correntes; não escrever o nome na imagem. Versão: traje azul com detalhes dourados do Exame Hunter. Preserve: Cabelo loiro curto em corte reto, traje azul de acabamento dourado, roupa clara sob o traje e correntes ligadas aos dedos. Priorizar a mão e a corrente; não substituir por espada. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Kurapika, de Hunter x Hunter, intitulada Olhos Escarlates no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo, traje e correntes; olhos vermelhos vivos e correntes luminosas em composição circular. Sem armadura nova ou mudança de cor do cabelo. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: olhos escarlates e Emperor Time. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U18 — Capitão do Chapéu de Palha

| Campo | Definição |
|---|---|
| ID | luffy |
| Personagem de referência | Monkey D. Luffy |
| Anime/franquia | One Piece |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Terra; DPS de múltiplos golpes |
| Versão base | pós-timeskip, casaco vermelho aberto |
| Nome do despertar | Punho do Capitão |
| Natureza do despertar | estado da obra: Gear Second |
| Vínculos | B11 — Promessa do Chapéu; B12 — Capitão e Atirador |

**Preservar na forma base:** Cabelo preto curto bagunçado, chapéu de palha com faixa vermelha, cicatriz sob o olho esquerdo, cicatriz em X no peito, casaco vermelho aberto, shorts azuis e sandálias. Membros elásticos, sem espada.

**Forma despertada:** Preservar roupa, chapéu, cicatrizes e cabelo preto; vapor branco e brilho avermelhado da pele com postura dinâmica. Não usar cabelo branco de Gear Fifth nessa variante.

**Mudança de gameplay no despertar:** Aumenta velocidade por turnos limitados e amplia o número de golpes, com dano por golpe controlado.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Soco Elástico: ataque alongado.
- Ativa — Metralhadora Elástica: vários golpes.
- Ultimate — Bazuca do Capitão: dano em linha.
- Passiva — Coragem do Capitão: bônus após um aliado receber controle.

**Composição visual:** Punho estendido em perspectiva e chapéu reconhecível sem esconder o rosto.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Monkey D. Luffy, de One Piece, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Capitão do Chapéu de Palha; não escrever o nome na imagem. Versão: pós-timeskip, casaco vermelho aberto. Preserve: Cabelo preto curto bagunçado, chapéu de palha com faixa vermelha, cicatriz sob o olho esquerdo, cicatriz em X no peito, casaco vermelho aberto, shorts azuis e sandálias. Membros elásticos, sem espada. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Monkey D. Luffy, de One Piece, intitulada Punho do Capitão no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar roupa, chapéu, cicatrizes e cabelo preto; vapor branco e brilho avermelhado da pele com postura dinâmica. Não usar cabelo branco de Gear Fifth nessa variante. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Gear Second. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U19 — Atirador dos Mares

| Campo | Definição |
|---|---|
| ID | usopp |
| Personagem de referência | Usopp |
| Anime/franquia | One Piece |
| Raridade base | 3 estrelas |
| Tipo elemental e papel | Terra; Debuff e precisão |
| Versão base | pós-timeskip com Kabuto |
| Nome do despertar | Olhar do Atirador |
| Natureza do despertar | aprimoramento de jogo inspirado no Haki da Observação |
| Vínculos | B12 — Capitão e Atirador |

**Preservar na forma base:** Nariz longo, cabelo preto cacheado, bandana ou chapéu claro da versão escolhida, óculos de atirador, macacão de tons amarelos e bolsa de munição. Estilingue Kabuto grande e vegetal, sempre visível.

**Forma despertada:** Preservar nariz, roupa, óculos e estilingue; acrescentar mira visual e munição vegetal em destaque. Não criar olhos de outra franquia ou trocar Kabuto por rifle.

**Mudança de gameplay no despertar:** Marca alvos e amplia precisão da equipe; suas sementes aplicam redução de defesa e velocidade.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Semente Certeira: projétil vegetal.
- Ativa — Raízes Prendedoras: debuff de velocidade.
- Ultimate — Arsenal do Atirador: sequência de munições.
- Passiva — Mira Cuidadosa: bônus contra alvo marcado.

**Composição visual:** Kabuto tensionado, nariz em perfil e munição vegetal à frente.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Usopp, de One Piece, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Atirador dos Mares; não escrever o nome na imagem. Versão: pós-timeskip com Kabuto. Preserve: Nariz longo, cabelo preto cacheado, bandana ou chapéu claro da versão escolhida, óculos de atirador, macacão de tons amarelos e bolsa de munição. Estilingue Kabuto grande e vegetal, sempre visível. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Usopp, de One Piece, intitulada Olhar do Atirador no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar nariz, roupa, óculos e estilingue; acrescentar mira visual e munição vegetal em destaque. Não criar olhos de outra franquia ou trocar Kabuto por rifle. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento de jogo inspirado no Haki da Observação. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U20 — Imperador Ruivo

| Campo | Definição |
|---|---|
| ID | shanks |
| Personagem de referência | Shanks |
| Anime/franquia | One Piece |
| Raridade base | Secreto |
| Tipo elemental e papel | Fogo; Carry e liderança |
| Versão base | imperador adulto com capa preta |
| Nome do despertar | Presença do Imperador |
| Natureza do despertar | aprimoramento de jogo baseado no Haki do Rei |
| Vínculos | B11 — Promessa do Chapéu |

**Preservar na forma base:** Cabelo vermelho, barba curta, três cicatrizes sobre o olho esquerdo, camisa clara aberta, calça estampada, sandálias e capa preta. Ausência do braço esquerdo e espada na mão direita são obrigatórias.

**Forma despertada:** Mesmo corpo, roupa, espada e braço ausente; relâmpagos de Haki vermelhos e negros e pressão de presença. Elemento Fogo é categoria de gameplay, não autorização para inventar fruta de fogo.

**Mudança de gameplay no despertar:** Ultimate aplica intimidação limitada e o líder fortalece aliados de menor raridade; valores sujeitos à simulação.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte do Imperador: golpe de espada.
- Ativa — Pressão Real: redução de ataque inimigo.
- Ultimate — Corte de Haki: dano em linha.
- Passiva — Presença: bônus limitado de crítico à equipe.

**Composição visual:** Capa ao vento, espada na mão direita e lado esquerdo coerente com a ausência do braço.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Shanks, de One Piece, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Imperador Ruivo; não escrever o nome na imagem. Versão: imperador adulto com capa preta. Preserve: Cabelo vermelho, barba curta, três cicatrizes sobre o olho esquerdo, camisa clara aberta, calça estampada, sandálias e capa preta. Ausência do braço esquerdo e espada na mão direita são obrigatórias. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Shanks, de One Piece, intitulada Presença do Imperador no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmo corpo, roupa, espada e braço ausente; relâmpagos de Haki vermelhos e negros e pressão de presença. Elemento Fogo é categoria de gameplay, não autorização para inventar fruta de fogo. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento de jogo baseado no Haki do Rei. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U21 — Herdeiro Esmeralda

| Campo | Definição |
|---|---|
| ID | deku |
| Personagem de referência | Izuku Midoriya / Deku |
| Anime/franquia | My Hero Academia |
| Raridade base | 3 estrelas |
| Tipo elemental e papel | Terra; DPS em preparação |
| Versão base | traje verde de herói do estágio Full Cowl |
| Nome do despertar | Corpo em Movimento |
| Natureza do despertar | estado da obra: Full Cowl |
| Vínculos | B13 — Rivais da U.A. |

**Preservar na forma base:** Cabelo verde-escuro bagunçado, sardas, olhos verdes e traje verde com detalhes brancos e escuros, luvas e botas vermelhas. Máscara de referência pode ficar abaixada para mostrar o rosto.

**Forma despertada:** Mesmo traje e rosto; linhas e descargas verdes pelo corpo, postura de corrida e golpes com pernas e braços. Não misturar uniforme de vigilante ou novos braços mecânicos.

**Mudança de gameplay no despertar:** Reduz a preparação e permite ataque adicional limitado após habilidade; evitar punição que destrua a unidade iniciante.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Golpe de Herdeiro: ataque físico.
- Ativa — Impulso Verde: ataque com ganho de velocidade.
- Ultimate — Impacto Total: golpe preparado de alto dano.
- Passiva — Aprendizado: acumula bônus limitado ao atacar.

**Composição visual:** Punho e perna em movimento com o rosto e sardas visíveis no retrato.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Izuku Midoriya / Deku, de My Hero Academia, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Herdeiro Esmeralda; não escrever o nome na imagem. Versão: traje verde de herói do estágio Full Cowl. Preserve: Cabelo verde-escuro bagunçado, sardas, olhos verdes e traje verde com detalhes brancos e escuros, luvas e botas vermelhas. Máscara de referência pode ficar abaixada para mostrar o rosto. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Izuku Midoriya / Deku, de My Hero Academia, intitulada Corpo em Movimento no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmo traje e rosto; linhas e descargas verdes pelo corpo, postura de corrida e golpes com pernas e braços. Não misturar uniforme de vigilante ou novos braços mecânicos. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Full Cowl. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U22 — Detonador Explosivo

| Campo | Definição |
|---|---|
| ID | bakugo |
| Personagem de referência | Katsuki Bakugo |
| Anime/franquia | My Hero Academia |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Fogo; DPS em área |
| Versão base | traje clássico de herói com manoplas de granada |
| Nome do despertar | Explosão Concentrada |
| Natureza do despertar | aprimoramento de jogo baseado na técnica Howitzer Impact |
| Vínculos | B13 — Rivais da U.A. |

**Preservar na forma base:** Cabelo loiro espetado, olhos vermelhos, máscara preta angular, traje preto com X laranja no peito, joelheiras e enormes manoplas em forma de granada. Explosões saem das mãos.

**Forma despertada:** Preservar traje, máscara e manoplas; acrescentar rotação de explosões e fumaça seguindo o corpo. Não trocar as manoplas por armas de fogo.

**Mudança de gameplay no despertar:** Ultimate ganha dano em área com queda nos alvos secundários; ataques não devem gerar flashes contínuos sem opção de reduzir efeitos.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Estouro Curto: explosão em um alvo.
- Ativa — Disparo Explosivo: dano em linha.
- Ultimate — Impacto Giratório: explosão em área.
- Passiva — Combustão: aumenta dano ao encadear habilidades, com teto.

**Composição visual:** Uma manopla à frente, explosão lateral e X laranja desobstruído.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Katsuki Bakugo, de My Hero Academia, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Detonador Explosivo; não escrever o nome na imagem. Versão: traje clássico de herói com manoplas de granada. Preserve: Cabelo loiro espetado, olhos vermelhos, máscara preta angular, traje preto com X laranja no peito, joelheiras e enormes manoplas em forma de granada. Explosões saem das mãos. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Katsuki Bakugo, de My Hero Academia, intitulada Explosão Concentrada no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar traje, máscara e manoplas; acrescentar rotação de explosões e fumaça seguindo o corpo. Não trocar as manoplas por armas de fogo. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento de jogo baseado na técnica Howitzer Impact. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U23 — Lanceiro Azul

| Campo | Definição |
|---|---|
| ID | cu_chulainn |
| Personagem de referência | Cú Chulainn / Lancer |
| Anime/franquia | Fate/stay night |
| Raridade base | 3 estrelas |
| Tipo elemental e papel | Água; DPS e perfuração |
| Versão base | Lancer de Fate/stay night, não Lancer de Fate/Zero |
| Nome do despertar | Lança do Destino |
| Natureza do despertar | aprimoramento de jogo baseado na liberação de Gáe Bolg |
| Vínculos | B14 — Lança e Espada |

**Preservar na forma base:** Cabelo azul-escuro com pequena cauda na nuca, olhos vermelhos, traje azul justo com placas e detalhes prateados, e lança vermelha longa Gáe Bolg. Manter lança inteira legível.

**Forma despertada:** Mesmo cabelo, traje e lança; runas vermelhas, rastro carmesim e postura de arremesso. Não trocar pela aparência de Diarmuid ou versões Alter.

**Mudança de gameplay no despertar:** Ultimate perfura parte da defesa e reduz cura recebida; elemento Água é classificação de gameplay, a lança continua vermelha.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Estocada Azul: dano em um alvo.
- Ativa — Golpe Rúnico: ataque com debuff.
- Ultimate — Lança do Destino: perfuração concentrada.
- Passiva — Sobrevivente: resiste uma vez a dano fatal com condição e recarga.

**Composição visual:** Lança vermelha atravessando a composição em diagonal, ponta e rosto visíveis.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Cú Chulainn / Lancer, de Fate/stay night, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Lanceiro Azul; não escrever o nome na imagem. Versão: Lancer de Fate/stay night, não Lancer de Fate/Zero. Preserve: Cabelo azul-escuro com pequena cauda na nuca, olhos vermelhos, traje azul justo com placas e detalhes prateados, e lança vermelha longa Gáe Bolg. Manter lança inteira legível. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Cú Chulainn / Lancer, de Fate/stay night, intitulada Lança do Destino no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmo cabelo, traje e lança; runas vermelhas, rastro carmesim e postura de arremesso. Não trocar pela aparência de Diarmuid ou versões Alter. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento de jogo baseado na liberação de Gáe Bolg. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U24 — Rei dos Cavaleiros

| Campo | Definição |
|---|---|
| ID | artoria |
| Personagem de referência | Artoria Pendragon / Saber |
| Anime/franquia | Fate/stay night |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Luz; DPS e defesa |
| Versão base | Saber de armadura azul e prata |
| Nome do despertar | Luz da Espada Sagrada |
| Natureza do despertar | aprimoramento de jogo baseado na liberação de Excalibur |
| Vínculos | B14 — Lança e Espada |

**Preservar na forma base:** Cabelo loiro em coque com trança e mecha erguida, olhos verdes, vestido azul real, armadura prateada e espada Excalibur. A apresentação usa a personagem Saber e mantém sua aparência feminina.

**Forma despertada:** Preservar cabelo, vestido e armadura; revelar lâmina dourada luminosa e feixe de luz. Não trocar para Saber Alter, cabelo branco ou armadura preta.

**Mudança de gameplay no despertar:** Ultimate causa dano em linha e concede escudo próprio; luz não equivale a imunidade a todos os elementos.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Real: ataque de espada.
- Ativa — Guarda do Rei: defesa e energia.
- Ultimate — Espada Sagrada: feixe dourado.
- Passiva — Instinto: precisão e resistência a crítico limitadas.

**Composição visual:** Espada entre as mãos, armadura azul-prata clara e feixe ao fundo.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Artoria Pendragon / Saber, de Fate/stay night, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Rei dos Cavaleiros; não escrever o nome na imagem. Versão: Saber de armadura azul e prata. Preserve: Cabelo loiro em coque com trança e mecha erguida, olhos verdes, vestido azul real, armadura prateada e espada Excalibur. A apresentação usa a personagem Saber e mantém sua aparência feminina. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Artoria Pendragon / Saber, de Fate/stay night, intitulada Luz da Espada Sagrada no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo, vestido e armadura; revelar lâmina dourada luminosa e feixe de luz. Não trocar para Saber Alter, cabelo branco ou armadura preta. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento de jogo baseado na liberação de Excalibur. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U25 — Aventureiro da Sorte

| Campo | Definição |
|---|---|
| ID | kazuma |
| Personagem de referência | Kazuma Satou |
| Anime/franquia | KonoSuba |
| Raridade base | 3 estrelas |
| Tipo elemental e papel | Água; Utilidade e debuff |
| Versão base | traje verde clássico de aventureiro |
| Nome do despertar | Sorte de Aventureiro |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B15 — Destino Compartilhado |

**Preservar na forma base:** Cabelo castanho curto, olhos verdes, camisa clara, calça castanha, botas e capa verde com acabamento amarelo. Espada simples e expressão esperta ou indignada.

**Forma despertada:** Preservar roupa, capa e espada; acrescentar ícones discretos de sorte e efeitos azuis de água na mão. Não dar armadura de paladino ou mudar o cabelo.

**Mudança de gameplay no despertar:** Melhora manipulação de energia e remoção de buff inimigo; não alterar odds de gacha através de um efeito de combate sem informação explícita.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Improvisado: dano físico.
- Ativa — Truque de Água: debuff de precisão.
- Ultimate — Roubo Oportunista: remove buff e causa dano.
- Passiva — Sorte de Combate: chance limitada de conservar energia.

**Composição visual:** Capa verde aberta, espada em uma mão e gesto de truque com a outra.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Kazuma Satou, de KonoSuba, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Aventureiro da Sorte; não escrever o nome na imagem. Versão: traje verde clássico de aventureiro. Preserve: Cabelo castanho curto, olhos verdes, camisa clara, calça castanha, botas e capa verde com acabamento amarelo. Espada simples e expressão esperta ou indignada. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Kazuma Satou, de KonoSuba, intitulada Sorte de Aventureiro no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar roupa, capa e espada; acrescentar ícones discretos de sorte e efeitos azuis de água na mão. Não dar armadura de paladino ou mudar o cabelo. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U26 — Deusa das Águas

| Campo | Definição |
|---|---|
| ID | aqua |
| Personagem de referência | Aqua |
| Anime/franquia | KonoSuba |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Água; Cura e purificação |
| Versão base | vestido azul clássico de arcipreste |
| Nome do despertar | Benção da Deusa |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B15 — Destino Compartilhado |

**Preservar na forma base:** Cabelo azul longo preso em laço alto, olhos azuis, vestido azul com detalhes claros, laço verde no peito, botas e cajado. Manter o visual de aventureira sem sexualização de enquadramento.

**Forma despertada:** Mesmo cabelo, vestido e cajado; círculos de água e luz azul-clara com postura de conjuração. Não criar uma nova transformação canônica.

**Mudança de gameplay no despertar:** Cura passa a remover um debuff; ultimate recebe bônus específico contra inimigos classificados como mortos-vivos.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Raio Purificador: dano leve.
- Ativa — Cura da Deusa: recupera HP.
- Ultimate — Purificação das Águas: cura em área e limpeza.
- Passiva — Benção: melhora recuperação de aliados com HP baixo.

**Composição visual:** Cajado erguido, laço verde visível e água formando círculo abaixo das mãos.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Aqua, de KonoSuba, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Deusa das Águas; não escrever o nome na imagem. Versão: vestido azul clássico de arcipreste. Preserve: Cabelo azul longo preso em laço alto, olhos azuis, vestido azul com detalhes claros, laço verde no peito, botas e cajado. Manter o visual de aventureira sem sexualização de enquadramento. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Aqua, de KonoSuba, intitulada Benção da Deusa no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmo cabelo, vestido e cajado; círculos de água e luz azul-clara com postura de conjuração. Não criar uma nova transformação canônica. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U27 — Guardião do Escudo

| Campo | Definição |
|---|---|
| ID | naofumi |
| Personagem de referência | Naofumi Iwatani |
| Anime/franquia | The Rising of the Shield Hero |
| Raridade base | 3 estrelas |
| Tipo elemental e papel | Terra; Tanque |
| Versão base | armadura e manto verde iniciais |
| Nome do despertar | Escudo da Ira |
| Natureza do despertar | estado da obra: Wrath Shield |
| Vínculos | B16 — Escudo e Espada |

**Preservar na forma base:** Cabelo preto bagunçado, olhos verdes, armadura escura e manto verde com gola de pelos claros. Escudo lendário preso ao braço, sempre visível. Não adicionar espada como arma ofensiva principal.

**Forma despertada:** Preservar rosto, manto e silhueta defensiva; escudo escuro com núcleo e energia vermelhos e negros. Evitar gore ou sugerir que a transformação é gratuita na narrativa.

**Mudança de gameplay no despertar:** Pode provocar inimigos e retaliar com custo/risco limitado; manter uma alternativa defensiva automática para não sabotar iniciantes.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Impacto de Escudo: dano leve.
- Ativa — Parede Protetora: escudo em aliado.
- Ultimate — Defesa da Ira: proteção e retaliação.
- Passiva — Guardião: intercepta um golpe da retaguarda por rodada.

**Composição visual:** Escudo ocupando a frente da pose, rosto à vista acima da borda.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Naofumi Iwatani, de The Rising of the Shield Hero, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Guardião do Escudo; não escrever o nome na imagem. Versão: armadura e manto verde iniciais. Preserve: Cabelo preto bagunçado, olhos verdes, armadura escura e manto verde com gola de pelos claros. Escudo lendário preso ao braço, sempre visível. Não adicionar espada como arma ofensiva principal. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Naofumi Iwatani, de The Rising of the Shield Hero, intitulada Escudo da Ira no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar rosto, manto e silhueta defensiva; escudo escuro com núcleo e energia vermelhos e negros. Evitar gore ou sugerir que a transformação é gratuita na narrativa. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Wrath Shield. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U28 — Lâmina do Escudo

| Campo | Definição |
|---|---|
| ID | raphtalia |
| Personagem de referência | Raphtalia |
| Anime/franquia | The Rising of the Shield Hero |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Luz; DPS e evasão |
| Versão base | aparência de combatente crescida, traje de aventureira |
| Nome do despertar | Espada de Luz |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B16 — Escudo e Espada |

**Preservar na forma base:** Cabelo castanho longo, orelhas e cauda de tanuki, olhos castanhos, roupa de aventureira em tons claros e marrons com peças de armadura e espada. Preservar orelhas, cauda e identidade de espadachim.

**Forma despertada:** Mesmo rosto, orelhas, cauda, traje e espada; adicionar trilhas luminosas e uma silhueta ilusória para evasão. Não mudar automaticamente para outro figurino de arco posterior.

**Mudança de gameplay no despertar:** Ativa acrescenta evasão temporária e ultimate ganha bônus contra inimigo que atacou Naofumi ou o tanque aliado.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Leal: dano de espada.
- Ativa — Passo Ilusório: ataque e evasão.
- Ultimate — Lâmina da Companheira: combo concentrado.
- Passiva — Proteção Recíproca: responde à defesa do aliado, com limite.

**Composição visual:** Espada à frente, cabelo e cauda acompanhando movimento lateral.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Raphtalia, de The Rising of the Shield Hero, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Lâmina do Escudo; não escrever o nome na imagem. Versão: aparência de combatente crescida, traje de aventureira. Preserve: Cabelo castanho longo, orelhas e cauda de tanuki, olhos castanhos, roupa de aventureira em tons claros e marrons com peças de armadura e espada. Preservar orelhas, cauda e identidade de espadachim. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Raphtalia, de The Rising of the Shield Hero, intitulada Espada de Luz no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmo rosto, orelhas, cauda, traje e espada; adicionar trilhas luminosas e uma silhueta ilusória para evasão. Não mudar automaticamente para outro figurino de arco posterior. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U29 — Ceifador Substituto

| Campo | Definição |
|---|---|
| ID | ichigo |
| Personagem de referência | Ichigo Kurosaki |
| Anime/franquia | Bleach |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Escuridão; DPS concentrado |
| Versão base | Shikai do início de Bleach, grande Zangetsu |
| Nome do despertar | Lua Negra |
| Natureza do despertar | transformação da obra: Bankai Tensa Zangetsu original |
| Vínculos | B17 — Poderes Compartilhados |

**Preservar na forma base:** Cabelo laranja espetado, olhos castanhos, uniforme preto de shinigami, faixa branca e grande espada Zangetsu de lâmina larga, com empunhadura enfaixada. Sem uniforme Quincy.

**Forma despertada:** Roupa preta alongada e ajustada de Bankai, katana preta mais fina e corrente curta no punho. Manter cabelo laranja. Não adicionar automaticamente máscara Hollow, chifres ou duas espadas.

**Mudança de gameplay no despertar:** Ultimate ganha velocidade e dano concentrado; preservar o Getsuga como assinatura visual escura.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Espiritual: ataque de espada.
- Ativa — Getsuga Tenshou: onda de energia.
- Ultimate — Lua Negra: investida com Getsuga.
- Passiva — Pressão Espiritual: aumenta dano após gastar energia, com teto.

**Composição visual:** Base com espada larga no ombro; despertar com katana preta apontada em diagonal.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Ichigo Kurosaki, de Bleach, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Ceifador Substituto; não escrever o nome na imagem. Versão: Shikai do início de Bleach, grande Zangetsu. Preserve: Cabelo laranja espetado, olhos castanhos, uniforme preto de shinigami, faixa branca e grande espada Zangetsu de lâmina larga, com empunhadura enfaixada. Sem uniforme Quincy. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Ichigo Kurosaki, de Bleach, intitulada Lua Negra no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Roupa preta alongada e ajustada de Bankai, katana preta mais fina e corrente curta no punho. Manter cabelo laranja. Não adicionar automaticamente máscara Hollow, chifres ou duas espadas. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Bankai Tensa Zangetsu original. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U30 — Espadachim da Geada

| Campo | Definição |
|---|---|
| ID | rukia |
| Personagem de referência | Rukia Kuchiki |
| Anime/franquia | Bleach |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Água; Controle e proteção |
| Versão base | shinigami com Sode no Shirayuki |
| Nome do despertar | Geada Absoluta |
| Natureza do despertar | transformação da obra: Bankai Hakka no Togame |
| Vínculos | B17 — Poderes Compartilhados |

**Preservar na forma base:** Cabelo preto curto com mecha frontal característica, olhos violeta, uniforme preto de shinigami e espada branca com fita na empunhadura. Gelo branco e azul-claro como linguagem.

**Forma despertada:** Preservar rosto e cabelo, agora em apresentação gélida da forma; veste branca longa com mangas e adornos de gelo, lâmina branca e aura fria. Não usar armadura de Noelle ou efeitos de água líquida como assinatura.

**Mudança de gameplay no despertar:** Controle em área vira debuff de velocidade contra bosses imunes; defesa própria temporária evita fragilidade excessiva.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Branco: dano de espada.
- Ativa — Dança da Geada: gelo e lentidão.
- Ultimate — Brancura Absoluta: dano em área.
- Passiva — Frio Contido: resistência a controle e proteção limitada.

**Composição visual:** Espada branca estendida, fita e mangas desenhando arcos de gelo.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Rukia Kuchiki, de Bleach, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Espadachim da Geada; não escrever o nome na imagem. Versão: shinigami com Sode no Shirayuki. Preserve: Cabelo preto curto com mecha frontal característica, olhos violeta, uniforme preto de shinigami e espada branca com fita na empunhadura. Gelo branco e azul-claro como linguagem. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Rukia Kuchiki, de Bleach, intitulada Geada Absoluta no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar rosto e cabelo, agora em apresentação gélida da forma; veste branca longa com mangas e adornos de gelo, lâmina branca e aura fria. Não usar armadura de Noelle ou efeitos de água líquida como assinatura. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Bankai Hakka no Togame. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U31 — Alquimista de Aço

| Campo | Definição |
|---|---|
| ID | edward |
| Personagem de referência | Edward Elric |
| Anime/franquia | Fullmetal Alchemist |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Terra; Utilidade e ruptura |
| Versão base | Brotherhood, casaco vermelho |
| Nome do despertar | Transmutação de Combate |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B18 — Irmãos Elric |

**Preservar na forma base:** Cabelo loiro em trança e mecha erguida, olhos dourados, casaco vermelho, roupa preta, botas, braço direito e perna esquerda de automail. Exibir o braço metálico ao transmutar.

**Forma despertada:** Preservar rosto, trança, casaco e membros corretos de automail. Converter parte do braço em lâmina e acrescentar energia azul de transmutação e pilares de pedra; não criar armadura integral dourada.

**Mudança de gameplay no despertar:** Ativa rompe escudo; ultimate cria proteção para um aliado com terreno transmutado.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Lâmina de Automail: golpe físico.
- Ativa — Ruptura Alquímica: dano e quebra de escudo.
- Ultimate — Transmutação do Terreno: área e proteção.
- Passiva — Troca Equivalente: melhora efeitos após alternar ataque e suporte.

**Composição visual:** Palmas se unindo antes da transmutação, braço metálico e casaco vermelho em destaque.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Edward Elric, de Fullmetal Alchemist, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Alquimista de Aço; não escrever o nome na imagem. Versão: Brotherhood, casaco vermelho. Preserve: Cabelo loiro em trança e mecha erguida, olhos dourados, casaco vermelho, roupa preta, botas, braço direito e perna esquerda de automail. Exibir o braço metálico ao transmutar. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Edward Elric, de Fullmetal Alchemist, intitulada Transmutação de Combate no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar rosto, trança, casaco e membros corretos de automail. Converter parte do braço em lâmina e acrescentar energia azul de transmutação e pilares de pedra; não criar armadura integral dourada. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U32 — Alma de Armadura

| Campo | Definição |
|---|---|
| ID | alphonse |
| Personagem de referência | Alphonse Elric |
| Anime/franquia | Fullmetal Alchemist |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Terra; Tanque e suporte |
| Versão base | armadura vazia de Brotherhood |
| Nome do despertar | Proteção Fraterna |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B18 — Irmãos Elric |

**Preservar na forma base:** Armadura alta de aço cinza, ombros grandes, elmo com chifre e estreita abertura de olhos, detalhe de tecido claro na cintura. Corpo inteiramente de armadura, sem rosto humano dentro.

**Forma despertada:** Mesma armadura, elmo e proporções; círculos e faíscas azuis de alquimia, mãos protegendo o aliado. Não transformar em corpo humano como melhoria de combate.

**Mudança de gameplay no despertar:** Escudo recebe bônus ao lado de Edward; pode absorver parte do dano de um aliado, com limite por rodada.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Punho de Aço: dano físico.
- Ativa — Guarda da Alma: escudo.
- Ultimate — Muralha Fraterna: defesa da equipe.
- Passiva — Corpo Vazio: resistência temática a veneno e sangramento, conforme regras.

**Composição visual:** Armadura ajoelhada protegendo alguém, visor e chifre inteiros no enquadramento.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Alphonse Elric, de Fullmetal Alchemist, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Alma de Armadura; não escrever o nome na imagem. Versão: armadura vazia de Brotherhood. Preserve: Armadura alta de aço cinza, ombros grandes, elmo com chifre e estreita abertura de olhos, detalhe de tecido claro na cintura. Corpo inteiramente de armadura, sem rosto humano dentro. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Alphonse Elric, de Fullmetal Alchemist, intitulada Proteção Fraterna no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesma armadura, elmo e proporções; círculos e faíscas azuis de alquimia, mãos protegendo o aliado. Não transformar em corpo humano como melhoria de combate. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U33 — Dançarina da Borboleta

| Campo | Definição |
|---|---|
| ID | shinobu |
| Personagem de referência | Shinobu Kocho |
| Anime/franquia | Demon Slayer |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Escuridão; Veneno e debuff |
| Versão base | uniforme de Hashira dos Insetos |
| Nome do despertar | Dança dos Insetos |
| Natureza do despertar | aprimoramento criado para o jogo |
| Vínculos | B19 — Aliança dos Pilares |

**Preservar na forma base:** Cabelo preto com pontas roxas preso com adorno de borboleta, olhos violeta, uniforme escuro, haori claro de bordas em padrão de asas e katana fina de estocada. A arma não deve virar katana larga.

**Forma despertada:** Preservar haori, cabelo, adorno e espada; borboletas e rastros violeta acompanham estocadas. Não inventar marca do caçador ou transformação demoníaca.

**Mudança de gameplay no despertar:** Veneno ganha aplicação mais confiável, teto de acúmulos e dano reduzido em bosses resistentes.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Estocada Leve: dano perfurante.
- Ativa — Veneno das Flores: aplica veneno.
- Ultimate — Dança da Borboleta: combo de estocadas.
- Passiva — Conhecimento de Toxinas: aumenta dano contra alvo envenenado.

**Composição visual:** Katana fina em estocada e haori aberto como asas, sem esconder o rosto.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Shinobu Kocho, de Demon Slayer, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Dançarina da Borboleta; não escrever o nome na imagem. Versão: uniforme de Hashira dos Insetos. Preserve: Cabelo preto com pontas roxas preso com adorno de borboleta, olhos violeta, uniforme escuro, haori claro de bordas em padrão de asas e katana fina de estocada. A arma não deve virar katana larga. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Shinobu Kocho, de Demon Slayer, intitulada Dança dos Insetos no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar haori, cabelo, adorno e espada; borboletas e rastros violeta acompanham estocadas. Não inventar marca do caçador ou transformação demoníaca. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: aprimoramento criado para o jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U34 — Pilar do Som

| Campo | Definição |
|---|---|
| ID | tengen |
| Personagem de referência | Tengen Uzui |
| Anime/franquia | Demon Slayer |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Luz; Área e suporte |
| Versão base | Distrito do Entretenimento, antes das lesões permanentes |
| Nome do despertar | Partitura de Batalha |
| Natureza do despertar | estado/técnica da obra, com bônus de jogo |
| Vínculos | B19 — Aliança dos Pilares |

**Preservar na forma base:** Cabelo branco-prateado preso, faixa de cabeça com joias e pingentes, maquiagem vermelha ao redor do olho, uniforme escuro sem mangas e duas lâminas grandes ligadas por corrente. Nesta versão possui ambos os braços e olhos.

**Forma despertada:** Mesmos membros, uniforme e lâminas; corrente em arco, explosões pontuais e marcas de ritmo como efeitos. Não criar transformação com braço restaurado em uma versão posterior.

**Mudança de gameplay no despertar:** Após observar algumas rodadas, melhora precisão e reduz dano de ataques já observados, com limites.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Corte Duplo: duas lâminas.
- Ativa — Ritmo Explosivo: dano em área.
- Ultimate — Partitura Final: sequência coordenada.
- Passiva — Leitura Musical: bônus após preparação.

**Composição visual:** Duas lâminas afastadas com a corrente visível e joias na faixa legíveis.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Tengen Uzui, de Demon Slayer, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Pilar do Som; não escrever o nome na imagem. Versão: Distrito do Entretenimento, antes das lesões permanentes. Preserve: Cabelo branco-prateado preso, faixa de cabeça com joias e pingentes, maquiagem vermelha ao redor do olho, uniforme escuro sem mangas e duas lâminas grandes ligadas por corrente. Nesta versão possui ambos os braços e olhos. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Tengen Uzui, de Demon Slayer, intitulada Partitura de Batalha no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Mesmos membros, uniforme e lâminas; corrente em arco, explosões pontuais e marcas de ritmo como efeitos. Não criar transformação com braço restaurado em uma versão posterior. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado/técnica da obra, com bônus de jogo. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U35 — Curandeira Celeste

| Campo | Definição |
|---|---|
| ID | wendy |
| Personagem de referência | Wendy Marvell |
| Anime/franquia | Fairy Tail |
| Raridade base | 4 estrelas |
| Tipo elemental e papel | Água; Cura e buffs |
| Versão base | vestido de combate azul e claro, cabelo azul em caudas |
| Nome do despertar | Força do Céu |
| Natureza do despertar | transformação da obra: Dragon Force |
| Vínculos | B20 — Laço dos Dragon Slayers |

**Preservar na forma base:** Cabelo azul longo em duas caudas laterais, olhos castanhos e vestido de combate azul e claro com botas da versão escolhida. Magia de ar em torno das mãos, aparência juvenil não sexualizada e sem cajado obrigatório.

**Forma despertada:** Cabelo muda para rosa na forma escolhida, preservando traços do rosto e figurino; energia de vento e traços dracônicos sutis conforme referência. Essa mudança de cabelo é específica do despertar, não uma troca arbitrária.

**Mudança de gameplay no despertar:** Cura acrescenta limpeza limitada e buffs de ATK/DEF recebem maior duração; continuar com papel de suporte.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Sopro Celeste: dano leve de vento.
- Ativa — Cura dos Céus: recupera HP.
- Ultimate — Encanto Celestial: fortalece a equipe.
- Passiva — Apoio do Vento: melhora aliados curados, com limite.

**Composição visual:** Mãos abertas sustentando um círculo de vento, caudas de cabelo bem separadas.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Wendy Marvell, de Fairy Tail, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Curandeira Celeste; não escrever o nome na imagem. Versão: vestido de combate azul e claro, cabelo azul em caudas. Preserve: Cabelo azul longo em duas caudas laterais, olhos castanhos e vestido de combate azul e claro com botas da versão escolhida. Magia de ar em torno das mãos, aparência juvenil não sexualizada e sem cajado obrigatório. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Wendy Marvell, de Fairy Tail, intitulada Força do Céu no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Cabelo muda para rosa na forma escolhida, preservando traços do rosto e figurino; energia de vento e traços dracônicos sutis conforme referência. Essa mudança de cabelo é específica do despertar, não uma troca arbitrária. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: transformação da obra: Dragon Force. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.


#### U36 — Matador de Dragões de Fogo

| Campo | Definição |
|---|---|
| ID | natsu |
| Personagem de referência | Natsu Dragneel |
| Anime/franquia | Fairy Tail |
| Raridade base | 5 estrelas |
| Tipo elemental e papel | Fogo; DPS e queimadura |
| Versão base | visual clássico de colete escuro e cachecol branco |
| Nome do despertar | Fúria do Dragão |
| Natureza do despertar | estado da obra: Dragon Force, versão visual a confirmar por referência |
| Vínculos | B20 — Laço dos Dragon Slayers |

**Preservar na forma base:** Cabelo rosa espetado, cachecol branco quadriculado, colete escuro com detalhes dourados, calça clara, sandálias e símbolo da guilda no ombro. Punhos de fogo e identidade de lutador desarmado.

**Forma despertada:** Preservar cabelo rosa, cachecol e roupa da versão escolhida; acrescentar aura de fogo intensa e detalhes dracônicos de uma única referência de Dragon Force. Não misturar com modo relâmpago-fogo ou outra fase.

**Mudança de gameplay no despertar:** Queimadura pode se espalhar para um alvo adicional com teto; ultimate ganha dano contra alvo já queimando.

**Habilidades propostas, com números definidos no balanceamento:**

- Básico — Punho Flamejante: ataque de fogo.
- Ativa — Garra do Dragão: múltiplos golpes.
- Ultimate — Rugido do Dragão de Fogo: ataque em linha.
- Passiva — Fogo Interior: melhora ataque após aplicar queimadura.

**Composição visual:** Punho em chamas avançando e cachecol branco flutuando atrás.

**Prompt individual da splash base:**

> Crie uma ilustração nova de Natsu Dragneel, de Fairy Tail, para a splash de um RPG de equipe em pixel art. Nome exibido no jogo: Matador de Dragões de Fogo; não escrever o nome na imagem. Versão: visual clássico de colete escuro e cachecol branco. Preserve: Cabelo rosa espetado, cachecol branco quadriculado, colete escuro com detalhes dourados, calça clara, sandálias e símbolo da guilda no ombro. Punhos de fogo e identidade de lutador desarmado. Composição vertical 2:3, corpo inteiro, pose de ação coerente com as habilidades, silhueta legível e acabamento em pixel art detalhada consistente com a coleção. Sem letras, moldura ou marca-d'água. Preserve o figurino desta versão; simplifique somente detalhes pequenos para leitura.

**Prompt individual da splash despertada:**

> Crie a splash despertada de Natsu Dragneel, de Fairy Tail, intitulada Fúria do Dragão no catálogo. Use a arte base aprovada como referência quando ela estiver disponível. Aplique estas alterações específicas: Preservar cabelo rosa, cachecol e roupa da versão escolhida; acrescentar aura de fogo intensa e detalhes dracônicos de uma única referência de Dragon Force. Não misturar com modo relâmpago-fogo ou outra fase. Preserve todos os demais sinais de identidade da ficha base. Tipo de despertar: estado da obra: Dragon Force, versão visual a confirmar por referência. Composição vertical 2:3, corpo inteiro, pose nova e maior intensidade visual com leitura clara. Mesmo estilo de pixel art da coleção. Sem texto, moldura ou marca-d'água.

**Aplicação no sprite:** usar os mesmos sinais da base e do despertar descritos nesta ficha, em dois conjuntos de animação. A arma e o efeito característico devem permanecer legíveis; partes complexas podem ficar em camada de VFX, sem alterar a identidade.

### Receita de sprite para cada ficha

Para cada uma das 36 fichas, gerar um prompt separado preenchendo os campos da unidade; não enviar o modelo com campos vazios para o gerador:

> Sprite de batalha de [referenceCharacter], de [referenceFranchise], versão [referenceVersion], para RPG em pixel art. Preservar integralmente os sinais de identidade da ficha: [visualAnchors + costumeDescription + weapon]. Corpo inteiro em quadros de 96×96, vista lateral de três quartos, voltado à direita, pivot fixo nos pés e fundo transparente. Produzir a animação [nome] com [quantidade] quadros em ordem; mesma escala, roupa, rosto e arma em todos os quadros. Sem texto, moldura, sombras de chão incorporadas ou elementos cortados. Se a arma não couber, aumentar a área do quadro e padronizar o atlas, sem encolher só esse personagem a ponto de perder legibilidade.

Para o despertar, substituir somente as características expressamente descritas em awakeningVisual. Criar e conferir uma pose de cada unidade antes de gerar animações completas. Uma única imagem gerada com vários quadros não prova consistência: conferir contagem, ordem e identidade de todos os quadros.

### Aceitação de arte do catálogo

Antes de aprovar cada unidade, conferir a versão, identidade em miniatura, roupa, rosto, cabelo, arma, assimetrias, pose e fidelidade entre splash/retrato/sprite. Verificar as mudanças permitidas do despertar e manter aparência base nos demais detalhes. Marcar como pendente qualquer asset que não atenda à ficha.

Noelle despertada exige armadura e lança de água; Asta exige espada preta e identidade dos Touros Negros; Shanks exige ausência do braço esquerdo; Lancer exige sua lança vermelha; Garou exige postura marcial e nunca cabaça de areia. Para todos os demais, aplicar o mesmo rigor aos sinais registrados.

### Referências oficiais para conferência

Consultadas como apoio de identificação e contexto em 13/12/2026; o desenho final de cada versão ainda precisa de conferência visual. Fontes de personagens não concedem licença de reutilização de suas imagens.

- [Black Clover: Noelle e Touros Negros](https://bclover.jp/character/noelle.php)
- [Black Clover: referência oficial de Valkyrie Dress](https://bclover.jp/news/detail.php?id=1136529)
- [Naruto: páginas e materiais de personagens](https://naruto-official.com/en/anime/naruto1?nolangsuggestion=1)
- [One Punch Man: visuais oficiais de corpo inteiro](https://onepunchman-anime.net/news/archives/6279)
- [Dragon Ball: Super Saiyajin Goku e Vegeta](https://en.dragon-ball-official.com/news/01_1400.html)
- [Solo Leveling: episódio e contexto de Igris](https://sololeveling-anime.net/story/1st.html)
- [Hunter x Hunter: Gon](https://www.ntv.co.jp/hunterhunter/character/gon.html)
- [Hunter x Hunter: Killua](https://www.ntv.co.jp/hunterhunter/character/kirua.html)
- [Hunter x Hunter: Kurapika](https://www.ntv.co.jp/hunterhunter/character/kurapika.html)
- [One Piece: Shanks e a promessa a Luffy](https://one-piece.com/character/Shanks/index.html)
- [My Hero Academia: personagens](https://heroaca.com/character/chara_group01/)
- [Fate/stay night: Saber e Lancer](https://www.fatestaynightusa.com/ubw/chara/)
- [KonoSuba: Kazuma e Aqua](https://konosuba.com/3rd/character/)
- [Shield Hero: história e personagens](https://shieldhero-anime.jp/en/1st/)
- [Bleach: personagens](https://bleach-anime.com/en/character/)
- [Fullmetal Alchemist: Edward e Alphonse](https://www.hagaren.jp/character/)
- [Demon Slayer: Hashira](https://demonslayer-anime.com/hta/character/)
- [Fairy Tail: Wendy](https://www.fairytail100yq.com/character/wendy-marvell.html)

## 4. Motor de combate

Equipe inicial de quatro heróis e um pet de suporte. Defina slots frontais e traseiros, com regras de alvo configuráveis. Pet não ocupa slot de herói e não executa um quinto turno comum.

Atributos: HP, ATK, DEF, SPD, crítico, dano crítico, precisão e resistência de efeitos. Defina fórmulas documentadas, limites e ordem de aplicação.

### Cinco tipos e vantagens elementais

Usar exclusivamente Água, Fogo, Terra, Luz e Escuridão para heróis, bosses e inimigos comuns. Ciclo: **Água vence Fogo; Fogo vence Terra; Terra vence Água**. Luz e Escuridão causam dano aumentado uma contra a outra, sem vantagem especial sobre os três primeiros tipos.

Matriz inicial obrigatória, configurável para balanceamento: linha = atacante; coluna = defensor. Vantagem causa **1,25× de dano (+25%)**; todos os demais confrontos causam 1×. Nesta versão não há penalidade adicional por desvantagem.

| Atacante / defensor | Água | Fogo | Terra | Luz | Escuridão |
|---|---|---|---|---|---|
| Água | 1× | 1,25× | 1× | 1× | 1× |
| Fogo | 1× | 1× | 1,25× | 1× | 1× |
| Terra | 1,25× | 1× | 1× | 1× | 1× |
| Luz | 1× | 1× | 1× | 1× | 1,25× |
| Escuridão | 1× | 1× | 1× | 1,25× | 1× |

Exemplo verificável: um ataque que causaria 1.000 antes da afinidade causa 1.250 de Água contra boss de Fogo e continua em 1.000 de Fogo contra Água, mantidos os demais fatores. Bosses também recebem um tipo explícito e aplicam a mesma matriz ao atacar; raridade não altera a afinidade. O Guardião do Abismo da demonstração é Terra.

O servidor aplica o multiplicador uma única vez por evento de dano, depois de defesa, crítico e demais bônus, antes do arredondamento final e da absorção por escudos. Dano periódico usa o tipo registrado no efeito; invocações auxiliares herdam o tipo do invocador. Cura, concessão de escudo e chance de controle não recebem +25%. O despertar mantém o tipo; habilidades de fogo, vento ou eletricidade descritas nas fichas não criam um segundo tipo de dano oculto.

Implementar ElementConfig com os cinco IDs, rótulos, ícones, cores e a matriz completa, além de um único resolvedor usado no combate e na prévia da interface. Água: gota azul; Fogo: chama vermelha/laranja; Terra: rocha marrom/ocre; Luz: estrela dourada; Escuridão: lua violeta. Não depender somente de cor. Todo inimigo e unidade tem tipo válido; dados ausentes são erro de validação, não um sexto elemento.

Mostrar tipo no catálogo, inventário, formação, invocação, leilão e trade; tipo do boss antes de entrar e junto à barra de HP. Na formação e seleção de alvo, indicar VANTAGEM +25% quando aplicável. O jogador deve poder comparar uma equipe elemental com outra baseada em raridade e vínculos.

### Turnos, efeitos e simulação

Turnos ordenados por SPD, com desempate determinístico. Cada unidade tem ataque básico, habilidade ativa e ultimate; passivas quando fizer sentido. Usar energia para ultimates e recargas medidas em turnos. Duração de efeitos segue turnos ou ações claramente definidos, nunca o tempo de animação.

Efeitos iniciais: escudo, cura, queimadura, veneno, atordoamento, redução de defesa, aumento de ataque e dissipação. Defina empilhamento, imunidades de boss e expiração.

Modo manual: escolher habilidade e alvo. Automático: política simples e configurável, como curar aliado ferido, usar habilidade útil e evitar desperdiçar ultimate em alvo quase morto. As decisões automáticas são feitas ou validadas pelo servidor.

Simulação autoritativa no servidor; cliente anima eventos numerados. Nunca aceitar dano, vitória, gemas, drops ou resultados de invocação calculados pelo cliente. RNG controlado no servidor. Seed injetável apenas nos testes.

Velocidades 1× e 2× gratuitas; 3× via gamepass. A velocidade acelera a cadência dos turnos/animações, sem multiplicar dano, recompensa por vitória ou duração em turnos. Use um agendador com limites, não multiplique todo Heartbeat sem controle. Em co-op, adote velocidade comum da partida; não permita relógios individuais incompatíveis. Defina os critérios de uso de 3× em co-op antes de ativá-lo. Eventos mundiais mantêm duração em tempo real.

## 5. Vínculos de equipe: requisito central

Vínculos são definidos por IDs de unidade, com nome, descrição, condições, beneficiários, efeitos, referenceFranchise e narrativeConnection. Só ativam com duas unidades distintas equipadas; uma cópia repetida ou uma invocação auxiliar temporária não conta. Despertar mantém o ID da unidade e seus vínculos.

Regra obrigatória: participantes da mesma franquia, com conexão identificável na história. Priorizar parentesco, amizade, parceria, rivalidade, mestre e discípulo ou confronto relevante. Um vínculo de organização deve ser identificado como tal. Não inventar intimidade ou relação canônica para justificar um bônus.

Os bônus abaixo são sugestões de protótipo; simular antes de fixar. Percentuais de ATK, dano, defesa e cura são relativos; efeitos explicitamente em pontos percentuais são aditivos e respeitam o teto do sistema. Energia usa escala definida no motor; expressões como pequena quantidade devem virar números de configuração documentados antes do teste.

| ID | Dupla de referências | Anime/franquia | Nome do vínculo | Conexão na história | Bônus proposto |
|---|---|---|---|---|---|
| B01 | Asta + Noelle Silva | Black Clover | Coragem dos Touros Negros | Companheiros dos Touros Negros, que lutam e crescem juntos. | Asta: +12% de dano contra alvo com escudo. Noelle: +12% de potência de escudos. Ao usar ultimate, Noelle concede escudo adicional a Asta, uma vez a cada três rodadas. |
| B02 | Naruto Uzumaki + Sasuke Uchiha | Naruto | Laço de Rivais | Companheiros do Time 7 e rivais. | Ambos recebem +12% ATK e +8% SPD. |
| B03 | Sasuke Uchiha + Itachi Uchiha | Naruto | Irmãos Uchiha | Irmãos com conflito central na história. | Sasuke recebe +10% de dano; ambos recebem +8 pontos percentuais de resistência a efeitos, respeitando o teto. |
| B04 | Gaara + Temari | Naruto | Irmãos da Areia | Irmãos de Sunagakure. | Gaara recebe +12% de potência de escudos; Temari recebe +10% de dano contra inimigo com velocidade reduzida. |
| B05 | Rock Lee + Naruto Uzumaki | Naruto | Esforço da Folha | Amigos e aliados de Konoha, com perseverança como tema em comum. | Lee recebe +10% SPD; Naruto recebe +8% HP. Não descrever Lee como integrante do Time 7. |
| B06 | Garou + Saitama | One Punch Man | Limites Superados | Confronto entre Garou e Saitama em One Punch Man. | Garou recebe +25% ATK e +15% de dano das habilidades. Saitama ocupa um slot normal e não precisa ser mítico para ativar. Comparar a composição a uma alternativa com quatro unidades distintas dos tiers mais altos disponíveis. |
| B07 | Son Goku + Vegeta | Dragon Ball | Orgulho dos Saiyajins | Rivais e aliados recorrentes. | Ambos recebem +10% ATK; cada um recupera pequena quantidade de energia ao outro usar ultimate, uma vez por rodada. |
| B08 | Sung Jin-Woo + Igris | Solo Leveling | Soberano e Cavaleiro | Igris torna-se um soldado de sombra leal sob comando de Jin-Woo. | Jin-Woo recebe +15% de dano das invocações; Igris recebe +15% de potência da proteção. Auxiliares temporários não contam como a unidade Igris equipada. |
| B09 | Gon Freecss + Killua Zoldyck | Hunter x Hunter | Amizade de Caçadores | Amigos que fazem parte da jornada um do outro. | Gon recebe +18% de dano na ultimate; Killua recebe +10% SPD. No primeiro controle sofrido por Gon, Killua ganha energia uma vez por luta. |
| B10 | Gon Freecss + Kurapika | Hunter x Hunter | Companheiros do Exame | Amigos que se conhecem no Exame Hunter. | Gon recebe +8% HP; Kurapika recebe +10% de potência de efeitos de suporte. Bônus menores que a dupla principal Gon/Killua. |
| B11 | Monkey D. Luffy + Shanks | One Piece | Promessa do Chapéu | Shanks inspira Luffy e lhe confia o chapéu de palha. | Shanks recebe +15% de dano no primeiro uso de ultimate; Luffy recebe +10% HP. Sem inventar que Luffy integra a tripulação do Ruivo. |
| B12 | Monkey D. Luffy + Usopp | One Piece | Capitão e Atirador | Companheiros da tripulação dos Chapéus de Palha. | Luffy recebe +12% de dano em inimigos marcados por Usopp; Usopp recebe +10 pontos percentuais de precisão, respeitando o teto. |
| B13 | Izuku Midoriya / Deku + Katsuki Bakugo | My Hero Academia | Rivais da U.A. | Colegas de infância e rivais com relação complexa. | Deku recebe +15% de dano da habilidade preparada; Bakugo recebe +10% de dano em área. |
| B14 | Cú Chulainn / Lancer + Artoria Pendragon / Saber | Fate/stay night | Lança e Espada | Servants que se enfrentam em Fate/stay night. | Lancer recebe +12% de dano contra defesa alta; Saber recebe +10% de potência do escudo próprio. Relação de confronto, sem inventar parceria canônica. |
| B15 | Kazuma Satou + Aqua | KonoSuba | Destino Compartilhado | Aqua acompanha Kazuma ao mundo de aventura e integra sua equipe. | Kazuma recebe +12% de eficiência de energia; Aqua recebe +12% de cura. O bônus de sorte de combate não altera chances de invocação. |
| B16 | Naofumi Iwatani + Raphtalia | The Rising of the Shield Hero | Escudo e Espada | Parceiros de jornada com confiança construída na história. | Raphtalia recebe +15% de dano após Naofumi proteger alguém; Naofumi recebe +10% de potência de escudos. |
| B17 | Ichigo Kurosaki + Rukia Kuchiki | Bleach | Poderes Compartilhados | O encontro com Rukia leva Ichigo a tornar-se shinigami substituto. | Ichigo recebe +12% de dano contra alvo com lentidão; Rukia recebe +10% de potência de efeitos defensivos. |
| B18 | Edward Elric + Alphonse Elric | Fullmetal Alchemist | Irmãos Elric | Irmãos que buscam recuperar seus corpos. | Edward recebe +12% de dano contra escudos; Alphonse recebe +12% DEF. Transmutação de Edward pode reforçar escudo já existente, uma vez por rodada. |
| B19 | Shinobu Kocho + Tengen Uzui | Demon Slayer | Aliança dos Pilares | Ambos pertencem aos Hashira do Esquadrão de Caçadores; vínculo de organização. | Ambos recebem +8% SPD. Não afirmar parentesco, romance ou parceria íntima que o catálogo não demonstra. |
| B20 | Wendy Marvell + Natsu Dragneel | Fairy Tail | Laço dos Dragon Slayers | Companheiros da Fairy Tail e Dragon Slayers. | Natsu recebe +15% ATK por um turno após ser curado por Wendy; Wendy recebe +12% de potência de buffs. |

Cada unidade deve registrar os IDs de seus vínculos. Ativação usa IDs, sem comparação por apelido exibido. A tabela tem 20 vínculos e cobre as 36 unidades. Asta e Noelle permanecem cinco estrelas; Garou permanece mítico e Saitama cinco estrelas.

Objetivo central: em alguns modos, Garou mítico + Saitama cinco estrelas deve superar Garou + outro mítico. Testar também Jin-Woo secreto/Igris, Gon mítico/Killua, Shanks secreto/Luffy e Goku divino/Vegeta. Em outros cenários, uma equipe de tiers altos ou uma composição elemental precisa ser melhor. O lançamento tem apenas dois IDs míticos, dois secretos e um divino; não exigir quatro míticos distintos para validar o elenco inicial. Evitar uma dupla obrigatória em todo conteúdo.

Regras de acúmulo: mesma fonte ativa uma vez; buffs de ATK relativos somam na categoria de vínculos antes de combinar com outras categorias conforme a fórmula documentada. Propor teto inicial de +40% ATK obtido de vínculos e limite equivalente para SPD/defesa, sujeito à simulação. Efeitos multiplicativos de dano não podem formar uma cadeia sem teto ou ordem definida. Sinergias não se reativam infinitamente umas às outras.

A tela de formação mostra vínculos ativos e possíveis, os heróis que faltam, os beneficiários e os atributos alterados. Exibir vínculo não equivale a recomendar a composição automaticamente.

Simular equipes com níveis, despertar e equipamentos comparáveis; considerar o custo de ocupar o slot com uma unidade inferior, número de turnos, sobrevivência e elemento do boss. Registrar múltiplas seeds, dano em janela fixa e taxa de vitória. Uma formação com os tiers mais altos disponíveis deve ser uma opção válida, sem invalidar personagens de tiers menores que ofereçam utilidade. Não usar cópias do mesmo unitId na equipe para fabricar um teste de quatro míticos no lançamento.

## 6. Progressão, inventário e despertar

Raridade base, nível, despertar e aprimoramento por cópias (+0 a +5) são eixos separados. Uma unidade cinco estrelas despertada continua cinco estrelas; um Secreto +5 continua Secreto. Aprimorar não muda o tipo, o unitId, os vínculos ou a forma visual de despertar.

Níveis, XP, equipamentos e despertar alteram atributos e/ou habilidades. Primeiro despertar: exige nível, materiais e moeda definidos em configuração; muda splash/sprite/efeito e melhora pelo menos uma habilidade. Evitar exigir múltiplos míticos duplicados para o primeiro ciclo de progressão.

### Aprimoramento por repetidos: +0 a +5

Implementar consumo direto de cópias do mesmo unitId para fortalecer a instância escolhida. A regra inicial é **uma cópia base por etapa**: +0 → +1 → +2 → +3 → +4 → +5. Cada etapa consome uma instância extra +0, de qualquer nível/despertar, com aviso se ela tiver investimento; nunca converter repetidos automaticamente em fragmentos. Para um +5 são necessárias seis cópias no total: a principal e cinco consumidas. É uma escolha de protótipo explícita e configurável, sem custos ocultos de gemas ou materiais nesta versão.

| Aprimoramento | Cópias extras consumidas no total | Multiplicador de ATK, HP e DEF da unidade |
|---|---|---|
| +0 | 0 | 1× |
| +1 | 1 | 1,10× |
| +2 | 2 | 1,20× |
| +3 | 3 | 1,30× |
| +4 | 4 | 1,40× |
| +5 | 5 | 1,50× |

Valores iniciais para simular: bônus linear de +10% por etapa, aplicado aos atributos da unidade calculados por nível/despertar antes dos equipamentos e buffs. Não aumentar SPD, chances de drop, sorte ou pity por essa regra. Não multiplicar em cadeia 1,10 cinco vezes.

Aplica-se a todos os tiers, inclusive Mítico, Secreto e Divino. +5 é o limite; as próximas cópias permanecem no inventário para negociação elegível, coleção ou outros usos futuros explícitos. Cópias +1 a +5 não podem ser usadas como material nesta versão, evitando desperdiçar cópias já incorporadas. Não conceder fragmentos ou recompensas novamente pelo consumo.

Cada cópia tem instanceId próprio. A instância principal preserva instanceId, XP, nível e despertar; os materiais são removidos permanentemente. Bloquear materiais favoritos, equipados, em expedição, anunciados, em escrow ou em outra transação. A principal pode estar equipada, com efeito a partir do próximo encontro; bloquear sua alteração durante trade, leilão ou expedição. Equipamentos dos materiais devem ser devolvidos com capacidade validada antes do consumo; se não couberem, abortar sem gasto. Nunca permitir usar a própria instância como material nem a mesma cópia duas vezes.

Na tela, selecionar a principal e os materiais explicitamente, mostrar +atual → +próximo, atributos antes/depois, instâncias consumidas e aviso sobre nível/despertar dos materiais. Mostrar o sufixo +N separado de estrelas, raridade e selo de despertar. O servidor revalida propriedade, unitId, estado e limite, e confirma consumo e melhoria em uma operação idempotente do perfil. Chamadas concorrentes, repetidas e reconexões não duplicam consumo nem evolução.

Inventário com filtros e ordenação por tipo, raridade, +N, nível, vínculo e elegibilidade de mercado. Diferenciar claramente GUARDAR, APRIMORAR e NEGOCIAR; não sacrificar uma unidade ao apenas abrir a prévia.

Equipamento inicial: arma, armadura e acessório. Recursos, fórmulas e custos em tabelas, sem espalhar números pelos scripts.

## 7. Invocações e economia

Três opções solicitadas:
- Normal: 100 gemas; fator de peso raro 1.
- Ouro: 1.500 gemas; fator de peso raro 15.
- Diamante: 7.500 gemas; fator de peso raro 75.

Defina “sorte” com honestidade matemática. Não multiplique todas as probabilidades pelo mesmo fator e não prometa 75× a probabilidade final quando houver normalização.

Sugestão de protótipo, total base 100: pesos por raridade 3 estrelas=70, 4 estrelas=25, 5 estrelas=4,5, Mítico=0,45, Secreto=0,045 e Divino=0,005. No pool inicial, dividir uniformemente o peso de cada tier entre seus IDs disponíveis: 6, 10, 15, 2, 2 e 1, respectivamente. Assim, no Normal sem pity/boosts, cada Secreto tem 0,0225% e o Divino 0,005%; recalcular sempre que um banner tiver outro pool. Ouro e Diamante multiplicam apenas os pesos de 5 estrelas, Mítico, Secreto e Divino pelo fator correspondente; depois normalize todos os pesos:
probabilidade(r) = pesoAjustado(r) / somaDosPesosAjustados.
Isso é “multiplicador de peso raro”, não “probabilidade final multiplicada”. Calcule e mostre as probabilidades efetivas, incluindo a chance de cada unidade, antes da compra. Se a regra econômica não sustentar o conceito, proponha ajustes documentados e preserve os preços solicitados no primeiro protótipo.

Faça simulação de custo esperado por tier e por unidade específica, número de pulls por sessão, eficiência por gema e esforço para obter a primeira cópia e alcançar +5, incluindo pity e fontes gratuitas. Esses pesos são ponto de partida para teste, não aprovação de um grind inviável; ajustar e registrar antes de publicar. Custar 15× não significa entregar 15 unidades. Diferencie claramente pull de pacote de pulls.

Pity configurável, com contador e regra visíveis, persistência e reset documentados. Se garantias ou boosts mudarem probabilidades, a interface precisa refletir o estado real. Sem compra silenciosa quando acabar a moeda. Autorrepetição só com ativação explícita e opção de parar.

Ganhos de gemas por história, infinito, eventos, guilda e conquistas; evitar fontes ilimitadas triviais. Todas as concessões têm origem e identificador para impedir recebimento repetido.

Como gemas, ovos ou boosts podem ser vendidos por Robux, implemente as regras atuais de itens aleatórios pagos, probabilidades numéricas e PolicyService. Bloqueie caminhos pagos restritos no servidor, incluindo caminhos indiretos. Não presuma que converter Robux em gema ou ticket muda a classificação. Em falha de consulta, suspenda apenas o caminho pago afetado e preserve formas gratuitas permitidas.


### 7.1. Mercado entre jogadores: obrigatório para o lançamento

Implementar **trade direto, leilão em gemas e vouchers negociáveis de benefícios de passes**. Eles integram a progressão por cópias, e não são extras excluídos do escopo. Fazer a base de combate primeiro, mas não declarar o lançamento completo sem mercado funcional e testado.

O mercado oficial usa exclusivamente itens elegíveis e moeda interna. Não criar cotação em reais, saque, promessa de lucro, pagamento externo ou entrega por mensagem. Objetivo: uma sobra negociável pode financiar outra unidade, cópias até +5 ou um voucher. A existência de preços não garante valorização ou comprador.

### 7.2. Trade direto

- Troca de itens entre dois jogadores no mesmo servidor, sem taxa de gemas e sem exigir passe básico. Na primeira versão, não transferir gemas diretamente pelo trade; vendas por gemas usam o leilão.
- Permitir cópias de heróis Míticos, Secretos e Divinos, pets, equipamentos e consumíveis explicitamente marcados como negociáveis, além de vouchers ainda não resgatados e permitidos para ambos os jogadores. Outros tiers de herói ficam fora da negociação inicial por configuração visível.
- Heróis podem ser negociados em +0 a +5 e com despertar já feito; transferir a instância inteira preservando nível, +N, despertar e origem, sem gerar cópia. Não devolver os materiais consumidos no +N. A procedência e as restrições também acompanham o item.
- Bloquear itens favoritos, equipados, enviados a expedição, em uso, anunciados ou reservados por outra transação. Desequipar/desbloquear explicitamente antes de negociar. Alterar estado, consumir ou evoluir não pode contornar a reserva.
- Tela com as duas ofertas, atributos, tipo, raridade, +N, despertar e quantidade. Exigir revisão e confirmação final dos dois jogadores; qualquer alteração invalida ambas as confirmações e reinicia a revisão.
- Ofertas e confirmações usam sessionId, offerRevision, prazo do servidor e transactionId. Validação final compara a revisão e a propriedade atuais. Proibir trade consigo mesmo, IDs forjados e saldo/quantidades inválidas.
- Reserva e commit recuperáveis, resultado entregue uma única vez. Desconexão antes do commit cancela e libera reservas; depois de iniciado o commit, reconciliar pelo registro durável. Falha não pode entregar só um lado, perder itens nem permitir reutilizar o mesmo item.
- Opções para desligar pedidos, cancelar e bloquear solicitações repetidas, com limites de frequência. Não usar promessa de “presente depois” como mecanismo de troca.

### 7.3. Leilão, taxa e entrega

Leilão global entre servidores, com busca/filtros por personagem/item, tipo, raridade, +N, despertar e preço. As mesmas regras de propriedade, procedência e elegibilidade do trade se aplicam. Listagens mostram a instância exata; não agrupar um +0 e um +5 como se fossem iguais.

- Configuração inicial: desbloqueio no nível de conta 25, um anúncio ativo e dez lances ativos por jogador; duração de 30 minutos; sem taxa de anúncio nesta versão. São decisões do nosso protótipo, não regras copiadas do jogo de referência.
- O vendedor define lance inicial e, opcionalmente, compra imediata com valor igual ou maior. Preços são inteiros positivos em gemas, dentro dos limites de configuração. Um lance novo deve superar o atual por ao menos max(1, ceil(lanceAtual × 0,10)); sem lances, aceitar o mínimo inicial.
- Reservar o item fora do inventário utilizável enquanto anunciado e reservar as gemas do lance líder. Ao ser superado, liberar/devolver a reserva uma única vez. Aumentar o próprio lance reserva apenas a diferença. Cancelar anúncio somente sem lances; sem venda, devolver o item sem taxa.
- Lance nos últimos 15 segundos estende o encerramento para pelo menos 15 segundos após esse lance. Usar tempo do servidor. Vendedor não pode dar lance na própria oferta.
- **Taxa de venda de 10%**, aplicada a toda venda concluída de item elegível, incluindo Mítico, Secreto e Divino. Comprador paga o valor total; vendedor recebe 90% sujeito ao arredondamento. Não cobrar novamente na entrega ou no resgate.
- Para valores inteiros, taxa = floor(preço × 0,10); líquido = preço − taxa. Exemplo: preço 1.000.000 → taxa 100.000 → vendedor 900.000. Em 101 gemas, taxa 10 e líquido 91. Mostrar a prévia exata antes de confirmar o anúncio.
- A taxa é destruída na economia de gemas, registrada para auditoria; não é Robux nem receita financeira recebida pelo desenvolvedor. Consumo de cópias retira unidades; a taxa retira moeda. Medir ambos separadamente.
- Expiração, lance e compra imediata competem por um único resultado com controle de revisão. Apenas um comprador vence. Usar caixa de entregas persistente para item comprado, receita líquida, reembolsos e devoluções, funcionando offline e com resgate idempotente. Compra imediata do líder usa sua reserva sem debitar o total duas vezes.
- Histórico de vendas concluídas e preço líquido para o próprio jogador. Não apresentar anúncio ainda aberto como venda realizada nem fabricar preços ou volume. Indicar indisponibilidade temporária em vez de exibir um mercado simulado como real.

Documentar e implementar escrow (custódia de itens/moeda), diário de transações e recuperação. Não presumir transação atômica entre perfis/DataStore keys diferentes: definir estados duráveis, execução idempotente, bloqueios com expiração/recuperação e compensação para operações interrompidas. Não liberar recursos de um commit pendente só porque um timeout ocorreu. Índices de busca e notificações não substituem o registro autoritativo. Antes do lançamento, provar com falhas injetadas que itens e gemas não são criados nem perdidos; a única destruição de gemas é a taxa explicitamente registrada.

### 7.4. Atualizações e novos personagens de topo

Lançamento: exatamente dois Secretos (Jin-Woo e Shanks) e um Divino (Goku), conforme o catálogo. Cada atualização de conteúdo acrescenta **um novo Secreto OU um novo Divino**, não ambos obrigatoriamente. Hotfixes e correções técnicas não exigem um personagem.

O novo destaque deve ser o **mais forte em potencial ofensivo no benchmark principal da atualização**, comparando unidades com o mesmo nível, +N, despertar e equipamento equivalente. Alvo de protótipo: cerca de +5% sobre o líder anterior no cenário neutro documentado; registrar qual métrica sustenta a afirmação (dano em janela fixa, sobrevivência e composição). Um novo Secreto pode superar um Divino anterior nesse cenário; tier também representa raridade e apresentação, não vitória garantida em todo confronto.

Afinidade elemental, vínculos, utilidade e investimento continuam relevantes: a novidade +0 não deve apagar automaticamente unidades anteriores +5, nem ser a melhor escolha contra todos os elementos. Validar a diferença usando o bônus de +50% de atributos em +5 e a matriz elemental. Não aumentar o teto por um multiplicador cumulativo escondido nem enfraquecer unidades antigas apenas para anunciar o novo líder.

Cada atualização declara em configuração: releaseVersion, nova unidade, tier, tipo, papel, habilidades, arte base/despertada, vínculo, fontes de obtenção, probabilidades/pity reais e boss/encontro de destaque. Pode combinar o lançamento de Água com boss de Fogo, por exemplo, mas manter alternativas viáveis com personagens anteriores. Rotação de conteúdo deve valorizar os cinco tipos, sem remover o uso dos demais.

Garantir que a nova unidade seja obtida jogando por caminho documentado, além de eventuais caminhos pagos elegíveis; dados e chances precisam existir antes de aparecer na loja/banner. Não inventar contagem regressiva ou exclusividade. Não remover as unidades antigas do pool ou do mercado silenciosamente. Se um banner mudar de pool, explicar a regra e recalcular as chances de cada ID.

Simular oferta, consumo de cópias até +5, geração/destruição de gemas, tempo até a primeira unidade de topo, acessibilidade do novo conteúdo e preços realizados. Aumentos de preço não são requisito de sucesso. Registrar o custo de manter novas unidades competitivas sem tornar a progressão anterior descartável.

## 8. Pets e raposas de uma a dez caudas

Pets são uma coleção de suporte, com um equipado inicialmente. Cada pet tem bônus principal, eventual passiva e apresentação ao lado da equipe. O pet contribui por buffs/efeitos, sem virar mais uma unidade normal.

Implementar uma família mítica de raposas espirituais com variantes de uma a dez caudas, progressivamente mais fortes. É uma família proposta para este jogo; não apresente as dez variantes como uma classificação canônica de Naruto. Se a arte referenciar Kurama ou outra criatura existente, registrar a referência e o estado de permissão com clareza.

Garanta contagem visual real de caudas no retrato e na splash. Para sprites pequenos, escolher poses legíveis e conferir manualmente cada variante. Caudas não devem virar manchas indistintas. Cada variante tem ID próprio, ícone e números próprios.

Prototipar progressão por variante n de 1 a 10:
- bônus de ATK da equipe = 3% + 1,5% × n;
- bônus de HP da equipe = 2% + 1% × n.
São valores iniciais para simular, não números finais. Passivas extras de variantes altas precisam de limites para não tornar todos os outros pets inúteis.

Ovo mítico obtido no endgame por marcos e conteúdo. Também prever compra antecipada do mesmo tipo de ovo com Robux para usuários elegíveis, com odds visíveis e validação por usuário. Ambos os caminhos usam o mesmo catálogo; compra paga não promete dez caudas.

Propor chances explícitas para as dez variantes, total 100%, e calcular esforço esperado. Propor progresso garantido por fragmentos para reduzir dependência de sorte, sem tornar a coleção gratuita inviável. Equipar, evoluir, bloquear e filtrar pets; não permitir consumo acidental de favorito.

Criar pets alternativos de cura, defesa, velocidade e dano elemental para haver escolhas de composição.

## 9. Modos obrigatórios

### História
Primeiro mundo com dez fases e um boss final. Cada fase concede até três estrelas, uma por objetivo: concluir; concluir sem heróis derrotados; concluir em até X rodadas. Valor X configurável por fase e critérios mostrados antes da luta.

Guardar melhor pontuação por fase, sem reduzir estrelas já conquistadas. Recompensa de primeira vitória e bônus de três estrelas separados. Ao somar 30/30 estrelas, conceder prêmio de conclusão de mundo uma única vez. Repetição dá recompensas menores e claras. Próximos mundos usam a mesma estrutura.

### Infinito
Ondas crescentes, boss a cada dez ondas como configuração inicial. Derrota encerra a tentativa e retorna à onda 1. Preservar XP, loot já concedido e melhor onda da conta; não resetar progressão permanente.
Autorreinício opcional, desativável, sem gastar recursos ou Robux silenciosamente. Derrota, desconexão e reconexão não podem duplicar recompensas. Escalar sem estouro numérico e sem gerar trabalho infinito no servidor.

### Incursões
Bosses com mecânica própria e dificuldades. Primeira versão solo funcional; depois co-op de até quatro jogadores com equipe de quatro por participante e regras explícitas de escala, turno e reconexão. Não chamar o modo de co-op antes de testar múltiplos clientes.
Rewards por participação válida, sem exigir último golpe. Exemplos: boss de escudo, boss que invoca ajudantes, boss com janela de vulnerabilidade.

### Corrida de bosses
Sequência de cinco bosses, HP/energia carregados entre encontros, sem cura total automática. Registrar progresso e resultado da corrida. Definir claramente o que restaura entre lutas.

### Corrida elemental
Variação com afinidade rotativa somente entre Água, Fogo, Terra, Luz e Escuridão, usando exatamente a matriz da seção 4. Mostrar tipo do boss, vantagem recomendada e eventual requisito mínimo de personagens antes da entrada. Criar rotação configurável sem exigir novo código; um boss de Fogo recomenda Água. Requisitos especiais de composição pertencem a esse modo, não bloqueiam toda a história por faltar a unidade nova.

### Chefe mundial
Evento global a cada cinco horas, com início baseado em epoch UTC compartilhado e janela inicial de vinte minutos. Interface mostra contagem regressiva no horário local do jogador.
Todos os servidores contribuem para a mesma vida global. Agrupar contribuições para respeitar limites; não fazer uma escrita persistente por hit. Definir identidade de evento, deduplicação, limites de dano e reconciliação quando uma chamada falhar.
MessagingService pode notificar; não deve ser a única fonte de verdade. Estado e recompensas precisam de desenho adequado de MemoryStore/DataStore e limites atuais verificados.
Mortes simultâneas em servidores diferentes devem produzir uma conclusão lógica e cada jogador só pode resgatar uma vez. Definir comportamento de dano enviado perto do fim, falhas e recompensa sem vitória.
Se ainda estiver em modo local de desenvolvimento, rotular como simulação local e não afirmar que sincronização global está pronta.

### Guildas
Criar, entrar, sair, cargos básicos e lista de membros. Nomes e descrições filtrados pelo mecanismo Roblox apropriado.
Expedições: escolher personagem/elemento, iniciar missão com timestamp do servidor e voltar após duração real para receber gemas e materiais. Podem terminar offline. No primeiro desenho, personagem enviado fica indisponível para equipe e outras expedições até conclusão ou cancelamento; permitir reorganização antes de confirmar.
Boss de guilda com contribuição acumulada e período semanal. Recompensa e participação persistidas sem resgate duplicado. Definir saída/entrada durante a semana para impedir abuso. Recursos e dano validados no servidor.

## 10. Monetização

Implementar primeiro como configuração e ambiente de testes, sem inventar IDs:
- Gamepass 3× de batalha para uso próprio, com alternativa de voucher negociável do mesmo benefício.
- Pacotes de gemas.
- Ovos míticos para usuários elegíveis.
- Cosméticos de interface e efeitos opcionais.
- Vouchers de benefícios de passes, compráveis com Robux por fluxo próprio de presente e revendíveis no mercado por gemas, conforme elegibilidade.
- Outros passes só se houver benefício claro e balanceado; não exigir passe para o trade básico ou o único espaço gratuito de leilão.

Preços não especificados ficam em configuração pendente. Produtos sem ID real ficam indisponíveis, sem diálogos de compra falsos.

MarketplaceService com titularidade verificada pelo servidor. Developer Products processados pelo fluxo correto de recibos, com concessão idempotente e tratamento de retry. Não conceder prêmio apenas pelo fechamento de uma janela de compra. Simular compras por adaptador restrito ao Studio; nunca aceitar sinal de compra enviado pelo cliente como prova.

Mostrar benefício, preço retornado pelo serviço e probabilidades quando aplicável. Evitar falsa escassez, probabilidades escondidas, compras automáticas e bloqueio artificial do básico para forçar passe.

### Vouchers negociáveis de benefícios de passes

Implementar como itens do jogo, distintos da titularidade de um Game Pass na plataforma. **Não transferir nem “revender” o Game Pass já ativado de uma conta Roblox para outra.** O item transferível é o voucher ainda não resgatado. O jogador pode comprá-lo com Robux e trocá-lo por itens elegíveis ou vendê-lo por gemas; outro jogador pode farmar e adquirir esse benefício sem compra própria de Robux. O criador monetiza a compra original em Robux, não cada trade.

Primeiro voucher: benefício de velocidade 3×. Preparar catálogo configurável para outros passes quando seus benefícios forem implementados. Não anunciar um voucher sem efeito funcional ou inventar IDs/preços. Comprar para si e comprar voucher são ações distintas e identificadas; a compra direta para si não cria voucher grátis nem permite clonar benefícios já ativados.

Cada voucher tem instanceId, benefitId, productId de origem, receiptId, ownerUserId, estado e procedência. Obter voucher por Developer Product específico com concessão idempotente pelo recibo; aquisição direta do Game Pass continua pelo fluxo de passe apropriado. Revalidar as regras e capacidades oficiais disponíveis ao implementar.

Resgate consome uma única vez o voucher e grava um entitlement interno persistido para aquele benefitId. O resolvedor do benefício aceita titularidade verificada do passe **ou** o resgate interno válido, sem aplicar o efeito duas vezes. O voucher não altera a titularidade do passe no site Roblox. Se o jogador já tiver o benefício, bloquear o resgate preservando o item para negociação elegível. Item resgatado não reaparece no inventário e benefício ativado não é transferível. Resolver concorrência entre resgate, anúncio, trade e compra direta por revalidação/revisão do benefício.

Compras pagas, itens aleatórios e trocas seguem PolicyService e as restrições atuais por usuário, verificadas no servidor. Preservar procedência paga/aleatória quando relevante, inclusive após aprimoramento e transferência. Vouchers não contornam restrições; verificar ambos os participantes e não liberar uma operação restrita por falha de consulta. Interface explica elegibilidade e benefício antes da confirmação.

## 11. Estrutura técnica e dados

Separar módulos compartilhados de regras/configuração, serviços do servidor e apresentação do cliente. Usar tipos Luau e interfaces pequenas; evitar um script gigante.

Domínios sugeridos: Combat, Elements, Units, Teams, Synergies, Summons, Progression, Enhancements, Pets, Story, Infinite, Raids, WorldBoss, Guilds, Inventory, Profiles, Rewards, Monetization, Vouchers, Trading, Auctions, Escrow, Deliveries e EconomyLedger. Não exigir framework pesado só para ter estrutura.

Persistir perfil versionado, moedas disponíveis/reservadas, instâncias únicas de unidades com tipo derivado da definição e +N, equipamentos, pets, equipes, pity, histórico mínimo de concessões, estrelas, melhor onda, expedições, benefícios resgatados, vouchers, IDs de recibo/resgate, anúncios, reservas, entregas e diário de transações de mercado. Criar migrações, exclusão mútua de sessão/estratégia equivalente e recuperação.
Se carregar o perfil falhar, não criar perfil vazio e sobrescrever o existente. Tratar erros e fechamento de servidor.
Concessões de moeda, gasto e resultado de pull precisam ser uma transação lógica segura; duas chamadas concorrentes não podem gastar o mesmo saldo.

Remotes com esquema, validação de tipos/faixas, autorização, limite de frequência e estado da sessão. Estado do cliente serve para apresentar e pedir ações. Não registrar segredos ou dados pessoais desnecessários.

Trade, leilão e vouchers são requisitos obrigatórios do lançamento e têm marcos próprios. Compartilhar o mesmo serviço de propriedade/reserva entre aprimoramento, equipes, expedições, recibos e mercado: uma instância não pode estar em dois lugares ou operações ao mesmo tempo. Saldos devem distinguir gemas disponíveis, reservadas e em entrega.

Migrar perfis antigos com regra determinística e versionada: Trevas → Escuridão; Vento, Raio e Natureza das unidades conhecidas → tipo definitivo pelo unitId deste catálogo; desconhecidos exigem mapeamento explícito, sem escolha aleatória. Instâncias antigas sem aprimoramento recebem enhancementLevel=0; criar instanceIds somente onde faltam, sem substituir IDs válidos ou duplicar unidades. Atualizar o tier de Goku/Jin-Woo/Shanks pela definição, sem gerar cópias. Migração repetida não reaplica bônus nem muda novamente a propriedade. Documentar todos os defaults e tratar dados inconsistentes antes de abrir o mercado.

## 12. Telas e especificação da interface aprovada

### Telas obrigatórias

1. Início/base: moedas, equipe e acesso aos modos.
2. Formação: quatro heróis, pet e painel de vínculos.
3. Inventário e detalhe de personagem: atributos, habilidades, nível, tipo, raridade, despertar, +0 a +5 e comparação/consumo de cópias.
4. Invocação: banners normal/ouro/diamante, probabilidades detalhadas, pity e revelação.
5. História: mapa de fases, objetivos, estrelas e prêmio de mundo.
6. Batalha: arena, HP, escudos, energia, ordem de ação, habilidades, alvo, automático e velocidade.
7. Resultado: progresso, recompensas e opção de repetir.
8. Pets: coleção, buffs, equipar e ovos.
9. Incursões/corridas: requisitos e recompensas.
10. Chefe mundial: estado global e contribuição pessoal.
11. Guilda: membros, expedições e boss.
12. Loja e configurações, com compra para si e compra de voucher bem diferenciadas.
13. Mercado/leilão: buscar, inspecionar, anunciar, dar lance, compra imediata, taxa de 10%, líquido e anúncios próprios.
14. Trade: solicitações, ofertas dos dois lados, inspeção de instâncias, revisão e dupla confirmação.
15. Caixa de entregas: compras, vendas líquidas, devoluções e reembolsos persistentes.
16. Coleção de vouchers/benefícios: itens não resgatados, elegibilidade, uso e benefícios já ativados.

Não apresentar botões sem função como sistemas concluídos. Recursos ainda em desenvolvimento ficam identificados apenas no ambiente de desenvolvimento.

### Referência visual e objetivo da tela de batalha

O usuário aprovou o estilo de pixel art da proposta Pixel Bonds e pediu a organização mais completa da segunda proposta: navegação lateral colorida, informações de conta e evento no topo, batalha ao centro e quatro cartões com invocação embaixo. Esta seção registra essa referência por escrito, de modo que possa ser implementada mesmo quando as imagens da conversa não estiverem disponíveis no Claude Code.

Preservar arte detalhada em pixels, silhuetas reconhecíveis, cenário de templo em ruínas ao entardecer, torii vermelhos, montanhas ao fundo, personagens 2D e efeitos característicos. Interface em índigo escuro com contornos dourados, barras de vida verdes, energia azul e cores distintas nos botões de navegação. Tipografia de alta legibilidade, com títulos expressivos e números claros.

Construir a interface com componentes reais do Roblox, textos e botões editáveis e assets separados por camada. Cenário, personagens, VFX, barras e cartões devem ser elementos independentes. A referência é uma composição visual; o combate e os menus precisam funcionar com dados reais.

### Organização em paisagem

Usar como referência inicial 1920×1080 e adaptar proporcionalmente; os percentuais são guias, sujeitos às áreas seguras e à leitura.

| Região | Posição aproximada | Conteúdo |
|---|---|---|
| Navegação | Faixa esquerda de 8–10% da largura | Sete botões de acesso aos sistemas |
| Cabeçalho | Topo da área restante, cerca de 18% da altura | Progresso, evento mundial, onda, controles, moedas e painéis compactos |
| Ordem de ação e boss | Faixa abaixo do cabeçalho | Pequenos retratos de turnos e barra do chefe |
| Arena | Centro; aproximadamente 25–76% da altura | Quatro heróis à esquerda, inimigos à direita e pet pequeno |
| Vínculos | Faixa fina acima dos cartões | Duplas ativas e indicador de amigos, se implementado |
| Equipe | Rodapé com aproximadamente 16–20% da altura | Quatro cartões de unidade e botão de invocação |

A arena precisa continuar ampla. Ajustar o tamanho dos sprites ao espaço da interface, preservando leitura; a quantidade de elementos do HUD não deve cobrir os corpos ou as armas. Usar espaços consistentes entre componentes.

### Menu lateral persistente

Sete botões com ícone ilustrado em pixel art e rótulo curto. Manter a mesma ordem e identidade nas telas principais.

| Botão | Ícone | Cor predominante | Destino |
|---|---|---|---|
| JOGAR | Espadas cruzadas | Laranja/vermelho | Seleção de modos |
| HERÓIS | Rostos de personagens | Roxo | Elenco, formação e evolução |
| MOCHILA | Mochila | Âmbar | Equipamentos, consumíveis, materiais e aba MERCADO com leilão, trade e entregas |
| PETS | Raposa e ovo | Dourado | Coleção e ovos |
| GUILDA | Estandarte | Verde | Membros, expedições e boss |
| MISSÕES | Pergaminho | Ciano | Missões diárias, semanais e conquistas |
| LOJA | Gema | Magenta | Produtos, passes, vouchers e cosméticos |

Exibir ponto de notificação somente quando houver algo concreto para ver ou resgatar. Cada botão abre a tela correspondente preservando a sessão de combate. Modificações de equipe durante uma luta devem seguir uma regra explícita do motor, como valer no próximo encontro; nunca resetar ou conceder recompensa por abrir um menu.

### Topo esquerdo: conta e evento global

Mostrar nome/emblema pequeno do jogo, nível da conta, barra de XP e valor atual/meta. Valores como nível 45 e 3.509/15.013 são apenas dados de demonstração; na implementação, vincular ao perfil.

Abaixo, incluir uma faixa com ícone de chefe mundial e estado:
- Quando ausente: CHEFE MUNDIAL EM e contagem regressiva.
- Quando ativo: CHEFE MUNDIAL ATIVO e acesso à tela do evento.
- Quando encerrado: resultado e próximo horário, conforme o estado global.

O contador usa a agenda global definida neste prompt, atualizado a partir do relógio do servidor. Não reiniciar ao trocar de modo nem codificar um horário fixo de exemplo.

### Topo central: infinito e controles de batalha

Painel principal com INFINITO · ONDA [número]. Linha secundária com RECORDE [melhor onda da conta]. Em ondas comuns, mostrar quantas faltam para o próximo boss; em onda de boss, usar o selo ONDA DE CHEFE.

Abaixo, manter os controles:
- PAUSAR/RETOMAR: atua apenas na simulação solo que admite pausa. Eventos compartilhados e seus relógios continuam seguindo as regras do servidor. Em co-op, usar o comportamento explícito do modo, sem prometer pausa global individual.
- Velocidade: 1× e 2× gratuitas, estado selecionado claro, 3× com cadeado enquanto não houver o passe. A ação de compra segue o fluxo de MarketplaceService.
- AUTOMÁTICO: estado ligado/desligado visível. Desligar permite escolher habilidades e alvos conforme o turno.

Uma fileira pequena de retratos pode mostrar a próxima ordem de ação; destacar o ator atual. Espelhar o estado do combate e atualizar a ordem quando necessário.

### Topo direito: economia e painéis auxiliares

Mostrar gemas e ouro em pequenos painéis com ícones próprios, saldos reais e acesso claro à loja quando aplicável. O cristal magenta presente no mockup é um recurso visual opcional: só incluir uma terceira moeda quando houver função, fontes e uso definidos na economia. Não inventar saldo ou criar uma moeda adicional apenas para preencher espaço.

Incluir botão de configurações. Abaixo, duas linhas expansíveis:
- JOGADORES [quantidade]: participantes reais do servidor ou da sessão, com o escopo indicado.
- ESTATÍSTICAS: abre dano, cura, escudos e outras métricas disponíveis da luta.

Começar recolhidas para preservar a arena. Quantidades e métricas são atualizadas a partir da sessão; o número 19 da proposta é exemplo. Na lista de jogadores, oferecer SOLICITAR TRADE quando permitido. A MOCHILA mantém acesso visível à aba MERCADO, com alertas reais de entregas e ofertas, sem adicionar uma coluna que cubra a arena.

### Arena, boss e efeitos

Quatro heróis em duas posições avançadas e duas recuadas à esquerda. Um pet pequeno próximo da equipe, com indicação de buff, sem parecer um quinto herói. Inimigos à direita; a quantidade varia conforme o encontro. Na demonstração de boss, mostrar um único chefe grande com silhueta legível, em torno de duas vezes a altura dos heróis, ajustado ao cenário.

Sobre cada herói, uma barra pequena de HP, seu ícone elemental e poucos ícones de estado. Não duplicar grandes painéis de informação acima de cada sprite.

Em onda de chefe, mostrar nome, tipo elemental, HP atual/máximo e barra proporcional na região superior direita da arena. Se exibir porcentagem, calculá-la a partir dos mesmos valores. Em ondas comuns, adaptar essa área sem manter uma barra de boss inexistente.

Efeitos acompanham habilidades: antimagia preta/vermelha de Asta, água de Noelle, Rasengan de Naruto e relâmpagos de Sasuke. Evitar cobrir as informações com todos os efeitos simultaneamente. Números de dano, cura e crítico devem ser breves e agrupados quando houver muitos acertos.

### Faixa de vínculos

Mostrar chips compactos com nome do vínculo e os dois retratos. Para a equipe de demonstração:
- TOUROS NEGROS: Asta e Noelle.
- LAÇO DE RIVAIS: Naruto e Sasuke.

Os chips refletem os vínculos e bônus da seção 5. Ao tocar/clicar, abrir a descrição e os beneficiários; nenhuma mudança nos bônus apenas por selecionar o chip. O indicador AMIGOS e seu eventual bônus só aparecem com a mecânica definida; não prometer bônus inexistente.

### Rodapé: quatro cartões e invocação

Quatro cartões alinhados, um por unidade equipada. Cada cartão contém:
- Retrato consistente com a forma atual e nome exibido do catálogo.
- Raridade em estrelas ou selo Mítico/Secreto/Divino, respeitando o tier da unidade; tipo elemental com ícone e sufixo +N de aprimoramento separados do selo de despertar.
- Nível real, HP atual/máximo e energia atual/máximo.
- Estado da ultimate: PRONTO quando os requisitos forem atendidos, ou progresso/recarga.
- Símbolo de despertar quando aplicável; borda ciano no herói selecionado.

Ao selecionar um herói, mostrar suas três ações em uma pequena paleta contextual acima do cartão, com ícones específicos e recargas. Em modo manual, disponibilidade respeita o turno e o estado. Em automático, as mesmas ações continuam legíveis, sem um painel grande cobrindo a batalha.

À direita dos quatro cartões, botão destacado INVOCAR, dourado com orbe violeta. Ele abre os banners e seus detalhes, sem executar uma compra imediatamente. A compra efetiva exige escolha clara de banner e validação do gasto no servidor.

### Equipe e encontro da demonstração visual

Usar para o primeiro teste de composição:
- Asta — Mago sem Magia, cinco estrelas, forma base, espada preta e manto dos Touros Negros.
- Noelle — Valquíria das Marés, cinco estrelas, despertada com armadura e lança de água.
- Naruto — Criança da Profecia, cinco estrelas, roupa laranja/preta e Rasengan.
- Sasuke — Herdeiro do Relâmpago, cinco estrelas, camisa clara, corda roxa, espada e Chidori.

Asta/Naruto à frente e Noelle/Sasuke atrás, com pequeno pet raposa equipado. Cenário de templo, ONDA 90 e boss provisório Guardião do Abismo, um guardião de pedra escura com núcleo vermelho e grande cutelo. É um exemplo para verificar o layout, sem substituir o sistema de geração de encontros.

Níveis 84, recorde 102, moedas e barras preenchidas do mockup são dados de desenvolvimento, nunca valores fixos da experiência publicada. Separar o estado de demonstração das fontes reais de dados.

### Adaptação a celular e validação de interface

No PC e celular em paisagem, manter essa organização com texto legível e áreas confortáveis para toque. Em telas menores, compactar o menu lateral, usar rolagem quando necessário e abrir detalhes em painéis. Evitar diminuir tudo indiscriminadamente até tornar os botões minúsculos.

Em retrato, reorganizar o topo e os cartões, inclusive em duas linhas quando necessário, preservando acesso aos controles. Respeitar recortes de câmera, áreas seguras e elementos nativos do Roblox.

Validar em pelo menos 1920×1080, 1280×720 e formatos móveis de paisagem/retrato. Conferir nomes longos, contadores grandes, número real de estrelas, jogador sem pet, unidade derrotada, HP parcial, manual/automático, 3× bloqueado/liberado por passe ou voucher, ausência de evento mundial, tipos elementais, +0/+5, selos Secreto/Divino, taxa/líquido de anúncio e confirmação de trade em tela pequena.

Capturar a interface realmente executada no Studio quando houver acesso. Marcar o que ainda depende de assets finais. A composição visual estará pronta para revisão quando menu, topo, arena, vínculos e rodapé funcionarem juntos com o mesmo estado de jogo.


## 13. Marcos e validação

A. Base vertical jogável: projeto Rojo, oito unidades, equipe de quatro, três inimigos, uma arena, cinco tipos/matriz elemental, combate manual/automático, 1×/2×, invocação normal, vínculos Asta/Noelle, Naruto/Sasuke e Garou/Saitama, recompensa e persistência. Tipar os três inimigos explicitamente; cobrir os 25 confrontos da matriz nos testes de regras.
B. História e infinito: dez fases, critérios de estrelas, prêmio 30/30, boss final, ondas e reinício.
C. Progressão e conteúdo: 36 unidades com tipos no catálogo/fichas, exatamente dois Secretos e um Divino iniciais, equipamentos, despertar, aprimoramento por cópias até +5, três banners e pity para todos os tiers.
D. Pets e monetização: coleção, dez raposas, ovos e políticas/recibos, passe 3× e voucher do benefício, com resgate persistente.
E. Bosses: incursões solo/co-op, duas corridas e chefe global.
F. Guildas: expedições, boss e recompensas.
G. Mercado: trade entre dois clientes, leilão global entre servidores, escrow/diário, taxa de 10%, vouchers negociáveis, entregas offline e recuperação de falhas.
H. Atualizações: configuração de lançamento de um Secreto ou Divino por update de conteúdo, benchmarks de poder e simulação de economia/+5. Criar fixture de teste fora do pool publicado para validar a inclusão futura; não lançar uma quarta unidade de topo só para provar esse marco.
I. Acabamento: implementar a composição da interface da seção 12, integrar artes finais, validar celular, áudio, acessibilidade e correções. Mercado, +5, tipos e lançamento configurado precisam funcionar antes de considerar o jogo pronto.

Em cada marco, testar o ciclo completo e registrar exatamente o que rodou em CLI, Studio e múltiplos clientes. Priorizar testes de comportamento:
- resultados de combate iguais para mesma seed e mesmas decisões em 1×/2×/3×;
- speed altera duração real sem alterar contagem de turnos/recompensa;
- vínculos ativam só com as unidades corretas e não acumulam por duplicatas;
- vínculos rejeitam participantes de franquias diferentes e registram uma conexão narrativa;
- Garou/Saitama tem vantagem em cenário preparado e custo de oportunidade em outro;
- morte, veneno, escudo, cura, stun e dissipação respeitam a ordem;
- os 25 pares elementais correspondem à matriz, incluindo Água → Fogo e Luz ↔ Escuridão; vantagem aplica uma vez, cura não recebe o bônus;
- índice e 36 fichas têm o mesmo tipo/tier por ID e somente os cinco tipos permitidos; lançamento contém exatamente dois Secretos e um Divino;
- consumir cinco cópias extras +0 leva a principal de +0 a +5, com bônus linear de 50%, sem +6; material errado/favorito/equipado/reservado não é consumido;
- chamadas concorrentes de aprimoramento/trade/anúncio não usam a mesma instância; melhoria preserva XP/despertar e não altera a luta já iniciada;
- trade exige aceitação dos dois lados sobre a mesma revisão; mudanças, cancelamentos e desconexões seguem o estado durável correto;
- expiração, compra imediata e lances concorrentes produzem um só vencedor; reembolso/resgate repetido não duplica saldo ou item;
- venda de 1.000.000 gera 900.000 ao vendedor e destrói 100.000; 101 gera líquido 91; expiração sem venda não cobra taxa;
- após injetar falha em cada etapa do mercado, reconciliar mantém conservação de itens/gemas, descontando apenas taxas e consumos registrados;
- voucher comprado/resgatado uma vez não duplica com retry, não pode ser resgatado após venda e nunca transfere um passe já ativado; benefício já possuído preserva o voucher;
- restrições de ambos os participantes e procedência dos itens são verificadas no servidor; falha da consulta não abre uma transferência restrita;
- migrações podem rodar duas vezes sem duplicar inventário, bônus, reservas ou benefícios;
- fixture de atualização acrescenta apenas um Secreto ou Divino, recalcula odds e compara dano em igualdade de investimento; unidade antiga +5 e vantagens mantêm cenários úteis;
- gastar saldo concorrente não duplica pulls; RNG e chances correspondem à configuração;
- pity persiste e garantias atualizam as informações exibidas;
- reconexão mantém perfil, estrelas, melhor onda e missão;
- prêmio 30/30, expedição, evento e recibo só concedem uma vez;
- chefe mundial converge entre dois servidores e tolera notificação perdida;
- compra restrita, recibo repetido e payload malicioso não concedem itens;
- UI funciona em resoluções de celular e PC, sem botões inacessíveis;
- menu lateral, topo, arena, quatro cartões, vínculos e invocação seguem a seção 12 e refletem o mesmo estado real;
- abrir menus preserva a sessão; pausar solo não congela o relógio global; botão INVOCAR abre opções antes de qualquer gasto.

Testes de frequência do RNG devem usar tolerância estatística adequada e amostra suficiente; não falhar por esperar contagem exata. Usar relógio e serviços falsos nos testes, sem esperar cinco horas.

## 14. Entrega e primeira ação

Entregue código executável, configuração Rojo, instruções Windows, catálogo completo das 36 unidades com tipo e tier e dos 20 vínculos incluído neste documento, manifesto/prompts de arte, matriz elemental, fórmulas/custos até +5, probabilidades calculadas incluindo Secretos/Divino, simulador de balanceamento/economia, trade/leilão/vouchers/entregas funcionais e registro de validação. Documentar regras e fluxos de recuperação em docs/ECONOMY.md, docs/MARKET.md e docs/UPDATE_PIPELINE.md. Assets que faltam devem ficar listados e substituíveis por IDs reais.

Leia este documento inteiro, incluindo as 36 fichas e os 20 vínculos, antes de tomar decisões de elenco. Comece agora inspecionando o repositório e as conexões. Apresente um diagnóstico curto e implemente o marco A. Não espere uma resposta apenas para escolher nomes de pastas, organização interna ou números provisórios já identificados como configuráveis.

Ao finalizar uma sessão, informe: o que está jogável; como abrir e executar; testes realmente executados; limitações concretas; próximo marco. Não trate uma coleção de documentos ou uma tela bonita isolada como jogo pronto.

