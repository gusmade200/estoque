--!strict
-- Encontros do marco A. Recompensas têm identificador de concessão para evitar recebimento repetido.
return {
	treino = {
		name = "Ruínas do Templo — Treino",
		background = "bg_temple",
		enemies = {
			{ enemyId = "golem_rock", slot = 1, level = 8 },
			{ enemyId = "imp_ember", slot = 2, level = 8 },
			{ enemyId = "slime_tide", slot = 3, level = 8 },
		},
		rewards = { gems = 40, gold = 60, unitXp = 80, accountXp = 40 },
		firstClear = { gems = 300, gold = 200 },
	},
	guardiao = {
		name = "Ruínas do Templo — Guardião do Abismo",
		background = "bg_temple",
		bossEncounter = true,
		enemies = {
			{ enemyId = "guardian_abyss", slot = 1, level = 12 },
		},
		rewards = { gems = 60, gold = 120, unitXp = 150, accountXp = 80 },
		firstClear = { gems = 500, gold = 300 },
	},
}
