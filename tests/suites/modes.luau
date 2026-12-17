return function(H, req)
	local Modes = req("Rules", "Modes")
	local MC = req("Config", "Modes")
	local Profile = req("Rules", "Profile")
	local Rng = req("Rules", "Rng")
	local Simulator = req("Rules", "Battle", "Simulator")
	local Auto = req("Rules", "Battle", "AutoPolicy")

	H.test("história: só a primeira fase começa liberada e a seguinte abre ao vencer", function()
		local p = Profile.new(1)
		H.truthy(Modes.storyUnlocked(p.modes, 1, 1))
		H.truthy(not Modes.storyUnlocked(p.modes, 1, 2))
		local spec, err = Modes.build("historia", { chapter = 1, stage = 2 }, p.modes, 0, Rng.new(1))
		H.eq(spec, nil)
		H.eq(err, "fase bloqueada")
		local r = Profile.applyModeResult(p, "b1", "historia", { won = true, chapter = 1, stage = 1, alive = 4, total = 4 }, {}, 10)
		H.truthy(r.firstClear)
		H.eq(r.stars, 3)
		H.truthy(Modes.storyUnlocked(p.modes, 1, 2))
		-- última fase do capítulo 1 libera o capítulo 2
		for st = 2, MC.historia.stagesPerChapter do
			Profile.applyModeResult(p, "c" .. st, "historia", { won = true, chapter = 1, stage = st, alive = 3, total = 4 }, {}, 10)
		end
		H.truthy(Modes.storyUnlocked(p.modes, 2, 1))
	end)

	H.test("história: primeira vitória paga uma vez; repetir paga só o valor de repetição", function()
		local p = Profile.new(1)
		local g0 = p.gems
		Profile.applyModeResult(p, "x1", "historia", { won = true, chapter = 1, stage = 1, alive = 4, total = 4 }, {}, 1)
		local g1 = p.gems
		H.eq(g1 - g0, MC.historia.firstClear.gems)
		local r = Profile.applyModeResult(p, "x2", "historia", { won = true, chapter = 1, stage = 1, alive = 2, total = 4 }, {}, 2)
		H.truthy(not r.firstClear)
		H.eq(p.gems, g1)
		H.eq(p.modes.historia.stars["1-1"], 3) -- estrela não diminui
		H.eq(Profile.applyModeResult(p, "x2", "historia", { won = true, chapter = 1, stage = 1 }, {}, 3), nil)
	end)

	H.test("infinito: ondas ficam mais fortes, chefe a cada 5 e recompensa cresce", function()
		local rng = Rng.new(3)
		local w1, w5, w12 = Modes.infiniteWave(1, rng), Modes.infiniteWave(5, rng), Modes.infiniteWave(12, rng)
		H.eq(#w1.enemies, 3)
		H.truthy(w5.boss)
		H.eq(#w12.enemies, 4)
		H.truthy(w12.enemies[1].level > w1.enemies[1].level)
		local r3, r10 = Modes.infiniteReward(3), Modes.infiniteReward(10)
		H.truthy(r10.gold > r3.gold)
		H.eq(r10.gems, MC.infinito.reward.gems * 2)
	end)

	H.test("infinito: recorde e marcos pagam uma única vez", function()
		local p = Profile.new(1)
		local r = Profile.applyModeResult(p, "i1", "infinito", { won = false, waves = 12 }, {}, 1)
		H.truthy(r.newRecord)
		H.eq(p.modes.infinito.best, 12)
		H.eq(#r.notes, 1) -- marco 10
		local r2 = Profile.applyModeResult(p, "i2", "infinito", { won = false, waves = 11 }, {}, 2)
		H.truthy(not r2.newRecord)
		H.eq(#r2.notes, 0)
	end)

	H.test("infinito: HP e energia passam para a próxima onda", function()
		local p = Profile.new(1)
		local heroes = Profile.teamSetup(p)
		heroes[1].hpPct = 0.5
		heroes[1].energy = 60
		heroes[2].hpPct = 0
		local sim = Simulator.new({ seed = 1, heroes = heroes, enemies = Modes.infiniteWave(2, Rng.new(1)).enemies })
		H.eq(sim.byUid[1].hp, math.floor(sim.byUid[1].maxHp * 0.5 + 0.5))
		H.eq(sim.byUid[1].energy, 60)
		H.truthy(not sim.byUid[2].alive)
	end)

	H.test("incursão: 3 tentativas por dia, renova no dia seguinte, recompensa por faixa de dano", function()
		local p = Profile.new(1)
		local day = 86400 * 100
		for _ = 1, MC.incursao.attemptsPerDay do
			H.truthy(Profile.consumeRaidAttempt(p, day + 10))
		end
		H.truthy(not Profile.consumeRaidAttempt(p, day + 20))
		local _, err = Modes.build("incursao", {}, p.modes, day + 30, Rng.new(1))
		H.eq(err, "sem tentativas hoje")
		H.truthy(Profile.consumeRaidAttempt(p, day + 86400))
		H.eq(Modes.raidTier(0).label, "C")
		H.eq(Modes.raidTier(90000).label, "S")
		local r = Profile.applyModeResult(p, "r1", "incursao", { won = true, damage = 45000 }, {}, day)
		H.eq(r.tier, "A")
		H.eq(p.modes.incursao.best, 45000)
	end)

	H.test("incursão: chefe sobrevive às 10 rodadas e o dano conta", function()
		local p = Profile.new(1)
		for _, inst in p.units do
			inst.level = 30
		end
		local spec = Modes.raidEncounter(86400 * 7)
		local sim = Simulator.new({ seed = 2, heroes = Profile.teamSetup(p), enemies = spec.enemies, maxRounds = spec.maxRounds })
		Auto.runToEnd(sim)
		H.truthy(sim.metrics.damageBySide.hero > 0)
		H.truthy(sim.round <= MC.incursao.maxRounds)
	end)

	H.test("torre: só o próximo andar abre; elemento muda por andar; chefe a cada 10", function()
		local p = Profile.new(1)
		local _, err = Modes.build("torre", { floor = 3 }, p.modes, 0, Rng.new(1))
		H.eq(err, "andar bloqueado")
		local spec = Modes.build("torre", { floor = 1 }, p.modes, 0, Rng.new(1))
		H.eq(spec.element, "agua")
		H.eq(Modes.towerFloor(2).element, "fogo")
		H.truthy(Modes.towerFloor(10).boss)
		for _, e in Modes.towerFloor(4).enemies do
			H.eq(req("Config", "Enemies").defs[e.enemyId].element, "luz")
		end
		Profile.applyModeResult(p, "t1", "torre", { won = true, floor = 1 }, {}, 1)
		H.eq(p.modes.torre.floor, 1)
		local r = Profile.applyModeResult(p, "t2", "torre", { won = true, floor = 1 }, {}, 2)
		H.truthy(not r.firstClear) -- repetir andar não paga de novo
		H.eq(p.modes.torre.floor, 1)
	end)

	H.test("perfil antigo (v1) ganha progresso de modos na migração", function()
		local p = Profile.new(1)
		p.modes = nil
		p.version = 1
		Profile.migrate(p)
		H.eq(p.version, 2)
		H.eq(p.modes.torre.floor, 0)
		Profile.migrate(p)
		H.eq(p.version, 2)
	end)
end
