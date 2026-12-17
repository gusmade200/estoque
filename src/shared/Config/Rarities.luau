--!strict
-- Tiers: 3 estrelas < 4 estrelas < 5 estrelas < Mítico < Secreto < Divino.
local Rarities = {}

Rarities.order = { "r3", "r4", "r5", "mitico", "secreto", "divino" }

Rarities.rank = { r3 = 1, r4 = 2, r5 = 3, mitico = 4, secreto = 5, divino = 6 }

Rarities.info = {
	r3 = { label = "3 estrelas", stars = 3, badge = nil, color = "9aa4b0" },
	r4 = { label = "4 estrelas", stars = 4, badge = nil, color = "5aa8f0" },
	r5 = { label = "5 estrelas", stars = 5, badge = nil, color = "f0c040" },
	mitico = { label = "Mítico", stars = 0, badge = "MÍTICO", color = "ff5a8a" },
	secreto = { label = "Secreto", stars = 0, badge = "SECRETO", color = "3ae0d0" },
	divino = { label = "Divino", stars = 0, badge = "DIVINO", color = "fff2a8" },
}

-- Atributos base no nível 1, antes do modificador de função da unidade.
Rarities.baseStats = {
	r3 = { hp = 900, atk = 90, def = 60, spd = 95 },
	r4 = { hp = 1050, atk = 105, def = 68, spd = 98 },
	r5 = { hp = 1250, atk = 125, def = 78, spd = 100 },
	mitico = { hp = 1450, atk = 145, def = 88, spd = 103 },
	secreto = { hp = 1650, atk = 165, def = 98, spd = 105 },
	divino = { hp = 1850, atk = 185, def = 108, spd = 107 },
}

-- Pesos de invocação (total base 100). Ver Rules/SummonOdds.
Rarities.summonWeight = { r3 = 70, r4 = 25, r5 = 4.5, mitico = 0.45, secreto = 0.045, divino = 0.005 }

-- Tiers afetados pelo "multiplicador de peso raro" dos banners Ouro e Diamante.
Rarities.rareTier = { r5 = true, mitico = true, secreto = true, divino = true }

-- Elegibilidade inicial de trade/leilão de heróis (marco G); configuração visível.
Rarities.tradeable = { mitico = true, secreto = true, divino = true }

return Rarities
