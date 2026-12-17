--!strict
-- Inimigos e chefes. Criações próprias do jogo; todo inimigo tem tipo elemental explícito.
local Enemies = {}

Enemies.baseStats = { hp = 820, atk = 82, def = 56, spd = 92 }

Enemies.defs = {
	slime_tide = {
		name = "Lodo das Marés",
		element = "agua",
		sprite = "slime_tide",
		mods = { hp = 1.0, atk = 0.9, def = 0.9, spd = 0.95 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy",
				reach = "any",
				cooldown = 3,
				actions = {
					{ kind = "damage", mult = 1.2 },
					{ kind = "effect", effect = "poison", value = 0.25, duration = 2, chance = 0.6 },
				},
			},
		},
	},
	imp_ember = {
		name = "Diabrete Ígneo",
		element = "fogo",
		sprite = "imp_ember",
		mods = { hp = 0.85, atk = 1.1, def = 0.8, spd = 1.05 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy",
				reach = "any",
				cooldown = 3,
				actions = {
					{ kind = "damage", mult = 1.1 },
					{ kind = "effect", effect = "burn", value = 0.3, duration = 2, chance = 0.7 },
				},
			},
		},
	},
	golem_rock = {
		name = "Golem de Pedra",
		element = "terra",
		sprite = "golem_rock",
		mods = { hp = 1.4, atk = 0.85, def = 1.3, spd = 0.85 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "self",
				cooldown = 3,
				actions = { { kind = "shield", scale = "def", pct = 2.0, duration = 2, to = "self" } },
			},
		},
	},
	guardian_abyss = {
		name = "Guardião do Abismo",
		element = "terra",
		sprite = "guardian_abyss",
		boss = true,
		immune = { stun = true },
		mods = { hp = 9.0, atk = 1.35, def = 1.35, spd = 0.9 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.1 } } },
			active = {
				target = "enemy_row",
				reach = "any",
				cooldown = 2,
				actions = { { kind = "damage", mult = 0.9 } },
			},
			ultimate = {
				target = "enemy_all",
				actions = {
					{ kind = "damage", mult = 1.2 },
					{ kind = "effect", effect = "defDown", value = 0.15, duration = 2, chance = 0.7 },
				},
			},
		},
	},
	wisp_dawn = {
		name = "Lampejo da Aurora",
		element = "luz",
		sprite = "wisp_dawn",
		mods = { hp = 0.8, atk = 1.05, def = 0.85, spd = 1.15 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy",
				reach = "any",
				cooldown = 3,
				actions = {
					{ kind = "damage", mult = 1.0 },
					{ kind = "effect", effect = "atkDown", value = 0.15, duration = 2, chance = 0.6 },
				},
			},
		},
	},
	shade_hollow = {
		name = "Sombra Oca",
		element = "escuridao",
		sprite = "shade_hollow",
		mods = { hp = 0.95, atk = 1.15, def = 0.85, spd = 1.0 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.05 } } },
			active = {
				target = "enemy",
				reach = "any",
				cooldown = 3,
				actions = { { kind = "damage", mult = 1.4 } },
			},
		},
	},
	hydra_tide = {
		name = "Hidra das Profundezas",
		element = "agua",
		sprite = "hydra_tide",
		boss = true,
		immune = { stun = true },
		mods = { hp = 9.0, atk = 1.3, def = 1.2, spd = 0.95 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy_all",
				cooldown = 2,
				actions = {
					{ kind = "damage", mult = 0.7 },
					{ kind = "effect", effect = "poison", value = 0.2, duration = 2, chance = 0.5 },
				},
			},
			ultimate = { target = "enemy_row", reach = "any", actions = { { kind = "damage", mult = 1.6 } } },
		},
	},
	colossus_ember = {
		name = "Colosso de Brasa",
		element = "fogo",
		sprite = "colossus_ember",
		boss = true,
		immune = { stun = true },
		mods = { hp = 10.0, atk = 1.4, def = 1.25, spd = 0.85 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.15 } } },
			active = {
				target = "enemy_row",
				reach = "any",
				cooldown = 2,
				actions = {
					{ kind = "damage", mult = 0.9 },
					{ kind = "effect", effect = "burn", value = 0.3, duration = 2, chance = 0.6 },
				},
			},
			ultimate = { target = "enemy_all", actions = { { kind = "damage", mult = 1.3 } } },
		},
	},
	-- segundo monstro comum de cada elemento (variedade nas fases)
	crab_reef = {
		name = "Caranguejo do Recife",
		element = "agua",
		sprite = "crab_reef",
		mods = { hp = 1.2, atk = 0.9, def = 1.2, spd = 0.85 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "self",
				cooldown = 3,
				actions = { { kind = "shield", scale = "def", pct = 1.6, duration = 2, to = "self" } },
			},
		},
	},
	salamander_ash = {
		name = "Salamandra de Cinzas",
		element = "fogo",
		sprite = "salamander_ash",
		mods = { hp = 0.95, atk = 1.15, def = 0.85, spd = 1.0 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy_row",
				reach = "any",
				cooldown = 3,
				actions = {
					{ kind = "damage", mult = 0.8 },
					{ kind = "effect", effect = "burn", value = 0.25, duration = 2, chance = 0.5 },
				},
			},
		},
	},
	boar_moss = {
		name = "Javali de Musgo",
		element = "terra",
		sprite = "boar_moss",
		mods = { hp = 1.2, atk = 1.05, def = 1.05, spd = 0.95 },
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.05 } } },
			active = {
				target = "enemy",
				reach = "front",
				cooldown = 3,
				actions = {
					{ kind = "damage", mult = 1.3 },
					{ kind = "effect", effect = "stun", duration = 1, chance = 0.35 },
				},
			},
		},
	},
	sentinel_prism = {
		name = "Sentinela de Prisma",
		element = "luz",
		sprite = "sentinel_prism",
		mods = { hp = 1.05, atk = 0.95, def = 1.1, spd = 0.95 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "ally_all",
				cooldown = 3,
				actions = { { kind = "heal", scale = "atk", pct = 1.2 } },
			},
		},
	},
	bat_umbral = {
		name = "Morcego Umbral",
		element = "escuridao",
		sprite = "bat_umbral",
		mods = { hp = 0.8, atk = 1.1, def = 0.8, spd = 1.2 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy",
				reach = "any",
				cooldown = 3,
				actions = {
					{ kind = "damage", mult = 1.1 },
					{ kind = "effect", effect = "poison", value = 0.2, duration = 2, chance = 0.6 },
				},
			},
		},
	},
	-- chefes elementais de Luz e Escuridão
	seraph_dawn = {
		name = "Serafim da Aurora",
		element = "luz",
		sprite = "seraph_dawn",
		boss = true,
		immune = { stun = true },
		mods = { hp = 8.5, atk = 1.3, def = 1.2, spd = 1.05 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "self",
				cooldown = 3,
				actions = { { kind = "heal", scale = "atk", pct = 3.0 } },
			},
			ultimate = {
				target = "enemy_all",
				actions = {
					{ kind = "damage", mult = 1.2 },
					{ kind = "effect", effect = "atkDown", value = 0.15, duration = 2, chance = 0.6 },
				},
			},
		},
	},
	eclipse_herald = {
		name = "Arauto do Eclipse",
		element = "escuridao",
		sprite = "eclipse_herald",
		boss = true,
		immune = { stun = true },
		mods = { hp = 8.5, atk = 1.45, def = 1.1, spd = 1.0 },
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 1.1 } } },
			active = {
				target = "enemy_row",
				reach = "any",
				cooldown = 2,
				actions = {
					{ kind = "damage", mult = 0.9 },
					{ kind = "effect", effect = "poison", value = 0.25, duration = 2, chance = 0.6 },
				},
			},
			ultimate = { target = "enemy_all", actions = { { kind = "damage", mult = 1.4 } } },
		},
	},
}

return Enemies
