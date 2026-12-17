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
		mods = { asta = { dmgVsShield = 0.12 }, noelle = { shieldPower = 0.12 } },
		triggers = {
			{ kind = "ultShieldPartner", source = "noelle", partner = "asta", scale = "atk", pct = 0.8, duration = 2, everyRounds = 3 },
		},
	},
	B02 = { status = "ativo", mods = { naruto = { atk = 0.12, spd = 0.08 }, sasuke = { atk = 0.12, spd = 0.08 } } },
	B03 = { status = "ativo", mods = { sasuke = { dmg = 0.10, effectRes = 0.08 }, itachi = { effectRes = 0.08 } } },
	B04 = { status = "parcial", mods = { gaara = { shieldPower = 0.12 } }, pending = "Temari +10% contra inimigo lento" },
	B05 = { status = "ativo", mods = { rock_lee = { spd = 0.10 }, naruto = { hp = 0.08 } } },
	B06 = { status = "ativo", mods = { garou = { atk = 0.25, skillDmg = 0.15 } } },
	B07 = { status = "parcial", mods = { goku = { atk = 0.10 }, vegeta = { atk = 0.10 } }, pending = "energia ao parceiro usar ultimate" },
	B08 = { status = "parcial", mods = {}, pending = "invocações de Jin-Woo e proteção de Igris" },
	B09 = { status = "parcial", mods = { gon = { ultDmg = 0.18 }, killua = { spd = 0.10 } }, pending = "energia de Killua no primeiro controle em Gon" },
	B10 = { status = "ativo", mods = { gon = { hp = 0.08 }, kurapika = { supportPower = 0.10 } } },
	B11 = { status = "parcial", mods = { luffy = { hp = 0.10 } }, pending = "Shanks +15% na primeira ultimate" },
	B12 = { status = "parcial", mods = { usopp = { accuracy = 0.10 } }, pending = "Luffy +12% contra marcados" },
	B13 = { status = "parcial", mods = { bakugo = { aoeDmg = 0.10 } }, pending = "Deku +15% na habilidade preparada" },
	B14 = { status = "parcial", mods = { artoria = { shieldPower = 0.10 } }, pending = "Lancer +12% contra defesa alta" },
	B15 = { status = "ativo", mods = { kazuma = { energyGain = 0.12 }, aqua = { healPower = 0.12 } } },
	B16 = { status = "parcial", mods = { naofumi = { shieldPower = 0.10 } }, pending = "Raphtalia +15% após proteção" },
	B17 = { status = "parcial", mods = { rukia = { supportPower = 0.10 } }, pending = "Ichigo +12% contra lentos" },
	B18 = { status = "parcial", mods = { alphonse = { def = 0.12 } }, pending = "Edward contra escudos e reforço" },
	B19 = { status = "ativo", mods = { shinobu = { spd = 0.08 }, tengen = { spd = 0.08 } } },
	B20 = { status = "parcial", mods = { wendy = { buffPower = 0.12 } }, pending = "Natsu +15% ATK após cura de Wendy" },
}
