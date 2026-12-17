--!strict
-- Modos de jogo. Conteúdo (mundo, capítulos, inimigos, chefes) é próprio do Pixel Bonds.
-- Números de recompensa são valores iniciais de balanceamento (ver docs/GAME_DESIGN.md).
local Modes = {}

Modes.order = { "infinito", "historia", "incursao", "torre" }

Modes.info = {
	infinito = {
		name = "Modo Infinito",
		short = "INFINITO",
		desc = "Ondas sem fim. A vida passa de uma onda para a outra; saia quando quiser e leve o que ganhou.",
		color = "e8562a",
		icon = "icon_jogar",
		main = true,
	},
	historia = {
		name = "Modo História",
		short = "HISTÓRIA",
		desc = "Atravesse o Arquipélago Partido, capítulo por capítulo.",
		color = "3a8ee6",
		icon = "icon_missoes",
	},
	incursao = {
		name = "Incursão de Chefe",
		short = "INCURSÃO",
		desc = "10 rodadas contra um chefe gigante. Quanto mais dano, melhor a recompensa. 3 tentativas por dia.",
		color = "b03ae0",
		icon = "icon_guilda",
	},
	torre = {
		name = "Torre Elemental",
		short = "TORRE",
		desc = "Cada andar é dominado por um elemento. Leve a vantagem certa e suba.",
		color = "3ab87a",
		icon = "icon_herois",
	},
}

-- Inimigos comuns por elemento (todos os modos sorteiam daqui)
Modes.commonByElement = {
	agua = { "slime_tide", "crab_reef" },
	fogo = { "imp_ember", "salamander_ash" },
	terra = { "golem_rock", "boar_moss" },
	luz = { "wisp_dawn", "sentinel_prism" },
	escuridao = { "shade_hollow", "bat_umbral" },
}
-- um chefe por elemento (rodízio na Incursão, no Infinito e na Torre)
Modes.bosses = { "guardian_abyss", "hydra_tide", "colossus_ember", "seraph_dawn", "eclipse_herald" }

Modes.infinito = {
	background = "bg_infinite",
	baseLevel = 6,
	levelPerWave = 2,
	healBetweenWaves = 0.15, -- fração do HP máximo recuperada entre ondas
	energyKeep = 1.0,
	bossEvery = 5, -- toda 5ª onda tem um chefe (com vida reduzida)
	bossHpMult = 0.35,
	enemiesPerWave = 3,
	enemiesFromWave10 = 4,
	maxWaves = 999,
	reward = { goldBase = 20, goldPerWave = 4, unitXpPerWave = 25, accountXpPerWave = 10, gemsEvery = 5, gems = 15 },
	-- bônus único ao alcançar o recorde pela primeira vez
	milestones = { [10] = 100, [20] = 200, [30] = 300, [50] = 500, [75] = 750, [100] = 1000 },
}

Modes.historia = {
	chapters = {
		{
			name = "Ruínas do Templo",
			background = "bg_temple",
			pool = { "golem_rock", "boar_moss", "slime_tide" },
			boss = "guardian_abyss",
		},
		{
			name = "Recife das Marés",
			background = "bg_reef",
			pool = { "slime_tide", "crab_reef", "boar_moss" },
			boss = "hydra_tide",
		},
		{
			name = "Forja Vulcânica",
			background = "bg_forge",
			pool = { "imp_ember", "salamander_ash", "crab_reef" },
			boss = "colossus_ember",
		},
		{
			name = "Santuário da Aurora",
			background = "bg_sanctuary",
			pool = { "wisp_dawn", "sentinel_prism", "bat_umbral" },
			boss = "seraph_dawn",
		},
		{
			name = "Cidadela do Eclipse",
			background = "bg_eclipse",
			pool = { "shade_hollow", "bat_umbral", "sentinel_prism" },
			boss = "eclipse_herald",
		},
	},
	stagesPerChapter = 5, -- a 5ª fase de cada capítulo é o chefe
	baseLevel = 6,
	levelPerStage = 3,
	levelPerChapter = 16,
	firstClear = { gems = 50, gold = 150 },
	firstClearBoss = { gems = 150, gold = 400 },
	repeatReward = { gold = 60, unitXp = 80, accountXp = 40 },
}

Modes.incursao = {
	background = "bg_raid",
	attemptsPerDay = 3,
	maxRounds = 10,
	bossLevel = 20,
	hpMult = 12, -- o chefe não é feito para morrer: a nota é o dano causado
	-- faixas por dano total (a maior alcançada vale)
	tiers = {
		{ damage = 0, gems = 10, gold = 100, label = "C" },
		{ damage = 15000, gems = 25, gold = 200, label = "B" },
		{ damage = 40000, gems = 50, gold = 400, label = "A" },
		{ damage = 80000, gems = 90, gold = 700, label = "S" },
		{ damage = 150000, gems = 150, gold = 1100, label = "SS" },
	},
	unitXp = 120,
	accountXp = 60,
}

Modes.torre = {
	background = "bg_tower",
	maxFloor = 100,
	baseLevel = 8,
	levelPerFloor = 2,
	elementCycle = { "agua", "fogo", "terra", "luz", "escuridao" },
	bossEvery = 10,
	bossHpMult = 0.5,
	firstClear = { gems = 20, gold = 80 },
	firstClearBoss = { gems = 150, gold = 400 },
	unitXp = 60,
	accountXp = 30,
}

return Modes
