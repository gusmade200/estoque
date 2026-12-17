--!strict
-- Persistência do perfil com trava de sessão (um servidor por vez), migração e recuperação.
-- Se carregar falhar, o jogador é desconectado: nunca criamos um perfil vazio que sobrescreva o real.
-- Sem acesso a API no Studio, usa memória local e avisa claramente (os dados somem ao sair).
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Profile = require(Shared.Rules.Profile)

local ProfileStore = {}

local STORE_NAME = "PixelBonds_Profiles_v1"
local LOCK_TIMEOUT = 30 * 60 -- trava considerada abandonada após 30 min sem renovação
local AUTOSAVE = 60
local LOAD_ATTEMPTS = 6

local store: DataStore? = nil
ProfileStore.mode = "datastore"

do
	local ok, ds = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		local probeOk, probeErr = pcall(function()
			return ds:GetAsync("__probe")
		end)
		if probeOk then
			store = ds
		elseif RunService:IsStudio() then
			ProfileStore.mode = "memoria"
			warn("[ProfileStore] Studio sem acesso a API (" .. tostring(probeErr) .. "). Usando MEMÓRIA LOCAL: nada será salvo.")
		else
			store = ds -- em produção, falhas transitórias são tratadas por tentativa
		end
	elseif RunService:IsStudio() then
		ProfileStore.mode = "memoria"
	end
end

local profiles: { [Player]: any } = {}
local memory: { [number]: any } = {}
local jobId = game.JobId ~= "" and game.JobId or ("studio-" .. tostring(os.time()))

local function key(userId: number): string
	return "p_" .. userId
end

function ProfileStore.get(player: Player): any
	return profiles[player]
end

local function loadFromStore(userId: number): (boolean, any)
	assert(store)
	for attempt = 1, LOAD_ATTEMPTS do
		local locked = false
		local ok, result = pcall(function()
			return (store :: DataStore):UpdateAsync(key(userId), function(old)
				local now = os.time()
				if old and old.session and old.session.jobId ~= jobId and now - (old.session.time or 0) < LOCK_TIMEOUT then
					locked = true
					return nil -- cancela: outro servidor está com o perfil
				end
				local data = old and old.data or nil
				return { data = data, session = { jobId = jobId, time = now } }
			end)
		end)
		if ok and not locked then
			return true, result and result.data
		end
		if not ok then
			warn(("[ProfileStore] falha ao carregar %d (tentativa %d): %s"):format(userId, attempt, tostring(result)))
		end
		task.wait(locked and 5 or 2 ^ attempt)
	end
	return false, nil
end

function ProfileStore.load(player: Player): any
	local userId = player.UserId
	local data
	if ProfileStore.mode == "memoria" then
		data = memory[userId]
	else
		local ok, loaded = loadFromStore(userId)
		if not ok then
			player:Kick("Não foi possível carregar seu perfil com segurança. Tente novamente em alguns minutos.")
			return nil
		end
		data = loaded
	end
	if data == nil then
		data = Profile.new(userId)
	end
	Profile.migrate(data)
	if player.Parent == nil then
		ProfileStore.save(player, true, data)
		return nil
	end
	profiles[player] = data
	return data
end

function ProfileStore.save(player: Player, release: boolean, override: any?): boolean
	local data = override or profiles[player]
	if not data then
		return false
	end
	local userId = player.UserId
	if ProfileStore.mode == "memoria" then
		memory[userId] = data
		return true
	end
	local ok, err = pcall(function()
		(store :: DataStore):UpdateAsync(key(userId), function(old)
			if old and old.session and old.session.jobId ~= jobId then
				return nil -- perdemos a trava: não sobrescrever o dado de outro servidor
			end
			return { data = data, session = (not release) and { jobId = jobId, time = os.time() } or nil }
		end)
	end)
	if not ok then
		warn(("[ProfileStore] falha ao salvar %d: %s"):format(userId, tostring(err)))
	end
	return ok
end

function ProfileStore.release(player: Player)
	ProfileStore.save(player, true)
	profiles[player] = nil
end

task.spawn(function()
	while true do
		task.wait(AUTOSAVE)
		for player in profiles do
			task.spawn(ProfileStore.save, player, false)
		end
	end
end)

game:BindToClose(function()
	local pending = 0
	for player in profiles do
		pending += 1
		task.spawn(function()
			ProfileStore.save(player, true)
			pending -= 1
		end)
	end
	local t = os.clock()
	while pending > 0 and os.clock() - t < 25 do
		task.wait(0.2)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	ProfileStore.release(player)
end)

return ProfileStore
