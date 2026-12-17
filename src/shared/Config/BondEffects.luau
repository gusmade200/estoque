--!strict
-- Efeitos numéricos dos vínculos (protótipo; simular antes de fixar).
-- mods: bônus relativos somados por categoria (atk, spd, def, hp, dmg, skillDmg, ultDmg, effectRes,
-- shieldPower, healPower, accuracy, dmgVsShield, aoeDmg). Pontos percentuais (effectRes, accuracy)
-- são aditivos e respeitam o teto do sistema.
-- status "ativo": implementado e testado. "parcial": a parte estática funciona e a condicional
-- descrita em pending ainda não. Ativação sempre por unitId, com duas unidades distintas equipadas.
return {
	B01 = {
		status = "ativo",
		mods = { kael = { dmgVsShield = 0.12 }, lira = { shieldPower = 0.12 } },
		triggers = {
			{ kind = "ultShieldPartner", source = "lira", partner = "kael", scale = "atk", pct = 0.8, duration = 2, everyRounds = 3 },
		},
	},
	B02 = { status = "ativo", mods = { ryo = { atk = 0.12, spd = 0.08 }, brasa = { atk = 0.12, spd = 0.08 } } },
	B03 = { status = "ativo", mods = { brasa = { dmg = 0.10, effectRes = 0.08 }, nyx = { effectRes = 0.08 } } },
	B04 = { status = "parcial", mods = { dunas = { shieldPower = 0.12 } }, pending = "Zéfira +10% contra inimigo lento" },
	B05 = { status = "ativo", mods = { tork = { spd = 0.10 }, ryo = { hp = 0.08 } } },
	B06 = { status = "ativo", mods = { varg = { atk = 0.25, skillDmg = 0.15 } } },
	B07 = { status = "parcial", mods = { helion = { atk = 0.10 }, aurel = { atk = 0.10 } }, pending = "energia ao parceiro usar ultimate" },
	B08 = { status = "parcial", mods = {}, pending = "invocações de Umbra e proteção de Morven" },
	B09 = { status = "parcial", mods = { tamba = { ultDmg = 0.18 }, lumi = { spd = 0.10 } }, pending = "energia de Lumi no primeiro controle em Tamba" },
	B10 = { status = "ativo", mods = { tamba = { hp = 0.08 }, prisma = { supportPower = 0.10 } } },
	B11 = { status = "parcial", mods = { rufo = { hp = 0.10 } }, pending = "Corsa +15% na primeira ultimate" },
	B12 = { status = "parcial", mods = { pita = { accuracy = 0.10 } }, pending = "Rufo +12% contra marcados" },
	B13 = { status = "parcial", mods = { pavio = { aoeDmg = 0.10 } }, pending = "Teo +15% na habilidade preparada" },
	B14 = { status = "parcial", mods = { alvara = { shieldPower = 0.10 } }, pending = "Lancer +12% contra defesa alta" },
	B15 = { status = "ativo", mods = { fino = { energyGain = 0.12 }, ondina = { healPower = 0.12 } } },
	B16 = { status = "parcial", mods = { brom = { shieldPower = 0.10 } }, pending = "Seli +15% após proteção" },
	B17 = { status = "parcial", mods = { neve = { supportPower = 0.10 } }, pending = "Ravel +12% contra lentos" },
	B18 = { status = "parcial", mods = { musgo = { def = 0.12 } }, pending = "Bia contra escudos e reforço" },
	B19 = { status = "ativo", mods = { vespa = { spd = 0.08 }, eco = { spd = 0.08 } } },
	B20 = { status = "parcial", mods = { brisa = { buffPower = 0.12 } }, pending = "Ignar +15% ATK após cura de Brisa" },
}
