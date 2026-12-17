--!strict
-- Batalhas autoritativas: o servidor simula, decide no automático, valida decisões manuais e envia
-- eventos numerados. A velocidade (1×/2×/3×) só muda a espera entre ações, nunca o resultado.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Combat = require(Shared.Config.Combat)
local ModesConfig = require(Shared.Config.Modes)
local Modes = require(Shared.Rules.Modes)
local Rng = require(Shared.Rules.Rng)
local Simulator = require(Shared.Rules.Battle.Simulator)
local AutoPolicy = require(Shared.Rules.Battle.AutoPolicy)
local Profile = require(Shared.Rules.Profile)

local Net = require(script.Parent.Net)
local ProfileStore = require(script.Parent.ProfileStore)
local Entitlements = require(script.Parent.Entitlements)

local BattleService = {}

type Session = {
	battleId: string,
	mode: string,
	params: any,
	spec: any,
	wave: number, -- infinito: onda atual (1..)
	wavesCleared: number,
	rng: any,
	heroSetup: { any },
	pet: string?,
	sim: any,
	auto: boolean,
	speed: number,
	paused: boolean,
	waiting: any?, -- { actorUid, deadline }
	decision: any?,
	teamIids: { string },
	finished: boolean,
}

local sessions: { [Player]: Session } = {}

local function teamIidsOf(profile: any): { string }
	local out = {}
	for slot = 1, 4 do
		local iid = profile.team.slots[slot]
		if iid then
			table.insert(out, iid)
		end
	end
	return out
end

local function flush(player: Player, s: Session)
	local events = s.sim:drainEvents()
	if #events > 0 then
		Net.push(player, "battle_events", { battleId = s.battleId, events = events, state = s.sim:snapshot() })
	end
end

local function wait(s: Session, seconds: number)
	local t = 0
	while t < seconds or s.paused do
		if s.finished then
			return
		end
		t += task.wait(0.05)
	end
end

local function heroesAlive(sim: any): (number, number)
	local alive, total = 0, 0
	for _, u in sim.units do
		if u.side == "hero" then
			total += 1
			if u.alive then
				alive += 1
			end
		end
	end
	return alive, total
end

local function finish(player: Player, s: Session)
	if s.finished then
		return
	end
	s.finished = true
	local profile = ProfileStore.get(player)
	local alive, total = heroesAlive(s.sim)
	local won = s.sim.winner == "hero"
	local result = {
		won = won,
		waves = s.wavesCleared,
		damage = s.mode == "incursao" and s.sim.metrics.damageBySide.hero or nil,
		alive = alive,
		total = total,
		chapter = s.params.chapter,
		stage = s.params.stage,
		floor = s.spec.floor or s.params.floor,
	}
	if s.mode == "incursao" then
		result.won = true -- a nota é o dano; não existe derrota na incursão
	end
	local reward = nil
	if profile then
		reward = Profile.applyModeResult(profile, s.battleId, s.mode, result, s.teamIids, os.time())
		task.spawn(ProfileStore.save, player, false)
	end
	Net.push(player, "battle_result", {
		battleId = s.battleId,
		mode = s.mode,
		winner = s.sim.winner,
		won = result.won,
		reason = s.sim.reason,
		rounds = s.sim.round,
		waves = s.wavesCleared,
		damage = result.damage,
		metrics = s.sim.metrics,
		reward = reward,
		profile = profile and Profile.view(profile),
	})
	if sessions[player] == s then
		sessions[player] = nil
	end
end

-- Infinito: monta a próxima onda herdando HP (com cura parcial) e energia dos heróis.
local function nextWave(player: Player, s: Session)
	local I = ModesConfig.infinito
	local carry = {}
	for _, u in s.sim.units do
		if u.side == "hero" then
			carry[u.slot] = { hpPct = u.alive and math.min(1, u.hp / u.maxHp + I.healBetweenWaves) or 0, energy = u.energy }
		end
	end
	local heroes = {}
	for _, h in s.heroSetup do
		local c = carry[h.slot]
		local copy = table.clone(h)
		if c then
			copy.hpPct, copy.energy = c.hpPct, c.energy
		end
		table.insert(heroes, copy)
	end
	s.wave += 1
	s.spec = Modes.infiniteWave(s.wave, s.rng)
	s.sim = Simulator.new({ seed = s.rng:nextInt(1, 2 ^ 31 - 2), heroes = heroes, enemies = s.spec.enemies, pet = s.pet })
	Net.push(player, "battle_wave", { battleId = s.battleId, wave = s.wave, name = s.spec.name, state = s.sim:snapshot() })
end

local function run(player: Player, s: Session)
	s.sim:start()
	flush(player, s)
	while player.Parent and not s.finished do
		local st = s.sim:advance()
		flush(player, s)
		if st.over then
			if s.mode == "infinito" and s.sim.winner == "hero" and s.wave < ModesConfig.infinito.maxWaves then
				s.wavesCleared = s.wave
				wait(s, 1.2)
				if s.finished then
					return
				end
				nextWave(player, s)
				s.sim:start()
				flush(player, s)
				continue
			end
			break
		end
		local actor = st.actor
		local decision
		if actor.side == "hero" and not s.auto then
			s.decision = nil
			s.waiting = { actorUid = actor.uid, deadline = os.clock() + Combat.manualDecisionTimeout }
			Net.push(player, "battle_decision", { battleId = s.battleId, actor = actor.uid, timeout = Combat.manualDecisionTimeout })
			while s.decision == nil and not s.auto and not s.finished and os.clock() < s.waiting.deadline do
				task.wait(0.05)
			end
			if s.finished then
				return
			end
			decision = s.decision
			s.waiting = nil
		end
		if decision == nil then
			decision = AutoPolicy.decide(s.sim, actor)
		end
		local ok = s.sim:act(actor.uid, decision)
		if not ok then
			s.sim:act(actor.uid, AutoPolicy.decide(s.sim, actor))
		end
		flush(player, s)
		wait(s, (Combat.actionSeconds :: any)[s.speed] or 1)
	end
	if not s.finished and player.Parent then
		finish(player, s)
	end
end

function BattleService.start(player: Player, payload: any): (any, string?)
	if sessions[player] then
		return nil, "já existe uma batalha em andamento"
	end
	local profile = ProfileStore.get(player)
	if not profile then
		return nil, "perfil não carregado"
	end
	local heroes = Profile.teamSetup(profile)
	if #heroes == 0 then
		return nil, "monte uma equipe primeiro"
	end
	local mode = payload.mode
	local params = { chapter = payload.chapter, stage = payload.stage, floor = payload.floor }
	local now = os.time()
	local rng = Rng.new(Random.new():NextInteger(1, 2 ^ 31 - 2))
	local spec, err = Modes.build(mode, params, profile.modes, now, rng)
	if not spec then
		return nil, err
	end
	if mode == "incursao" and not Profile.consumeRaidAttempt(profile, now) then
		return nil, "sem tentativas hoje"
	end
	if mode == "torre" then
		spec.floor = profile.modes.torre.floor + 1
	end
	local sim = Simulator.new({
		seed = rng:nextInt(1, 2 ^ 31 - 2),
		heroes = heroes,
		enemies = spec.enemies,
		pet = profile.team.pet,
		maxRounds = spec.maxRounds,
	})
	local speed = payload.speed or 1
	if speed == 3 and not Entitlements.has(player, profile, "speed3") then
		speed = 2
	end
	local s: Session = {
		battleId = HttpService:GenerateGUID(false),
		mode = mode,
		params = params,
		spec = spec,
		wave = 1,
		wavesCleared = 0,
		rng = rng,
		heroSetup = heroes,
		pet = profile.team.pet,
		sim = sim,
		auto = payload.auto ~= false,
		speed = speed,
		paused = false,
		waiting = nil,
		decision = nil,
		teamIids = teamIidsOf(profile),
		finished = false,
	}
	sessions[player] = s
	task.spawn(run, player, s)
	return { battleId = s.battleId, mode = mode, name = spec.name, background = spec.background, wave = 1, state = sim:snapshot() }, nil
end

function BattleService.decide(player: Player, payload: any): (any, string?)
	local s = sessions[player]
	if not s or s.battleId ~= payload.battleId then
		return nil, "batalha não encontrada"
	end
	if not s.waiting or s.waiting.actorUid ~= payload.actor then
		return nil, "não é a vez deste herói"
	end
	-- valida antes de aceitar: a simulação recusa alvos e habilidades inválidos
	local actor = s.sim.byUid[payload.actor]
	if not s.sim:skillReady(actor, payload.skill) then
		return nil, "habilidade indisponível"
	end
	s.decision = { skill = payload.skill, target = payload.target }
	return { accepted = true }, nil
end

function BattleService.options(player: Player, payload: any): (any, string?)
	local s = sessions[player]
	if not s or s.battleId ~= payload.battleId then
		return nil, "batalha não encontrada"
	end
	if payload.auto ~= nil then
		s.auto = payload.auto
	end
	if payload.speed ~= nil then
		local profile = ProfileStore.get(player)
		if payload.speed == 3 and not Entitlements.has(player, profile, "speed3") then
			return nil, "3× exige o passe de velocidade"
		end
		s.speed = payload.speed
	end
	if payload.paused ~= nil then
		s.paused = payload.paused -- só a simulação solo admite pausa
	end
	return { auto = s.auto, speed = s.speed, paused = s.paused }, nil
end

function BattleService.forfeit(player: Player, payload: any): (any, string?)
	local s = sessions[player]
	if not s or s.battleId ~= payload.battleId then
		return nil, "batalha não encontrada"
	end
	-- no Infinito, sair = levar as ondas já vencidas; nos outros modos conta como derrota
	s.sim.over, s.sim.winner, s.sim.reason = true, "enemy", s.mode == "infinito" and "saiu" or "desistencia"
	finish(player, s)
	return { ok = true }, nil
end

Players.PlayerRemoving:Connect(function(player)
	local s = sessions[player]
	if s then
		s.finished = true
		sessions[player] = nil
	end
end)

return BattleService
