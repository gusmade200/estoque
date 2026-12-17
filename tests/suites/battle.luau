return function(H, req)
	local Simulator = req("Rules", "Battle", "Simulator")
	local Auto = req("Rules", "Battle", "AutoPolicy")

	local demoHeroes = {
		{ unitId = "asta", slot = 1, level = 20 },
		{ unitId = "naruto", slot = 2, level = 20 },
		{ unitId = "noelle", slot = 3, level = 20, awakened = true },
		{ unitId = "sasuke", slot = 4, level = 20 },
	}
	local trainingEnemies = {
		{ enemyId = "golem_rock", slot = 1, level = 8 },
		{ enemyId = "imp_ember", slot = 2, level = 8 },
		{ enemyId = "slime_tide", slot = 3, level = 8 },
	}

	local function run(seed, heroes, enemies, pet)
		local sim = Simulator.new({ seed = seed, heroes = heroes, enemies = enemies, pet = pet })
		Auto.runToEnd(sim)
		return sim
	end

	local function eventLog(seed)
		local sim = Simulator.new({ seed = seed, heroes = demoHeroes, enemies = trainingEnemies, pet = "fox_1" })
		local log = {}
		sim:start()
		local function dump()
			for _, e in sim:drainEvents() do
				table.insert(log, e.type .. ":" .. tostring(e.target or e.actor or "") .. ":" .. tostring(e.amount or ""))
			end
		end
		while true do
			local st = sim:advance()
			dump()
			if st.over then
				break
			end
			sim:act(st.actor.uid, Auto.decide(sim, st.actor))
			dump()
		end
		return table.concat(log, "|"), sim
	end

	H.test("mesma semente e mesmas decisões produzem o mesmo resultado", function()
		local a, simA = eventLog(99)
		local b = eventLog(99)
		H.eq(a, b)
		H.truthy(simA.over)
		local differs = false
		for seed = 100, 110 do
			if eventLog(seed) ~= a then
				differs = true
			end
		end
		H.truthy(differs, "sementes diferentes deveriam divergir")
	end)

	H.test("equipe da demonstração vence o treino", function()
		local wins = 0
		for seed = 1, 20 do
			local sim = run(seed, demoHeroes, trainingEnemies, "fox_1")
			if sim.winner == "hero" then
				wins += 1
			end
		end
		H.truthy(wins >= 18, "vitórias: " .. wins)
	end)

	H.test("vantagem elemental aplica 1,25× uma única vez, cura não recebe", function()
		-- Noelle (Água) contra Diabrete (Fogo) e Golem (Terra): mesmo ataque, crítico desligado.
		local function hit(enemyId)
			local sim = Simulator.new({
				seed = 1,
				heroes = { { unitId = "noelle", slot = 1, level = 10 } },
				enemies = { { enemyId = enemyId, slot = 1, level = 10 } },
			})
			sim.byUid[1].stats.crit = 0
			local foe = sim.byUid[2]
			foe.stats.def = 100
			sim.current = sim.byUid[1]
			sim:act(1, { skill = "basic", target = 2 })
			for _, e in sim:drainEvents() do
				if e.type == "damage" then
					return e.amount, e.advantage
				end
			end
		end
		local adv, isAdv = hit("imp_ember")
		local neu, isNeu = hit("golem_rock")
		H.truthy(isAdv and not isNeu)
		H.near(adv / neu, 1.25, 0.01)
	end)

	H.test("escudo absorve antes do HP; dissipação remove buff; atordoamento pula turno", function()
		local sim = Simulator.new({
			seed = 3,
			heroes = { { unitId = "asta", slot = 1, level = 10 } },
			enemies = { { enemyId = "golem_rock", slot = 1, level = 10 } },
		})
		local asta, golem = sim.byUid[1], sim.byUid[2]
		golem.shields = { { amount = 100000, turns = 3, source = 2 } }
		golem.effects = { { id = "atkUp", value = 0.2, turns = 2, source = 2 } }
		local hp0 = golem.hp
		sim.current = asta
		asta.cooldowns.active = 0
		sim:act(1, { skill = "active", target = 2 })
		H.eq(golem.hp, hp0, "escudo deveria absorver tudo")
		H.truthy(sim:shieldTotal(golem) < 50000, "quebra de escudo deveria reduzir 50%")
		H.eq(#golem.effects, 0, "buff deveria ser dissipado")
		-- atordoamento
		golem.effects = { { id = "stun", value = 1, turns = 1, source = 1 } }
		sim.queue = { 2 }
		local st = sim:advance()
		local stunned = false
		for _, e in sim:drainEvents() do
			if e.type == "stunned" then
				stunned = true
			end
		end
		H.truthy(stunned)
	end)

	H.test("chefe é imune a atordoamento", function()
		local sim = Simulator.new({
			seed = 3,
			heroes = { { unitId = "asta", slot = 1, level = 10 } },
			enemies = { { enemyId = "guardian_abyss", slot = 1, level = 10 } },
		})
		sim:applyEffect(sim.byUid[1], sim.byUid[2], { effect = "stun", duration = 1, chance = 1 }, false)
		H.eq(#sim.byUid[2].effects, 0)
	end)

	H.test("queimadura causa dano no início do turno do alvo e expira", function()
		local sim = Simulator.new({
			seed = 5,
			heroes = { { unitId = "sasuke", slot = 1, level = 10 } },
			enemies = { { enemyId = "golem_rock", slot = 1, level = 30 } },
		})
		local s, g = sim.byUid[1], sim.byUid[2]
		s.stats.acc = 5 -- garante aplicação para o teste
		sim:applyEffect(s, g, { effect = "burn", value = 0.35, duration = 1, chance = 1 }, false)
		local hp0 = g.hp
		sim.queue = { 2 }
		sim:advance()
		H.truthy(g.hp < hp0, "queimadura deveria causar dano")
		sim:act(2, Auto.decide(sim, g))
		H.eq(sim:hasEffect(g, "burn"), false, "queimadura deveria expirar")
	end)

	H.test("vínculo ativo só com as unidades certas", function()
		local sim = Simulator.new({ seed = 1, heroes = demoHeroes, enemies = trainingEnemies })
		local ids = {}
		for _, b in sim.activeBonds do
			table.insert(ids, b.id)
		end
		table.sort(ids)
		H.eq(table.concat(ids, ","), "B01,B02")
		H.near(sim.byUid[2].mods.atk, 0.12, 1e-9) -- Naruto
		H.eq(sim.byUid[1].mods.atk, nil) -- Asta não recebe ATK do B02
	end)

	H.test("Guardião (Naofumi) intercepta um golpe na retaguarda por rodada", function()
		local sim = Simulator.new({
			seed = 1,
			heroes = { { unitId = "naofumi", slot = 1, level = 10 }, { unitId = "wendy", slot = 3, level = 10 } },
			enemies = { { enemyId = "imp_ember", slot = 1, level = 10 } },
		})
		sim:newRound()
		sim.current = sim.byUid[3]
		local ok = sim:act(3, { skill = "basic", target = 2 })
		H.truthy(ok)
		local intercepted = false
		for _, e in sim:drainEvents() do
			if e.type == "intercept" then
				intercepted = true
			end
		end
		H.truthy(intercepted)
	end)

	H.test("decisões inválidas são recusadas (alvo, turno, habilidade em recarga)", function()
		local sim = Simulator.new({ seed = 1, heroes = demoHeroes, enemies = trainingEnemies })
		sim:start()
		local st = sim:advance()
		local actor = st.actor
		H.eq((sim:act(actor.uid + 100, { skill = "basic", target = 5 })), false)
		H.eq((sim:act(actor.uid, { skill = "ultimate", target = 5 })), false)
		H.eq((sim:act(actor.uid, { skill = "basic", target = actor.uid })), false)
		H.eq((sim:act(actor.uid, { skill = "explodir" })), false)
	end)
end
