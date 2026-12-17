--!strict
-- Tela principal (seção 12): menu lateral, topo (conta, evento, modo, controles, moedas), arena,
-- faixa de vínculos, quatro cartões e botão INVOCAR. Construída a partir de um view model; os
-- eventos (cliques) são conectados por quem chama, usando as referências devolvidas.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rarities = require(Shared.Config.Rarities)
local Units = require(Shared.Rules.Units)
local Bonds = require(Shared.Rules.Bonds)
local Enemies = require(Shared.Config.Enemies)
local ElementResolver = require(Shared.Rules.ElementResolver)
local Elements = require(Shared.Config.Elements)
local Kit = require(script.Parent.Kit)
local Sprites = require(script.Parent.Parent.Assets.Sprites)

local T = Kit.theme
local HUD = {}

-- Pontos dos pés (referência 1920×1080) e escala do sprite.
HUD.heroFeet = { [1] = { 720, 700 }, [2] = { 640, 805 }, [3] = { 470, 680 }, [4] = { 390, 785 } }
HUD.enemyFeet = { [1] = { 1240, 700 }, [2] = { 1320, 805 }, [3] = { 1490, 680 }, [4] = { 1570, 785 } }
HUD.bossFeet = { 1430, 815 }
HUD.petFeet = { 860, 805 }
HUD.spriteScale = 3
HUD.sheetScale = 3

local NAV = {
	{ id = "jogar", label = "JOGAR", icon = "icon_jogar" },
	{ id = "herois", label = "HERÓIS", icon = "icon_herois" },
	{ id = "mochila", label = "MOCHILA", icon = "icon_mochila" },
	{ id = "pets", label = "PETS", icon = "icon_pets" },
	{ id = "guilda", label = "GUILDA", icon = "icon_guilda" },
	{ id = "missoes", label = "MISSÕES", icon = "icon_missoes" },
	{ id = "loja", label = "LOJA", icon = "icon_loja" },
}
HUD.nav = NAV

-- Recorte do rosto usado como retrato provisório até existir o retrato 256×256.
HUD.faceCrop = { 30, 10, 40, 40 }
HUD.bustCrop = { 24, 4, 51, 60 }

-- Recorte do rosto/busto: o da folha do personagem, se existir; senão o genérico.
local function cropOf(key: string, kind: string): { number }
	return Sprites.crop(key, kind) or (kind == "face" and HUD.faceCrop or HUD.bustCrop)
end
HUD.cropOf = cropOf

local function fmt(n: number): string
	if n >= 1e6 then
		return ("%.1fM"):format(n / 1e6)
	elseif n >= 1e4 then
		return ("%.1fK"):format(n / 1e3)
	end
	local s = tostring(math.floor(n))
	return (s:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))
end
HUD.fmt = fmt

local function spriteKey(u: any): string
	if u.side == "enemy" then
		return (Enemies.defs :: any)[u.id].sprite
	end
	if u.awakened and Sprites.has(u.id .. "_awakened") then
		return u.id .. "_awakened"
	end
	if Sprites.has(u.id) then
		return u.id
	end
	return "sil_" .. tostring(u.element) -- sem arte ainda: silhueta neutra
end
HUD.spriteKey = spriteKey

local function rarityBadge(parent: Instance, r: { number }, rarity: string)
	local info = (Rarities.info :: any)[rarity]
	if info.badge then
		local b = Kit.panel(parent, r, { color = (T.rarity :: any)[rarity], stroke = T.outline, thickness = 2, corner = 3, name = "Selo" })
		Kit.text(b, { 0, 0, r[3], r[4] }, info.badge, { size = 12, align = Enum.TextXAlignment.Center })
	else
		for i = 1, info.stars do
			Kit.icon(parent, { r[1] + (i - 1) * (r[4] - 2), r[2], r[4], r[4] }, "icon_star")
		end
	end
end
HUD.rarityBadge = rarityBadge

-- menu lateral -------------------------------------------------------------------------------------
local function buildNav(root: Instance, refs: any)
	refs.nav = {}
	for i, item in NAV do
		local y = 108 + (i - 1) * 132
		local b = Kit.new("TextButton", { Name = "Nav_" .. item.id, BackgroundColor3 = (T.nav :: any)[item.id], Text = "", BorderSizePixel = 0, Parent = root })
		Kit.place(b, { 22, y, 136, 120 })
		local c = (T.nav :: any)[item.id]
		Kit.skin(b, "ui_btn", c)
		Kit.icon(b, { 36, 8, 64, 64 }, item.icon)
		Kit.text(b, { 0, 72, 136, 30 }, item.label, { size = 16, align = Enum.TextXAlignment.Center })
		refs.nav[item.id] = b
	end
end

-- topo ---------------------------------------------------------------------------------------------
local function buildTop(root: Instance, vm: any, refs: any)
	local p = vm.profile
	-- conta
	local acc = Kit.panel(root, { 180, 14, 400, 78 }, { name = "Conta" })
	Kit.text(acc, { 14, 6, 120, 22 }, "NÍVEL", { size = 12, color = T.textDim })
	Kit.text(acc, { 14, 26, 120, 44 }, tostring(p.accountLevel), { size = 34, color = T.textGold })
	local pct = p.accountXp / math.max(1, p.accountXpToNext)
	local _, xpText = Kit.bar(acc, { 128, 24, 256, 30 }, pct, T.purple:Lerp(T.cyan, 0.2), T.inset, ("%s / %s XP"):format(fmt(p.accountXp), fmt(p.accountXpToNext)), 14)
	refs.xpText = xpText
	-- evento mundial (marco E): só identificado em desenvolvimento
	local ev = Kit.panel(root, { 180, 102, 400, 40 }, { color = Color3.fromRGB(120, 30, 40), stroke = T.red, thickness = 2, name = "ChefeMundial" })
	Kit.text(ev, { 12, 0, 380, 40 }, vm.worldBossText or "CHEFE MUNDIAL · EM BREVE (DEV)", { size = 14 })

	-- modo/onda
	local mode = Kit.panel(root, { 740, 10, 440, 100 }, { name = "Modo" })
	Kit.text(mode, { 0, 8, 440, 50 }, vm.modeTitle or "PREPARAÇÃO", { size = 30, align = Enum.TextXAlignment.Center, color = T.textGold })
	refs.modeSub = Kit.text(mode, { 0, 60, 440, 30 }, vm.modeSub or "", { size = 14, align = Enum.TextXAlignment.Center, color = T.textDim })

	-- controles
	local o = vm.options or { auto = true, speed = 1, paused = false, speed3 = false }
	refs.pause = Kit.button(root, { 690, 122, 180, 58 }, o.paused and "RETOMAR" or "PAUSA", T.purple, { name = "Pausa" })
	local speedLabel = (o.speed or 1) .. "×"
	refs.speed = Kit.button(root, { 880, 122, 180, 58 }, "» " .. speedLabel, T.blue, { name = "Velocidade" })
	if not o.speed3 then
		Kit.icon(refs.speed, { 146, 6, 26, 26 }, "icon_lock")
	end
	refs.auto = Kit.button(root, { 1070, 122, 220, 58 }, "AUTOMÁTICO", o.auto and T.green or Color3.fromRGB(90, 90, 110), { name = "Automatico" })

	-- moedas
	local cur = Kit.panel(root, { 1410, 12, 490, 70 }, { name = "Moedas" })
	Kit.icon(cur, { 14, 14, 42, 42 }, "icon_gema")
	refs.gems = Kit.text(cur, { 62, 0, 170, 70 }, fmt(p.gems), { size = 26, color = Color3.fromRGB(255, 120, 190) })
	Kit.icon(cur, { 236, 14, 42, 42 }, "icon_ouro")
	refs.gold = Kit.text(cur, { 284, 0, 140, 70 }, fmt(p.gold), { size = 26, color = T.textGold })
	refs.shop = Kit.button(cur, { 428, 10, 50, 50 }, "+", T.green, { textSize = 26, name = "Loja" })
	-- jogadores / estatísticas (recolhidos)
	refs.players = Kit.button(root, { 1560, 94, 340, 54 }, "JOGADORES  " .. tostring(vm.players or 1), T.panelLight, { textSize = 18, name = "Jogadores" })
	refs.stats = Kit.button(root, { 1600, 156, 300, 46 }, "ESTATÍSTICAS", T.panelLight, { textSize = 14, name = "Estatisticas" })
end

-- arena --------------------------------------------------------------------------------------------
local function buildUnit(arena: Instance, u: any, refs: any)
	local key = spriteKey(u)
	local w, h = Sprites.size(key)
	local sc = HUD.spriteScale
	local feet = u.side == "hero" and HUD.heroFeet[u.slot] or HUD.enemyFeet[u.slot]
	if u.boss then
		feet = HUD.bossFeet
	end
	-- personagens com folha própria têm quadro menor e mais detalhado: escala maior
	if Sprites.sheet(key) then
		sc = HUD.sheetScale
	end
	local pvx, pvy = Sprites.pivot(key)
	local holder = Kit.frame(arena, { feet[1] - pvx * sc, feet[2] - pvy * sc, w * sc, h * sc }, nil, 1, "Unit_" .. u.uid)
	local img = Kit.icon(holder, { 0, 0, w * sc, h * sc }, key)
	img.Name = "Sprite"
	img:SetAttribute("SheetKey", Sprites.sheet(key) and key or nil)
	if u.side == "enemy" then
		-- inimigos olham para a esquerda: ImageRectSize negativo espelha na horizontal
		img.ImageRectOffset = Vector2.new(w, 0)
		img.ImageRectSize = Vector2.new(-w, h)
	end
	if not u.alive then
		img.ImageTransparency = 0.7
	end
	-- barra de HP pequena sobre a cabeça, ícone elemental e escudo
	local barW = u.boss and 0 or 150
	local unitRefs: any = { holder = holder, sprite = img }
	if barW > 0 then
		local top = u.side == "hero" and 6 * sc or 10 * sc
		Kit.icon(holder, { w * sc / 2 - barW / 2 - 30, top - 4, 28, 28 }, "el_" .. u.element)
		local fill, txt = Kit.bar(holder, { w * sc / 2 - barW / 2, top, barW, 22 }, u.hp / u.maxHp, T.hp, T.hpBack, fmt(u.hp), 13)
		unitRefs.hpFill, unitRefs.hpText = fill, txt
		if (u.shield or 0) > 0 then
			Kit.text(holder, { w * sc / 2 + barW / 2 + 4, top - 2, 120, 26 }, "+" .. fmt(u.shield), { size = 12, color = T.shield })
		end
		if #u.effects > 0 then
			local labels = {}
			for _, e in u.effects do
				table.insert(labels, (HUD.effectShort :: any)[e.id] or e.id)
			end
			Kit.text(holder, { w * sc / 2 - barW / 2, top - 26, 260, 22 }, table.concat(labels, " "), { size = 11, color = T.textGold })
		end
	end
	refs.units[u.uid] = unitRefs
end

HUD.effectShort = {
	atkUp = "ATK↑",
	atkDown = "ATK↓",
	defUp = "DEF↑",
	defDown = "DEF↓",
	dmgUp = "DANO↑",
	spdUp = "VEL↑",
	burn = "QUEIM",
	poison = "VENENO",
	stun = "ATORD",
	taunt = "PROVOC",
}

local function buildBossBar(root: Instance, u: any, refs: any)
	local panel = Kit.panel(root, { 1180, 222, 700, 86 }, { name = "BarraChefe", color = T.panelDark })
	Kit.icon(panel, { 12, 10, 36, 36 }, "el_" .. u.element)
	Kit.text(panel, { 56, 6, 460, 40 }, Kit.upper(u.name), { size = 20, color = T.textGold })
	Kit.text(panel, { 470, 6, 216, 40 }, Kit.upper(ElementResolver.label(u.element)), { size = 14, align = Enum.TextXAlignment.Right, color = T.textDim })
	local pct = u.hp / u.maxHp
	local fill, txt = Kit.bar(panel, { 12, 50, 676, 26 }, pct, T.red, Color3.fromRGB(60, 16, 20), ("%s / %s  (%d%%)"):format(fmt(u.hp), fmt(u.maxHp), math.floor(pct * 100 + 0.5)), 13)
	refs.bossFill, refs.bossText = fill, txt
end

local function buildTurnOrder(root: Instance, vm: any, refs: any)
	local b = vm.battle
	if not b or #b.queue == 0 and not b.current then
		return
	end
	local list = {}
	if b.current then
		table.insert(list, b.current)
	end
	for _, uid in b.queue do
		table.insert(list, uid)
	end
	local byUid = {}
	for _, u in b.units do
		byUid[u.uid] = u
	end
	-- prévia da próxima rodada: vivos por velocidade (o servidor recalcula; isto é só exibição)
	local nextRound = {}
	for _, u in b.units do
		if u.hp > 0 then
			table.insert(nextRound, u)
		end
	end
	table.sort(nextRound, function(a, c)
		if (a.spd or 0) ~= (c.spd or 0) then
			return (a.spd or 0) > (c.spd or 0)
		end
		return a.uid < c.uid
	end)
	for _, u in nextRound do
		table.insert(list, u.uid)
	end
	local x = 690
	for i, uid in list do
		if i > 9 then
			break
		end
		local u = byUid[uid]
		if u then
			local box = Kit.panel(root, { x, 194, 56, 56 }, {
				color = u.side == "hero" and T.panelLight or Color3.fromRGB(80, 30, 40),
				stroke = i == 1 and T.cyan or T.outline,
				thickness = i == 1 and 4 or 2,
				name = "Ordem" .. i,
			})
			if u.side == "hero" then
				local fk = spriteKey(u)
				Kit.crop(box, { 2, 2, 52, 52 }, fk, cropOf(fk, "face"))
			else
				Kit.icon(box, { 4, 4, 48, 48 }, spriteKey(u))
			end
			x += 62
		end
	end
end

-- vínculos e cartões -------------------------------------------------------------------------------
local function buildBonds(root: Instance, vm: any, refs: any)
	local b = vm.battle
	local bondIds = b and b.bonds or vm.teamBonds or {}
	local x = 180
	Kit.text(root, { x, 774, 170, 40 }, "VÍNCULOS", { size = 14, color = T.textGold })
	x += 150
	refs.bondChips = {}
	for _, id in bondIds do
		local bond = Bonds.get(id)
		local chip = Kit.new("TextButton", { Name = "Vinculo_" .. id, BackgroundColor3 = T.panelDark, Text = "", BorderSizePixel = 0, Parent = root })
		Kit.place(chip, { x, 772, 390, 44 })
		Kit.skin(chip, "ui_card_r5", nil, 2)
		for i, uid in bond.unitIds do
			local box = Kit.frame(chip, { 6 + (i - 1) * 40, 6, 34, 32 }, T.inset, 0, "Rosto")
			local fk = Sprites.has(uid) and uid or "sil_" .. tostring(Units.get(uid) and Units.get(uid).element or "agua")
			Kit.crop(box, { 0, 0, 32, 32 }, fk, cropOf(fk, "face"))
		end
		Kit.text(chip, { 90, 0, 296, 44 }, Kit.upper(bond.name), { size = 12 })
		refs.bondChips[id] = chip
		x += 404
	end
	if #bondIds == 0 then
		Kit.text(root, { x, 774, 600, 40 }, "nenhum vínculo ativo", { size = 12, color = T.textDim })
	end
end

local function buildCard(root: Instance, u: any, x: number, selected: boolean, refs: any)
	local rarity = u.rarity or "r3"
	local border = selected and T.cyan or (T.rarity :: any)[rarity]
	local card = Kit.new("TextButton", { Name = "Cartao_" .. u.uid, BackgroundColor3 = T.panelDark, Text = "", BorderSizePixel = 0, Parent = root })
	Kit.place(card, { x, 826, 362, 236 })
	Kit.skin(card, selected and "ui_card_secreto" or Kit.rarityKey(rarity))
	local _ = border
	-- retrato
	local einfo = (Elements.info :: any)[u.element]
	local pf = Kit.frame(card, { 14, 14, 132, 156 }, einfo and Kit.rgb(einfo.color):Lerp(T.inset, 0.7) or T.inset, 0, "Retrato")
	Kit.stroke(pf, T.outline, 3)
	local pk = spriteKey(u)
	Kit.crop(pf, { 0, 0, 132, 156 }, pk, cropOf(pk, "bust"))
	Kit.icon(card, { 14, 14, 30, 30 }, "el_" .. u.element)
	if (u.enhancement or 0) > 0 then
		local plus = Kit.panel(card, { 94, 132, 50, 32 }, { color = T.blue, stroke = T.outline, thickness = 2, name = "Mais" })
		Kit.text(plus, { 0, 0, 50, 32 }, "+" .. u.enhancement, { size = 14, align = Enum.TextXAlignment.Center })
	end
	if u.awakened then
		Kit.text(card, { 14, 140, 80, 26 }, "AWK", { size = 13, color = T.textGold })
	end
	-- dados
	Kit.text(card, { 156, 10, 200, 26 }, u.name, { size = 12, wrap = true, valign = Enum.TextYAlignment.Top })
	rarityBadge(card, { 156, 42, 0, 20 }, rarity)
	Kit.text(card, { 262, 40, 96, 24 }, "Nv " .. tostring(u.level or 1), { size = 13, color = T.textGold, align = Enum.TextXAlignment.Right })
	local _, hpT = Kit.bar(card, { 156, 74, 196, 32 }, u.hp / u.maxHp, T.hp, T.hpBack, ("%s / %s"):format(fmt(u.hp), fmt(u.maxHp)), 12)
	local enFill = Kit.bar(card, { 156, 114, 196, 18 }, u.energy / u.energyMax, T.energy, T.energyBack)
	local ult
	if not u.alive then
		ult = Kit.panel(card, { 156, 140, 196, 30 }, { color = Color3.fromRGB(70, 70, 80), stroke = T.outline, thickness = 2, name = "Ult" })
		Kit.text(ult, { 0, 0, 196, 30 }, "DERROTADO", { size = 12, align = Enum.TextXAlignment.Center })
	elseif u.ultReady then
		ult = Kit.panel(card, { 156, 140, 196, 30 }, { color = Color3.fromRGB(232, 140, 40), stroke = T.outline, thickness = 2, name = "Ult" })
		Kit.text(ult, { 0, 0, 196, 30 }, "PRONTO", { size = 14, align = Enum.TextXAlignment.Center })
	else
		Kit.text(card, { 156, 140, 196, 30 }, ("ULT %d%%"):format(math.floor(u.energy / u.energyMax * 100)), { size = 12, color = T.textDim, align = Enum.TextXAlignment.Center })
	end
	if u.cooldown and u.cooldown > 0 then
		Kit.text(card, { 10, 182, 340, 24 }, ("HABILIDADE EM %d TURNO(S)"):format(u.cooldown), { size = 10, color = T.textDim })
	else
		Kit.text(card, { 10, 182, 340, 24 }, "HABILIDADE PRONTA", { size = 10, color = T.hp })
	end
	Kit.text(card, { 10, 206, 340, 24 }, Units.get(u.id) and Units.get(u.id).role or "", { size = 9, color = T.textDim })
	refs.cards[u.uid] = { card = card, hpText = hpT, energy = enFill }
end

local function buildInvoke(root: Instance, refs: any)
	local b = Kit.new("TextButton", { Name = "Invocar", BackgroundColor3 = Color3.fromRGB(232, 176, 56), Text = "", BorderSizePixel = 0, Parent = root })
	Kit.place(b, { 1690, 836, 212, 220 })
	Kit.skin(b, "ui_btn", Color3.fromRGB(240, 176, 56), 4)
	Kit.icon(b, { 46, 22, 120, 120 }, "icon_orb")
	Kit.text(b, { 0, 148, 212, 48 }, "INVOCAR", { size = 26, align = Enum.TextXAlignment.Center })
	refs.invoke = b
end

-- Constrói a tela inteira. vm.battle = snapshot do simulador (ou nil fora de batalha).
function HUD.build(root: Instance, vm: any): any
	local refs: any = { units = {}, cards = {} }
	local bg = Kit.new("ImageLabel", { Name = "Cenario", BackgroundTransparency = 1, Parent = root })
	Kit.place(bg, { 0, 0, 1920, 1080 })
	local bgKey = vm.background or "bg_temple"
	Sprites.apply(bg, Sprites.has(bgKey) and bgKey or "bg_temple") -- cenário sem arte ainda usa o templo
	Kit.frame(root, { 0, 0, 1920, 260 }, Color3.fromRGB(10, 6, 24), 0.55, "SombraTopo")
	Kit.frame(root, { 0, 760, 1920, 320 }, Color3.fromRGB(10, 6, 24), 0.35, "SombraBase")

	local arena = Kit.frame(root, { 0, 0, 1920, 1080 }, nil, 1, "Arena")
	refs.arena = arena
	local b = vm.battle
	local heroes = {}
	if b then
		for _, u in b.units do
			buildUnit(arena, u, refs)
			if u.side == "hero" then
				table.insert(heroes, u)
			elseif u.boss then
				buildBossBar(root, u, refs)
			end
		end
		if b.pet then
			local pw, ph = Sprites.size(b.pet)
			local f = HUD.petFeet
			Kit.icon(arena, { f[1] - pw * 1.25, f[2] - ph * 2.5, pw * 2.5, ph * 2.5 }, b.pet).Name = "Pet"
		end
	else
		heroes = vm.teamUnits or {}
		for _, u in heroes do
			buildUnit(arena, u, refs)
		end
	end
	buildNav(root, refs)
	buildTop(root, vm, refs)
	buildTurnOrder(root, vm, refs)
	buildBonds(root, vm, refs)
	table.sort(heroes, function(a, c)
		return a.slot < c.slot
	end)
	for i, u in heroes do
		buildCard(root, u, 180 + (i - 1) * 374, vm.selectedUid == u.uid, refs)
	end
	buildInvoke(root, refs)
	return refs
end

return HUD
