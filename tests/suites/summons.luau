return function(H, req)
	local SummonOdds = req("Rules", "SummonOdds")
	local Units = req("Rules", "Units")
	local Rng = req("Rules", "Rng")

	local allIds = {}
	for _, u in Units.all() do
		table.insert(allIds, u.id)
	end

	H.test("Normal com o pool completo: cada Secreto 0,0225% e o Divino 0,005%", function()
		local o = SummonOdds.compute("normal", allIds)
		H.near(o.units.jinwoo, 0.000225, 1e-12)
		H.near(o.units.shanks, 0.000225, 1e-12)
		H.near(o.units.goku, 0.00005, 1e-12)
		H.near(o.tiers.r3, 0.70, 1e-12)
		local total = 0
		for _, p in o.units do
			total += p
		end
		H.near(total, 1, 1e-9)
	end)

	H.test("Ouro multiplica só os pesos raros e normaliza (não é 15× a chance final)", function()
		local o = SummonOdds.compute("ouro", allIds)
		local sum = 70 + 25 + (4.5 + 0.45 + 0.045 + 0.005) * 15
		H.near(o.tiers.divino, 0.005 * 15 / sum, 1e-12)
		H.near(o.tiers.r3, 70 / sum, 1e-12)
		local n = SummonOdds.compute("normal", allIds)
		H.truthy(o.tiers.divino / n.tiers.divino < 15, "chance final não pode ser 15×")
	end)

	H.test("Diamante: grupo raro ≈ 78,9%", function()
		local o = SummonOdds.compute("diamante", allIds)
		local rare = 5 * 75
		H.near(o.rareGroupProbability, rare / (95 + rare), 1e-9)
	end)

	H.test("frequência do sorteio bate com as chances (tolerância estatística)", function()
		local pool = Units.playableIds()
		local o = SummonOdds.compute("normal", pool)
		local rng = Rng.new(12345)
		local n = 200000
		local counts = {}
		for _ = 1, n do
			local _, tier = SummonOdds.roll(o, rng, false)
			counts[tier] = (counts[tier] or 0) + 1
		end
		for tier, p in o.tiers do
			local sigma = math.sqrt(n * p * (1 - p))
			H.near(counts[tier] or 0, n * p, 5 * sigma + 1, tier)
		end
	end)

	H.test("pity garante 5 estrelas ou superior", function()
		local o = SummonOdds.compute("normal", Units.playableIds())
		local rng = Rng.new(7)
		for _ = 1, 2000 do
			local id = SummonOdds.roll(o, rng, true)
			H.truthy(Units.rarityRank(id) >= 3, id)
		end
	end)
end
