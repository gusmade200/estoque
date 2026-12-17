--!strict
-- Batalhas autoritativas: o servidor simula, decide no automático, valida decisões manuais e envia
-- eventos numerados. A velocidade (1×/2×/3×) só muda a espera entre ações, nunca o resultado.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Combat = require(Shared.Config.Combat)
local Encounters = require(Shared.Config.Encounters)
local Simulator = require(Shared.Rules.Battle.Simulator)
local AutoPolicy = require(Shared.Rules.Battle.AutoPolicy)
local Profile = require(Shared.Rules.Profile)

local Net = require(script.Parent.Net)
local ProfileStore = require(script.Parent.ProfileStore)
local Entitlements = require(script.Parent.Entitlements)

local BattleService = {}

type Session = {
	battleId: string,
	encounterId: string,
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

local function finish(player: Player, s: Session)
	s.finished = true
	local profile = ProfileStore.get(player)
	local reward = nil
	if profile then
		reward = Profile.applyBattleResult(profile, s.battleId, s.encounterId, s.sim.winner == "hero", s.teamIids, os.time())
	end
	Net.push(player, "battle_result", {
		battleId = s.battleId,
		encounterId = s.encounterId,
		winner = s.sim.winner,
		reason = s.sim.reason,
		rounds = s.sim.round,
		metrics = s.sim.metrics,
		reward = reward,
		profile = profile and Profile.view(profile),
	})
	if sessions[player] == s then
		sessions[player] = nil
	end
end

local function run(player: Player, s: Session)
	s.sim:start()
	flush(player, s)
	while player.Parent and not s.finished do
		local st = s.sim:advance()
		flush(player, s)
		if st.over then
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
	local enc = (Encounters :: any)[payload.encounterId]
	if not enc then
		return nil, "encontro desconhecido"
	end
	local heroes = Profile.teamSetup(profile)
	if #heroes == 0 then
		return nil, "monte uma equipe primeiro"
	end
	local seed = Random.new():NextInteger(1, 2 ^ 31 - 2)
	local sim = Simulator.new({ seed = seed, heroes = heroes, enemies = enc.enemies, pet = profile.team.pet })
	local speed = payload.speed or 1
	if speed == 3 and not Entitlements.has(player, profile, "speed3") then
		speed = 2
	end
	local s: Session = {
		battleId = HttpService:GenerateGUID(false),
		encounterId = payload.encounterId,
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
	return { battleId = s.battleId, encounter = payload.encounterId, background = enc.background, state = sim:snapshot() }, nil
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
	s.sim.over, s.sim.winner, s.sim.reason = true, "enemy", "desistencia"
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
