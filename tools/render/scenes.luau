-- Cenas de prévia: montam view models com dados REAIS do simulador/perfil e chamam o código da UI.
local Scenes = {}

local function battleVm(H, shared, encounterId, turns, seed)
	local Simulator = H.require(shared.Rules.Battle.Simulator)
	local Auto = H.require(shared.Rules.Battle.AutoPolicy)
	local Profile = H.require(shared.Rules.Profile)
	local Encounters = H.require(shared.Config.Encounters)
	local p = Profile.new(1)
	for _, inst in p.units do
		inst.level = 30
	end
	local enc = Encounters[encounterId]
	local sim = Simulator.new({ seed = seed or 4, heroes = Profile.teamSetup(p), enemies = enc.enemies, pet = p.team.pet })
	sim:start()
	local n = 0
	while n < turns do
		local st = sim:advance()
		if st.over then
			break
		end
		sim:act(st.actor.uid, Auto.decide(sim, st.actor))
		n += 1
	end
	local st = sim:advance()
	sim:drainEvents()
	local view = Profile.view(p)
	return {
		profile = view,
		battle = sim:snapshot(),
		background = enc.background,
		modeTitle = encounterId == "guardiao" and "CHEFE" or "TREINO",
		modeSub = ("%s · RODADA %d"):format(enc.name:gsub("Ruínas do Templo — ", ""):upper(), sim.round),
		options = { auto = true, speed = 2, paused = false, speed3 = false },
		players = 1,
		selectedUid = st.actor and st.actor.side == "hero" and st.actor.uid or 1,
	}, sim, p
end

Scenes.battle = function(H, client, shared, root)
	local HUD = H.require(client.UI.HUD)
	local vm = battleVm(H, shared, "guardiao", 9)
	HUD.build(root, vm)
end

Scenes.treino = function(H, client, shared, root)
	local HUD = H.require(client.UI.HUD)
	local vm = battleVm(H, shared, "treino", 5)
	HUD.build(root, vm)
end

Scenes.herois = function(H, client, shared, root)
	local HUD = H.require(client.UI.HUD)
	local Screens = H.require(client.UI.Screens)
	local vm, _, p = battleVm(H, shared, "guardiao", 0)
	HUD.build(root, vm)
	-- coleção de demonstração: algumas cópias extras para mostrar a grade
	local Profile = H.require(shared.Rules.Profile)
	local Rng = H.require(shared.Rules.Rng)
	local Units = H.require(shared.Rules.Units)
	p.gems = 5000
	Profile.summon(p, "normal", 10, Rng.new(11), Units.playableIds(), "demo")
	Screens.heroes(root, { profile = Profile.view(p), selected = p.team.slots[1] })
end

Scenes.invocar = function(H, client, shared, root)
	local HUD = H.require(client.UI.HUD)
	local Screens = H.require(client.UI.Screens)
	local vm, _, p = battleVm(H, shared, "guardiao", 0)
	HUD.build(root, vm)
	local Profile = H.require(shared.Rules.Profile)
	local Rng = H.require(shared.Rules.Rng)
	local Units = H.require(shared.Rules.Units)
	local res = Profile.summon(p, "normal", 10, Rng.new(5), Units.playableIds(), "demo")
	Screens.summon(root, { profile = Profile.view(p), banner = "normal", results = res.results })
end

Scenes.jogar = function(H, client, shared, root)
	local HUD = H.require(client.UI.HUD)
	local Screens = H.require(client.UI.Screens)
	local vm, _, p = battleVm(H, shared, "guardiao", 0)
	vm.battle = nil
	HUD.build(root, vm)
	local Profile = H.require(shared.Rules.Profile)
	-- progresso de exemplo: 3 fases vencidas, recorde 14 no Infinito, andar 6 na torre
	Profile.applyModeResult(p, "d1", "historia", { won = true, chapter = 1, stage = 1, alive = 4, total = 4 }, {}, 1)
	Profile.applyModeResult(p, "d2", "historia", { won = true, chapter = 1, stage = 2, alive = 3, total = 4 }, {}, 1)
	Profile.applyModeResult(p, "d3", "historia", { won = true, chapter = 1, stage = 3, alive = 2, total = 4 }, {}, 1)
	Profile.applyModeResult(p, "d4", "infinito", { won = false, waves = 14 }, {}, 1)
	p.modes.torre.floor = 5
	Screens.modes(root, { profile = Profile.view(p), now = 86400 * 3 })
end

Scenes.infinito = function(H, client, shared, root)
	local HUD = H.require(client.UI.HUD)
	local Simulator = H.require(shared.Rules.Battle.Simulator)
	local Auto = H.require(shared.Rules.Battle.AutoPolicy)
	local Profile = H.require(shared.Rules.Profile)
	local Modes = H.require(shared.Rules.Modes)
	local Rng = H.require(shared.Rules.Rng)
	local p = Profile.new(1)
	for _, inst in p.units do
		inst.level = 30
	end
	local spec = Modes.infiniteWave(7, Rng.new(9))
	local sim = Simulator.new({ seed = 3, heroes = Profile.teamSetup(p), enemies = spec.enemies, pet = p.team.pet })
	sim:start()
	for _ = 1, 6 do
		local st = sim:advance()
		if st.over then
			break
		end
		sim:act(st.actor.uid, Auto.decide(sim, st.actor))
	end
	sim:advance()
	HUD.build(root, {
		profile = Profile.view(p),
		battle = sim:snapshot(),
		background = spec.background,
		modeTitle = "ONDA 7",
		modeSub = ("MODO INFINITO · RODADA %d"):format(sim.round),
		options = { auto = true, speed = 2, paused = false, speed3 = false },
		players = 1,
		selectedUid = 1,
	})
end

return Scenes
