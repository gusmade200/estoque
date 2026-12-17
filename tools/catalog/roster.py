"""Elenco original do Pixel Bonds.

O prompt mestre descreve 36 vagas (raridade, elemento, papel, mecânica das habilidades e
vínculos) usando personagens de anime de terceiros como referência. O jogo NÃO usa esses
personagens: cada vaga recebe aqui um herói original, com nome, aparência, cores e textos
próprios. O gerador (gen_catalog.py) lê do prompt apenas a estrutura de jogo (raridade,
elemento, papel, descrição mecânica) e todo o resto vem deste arquivo.

Ordem = ordem das fichas U01..U36 do prompt. A chave "slot" é o ID técnico usado no
prompt e serve só para casar as fichas; nunca aparece no jogo.
"""

# slot do prompt -> herói original
HEROES = {
    "asta": dict(
        id="kael", name="Kael", title="Quebra-Feitiço",
        look="Jovem ferreiro de cabelo ruivo-cobre bagunçado, cachecol amarelo-mostarda longo, gibão de couro marrom "
             "com placas de bronze e luva grossa na mão direita. Espada larga de obsidiana roxo-escura com runas lilases "
             "que brilham quando absorvem feitiços.",
        weapon="espada larga de obsidiana com runas",
        awakening="Forja Devoradora",
        awakeningLook="As runas sobem pelo braço direito como rachaduras de magma violeta; a espada ganha uma borda de "
                      "fogo lilás e o cachecol vira chama.",
        abilities=("Talho Rúnico", "Rompe-Encanto", "Golpe da Bigorna", "Sangue de Ferreiro"),
    ),
    "noelle": dict(
        id="lira", name="Lira", title="Aquamante da Corte",
        look="Aquamante nobre de pele morena, cabelo azul-marinho em coque trançado com fita dourada, olhos turquesa, "
             "túnica branca com faixas verde-água e ombreira de concha. Cajado de coral com uma esfera de água flutuando.",
        weapon="cajado de coral (base); tridente de água (despertada)",
        awakening="Coroa de Espuma",
        awakeningLook="Armadura de espuma e coral branco-azulada com aletas nos ombros; o cajado vira um tridente de água "
                      "e uma coroa de espuma flutua sobre o coque.",
        abilities=("Gota Afiada", "Véu de Coral", "Onda da Rainha", "Dever da Corte"),
    ),
    "naruto": dict(
        id="ryo", name="Ryo", title="Mil Reflexos",
        look="Rapaz magro de cabelo azul-escuro com uma mecha branca, faixa de testa cinza lisa, colete sem mangas "
             "verde-azulado, antebraços enfaixados e dois chakrams de vidro azul nas costas.",
        weapon="dois chakrams de vidro",
        awakening="Lago Espelhado",
        awakeningLook="O corpo ganha contornos de água corrente; três reflexos translúcidos acompanham cada movimento.",
        abilities=("Reflexo Cortante", "Chakram Duplo", "Tempestade de Espelhos", "Não Desisto"),
    ),
    "sasuke": dict(
        id="brasa", name="Brasa", title="Duelista das Cinzas",
        look="Duelista de cabelo cinza-claro preso em rabo alto, olhos âmbar, casaco longo carmesim de gola alta preta "
             "e sabre curvo de lâmina alaranjada que solta faíscas.",
        weapon="sabre curvo incandescente",
        awakening="Lâmina Fênix",
        awakeningLook="Asas de brasa nascem do sabre; o casaco queima nas pontas sem se consumir.",
        abilities=("Corte Fagulha", "Estocada Rubra", "Chuva de Cinzas", "Olho de Âmbar"),
    ),
    "itachi": dict(
        id="nyx", name="Nyx", title="Oráculo dos Corvos",
        look="Oráculo com máscara de prata lisa, capa de penas pretas, cabelo violeta comprido, olhos roxos visíveis "
             "pela máscara e um orbe de cristal escuro flutuando na mão.",
        weapon="orbe de cristal escuro",
        awakening="Noite Sem Lua",
        awakeningLook="A capa se desfaz em corvos de sombra que orbitam; a máscara ganha uma rachadura de luz roxa.",
        abilities=("Pena Sombria", "Presságio", "Revoada", "Já Vi Isto"),
    ),
    "rock_lee": dict(
        id="tork", name="Tork", title="Punho de Granito",
        look="Monge baixo e robusto, careca, tatuagem de folha verde na nuca, faixa laranja na cintura, braçadeiras de "
             "pedra cinza e pés descalços.",
        weapon="braçadeiras de pedra",
        awakening="Montanha Viva",
        awakeningLook="Placas de granito cobrem ombros e punhos; poeira dourada sobe dos pés.",
        abilities=("Chute de Rocha", "Avalanche", "Mil Pedregulhos", "Treino Diário"),
    ),
    "temari": dict(
        id="zefira", name="Zéfira", title="Dançarina do Siroco",
        look="Dançarina do deserto de cabelo loiro-areia curto, véu turquesa, roupas leves bege e terracota, chicote "
             "de poeira dourada.",
        weapon="chicote de poeira",
        awakening="Tempestade de Areia",
        awakeningLook="Um redemoinho de areia permanente gira à volta dela; o véu vira uma faixa de vento.",
        abilities=("Chicotada", "Rajada de Areia", "Siroco", "Passo Leve"),
    ),
    "gaara": dict(
        id="dunas", name="Dunas", title="Escudo do Oásis",
        look="Garoto pequeno de pele escura e cabelo preto raspado, armadura de arenito e grande escudo-torre de pedra "
             "com gravura de sol.",
        weapon="escudo-torre de arenito",
        awakening="Fortaleza Viva",
        awakeningLook="O escudo cresce e ganha duas pilastras de arenito; olhos brilham em âmbar.",
        abilities=("Batida de Escudo", "Muralha de Arenito", "Areia Movediça", "Reflexo de Pedra"),
    ),
    "saitama": dict(
        id="orin", name="Orin", title="Mestre da Palma Única",
        look="Ancião monge alto de barba branca até o peito, sobrancelhas grossas, robe branco e dourado, uma manopla "
             "dourada radiante só na mão direita e sandálias.",
        weapon="manopla dourada",
        awakening="Palma do Amanhecer",
        awakeningLook="A manopla se acende como um sol pequeno; a barba flutua com o vento da aura.",
        abilities=("Palma", "Cem Palmas", "Palma do Fim", "Serenidade"),
    ),
    "garou": dict(
        id="varg", name="Varg", title="Fera Insone",
        look="Lutador de cabelo prateado desgrenhado com orelhas de lobo, máscara de lobo cinza cobrindo a boca, "
             "tatuagens azul-escuras nos braços, calça larga preta e faixas vermelhas nos punhos.",
        weapon="garras e artes marciais",
        awakening="Lua de Sangue",
        awakeningLook="As tatuagens brilham em azul; garras de energia sombria saem dos punhos e a máscara racha.",
        abilities=("Investida da Fera", "Garra Fluida", "Caçada sem Fim", "Instinto"),
    ),
    "goku": dict(
        id="helion", name="Hélion", title="Cavaleiro do Sol",
        look="Cavaleiro de armadura branca e dourada, auréola de luz atrás da cabeça, cabelo loiro-claro longo e "
             "ondulado, pequenas asas de luz e lança com ponta em forma de sol.",
        weapon="lança solar",
        awakening="Meio-Dia Eterno",
        awakeningLook="As asas crescem em seis penas de luz; a auréola vira um disco solar completo.",
        abilities=("Golpe Solar", "Lanças de Luz", "Coroa do Sol", "Chama Interior"),
    ),
    "vegeta": dict(
        id="aurel", name="Aurel", title="Florete Dourado",
        look="Duelista elegante de cabelo dourado penteado para trás com trança lateral, monóculo, casaca azul-real "
             "bordada a ouro e florete fino.",
        weapon="florete fino",
        awakening="Estilo Imperial",
        awakeningLook="A casaca vira armadura leve dourada; o florete deixa rastros de luz.",
        abilities=("Estocada Nobre", "Explosão Áurea", "Golpe de Gala", "Vaidade"),
    ),
    "jinwoo": dict(
        id="umbra", name="Umbra", title="Lanterneira das Almas",
        look="Necromante encapuzada de manto cinza-azulado rasgado, rosto pálido, olhos azul-gelo e lanterna de "
             "ferro com chama azul que libera espíritos de sombra.",
        weapon="lanterna de chama azul",
        awakening="Procissão Azul",
        awakeningLook="A lanterna se multiplica em três que flutuam; o manto vira névoa azul.",
        abilities=("Chama Fria", "Colheita de Almas", "Procissão", "Guia dos Perdidos"),
    ),
    "igris": dict(
        id="morven", name="Morven", title="Elmo Vazio",
        look="Armadura de cavaleiro vazia, cinza-escura, com fendas que brilham em verde-esmeralda, penacho "
             "verde-musgo, espadão de duas mãos e escudo pequeno.",
        weapon="espadão de duas mãos",
        awakening="Juramento Eterno",
        awakeningLook="As fendas transbordam fogo verde; o penacho vira chama.",
        abilities=("Corte de Guarda", "Escudo Leal", "Execução", "Juramento"),
    ),
    "gon": dict(
        id="tamba", name="Tamba", title="Garoto da Selva",
        look="Garoto de cabelo castanho volumoso com penas, pintura facial branca, colete de pele e um bumerangue "
             "gigante de madeira entalhada.",
        weapon="bumerangue gigante",
        awakening="Rei da Selva",
        awakeningLook="Pinturas brilham em verde; o bumerangue ganha folhas e espinhos de energia.",
        abilities=("Arremesso", "Bumerangue Duplo", "Rugido da Selva", "Vontade"),
    ),
    "killua": dict(
        id="lumi", name="Lumi", title="Raposa Relâmpago",
        look="Garota de orelhas de raposa brancas, cabelo branco curto com pontas azul-elétricas, jaqueta curta "
             "amarela e duas adagas que soltam raios.",
        weapon="duas adagas elétricas",
        awakening="Cauda de Trovão",
        awakeningLook="Ganha uma cauda de raios; o cabelo fica todo azul-elétrico.",
        abilities=("Picada", "Palma Estática", "Corrida Relâmpago", "Reflexos"),
    ),
    "kurapika": dict(
        id="prisma", name="Prisma", title="Bardo de Cristal",
        look="Bardo de cabelo rosa-claro com franja longa, roupa branca com prismas costurados e um alaúde de "
             "cristal que projeta arco-íris.",
        weapon="alaúde de cristal",
        awakening="Sinfonia Refratada",
        awakeningLook="Prismas flutuam em anel ao redor; o alaúde vira uma harpa de luz.",
        abilities=("Nota Aguda", "Acorde Preso", "Refrão Final", "Harmonia"),
    ),
    "luffy": dict(
        id="rufo", name="Rufo", title="Âncora Brava",
        look="Marinheiro grandalhão de barba ruiva curta, gorro de lã verde, camiseta listrada azul e branca e uma "
             "âncora presa a corrente grossa.",
        weapon="âncora com corrente",
        awakening="Maré Alta",
        awakeningLook="A corrente se multiplica; ondas de espuma seguem os golpes.",
        abilities=("Ancorada", "Giro de Corrente", "Naufrágio", "Coração de Capitão"),
    ),
    "usopp": dict(
        id="pita", name="Pita", title="Mira de Semente",
        look="Halfling baixinha de tranças castanhas, óculos de aviador, colete cheio de bolsos e besta pequena de "
             "madeira com sementes explosivas.",
        weapon="besta de sementes",
        awakening="Jardim de Guerra",
        awakeningLook="A besta ganha um tambor giratório de sementes; vinhas enrolam os braços.",
        abilities=("Semente Certeira", "Vinhas Presas", "Arsenal Verde", "Olho Paciente"),
    ),
    "shanks": dict(
        id="corsa", name="Corsa", title="Capitã Rubra",
        look="Capitã pirata de cabelo preto longo com mecha vermelha, tapa-olho dourado, casaco vinho com dragonas, "
             "tricórnio com pena e sabre que pega fogo.",
        weapon="sabre em chamas",
        awakening="Bandeira em Chamas",
        awakeningLook="O casaco vira uma bandeira de fogo às costas; o sabre fica branco de calor.",
        abilities=("Corte Pirata", "Ordem da Capitã", "Abordagem", "Presença"),
    ),
    "deku": dict(
        id="teo", name="Teo", title="Aprendiz da Bigorna",
        look="Aprendiz de cabelo castanho curto, avental de couro, óculos de proteção na testa e martelo enorme com "
             "núcleo verde que acumula energia.",
        weapon="martelo com núcleo de energia",
        awakening="Martelo Mestre",
        awakeningLook="O núcleo verde se espalha em linhas pelo braço; o martelo solta vapor.",
        abilities=("Marretada", "Impulso Verde", "Impacto Total", "Aprendizado"),
    ),
    "bakugo": dict(
        id="pavio", name="Pavio", title="Granadeiro",
        look="Granadeiro de cabelo laranja espetado, bandana amarela, macacão marrom, bandoleira de bombas redondas e "
             "luvas de cano longo.",
        weapon="bombas de mão",
        awakening="Pavio Curto",
        awakeningLook="As bombas orbitam o corpo; faíscas saem das luvas.",
        abilities=("Estalo", "Bomba Rasteira", "Barragem", "Combustão"),
    ),
    "cu_chulainn": dict(
        id="nerin", name="Nerin", title="Arpoador",
        look="Caçador de pele bronzeada e cabelo verde-mar preso, colete de couro de tubarão e arpão longo com corda.",
        weapon="arpão com corda",
        awakening="Fúria Abissal",
        awakeningLook="O arpão vira um dente de leviatã; escamas verdes cobrem os braços.",
        abilities=("Estocada", "Arpão Farpado", "Lança do Abismo", "Sobrevivente"),
    ),
    "artoria": dict(
        id="alvara", name="Alvara", title="Cavaleira da Aurora",
        look="Cavaleira de armadura prateada e capa branca, cabelo castanho-avermelhado curto, lança longa e escudo "
             "redondo com sol nascente.",
        weapon="lança e escudo redondo",
        awakening="Aurora Plena",
        awakeningLook="O escudo projeta um anel de luz; a capa fica dourada.",
        abilities=("Investida", "Guarda da Aurora", "Raio da Manhã", "Instinto"),
    ),
    "kazuma": dict(
        id="fino", name="Fino", title="Apostador",
        look="Apostador de cabelo preto lambido, chapéu-coco, colete xadrez verde, dados azuis flutuando ao redor da "
             "mão e adaga curta.",
        weapon="dados e adaga",
        awakening="Sete Duplo",
        awakeningLook="Os dados viram dois cubos grandes que orbitam; o colete brilha em verde.",
        abilities=("Corte Rápido", "Dado Viciado", "Aposta Alta", "Sorte de Combate"),
    ),
    "aqua": dict(
        id="ondina", name="Ondina", title="Sacerdotisa da Fonte",
        look="Sacerdotisa de cabelo verde-água muito longo, vestido azul-claro com babados de espuma e um sino de "
             "concha na mão.",
        weapon="sino de concha",
        awakening="Fonte Sagrada",
        awakeningLook="Uma fonte de água gira atrás dela; o sino vira um cetro de concha.",
        abilities=("Respingo", "Prece da Fonte", "Chuva Sagrada", "Bênção"),
    ),
    "naofumi": dict(
        id="brom", name="Brom", title="Muralha Anã",
        look="Anão ruivo de barba trançada, capacete de ferro com chifres curtos e escudo-muralha retangular de ferro "
             "e madeira maior que o próprio corpo.",
        weapon="escudo-muralha",
        awakening="Muralha Ancestral",
        awakeningLook="Runas de pedra acendem no escudo; a barba trançada ganha anéis de ouro.",
        abilities=("Empurrão", "Parede Protetora", "Retaliação", "Guardião"),
    ),
    "raphtalia": dict(
        id="seli", name="Seli", title="Lâmina Crescente",
        look="Acrobata de cabelo lilás em rabo baixo, roupa justa roxa e prata e lâmina em forma de lua crescente.",
        weapon="lâmina crescente",
        awakening="Lua Cheia",
        awakeningLook="A lâmina vira um disco completo; rastros prateados seguem os saltos.",
        abilities=("Corte Lunar", "Salto Ilusório", "Eclipse", "Proteção Recíproca"),
    ),
    "ichigo": dict(
        id="ravel", name="Ravel", title="Ceifador Pálido",
        look="Ceifador de cabelo preto comprido e pele pálida, manto preto com forro vermelho e foice longa de "
             "lâmina de osso.",
        weapon="foice de osso",
        awakening="Colheita Rubra",
        awakeningLook="O forro vermelho vira chamas escuras; a foice dobra de tamanho.",
        abilities=("Ceifada", "Onda Rubra", "Meia-Noite", "Pressão"),
    ),
    "rukia": dict(
        id="neve", name="Neve", title="Esgrimista do Inverno",
        look="Esgrimista de cabelo azul-gelo em chanel, casaco branco com gola de pelos e florete de gelo cristalino.",
        weapon="florete de gelo",
        awakening="Inverno Absoluto",
        awakeningLook="O casaco vira um vestido de cristal; flocos de neve giram ao redor.",
        abilities=("Toque Gelado", "Dança da Geada", "Nevasca", "Frio Contido"),
    ),
    "edward": dict(
        id="bia", name="Bia", title="Engenheira de Campo",
        look="Engenheira de cabelo cacheado preso em lenço vermelho, macacão azul-petróleo, mochila com engrenagens e "
             "picareta que se monta em torreta.",
        weapon="picareta-torreta",
        awakening="Oficina Total",
        awakeningLook="A mochila abre braços mecânicos; a picareta vira uma broca.",
        abilities=("Picaretada", "Broca Rompe-Escudo", "Fortificação", "Improviso"),
    ),
    "alphonse": dict(
        id="musgo", name="Musgo", title="Golem Gentil",
        look="Golem guardião de pedra cinza coberto de musgo e flores, olhos cor de âmbar e braços enormes.",
        weapon="punhos de pedra",
        awakening="Floresta de Pedra",
        awakeningLook="Árvores pequenas crescem nos ombros; os olhos ficam verdes.",
        abilities=("Punho de Pedra", "Abraço de Musgo", "Raízes Guardiãs", "Corpo de Pedra"),
    ),
    "shinobu": dict(
        id="vespa", name="Vespa", title="Ferrão Noturno",
        look="Envenenadora de asas translúcidas de vespa, cabelo preto com mechas amarelas em coque, roupa preta "
             "justa e agulha-ferrão.",
        weapon="agulha-ferrão",
        awakening="Rainha da Colmeia",
        awakeningLook="As asas ficam douradas; vespas de sombra a acompanham.",
        abilities=("Ferroada", "Veneno de Colmeia", "Enxame", "Toxicologia"),
    ),
    "tengen": dict(
        id="eco", name="Eco", title="Tambor de Guerra",
        look="Tamborileiro alto de cabelo branco em dreads, pintura dourada nos olhos e dois tambores de guerra presos "
             "à cintura.",
        weapon="tambores de guerra",
        awakening="Trovão Rítmico",
        awakeningLook="Ondas sonoras douradas saem dos tambores; os dreads flutuam.",
        abilities=("Baqueta Dupla", "Ritmo Explosivo", "Grande Final", "Ouvido Absoluto"),
    ),
    "wendy": dict(
        id="brisa", name="Brisa", title="Tecelã de Nuvens",
        look="Menina de cabelo azul-céu em duas tranças com laços brancos, vestido branco e lilás e uma pipa de pano "
             "que solta vento.",
        weapon="pipa de vento",
        awakening="Céu Aberto",
        awakeningLook="Nuvens pequenas formam asas nas costas; a pipa vira um par de fitas de vento.",
        abilities=("Sopro", "Nuvem Curativa", "Céu Claro", "Apoio do Vento"),
    ),
    "natsu": dict(
        id="ignar", name="Ignar", title="Lagarto Flamejante",
        look="Lagarto humanoide de escamas vermelhas, crista laranja, colete de couro, punhos envoltos em chamas e "
             "cauda grossa.",
        weapon="punhos em chamas",
        awakening="Sangue de Vulcão",
        awakeningLook="As escamas racham mostrando lava; a crista vira fogo.",
        abilities=("Punho Ardente", "Garras de Brasa", "Sopro Vulcânico", "Fogo Interior"),
    ),
}

# Vínculos: mesmo par de vagas e mesma mecânica do prompt; nomes e histórias originais.
BONDS = {
    "B01": ("Forja e Maré", "Cresceram na mesma vila portuária e treinam juntos desde crianças.",
            "Kael: +12% de dano contra alvo com escudo. Lira: +12% de potência de escudos. Ao usar ultimate, Lira "
            "concede escudo adicional a Kael, uma vez a cada três rodadas."),
    "B02": ("Água e Brasa", "Rivais desde a academia; nenhum dos dois admite que precisa do outro.",
            "Ambos recebem +12% ATK e +8% SPD."),
    "B03": ("Sangue de Cinza", "Irmãos separados por uma profecia de Nyx.",
            "Brasa recebe +10% de dano; ambos recebem +8 pontos percentuais de resistência a efeitos, respeitando o teto."),
    "B04": ("Filhos do Deserto", "Irmãos criados no mesmo oásis.",
            "Dunas recebe +12% de potência de escudos; Zéfira recebe +10% de dano contra inimigo com velocidade reduzida."),
    "B05": ("Disciplina do Mosteiro", "Ryo treinou um verão inteiro no mosteiro de Tork.",
            "Tork recebe +10% SPD; Ryo recebe +8% HP."),
    "B06": ("Mestre e Fera", "Varg desafia Orin todo amanhecer e ainda não venceu.",
            "Varg recebe +25% ATK e +15% de dano das habilidades. Orin ocupa um slot normal."),
    "B07": ("Coroa do Sol", "Dois nobres do mesmo reino, rivais na corte e aliados na guerra.",
            "Ambos recebem +10% ATK; cada um recupera pequena quantidade de energia quando o outro usa ultimate, uma "
            "vez por rodada."),
    "B08": ("Lanterna e Elmo", "Morven é a armadura que a lanterna de Umbra despertou.",
            "Umbra recebe +15% de dano das invocações; Morven recebe +15% de potência da proteção. Auxiliares "
            "temporários não contam como a unidade Morven equipada."),
    "B09": ("Pegadas na Selva", "Amigos inseparáveis desde que Lumi se perdeu na selva de Tamba.",
            "Tamba recebe +18% de dano na ultimate; Lumi recebe +10% SPD. No primeiro controle sofrido por Tamba, Lumi "
            "ganha energia, uma vez por luta."),
    "B10": ("Canção da Trilha", "Prisma compôs uma música sobre as aventuras de Tamba.",
            "Tamba recebe +8% HP; Prisma recebe +10% de potência de efeitos de suporte."),
    "B11": ("Velas Vermelhas", "Corsa tirou Rufo do mar numa tempestade.",
            "Corsa recebe +15% de dano no primeiro uso de ultimate; Rufo recebe +10% HP."),
    "B12": ("Proa e Mira", "Tripulação do mesmo barco pesqueiro.",
            "Rufo recebe +12% de dano em inimigos marcados por Pita; Pita recebe +10 pontos percentuais de precisão, "
            "respeitando o teto."),
    "B13": ("Oficina Barulhenta", "Dividem a mesma oficina e brigam por espaço todo dia.",
            "Teo recebe +15% de dano da habilidade preparada; Pavio recebe +10% de dano em área."),
    "B14": ("Lança e Escudo", "Duelo marcado há anos e nunca terminado.",
            "Nerin recebe +12% de dano contra defesa alta; Alvara recebe +10% de potência do escudo próprio."),
    "B15": ("Sorte Abençoada", "Fino jura que a sorte dele vem das preces de Ondina.",
            "Fino recebe +12% de eficiência de energia; Ondina recebe +12% de cura. A sorte de combate não altera "
            "chances de invocação."),
    "B16": ("Muralha e Lâmina", "Brom segura a linha, Seli acaba a luta.",
            "Seli recebe +15% de dano depois que Brom protege alguém; Brom recebe +10% de potência de escudos."),
    "B17": ("Inverno Eterno", "Parceiros de patrulha nas terras geladas.",
            "Ravel recebe +12% de dano contra alvo com lentidão; Neve recebe +10% de potência de efeitos defensivos."),
    "B18": ("Engrenagem e Pedra", "Bia consertou Musgo depois de uma avalanche.",
            "Bia recebe +12% de dano contra escudos; Musgo recebe +12% DEF. A fortificação de Bia pode reforçar escudo "
            "já existente, uma vez por rodada."),
    "B19": ("Ritmo e Ferrão", "Se apresentam juntos no festival da colmeia.",
            "Ambos recebem +8% SPD."),
    "B20": ("O Vento Alimenta a Chama", "Brisa cuida de Ignar desde que ele era um filhote.",
            "Ignar recebe +15% ATK por um turno após ser curado por Brisa; Brisa recebe +12% de potência de buffs."),
}

# Descrições mecânicas do prompt que citam termos de outras obras: substituir.
DESCRIPTION_FIXES = {
    "golpe cortante de Nen.": "golpe cortante.",
    "investida com Getsuga.": "investida com onda de energia.",
}

# Trechos dos efeitos de despertar do prompt que citam outras obras: substituir.
AWAKENING_FIXES = {
    "Susanoo parcial protege Sasuke com escudo limitado": "um manto de brasas protege Brasa com escudo limitado",
    "Kamehameha ganha dano em linha": "Coroa do Sol ganha dano em linha",
    "atacou Naofumi ou o tanque aliado": "atacou Brom ou o tanque aliado",
    "; preservar o Getsuga como assinatura visual escura": "",
}
