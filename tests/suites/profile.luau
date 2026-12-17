return function(H, req)
	local Profile = req("Rules", "Profile")
	local Units = req("Rules", "Units")
	local Rng = req("Rules", "Rng")

	local function fresh()
		return Profile.new(42)
	end

	H.test("perfil novo tem a equipe inicial e é migração idempotente", function()
		local p = fresh()
		H.eq(#Profile.teamSetup(p), 4)
		local before = #Profile.view(p).units
		Profile.migrate(p)
		Profile.migrate(p)
		H.eq(#Profile.view(p).units, before)
		H.eq(p.version, Profile.VERSION)
	end)

	H.test("migração de perfil antigo cria campos faltantes sem duplicar unidades", function()
		local old = { userId = 1, gems = 10, gold = 0, units = { ["1-1"] = { unitId = "kael", level = 3 } }, team = { slots = {} } }
		Profile.migrate(old)
		Profile.migrate(old)
		H.eq(old.units["1-1"].enhancementLevel, 0)
		H.eq(old.units["1-1"].instanceId, "1-1")
		local n = 0
		for _ in old.units do
			n += 1
		end
		H.eq(n, 1)
	end)

	H.test("invocação gasta uma vez e não deixa saldo negativo", function()
		local p = fresh()
		p.gems = 250
		local res, err = Profile.summon(p, "normal", 3, Rng.new(1), Units.playableIds(), "a")
		H.eq(res, nil)
		H.eq(err, "gemas insuficientes")
		H.eq(p.gems, 250)
		res = Profile.summon(p, "normal", 2, Rng.new(1), Units.playableIds(), "b")
		H.eq(#res.results, 2)
		H.eq(p.gems, 50)
		local again = Profile.summon(p, "normal", 0, Rng.new(1), Units.playableIds(), "b")
		H.eq(again, nil)
		local repeated, e2 = Profile.summon(p, "normal", 1, Rng.new(1), Units.playableIds(), "b")
		H.eq(repeated, nil)
		H.eq(e2, "invocação repetida")
	end)

	H.test("banners Ouro/Diamante desligados no marco A não aceitam compra", function()
		local p = fresh()
		p.gems = 100000
		local res, err = Profile.summon(p, "ouro", 1, Rng.new(1), Units.playableIds(), "x")
		H.eq(res, nil)
		H.eq(err, "banner indisponível")
		H.eq(p.gems, 100000)
	end)

	H.test("pity persiste e garante 5★+ no limite", function()
		local p = fresh()
		p.gems = 100 * 200
		p.pity.normal = 59
		local res = Profile.summon(p, "normal", 1, Rng.new(3), Units.playableIds(), "pity")
		H.truthy(Units.rarityRank(res.results[1].unitId) >= 3)
		H.eq(p.pity.normal, 0)
	end)

	H.test("equipe recusa repetidos, instâncias alheias e pet inválido", function()
		local p = fresh()
		local iids = p.team.slots
		H.eq((Profile.setTeam(p, { iids[1], iids[1] }, nil)), false)
		H.eq((Profile.setTeam(p, { "999-1" }, nil)), false)
		H.eq((Profile.setTeam(p, { iids[1] }, "fox_10")), false)
		H.eq((Profile.setTeam(p, { iids[2], iids[1] }, "fox_1")), true)
	end)

	H.test("recompensa de batalha é concedida uma única vez e primeira vitória só uma vez", function()
		local p = fresh()
		local g0 = p.gems
		local r1 = Profile.applyBattleResult(p, "b1", "treino", true, p.team.slots, 1)
		H.truthy(r1.firstClear)
		H.eq(Profile.applyBattleResult(p, "b1", "treino", true, p.team.slots, 1), nil)
		local r2 = Profile.applyBattleResult(p, "b2", "treino", true, p.team.slots, 2)
		H.eq(r2.firstClear, false)
		H.eq(p.gems, g0 + r1.gems + r2.gems)
	end)

	H.test("aprimoramento: cinco cópias +0 levam a principal de +0 a +5, sem +6", function()
		local p = fresh()
		p.gems = 0
		local main = p.team.slots[1]
		local unitId = p.units[main].unitId
		local mats = {}
		for i = 1, 6 do
			p.nextInstanceSeq += 1
			local iid = "42-x" .. i
			p.units[iid] = { instanceId = iid, unitId = unitId, level = 1, xp = 0, awakened = false, enhancementLevel = 0, locked = false, transactionState = "none", revision = 1 }
			table.insert(mats, iid)
		end
		local r, err = Profile.enhance(p, main, { mats[1], mats[2], mats[3], mats[4], mats[5] }, "op1")
		H.truthy(r, err)
		H.eq(p.units[main].enhancementLevel, 5)
		H.eq(p.units[mats[1]], nil)
		local r2, err2 = Profile.enhance(p, main, { mats[6] }, "op2")
		H.eq(r2, nil)
		H.eq(err2, "limite +5")
		H.truthy(p.units[mats[6]] ~= nil, "material não pode ser consumido em falha")
	end)

	H.test("aprimoramento recusa material errado, favorito, equipado e a própria principal", function()
		local p = fresh()
		local main = p.team.slots[1]
		local other = p.team.slots[2]
		H.eq((Profile.enhance(p, main, { main }, "a")), nil)
		H.eq((Profile.enhance(p, main, { other }, "b")), nil)
		local unitId = p.units[main].unitId
		p.units["42-fav"] = { instanceId = "42-fav", unitId = unitId, level = 1, xp = 0, enhancementLevel = 0, locked = true, transactionState = "none", revision = 1 }
		H.eq((Profile.enhance(p, main, { "42-fav" }, "c")), nil)
		H.truthy(p.units["42-fav"])
		p.units["42-fav"].locked = false
		p.units["42-fav"].transactionState = "leilao"
		H.eq((Profile.enhance(p, main, { "42-fav" }, "d")), nil)
		H.eq(p.units[main].enhancementLevel, 0)
	end)
end
