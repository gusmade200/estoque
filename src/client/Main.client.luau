--!strict
-- Cliente do Pixel Bonds: monta a interface, conversa com o servidor por Remotes e só EXIBE estado.
-- Tudo que vale (dano, recompensas, invocação, equipe) é decidido no servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Profile = require(Shared.Rules.Profile)
local Simulator = require(Shared.Rules.Battle.Simulator)
local Bonds = require(Shared.Rules.Bonds)
local Encounters = require(Shared.Config.Encounters)

local Client = script.Parent
local Kit = require(Client.UI.Kit)
local HUD = require(Client.UI.HUD)
local Screens = require(Client.UI.Screens)

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Request = Remotes:WaitForChild("Request") :: RemoteFunction
local Push = Remotes:WaitForChild("Push") :: RemoteEvent

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "PixelBonds"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- estado local (cópia do que o servidor mandou) ----------------------------------------------------
local state: any = {
	profile = nil,
	speed3 = false,
	battle = nil, -- { id, encounterId, background, snapshot }
	options = { auto = true, speed = 1, paused = false },
	overlay = nil, -- "heroes" | "summon" | "modes" | "result"
	banner = "normal",
	summonResults = nil,
	result = nil,
	selectedSlot = nil,
	decisionActor = nil,
	toast = nil,
}

local function call(action: string, payload: any?): (any, string?)
	local ok, res = pcall(function()
		return Request:InvokeServer(action, payload or {})
	end)
	if not ok or type(res) ~= "table" then
		return nil, "sem resposta do servidor"
	end
	if not res.ok then
		return nil, res.error
	end
	return res.data, nil
end

local render: () -> ()

local function toast(msg: string)
	state.toast = msg
	render()
	task.delay(2.5, function()
		if state.toast == msg then
			state.toast = nil
			render()
		end
	end)
end

-- view model fora de batalha: equipe montada pelas mesmas regras do servidor, só para exibição
local function idleTeam(p: any): ({ any }, { string })
	local ok, sim = pcall(function()
		return Simulator.new({ seed = 1, heroes = Profile.teamSetup(p), enemies = {}, pet = p.team.pet })
	end)
	if not ok then
		return {}, {}
	end
	local snap = sim:snapshot()
	local heroes, ids = {}, {}
	for _, u in snap.units do
		if u.side == "hero" then
			table.insert(heroes, u)
			table.insert(ids, u.id)
		end
	end
	local bondIds = {}
	for _, b in Bonds.active(ids) do
		table.insert(bondIds, b.id)
	end
	return heroes, bondIds
end

local function buildVm(): any
	local p = state.profile
	local vm: any = {
		profile = p,
		options = { auto = state.options.auto, speed = state.options.speed, paused = state.options.paused, speed3 = state.speed3 },
		players = #Players:GetPlayers(),
	}
	local b = state.battle
	if b and b.snapshot then
		local enc = (Encounters :: any)[b.encounterId]
		vm.battle = b.snapshot
		vm.background = b.background
		vm.modeTitle = enc and enc.bossEncounter and "CHEFE" or "BATALHA"
		vm.modeSub = ("%s · RODADA %d"):format(Kit.upper(enc and enc.name or ""), b.snapshot.round or 1)
		vm.selectedUid = state.decisionActor or b.snapshot.current
	else
		vm.modeTitle = "ACAMPAMENTO"
		vm.modeSub = "Escolha JOGAR para batalhar"
		vm.teamUnits, vm.teamBonds = idleTeam(p)
	end
	return vm
end

-- telas -------------------------------------------------------------------------------------------
local function startBattle(encounterId: string)
	local data, err = call("StartBattle", { encounterId = encounterId, auto = state.options.auto, speed = state.options.speed })
	if not data then
		toast(err or "não foi possível começar")
		return
	end
	state.battle = { id = data.battleId, encounterId = data.encounter, background = data.background, snapshot = data.state }
	state.overlay = nil
	state.result = nil
	render()
end

local function setOption(key: string, value: any)
	state.options[key] = value
	if state.battle then
		local payload = { battleId = state.battle.id }
		payload[key] = value
		local _, err = call("BattleOptions", payload)
		if err then
			toast(err)
		end
	end
	render()
end

local function decide(actorUid: number)
	local b = state.battle
	if not b or state.decisionActor ~= actorUid then
		return
	end
	local unit = nil
	for _, u in b.snapshot.units do
		if u.uid == actorUid then
			unit = u
		end
	end
	if not unit then
		return
	end
	-- toque no cartão: ultimate se pronta, senão habilidade se fora de recarga, senão básico
	local skill = unit.ultReady and "ultimate" or (unit.cooldown == 0 and "active" or "basic")
	local _, err = call("Decide", { battleId = b.id, actor = actorUid, skill = skill })
	if err then
		toast(err)
	else
		state.decisionActor = nil
		render()
	end
end

local function modesWindow(root: Instance)
	local win, inner, close = Kit.window(root, "JOGAR", { 560, 220, 800, 560 })
	close.Activated:Connect(function()
		state.overlay = nil
		render()
	end)
	local y = 20
	for _, id in { "treino", "guardiao" } do
		local enc = (Encounters :: any)[id]
		if enc then
			local cleared = state.profile.cleared and state.profile.cleared[id]
			local b = Kit.button(inner, { 30, y, 704, 150 }, Kit.upper(enc.name), id == "guardiao" and Kit.theme.red or Kit.theme.blue, { textSize = 26, name = "Modo_" .. id })
			Kit.text(b, { 0, 100, 704, 30 }, cleared and "Concluído — recompensa normal" or "Primeira vitória: recompensa extra", { size = 14, color = Kit.theme.textGold, align = Enum.TextXAlignment.Center })
			b.Activated:Connect(function()
				startBattle(id)
			end)
			y += 180
		end
	end
	return win
end

local function resultWindow(root: Instance)
	local r = state.result
	local won = r.winner == "hero"
	local _, inner, close = Kit.window(root, won and "VITÓRIA!" or "DERROTA", { 560, 200, 800, 620 })
	local function done()
		state.overlay = nil
		state.result = nil
		state.battle = nil
		render()
	end
	close.Activated:Connect(done)
	Kit.text(inner, { 0, 20, 764, 50 }, ("%d rodadas"):format(r.rounds or 0), { size = 22, color = Kit.theme.textDim, align = Enum.TextXAlignment.Center })
	local rw = r.reward
	local lines = {}
	if rw then
		if rw.gold and rw.gold > 0 then
			table.insert(lines, ("+%d ouro"):format(rw.gold))
		end
		if rw.gems and rw.gems > 0 then
			table.insert(lines, ("+%d gemas"):format(rw.gems))
		end
		if rw.accountXp and rw.accountXp > 0 then
			table.insert(lines, ("+%d XP de conta"):format(rw.accountXp))
		end
		if rw.unitXp and rw.unitXp > 0 then
			table.insert(lines, ("+%d XP por herói"):format(rw.unitXp))
		end
		if rw.firstClear then
			table.insert(lines, "Bônus de primeira vitória!")
		end
	end
	if #lines == 0 then
		table.insert(lines, won and "Sem recompensa adicional" or "Tente outra formação ou elemento")
	end
	for i, line in lines do
		Kit.text(inner, { 0, 70 + i * 56, 764, 50 }, line, { size = 28, color = Kit.theme.textGold, align = Enum.TextXAlignment.Center })
	end
	local ok = Kit.button(inner, { 232, 400, 300, 90 }, "CONTINUAR", Kit.theme.green, { textSize = 28, name = "Continuar" })
	ok.Activated:Connect(done)
end

local function heroesWindow(root: Instance)
	local p = state.profile
	local refs = Screens.heroes(root, { profile = p, selected = state.selectedSlot and p.team.slots[state.selectedSlot] })
	refs.close.Activated:Connect(function()
		state.overlay = nil
		state.selectedSlot = nil
		render()
	end)
	for slot, btn in refs.slots do
		btn.Activated:Connect(function()
			state.selectedSlot = (state.selectedSlot == slot) and nil or slot
			render()
		end)
	end
	for iid, tile in refs.tiles do
		tile.Activated:Connect(function()
			local slot = state.selectedSlot
			if not slot then
				toast("Toque num espaço da formação e depois no herói")
				return
			end
			local slots = table.clone(p.team.slots)
			for s, v in slots do
				if v == iid then
					slots[s] = nil -- herói muda de lugar
				end
			end
			slots[slot] = iid
			local data, err = call("SetTeam", { s1 = slots[1], s2 = slots[2], s3 = slots[3], s4 = slots[4], pet = p.team.pet })
			if data then
				state.profile = data
				state.selectedSlot = nil
			else
				toast(err or "formação recusada")
			end
			render()
		end)
	end
end

local function summonWindow(root: Instance)
	local refs = Screens.summon(root, { profile = state.profile, banner = state.banner, results = state.summonResults })
	refs.close.Activated:Connect(function()
		state.overlay = nil
		state.summonResults = nil
		render()
	end)
	for id, tab in refs.tabs do
		tab.Activated:Connect(function()
			state.banner = id
			state.summonResults = nil
			render()
		end)
	end
	local function buy(count: number)
		local data, err = call("Summon", { banner = state.banner, count = count, requestId = HttpService:GenerateGUID(false) })
		if not data then
			toast(err or "invocação recusada")
			return
		end
		state.profile = data.profile
		state.summonResults = data.results
		render()
	end
	refs.buy1.Activated:Connect(function()
		buy(1)
	end)
	refs.buy10.Activated:Connect(function()
		buy(10)
	end)
end

-- montagem ------------------------------------------------------------------------------------------
render = function()
	gui:ClearAllChildren()
	if not state.profile then
		local f = Kit.frame(gui, { 0, 0, 1920, 1080 }, Kit.theme.panelDark, 0, "Carregando")
		f.Position, f.Size = UDim2.new(), UDim2.fromScale(1, 1)
		Kit.text(f, { 0, 480, 1920, 120 }, "Carregando…", { size = 48, align = Enum.TextXAlignment.Center })
		return
	end
	local root = Kit.frame(gui, { 0, 0, 1920, 1080 }, nil, 1, "Root")
	root.Position = UDim2.fromOffset(Kit.offsetX, Kit.offsetY)
	local refs = HUD.build(root, buildVm())

	refs.nav.jogar.Activated:Connect(function()
		state.overlay = state.battle and nil or "modes"
		render()
	end)
	refs.nav.herois.Activated:Connect(function()
		if state.battle then
			toast("Termine a batalha para mudar a formação")
			return
		end
		state.overlay = "heroes"
		render()
	end)
	for _, id in { "mochila", "pets", "guilda", "missoes", "loja" } do
		refs.nav[id].Activated:Connect(function()
			toast("Em breve")
		end)
	end
	refs.invoke.Activated:Connect(function()
		state.overlay = "summon"
		render()
	end)
	refs.pause.Activated:Connect(function()
		setOption("paused", not state.options.paused)
	end)
	refs.speed.Activated:Connect(function()
		local maxSpeed = state.speed3 and 3 or 2
		setOption("speed", state.options.speed % maxSpeed + 1)
	end)
	refs.auto.Activated:Connect(function()
		setOption("auto", not state.options.auto)
	end)
	for uid, c in refs.cards do
		c.card.Activated:Connect(function()
			decide(uid)
		end)
	end

	if state.overlay == "modes" then
		modesWindow(root)
	elseif state.overlay == "heroes" then
		heroesWindow(root)
	elseif state.overlay == "summon" then
		summonWindow(root)
	elseif state.overlay == "result" and state.result then
		resultWindow(root)
	end
	if state.toast then
		local t = Kit.frame(root, { 660, 960, 600, 70 }, Kit.theme.panelDark, 0.1, "Aviso")
		Kit.pill(t)
		Kit.stroke(t, Kit.theme.gold, 2)
		Kit.text(t, { 0, 0, 600, 70 }, state.toast, { size = 20, align = Enum.TextXAlignment.Center })
	end
end

-- eventos do servidor -------------------------------------------------------------------------------
local pending = false
local function renderSoon()
	if pending then
		return
	end
	pending = true
	task.defer(function()
		pending = false
		render()
	end)
end

Push.OnClientEvent:Connect(function(kind: string, data: any)
	if kind == "profile_ready" and data then
		state.profile = data.profile
		state.speed3 = data.speed3 == true
		renderSoon()
	elseif kind == "battle_events" and state.battle and data.battleId == state.battle.id then
		state.battle.snapshot = data.state
		renderSoon()
	elseif kind == "battle_decision" and state.battle and data.battleId == state.battle.id then
		state.decisionActor = data.actor
		renderSoon()
	elseif kind == "battle_result" and state.battle and data.battleId == state.battle.id then
		if data.profile then
			state.profile = data.profile
		end
		state.result = data
		state.overlay = "result"
		state.decisionActor = nil
		renderSoon()
	end
end)

-- escala da tela ------------------------------------------------------------------------------------
local function rescale()
	local cam = Workspace.CurrentCamera
	if cam then
		Kit.setScreen(cam.ViewportSize.X, cam.ViewportSize.Y)
	end
	renderSoon()
end
local cam = Workspace.CurrentCamera
if cam then
	cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
end
rescale()

-- estado inicial (caso o push de perfil tenha chegado antes deste script)
task.spawn(function()
	local data = call("GetState")
	if data and data.profile then
		state.profile = data.profile
		state.speed3 = data.speed3 == true
		renderSoon()
	end
end)
