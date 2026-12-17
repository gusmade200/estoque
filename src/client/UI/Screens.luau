--!strict
-- Janelas sobre o HUD: Heróis/Formação e Invocação. Só exibem dados; ações viram pedidos ao servidor
-- (quem chama conecta os botões retornados em refs).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rarities = require(Shared.Config.Rarities)
local Elements = require(Shared.Config.Elements)
local Summons = require(Shared.Config.Summons)
local Units = require(Shared.Rules.Units)
local Bonds = require(Shared.Rules.Bonds)
local SummonOdds = require(Shared.Rules.SummonOdds)
local Modes = require(Shared.Rules.Modes)
local ModesConfig = require(Shared.Config.Modes)
local Enemies = require(Shared.Config.Enemies)
local Kit = require(script.Parent.Kit)
local Sprites = require(script.Parent.Parent.Assets.Sprites)

local T = Kit.theme
local Screens = {}

local function rarityColor(r: string): Color3
	return Kit.rgb((Rarities.info :: any)[r].color)
end

local function elementColor(el: string): Color3
	return Kit.rgb((Elements.info :: any)[el].color)
end

-- Sprite da unidade: arte do usuário (ou despertada) se existir; senão, silhueta neutra.
local function unitSprite(unitId: string, awakened: boolean?): string
	if awakened and Sprites.has(unitId .. "_awakened") then
		return unitId .. "_awakened"
	end
	if Sprites.has(unitId) then
		return unitId
	end
	return "sil_" .. Units.get(unitId).element
end
Screens.unitSprite = unitSprite

local function stars(parent: Instance, r: { number }, rarity: string, size: number?)
	local info = (Rarities.info :: any)[rarity]
	if info.badge then
		local chip = Kit.frame(parent, r, rarityColor(rarity), 0, "Selo")
		Kit.pill(chip)
		Kit.vgrad(chip, rarityColor(rarity), 0.25, 0.25)
		Kit.text(chip, { 0, 0, r[3], r[4] }, info.badge, { size = (size or 16) * 0.8, align = Enum.TextXAlignment.Center })
		return
	end
	local s = size or 18
	for i = 1, info.stars do
		Kit.icon(parent, { r[1] + (i - 1) * (s + 2), r[2], s, s }, "icon_star")
	end
end

-- Cartão de unidade (grade e slots). inst = instância do perfil.
local function unitTile(parent: Instance, r: { number }, inst: any, opts: any?): TextButton
	opts = opts or {}
	local def = Units.get(inst.unitId)
	local rc = rarityColor(def.rarity)
	local b = Kit.new("TextButton", { Name = "Unidade_" .. inst.instanceId, Text = "", BorderSizePixel = 0, BackgroundColor3 = elementColor(def.element), Parent = parent })
	Kit.place(b, r)
	local w, h = r[3], r[4]
	local _ = rc
	Kit.skin(b, opts.selected and "ui_card_secreto" or Kit.rarityKey(def.rarity), nil, 2)
	-- fundo do elemento dentro da moldura (chapado, mais escuro)
	Kit.frame(b, { 8, 8, w - 16, h - 48 }, elementColor(def.element):Lerp(T.inset, 0.55), 0, "FundoElemento")
	Kit.icon(b, { 6, 6, w - 12, h - 44 }, unitSprite(inst.unitId, inst.awakened))
	Kit.icon(b, { 8, 8, 26, 26 }, "el_" .. def.element)
	local lvl = "Nv " .. inst.level .. (((inst.enhancement or 0) > 0) and ("  +" .. inst.enhancement) or "")
	Kit.text(b, { w - 110, 8, 102, 26 }, lvl, { size = 13, color = T.textGold, align = Enum.TextXAlignment.Right })
	if inst.awakened then
		Kit.text(b, { w - 60, h - 66, 54, 22 }, "DESP.", { size = 12, color = T.cyan, align = Enum.TextXAlignment.Right })
	end
	local strip = Kit.frame(b, { 8, h - 42, w - 16, 34 }, T.outline, 0.2, "Faixa")
	local nameLabel = Kit.text(strip, { 4, 0, w - 24, 34 }, def.displayName, { size = 13, align = Enum.TextXAlignment.Center })
	nameLabel.TextScaled = #def.displayName > 12 -- nomes longos encolhem para caber
	local lim = Kit.new("UITextSizeConstraint", { MaxTextSize = Kit.S(13 * Kit.textScale), Parent = nameLabel })
	lim.Name = "Limite"
	stars(b, { 10, h - 62, 80, 18 }, def.rarity, 14)
	return b
end
Screens.unitTile = unitTile

local function byInstance(profile: any): { [string]: any }
	local map = {}
	for _, inst in profile.units do
		map[inst.instanceId] = inst
	end
	return map
end

-- HERÓIS / FORMAÇÃO -------------------------------------------------------------------------------
function Screens.heroes(root: Instance, vm: any): any
	local refs: any = { slots = {}, tiles = {} }
	local profile = vm.profile
	local win, inner, close = Kit.window(root, "HERÓIS", { 200, 90, 1520, 930 })
	refs.window, refs.close = win, close
	local insts = byInstance(profile)

	-- coluna esquerda: formação
	local form = Kit.panel(inner, { 16, 16, 560, 560 }, { color = T.panelDark, name = "Formacao" })
	Kit.text(form, { 20, 12, 520, 40 }, "FORMAÇÃO", { size = 24, color = T.textGold })
	local rows = { { label = "FRENTE", slots = { 1, 2 }, y = 70 }, { label = "TRÁS", slots = { 3, 4 }, y = 300 } }
	local teamIds = {}
	for _, row in rows do
		Kit.text(form, { 20, row.y, 200, 30 }, row.label, { size = 16, color = T.textDim })
		for i, slot in row.slots do
			local r = { 20 + (i - 1) * 270, row.y + 34, 250, 190 }
			local iid = profile.team.slots[slot]
			local inst = iid and insts[iid]
			if inst then
				refs.slots[slot] = unitTile(form, r, inst, { selected = vm.selected == iid })
				table.insert(teamIds, inst.unitId)
			else
				local empty = Kit.new("TextButton", { Name = "Vazio_" .. slot, Text = "", BorderSizePixel = 0, BackgroundColor3 = T.inset, BackgroundTransparency = 0.3, Parent = form })
				Kit.place(empty, r)
				Kit.corner(empty, 18)
				Kit.stroke(empty, Color3.new(1, 1, 1), 2, 0.7)
				Kit.text(empty, { 0, 0, r[3], r[4] }, "+", { size = 60, color = T.textDim, align = Enum.TextXAlignment.Center })
				refs.slots[slot] = empty
			end
		end
	end

	-- vínculos da equipe
	local bonds = Kit.panel(inner, { 16, 592, 560, 236 }, { color = T.panelDark, name = "Vinculos" })
	Kit.text(bonds, { 20, 10, 520, 36 }, "VÍNCULOS", { size = 22, color = T.textGold })
	local y = 54
	for _, bond in Bonds.active(teamIds) do
		local chip = Kit.frame(bonds, { 16, y, 528, 50 }, T.green, 0.2, "Ativo_" .. bond.id)
		Kit.pill(chip)
		Kit.text(chip, { 18, 0, 500, 50 }, "ATIVO  ·  " .. Kit.upper(bond.name), { size = 14 })
		y += 58
	end
	for _, p in Bonds.possible(teamIds) do
		if y > 180 then
			break
		end
		local chip = Kit.frame(bonds, { 16, y, 528, 50 }, T.panelLight, 0.3, "Possivel_" .. p.bond.id)
		Kit.pill(chip)
		Kit.text(chip, { 18, 0, 500, 50 }, ("%s — falta %s"):format(Kit.upper(p.bond.name), Units.get(p.missing).displayName), { size = 12, color = T.textDim })
		y += 58
	end

	-- coluna direita: coleção
	local grid = Kit.panel(inner, { 592, 16, 892, 812 }, { color = T.panelDark, name = "Colecao" })
	Kit.text(grid, { 20, 12, 600, 40 }, ("COLEÇÃO  (%d)"):format(#profile.units), { size = 24, color = T.textGold })
	local cols, tw, th, gap = 5, 160, 200, 12
	for i, inst in profile.units do
		if i > 15 then
			break
		end
		local c, rr = (i - 1) % cols, (i - 1) // cols
		local tile = unitTile(grid, { 20 + c * (tw + gap), 64 + rr * (th + gap), tw, th }, inst, { selected = vm.selected == inst.instanceId })
		refs.tiles[inst.instanceId] = tile
	end
	return refs
end

-- INVOCAÇÃO ------------------------------------------------------------------------------------------
function Screens.summon(root: Instance, vm: any): any
	local refs: any = {}
	local profile = vm.profile
	local bannerId = vm.banner or "normal"
	local banner = (Summons.banners :: any)[bannerId]
	local win, inner, close = Kit.window(root, "INVOCAR", { 200, 90, 1520, 930 })
	refs.window, refs.close = win, close

	-- abas de banner
	local tabs = { "normal", "ouro", "diamante" }
	refs.tabs = {}
	for i, id in tabs do
		local bn = (Summons.banners :: any)[id]
		local col = id == bannerId and T.purple or T.panelLight
		local tb = Kit.button(inner, { 16 + (i - 1) * 300, 14, 284, 64 }, Kit.upper(bn.name:gsub("Invocação ", "")), col, { textSize = 18, name = "Aba_" .. id })
		if not bn.enabled then
			Kit.icon(tb, { 240, 14, 32, 32 }, "icon_lock")
		end
		refs.tabs[id] = tb
	end

	-- painel de chances
	local odds = SummonOdds.compute(bannerId, Units.playableIds())
	local op = Kit.panel(inner, { 16, 96, 420, 732 }, { color = T.panelDark, name = "Chances" })
	Kit.text(op, { 20, 12, 380, 40 }, "CHANCES", { size = 22, color = T.textGold })
	local y = 60
	for _, tier in Rarities.order do
		local pct = (odds.tiers :: any)[tier] or 0
		local row = Kit.frame(op, { 16, y, 388, 48 }, rarityColor(tier), 0.75, "Chance_" .. tier)
		Kit.pill(row)
		Kit.text(row, { 16, 0, 220, 48 }, (Rarities.info :: any)[tier].label, { size = 15 })
		Kit.text(row, { 220, 0, 152, 48 }, ("%.3f%%"):format(pct * 100):gsub("%.?0+%%$", "%%"), { size = 15, align = Enum.TextXAlignment.Right })
		y += 56
	end
	local pityLimit = (Summons.pity :: any)[bannerId]
	local pity = (profile.pity or {})[bannerId] or 0
	Kit.text(op, { 20, y + 16, 380, 30 }, "GARANTIA 5 ESTRELAS OU MAIS", { size = 16, color = T.textDim })
	Kit.bar(op, { 20, y + 52, 380, 34 }, pity / pityLimit, T.purple, T.inset, ("%d / %d"):format(pity, pityLimit), 16)
	if not banner.enabled then
		Kit.text(op, { 20, y + 100, 380, 60 }, "Disponível em atualização futura.", { size = 14, color = T.textDim, wrap = true })
	end

	-- resultados
	local res = Kit.panel(inner, { 452, 96, 1032, 586 }, { color = T.panelDark, name = "Resultados" })
	local results = vm.results or {}
	if #results == 0 then
		Kit.text(res, { 0, 0, 1032, 590 }, "Invoque para receber heróis!", { size = 24, color = T.textDim, align = Enum.TextXAlignment.Center })
	end
	for i, r in results do
		local c, rr = (i - 1) % 5, (i - 1) // 5
		local inst = { instanceId = r.instanceId, unitId = r.unitId, level = 1, enhancement = 0 }
		local tile = unitTile(res, { 22 + c * 200, 20 + rr * 280, 186, 262 }, inst)
		if r.pity then
			Kit.text(tile, { 0, 40, 186, 24 }, "GARANTIDO", { size = 12, color = T.textGold, align = Enum.TextXAlignment.Center })
		end
	end

	-- botões de compra
	local cost1, cost10 = banner.cost, banner.cost * 10
	local canBuy = banner.enabled
	refs.buy1 = Kit.button(inner, { 452, 720, 500, 104 }, ("INVOCAR ×1   %d"):format(cost1), canBuy and T.blue or T.panelLight, { textSize = 26, icon = "icon_gema", iconSize = 48, name = "Comprar1" })
	refs.buy10 = Kit.button(inner, { 984, 720, 500, 104 }, ("INVOCAR ×10   %d"):format(cost10), canBuy and Color3.fromRGB(232, 120, 40) or T.panelLight, { textSize = 26, icon = "icon_gema", iconSize = 48, name = "Comprar10" })
	Kit.text(inner, { 452, 690, 1032, 22 }, ("Você tem %d gemas"):format(profile.gems), { size = 14, color = T.textDim, align = Enum.TextXAlignment.Center })
	return refs
end

-- JOGAR: escolha de modo ------------------------------------------------------------------------
-- vm.profile, vm.now (os.time do servidor aproximado), vm.mode (modo aberto em detalhe ou nil),
-- vm.chapter (capítulo aberto na História)
function Screens.modes(root: Instance, vm: any): any
	local refs: any = { modes = {}, stages = {}, chapters = {} }
	local profile = vm.profile
	local prog = profile.modes
	local _, inner, close = Kit.window(root, "JOGAR", { 200, 90, 1520, 930 })
	refs.close = close

	-- cartões dos modos (o Infinito é o principal e ocupa a coluna inteira)
	local function modeCard(r: { number }, id: string, lines: { string }, cta: string, enabled: boolean)
		local info = (ModesConfig.info :: any)[id]
		local col = Kit.rgb(info.color)
		local card = Kit.panel(inner, r, { skin = "ui_panel", name = "Modo_" .. id })
		local head = Kit.frame(card, { 12, 12, r[3] - 24, 120 }, col:Lerp(T.outline, 0.45), 0, "Cabecalho")
		Kit.new("Frame", { Name = "Friso", BackgroundColor3 = col, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -Kit.S(6)), Size = UDim2.new(1, 0, 0, Kit.S(6)), Parent = head })
		Kit.icon(card, { 24, 24, 72, 72 }, info.icon)
		Kit.text(card, { 110, 22, r[3] - 130, 44 }, Kit.upper(info.name), { size = 28, color = T.textGold })
		Kit.text(card, { 110, 66, r[3] - 130, 64 }, info.desc, { size = 14, color = T.text, wrap = true, valign = Enum.TextYAlignment.Top, bold = false })
		local y = 150
		for _, line in lines do
			Kit.text(card, { 24, y, r[3] - 48, 30 }, line, { size = 16, color = T.textDim })
			y += 34
		end
		local b = Kit.button(card, { 24, r[4] - 96, r[3] - 48, 72 }, cta, enabled and col or T.panelLight, { textSize = 24, name = "Jogar_" .. id })
		refs.modes[id] = b
		return card
	end

	local best = prog.infinito.best
	modeCard({ 16, 16, 560, 812 }, "infinito", {
		("Recorde: onda %d"):format(best),
		("Chefe a cada %d ondas"):format(ModesConfig.infinito.bossEvery),
		("Cura de %d%% entre ondas"):format(ModesConfig.infinito.healBetweenWaves * 100),
		"Sair a qualquer momento = levar tudo",
	}, "COMEÇAR", true)
	-- marcos de onda (recompensa em gemas) e inimigos que aparecem
	local inf = refs.modes.infinito.Parent
	Kit.text(inf, { 24, 290, 512, 30 }, "MARCOS DE ONDA", { size = 18, color = T.textGold })
	local marks = {}
	for wave in ModesConfig.infinito.milestones do
		table.insert(marks, wave)
	end
	table.sort(marks)
	for i, wave in marks do
		local cx = 24 + ((i - 1) % 3) * 172
		local cy = 326 + math.floor((i - 1) / 3) * 92
		local chip = Kit.panel(inf, { cx, cy, 160, 82 }, { skin = best >= wave and "ui_card_r5" or "ui_panel_dark", px = 2, name = "Marco_" .. wave })
		Kit.text(chip, { 0, 6, 160, 34 }, ("ONDA %d"):format(wave), { size = 18, align = Enum.TextXAlignment.Center, color = best >= wave and T.textGold or T.text })
		Kit.icon(chip, { 30, 44, 28, 28 }, "icon_gema")
		Kit.text(chip, { 62, 42, 90, 32 }, tostring(ModesConfig.infinito.milestones[wave]), { size = 16 })
	end
	Kit.text(inf, { 24, 518, 512, 30 }, "INIMIGOS", { size = 18, color = T.textGold })
	local shelf = Kit.panel(inf, { 24, 554, 512, 150 }, { skin = "ui_inset", name = "Inimigos" })
	local foes = { "slime_tide", "imp_ember", "golem_rock", "wisp_dawn", "shade_hollow", "guardian_abyss" }
	for i, key in foes do
		Kit.icon(shelf, { 14 + (i - 1) * 82, 22, 78, 110 }, key)
	end

	-- História: capítulo atual e próxima fase
	local nextCh, nextSt = 1, 1
	for ch = 1, #ModesConfig.historia.chapters do
		for st = 1, ModesConfig.historia.stagesPerChapter do
			if Modes.storyUnlocked(prog, ch, st) then
				nextCh, nextSt = ch, st
			end
		end
	end
	local storyCard = modeCard({ 592, 16, 892, 300 }, "historia", {}, ("FASE %d-%d"):format(nextCh, nextSt), true)
	-- trilha de fases do capítulo
	local ch = vm.chapter or nextCh
	local chapter = ModesConfig.historia.chapters[ch]
	Kit.text(storyCard, { 24, 160, 400, 30 }, ("Cap. %d — %s"):format(ch, chapter.name), { size = 16, color = T.textDim })
	for st = 1, ModesConfig.historia.stagesPerChapter do
		local key = Modes.stageKey(ch, st)
		local open = Modes.storyUnlocked(prog, ch, st)
		local stars = prog.historia.stars[key] or 0
		local isBoss = st == ModesConfig.historia.stagesPerChapter
		local node = Kit.new("TextButton", { Name = "Fase_" .. key, Text = "", BorderSizePixel = 0, BackgroundColor3 = open and (isBoss and T.red or T.blue) or T.inset, Parent = storyCard })
		Kit.place(node, { 440 + (st - 1) * 86, 140, 72, 72 })
		Kit.skin(node, open and (isBoss and "ui_card_mitico" or "ui_card_r5") or "ui_panel_dark", nil, 2)
		Kit.text(node, { 0, 0, 72, 60 }, isBoss and "!" or tostring(st), { size = 24, align = Enum.TextXAlignment.Center })
		if stars > 0 then
			Kit.text(node, { 0, 50, 72, 20 }, string.rep("*", stars), { size = 16, color = T.textGold, align = Enum.TextXAlignment.Center })
		end
		refs.stages[st] = { button = node, chapter = ch, stage = st, open = open }
	end

	-- Incursão
	local now = vm.now or os.time()
	local boss = Modes.raidBossForDay(Modes.dayKey(now))
	local left = Modes.raidAttemptsLeft(prog, now)
	local raid = modeCard({ 592, 332, 438, 496 }, "incursao", {
		"Chefe de hoje: " .. (Enemies.defs :: any)[boss].name,
		("Tentativas: %d / %d"):format(left, ModesConfig.incursao.attemptsPerDay),
		("Recorde: %s de dano"):format(tostring(prog.incursao.best)),
	}, left > 0 and "ENFRENTAR" or "VOLTE AMANHÃ", left > 0)
	Kit.icon(raid, { 300, 230, 120, 120 }, (Enemies.defs :: any)[boss].sprite)

	-- Torre
	local floor = prog.torre.floor + 1
	local el = Modes.towerElement(math.min(floor, ModesConfig.torre.maxFloor))
	local tower = modeCard({ 1046, 332, 438, 496 }, "torre", {
		("Próximo andar: %d"):format(floor),
		"Elemento do andar: " .. (Elements.info :: any)[el].label,
		floor % ModesConfig.torre.bossEvery == 0 and "Andar de chefe!" or ("Chefe no andar %d"):format(math.ceil(floor / ModesConfig.torre.bossEvery) * ModesConfig.torre.bossEvery),
	}, ("ANDAR %d"):format(floor), floor <= ModesConfig.torre.maxFloor)
	Kit.icon(tower, { 340, 240, 72, 72 }, "el_" .. el)
	refs.next = { chapter = nextCh, stage = nextSt, floor = floor }
	return refs
end

return Screens
