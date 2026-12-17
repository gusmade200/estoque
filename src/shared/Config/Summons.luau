--!strict
-- Banners. "rareWeightFactor" multiplica só os pesos de 5 estrelas, Mítico, Secreto e Divino,
-- depois normaliza (ver Rules/SummonOdds). Não é "probabilidade final multiplicada".
return {
	banners = {
		normal = { name = "Invocação Normal", cost = 100, currency = "gems", rareWeightFactor = 1, enabled = true },
		ouro = { name = "Invocação Ouro", cost = 1500, currency = "gems", rareWeightFactor = 15, enabled = false, note = "marco C" },
		diamante = { name = "Invocação Diamante", cost = 7500, currency = "gems", rareWeightFactor = 75, enabled = false, note = "marco C" },
	},
	-- Pity: após N invocações seguidas sem 5 estrelas ou superior, a próxima garante esse grupo
	-- (sorteado com os pesos relativos do grupo). Contador por banner, persistido no perfil,
	-- zera ao obter 5 estrelas ou superior.
	pity = { normal = 60, ouro = 20, diamante = 8 },
	maxMulti = 10,
}
