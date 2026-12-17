--!strict
-- Kits de combate (números de balanceamento) das unidades jogáveis.
-- Marco A: as 8 unidades prioritárias. Unidades sem kit ficam fora do pool de invocação
-- até serem implementadas (ver docs/TASKS.md); o catálogo completo está em Config/Catalog.
--
-- Esquema de habilidade:
--   target: "enemy" | "enemy_all" | "enemy_row" | "ally" | "ally_all" | "self"
--   reach:  "front" (alvo único corpo a corpo: linha da frente enquanto houver alguém vivo) | "any"
--   actions: lista executada em ordem; "to" muda o destinatário (target | self | ally_lowest | ally_all)
--   awakened: campos que substituem os da forma base quando a instância está despertada

local Kits = {}

Kits.units = {
	asta = {
		roleMods = { hp = 1.0, atk = 1.12, def = 0.95, spd = 1.0 },
		passive = "sem_magia",
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy",
				reach = "front",
				cooldown = 2,
				actions = {
					{ kind = "dispel", count = 1 },
					{ kind = "shieldBreak", pct = 0.5 },
					{ kind = "damage", mult = 1.6 },
				},
				awakened = {
					actions = {
						{ kind = "dispel", count = 2 },
						{ kind = "shieldBreak", pct = 0.5 },
						{ kind = "damage", mult = 1.6 },
					},
				},
			},
			ultimate = {
				target = "enemy",
				reach = "front",
				actions = { { kind = "damage", mult = 3.2 } },
				awakened = { actions = { { kind = "damage", mult = 3.2, bonusVsShield = 0.3 } } },
			},
		},
	},
	noelle = {
		roleMods = { hp = 1.05, atk = 1.0, def = 1.0, spd = 0.98 },
		passive = "orgulho_real",
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 0.95 } } },
			active = {
				target = "ally",
				cooldown = 2,
				actions = { { kind = "shield", scale = "atk", pct = 1.6, duration = 2 } },
				awakened = {
					target = "self", -- o escudo vai sempre ao aliado mais ferido
					actions = { { kind = "shield", scale = "atk", pct = 1.6, duration = 2, to = "ally_lowest" } },
				},
			},
			ultimate = {
				target = "enemy_row",
				reach = "any",
				actions = { { kind = "damage", mult = 2.8 } },
				awakened = {
					actions = {
						{ kind = "damage", mult = 2.8, pierce = 0.3 },
						{ kind = "shield", scale = "atk", pct = 1.0, duration = 2, to = "self" },
					},
				},
			},
		},
	},
	naruto = {
		roleMods = { hp = 1.05, atk = 1.05, def = 0.95, spd = 1.0 },
		passive = "persistencia",
		skills = {
			basic = {
				target = "enemy",
				reach = "front",
				actions = { { kind = "damage", mult = 0.55, hits = 2 } },
				awakened = { actions = { { kind = "damage", mult = 0.5, hits = 3 } } },
			},
			active = { target = "enemy", reach = "front", cooldown = 2, actions = { { kind = "damage", mult = 1.9 } } },
			ultimate = {
				target = "enemy_all",
				actions = { { kind = "damage", mult = 2.2 } },
				awakened = {
					actions = {
						{ kind = "damage", mult = 2.2 },
						{ kind = "effect", effect = "defDown", value = 0.2, duration = 2, chance = 0.8 },
					},
				},
			},
		},
	},
	sasuke = {
		roleMods = { hp = 0.95, atk = 1.12, def = 0.9, spd = 1.04 },
		passive = "olhar_analitico",
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.0 } } },
			active = {
				target = "enemy",
				reach = "front",
				cooldown = 2,
				actions = { { kind = "damage", mult = 1.7, pierce = 0.35 } },
			},
			ultimate = {
				target = "enemy",
				reach = "any",
				actions = {
					{ kind = "damage", mult = 2.6 },
					{ kind = "effect", effect = "burn", value = 0.35, duration = 3, chance = 1.0 },
				},
				awakened = {
					actions = {
						{ kind = "damage", mult = 2.6, pierce = 0.25 },
						{ kind = "effect", effect = "burn", value = 0.35, duration = 3, chance = 1.0 },
						{ kind = "shield", scale = "atk", pct = 0.8, duration = 2, to = "self" },
					},
				},
			},
		},
	},
	saitama = {
		roleMods = { hp = 1.1, atk = 1.1, def = 1.0, spd = 0.97 },
		passive = "calma_absoluta",
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 1.05 } } },
			active = {
				target = "enemy",
				reach = "front",
				cooldown = 2,
				actions = { { kind = "damage", mult = 0.45, hits = 5 } },
			},
			ultimate = {
				target = "enemy",
				reach = "front",
				actions = { { kind = "damage", mult = 3.4 } },
				awakened = { actions = { { kind = "damage", mult = 3.4, bonusVsBoss = 0.3 } } },
			},
		},
	},
	garou = {
		roleMods = { hp = 1.0, atk = 1.12, def = 1.0, spd = 1.03 },
		passive = "adaptacao",
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 0.4, hits = 3 } } },
			active = {
				target = "enemy",
				reach = "front",
				cooldown = 2,
				actions = {
					{ kind = "damage", mult = 1.6 },
					{ kind = "effect", effect = "atkDown", value = 0.15, duration = 2, chance = 0.9 },
				},
			},
			ultimate = {
				target = "enemy",
				reach = "front",
				actions = { { kind = "damage", mult = 0.7, hits = 5, rampPerHit = 0.15 } },
			},
		},
	},
	naofumi = {
		roleMods = { hp = 1.45, atk = 0.7, def = 1.5, spd = 0.95 },
		passive = "guardiao",
		skills = {
			basic = { target = "enemy", reach = "front", actions = { { kind = "damage", mult = 0.7 } } },
			active = {
				target = "ally",
				cooldown = 2,
				actions = { { kind = "shield", scale = "def", pct = 2.2, duration = 2 } },
			},
			ultimate = {
				target = "ally_all",
				actions = { { kind = "shield", scale = "def", pct = 1.4, duration = 2 } },
				awakened = {
					actions = {
						{ kind = "shield", scale = "def", pct = 1.4, duration = 2 },
						{ kind = "effect", effect = "taunt", value = 1, duration = 2, chance = 1.0, to = "self" },
					},
				},
			},
		},
	},
	wendy = {
		roleMods = { hp = 1.0, atk = 0.85, def = 1.0, spd = 1.02 },
		passive = "apoio_do_vento",
		skills = {
			basic = { target = "enemy", reach = "any", actions = { { kind = "damage", mult = 0.8 } } },
			active = {
				target = "ally",
				cooldown = 1,
				actions = { { kind = "heal", pct = 2.2 } },
				awakened = { actions = { { kind = "heal", pct = 2.2 }, { kind = "cleanse", count = 1 } } },
			},
			ultimate = {
				target = "ally_all",
				actions = {
					{ kind = "heal", pct = 0.8 },
					{ kind = "effect", effect = "atkUp", value = 0.2, duration = 2, chance = 1.0 },
					{ kind = "effect", effect = "defUp", value = 0.15, duration = 2, chance = 1.0 },
				},
				awakened = {
					actions = {
						{ kind = "heal", pct = 0.8 },
						{ kind = "effect", effect = "atkUp", value = 0.2, duration = 3, chance = 1.0 },
						{ kind = "effect", effect = "defUp", value = 0.15, duration = 3, chance = 1.0 },
					},
				},
			},
		},
	},
}

-- Parâmetros das passivas (números de configuração).
Kits.passives = {
	sem_magia = { effectRes = 0.20 },
	orgulho_real = { dmgUp = 0.10, duration = 2 },
	persistencia = { hitPctOfMaxHp = 0.15, energy = 15 },
	olhar_analitico = { accPerStack = 0.10, maxStacks = 3 },
	calma_absoluta = { controlResist = 0.5 },
	adaptacao = { defPerStack = 0.04, maxStacks = 5 },
	guardiao = { interceptsPerRound = 1 },
	apoio_do_vento = { atkUp = 0.08, duration = 1 },
}

return Kits
