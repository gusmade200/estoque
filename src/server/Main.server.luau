--!strict
-- Ponto de entrada do servidor: carrega perfis e registra as ações remotas.
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Profile = require(Shared.Rules.Profile)
local Units = require(Shared.Rules.Units)
local Rng = require(Shared.Rules.Rng)

local Services = script.Parent.Services
local Net = require(Services.Net)
local ProfileStore = require(Services.ProfileStore)
local BattleService = require(Services.BattleService)
local Entitlements = require(Services.Entitlements)

local modeEnum = { infinito = true, historia = true, incursao = true, torre = true }
local skillEnum = { kind = "enum", values = { basic = true, active = true, ultimate = true } }

local function stateFor(player: Player): any
	local p = ProfileStore.get(player)
	if not p then
		return nil
	end
	return {
		profile = Profile.view(p),
		storageMode = ProfileStore.mode,
		speed3 = Entitlements.has(player, p, "speed3"),
		playable = Units.playableIds(),
	}
end

Net.handle("GetState", {}, 60, function(player)
	return stateFor(player)
end)

Net.handle("SetTeam", { s1 = "string?", s2 = "string?", s3 = "string?", s4 = "string?", pet = "string?" }, 30, function(player, payload)
	local p = ProfileStore.get(player)
	if not p then
		return nil, "perfil não carregado"
	end
	local ok, err = Profile.setTeam(p, { payload.s1, payload.s2, payload.s3, payload.s4 }, payload.pet)
	if not ok then
		return nil, err
	end
	return Profile.view(p)
end)

Net.handle("Summon", {
	banner = { kind = "enum", values = { normal = true, ouro = true, diamante = true } },
	count = { kind = "range", min = 1, max = 10 },
	requestId = "string",
}, 30, function(player, payload)
	local p = ProfileStore.get(player)
	if not p then
		return nil, "perfil não carregado"
	end
	local rng = Rng.new(Random.new():NextInteger(1, 2 ^ 31 - 2))
	local res, err = Profile.summon(p, payload.banner, payload.count, rng, Units.playableIds(), payload.requestId)
	if not res then
		return nil, err
	end
	task.spawn(ProfileStore.save, player, false)
	res.profile = Profile.view(p)
	return res
end)

Net.handle("Enhance", {
	main = "string",
	materials = { kind = "array", of = "string", max = 5 },
	requestId = "string",
}, 30, function(player, payload)
	local p = ProfileStore.get(player)
	if not p then
		return nil, "perfil não carregado"
	end
	local res, err = Profile.enhance(p, payload.main, payload.materials, payload.requestId)
	if not res then
		return nil, err
	end
	res.profile = Profile.view(p)
	return res
end)

Net.handle("StartBattle", {
	mode = { kind = "enum", values = modeEnum },
	chapter = "integer?",
	stage = "integer?",
	floor = "integer?",
	auto = "boolean?",
	speed = "integer?",
}, 20, function(player, payload)
	if payload.speed ~= nil and (payload.speed < 1 or payload.speed > 3) then
		return nil, "velocidade inválida"
	end
	return BattleService.start(player, payload)
end)

Net.handle("Decide", { battleId = "string", actor = "integer", skill = skillEnum, target = "integer?" }, 120, function(player, payload)
	return BattleService.decide(player, payload)
end)

Net.handle("BattleOptions", { battleId = "string", auto = "boolean?", speed = "integer?", paused = "boolean?" }, 60, function(player, payload)
	if payload.speed ~= nil and (payload.speed < 1 or payload.speed > 3) then
		return nil, "velocidade inválida"
	end
	return BattleService.options(player, payload)
end)

Net.handle("Forfeit", { battleId = "string" }, 20, function(player, payload)
	return BattleService.forfeit(player, payload)
end)

local function onPlayer(player: Player)
	local p = ProfileStore.load(player)
	if p then
		Net.push(player, "profile_ready", stateFor(player))
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end

