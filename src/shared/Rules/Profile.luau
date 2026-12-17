--!strict
-- Operações puras sobre o perfil do jogador. Só o servidor chama as funções que alteram o perfil;
-- cada operação valida tudo antes de mudar qualquer campo (falha = perfil intacto).
local Config = script.Parent.Parent.Config
local Combat = require(Config.Combat)
local Progression = require(Config.Progression)
local Summons = require(Config.Summons)
local Pets = require(Config.Pets)
local Encounters = require(Config.Encounters)
local Units = require(script.Parent.Units)
local SummonOdds = require(script.Parent.SummonOdds)

local Profile = {}

Profile.VERSION = 1
Profile.MAX_GRANT_LOG = 500

local function newInstance(p: any, unitId: string, provenance: string): any
	p.nextInstanceSeq += 1
	local iid = ("%d-%d"):format(p.userId, p.nextInstanceSeq)
	local inst = {
		instanceId = iid,
		unitId = unitId,
		ownerUserId = p.userId,
		level = 1,
		xp = 0,
		awakened = false,
		enhancementLevel = 0,
		locked = false,
		transactionState = "none",
		provenance = provenance,
		revision = 1,
	}
	p.units[iid] = inst
	return inst
end

function Profile.new(userId: number): any
	local p = {
		version = Profile.VERSION,
		userId = userId,
		gems = Progression.starter.gems,
		gold = Progression.starter.gold,
		accountLevel = 1,
		accountXp = 0,
		units = {},
		nextInstanceSeq = 0,
		team = { slots = {}, pet = Progression.starter.pet },
		pets = { [Progression.starter.pet] = true },
		pity = { normal = 0, ouro = 0, diamante = 0 },
		grants = {},
		grantOrder = {},
		cleared = {},
		stats = { pulls = 0, battles = 0, wins = 0 },
	}
	for slot, unitId in Progression.starter.units do
		local inst = newInstance(p, unitId, "inicial")
		inst.level = Progression.starter.level
		inst.awakened = (Progression.starter.awakened :: any)[unitId] == true
		p.team.slots[slot] = inst.instanceId
	end
	return p
end

-- Migração determinística e idempotente (rodar duas vezes não muda nada).
function Profile.migrate(p: any): any
	p.version = p.version or 0
	if p.version < 1 then
		p.units = p.units or {}
		p.nextInstanceSeq = p.nextInstanceSeq or 0
		for key, inst in p.units do
			inst.enhancementLevel = inst.enhancementLevel or 0
			inst.transactionState = inst.transactionState or "none"
			inst.revision = inst.revision or 1
			if not inst.instanceId then
				inst.instanceId = key
			end
		end
		p.pity = p.pity or { normal = 0, ouro = 0, diamante = 0 }
		p.grants = p.grants or {}
		p.grantOrder = p.grantOrder or {}
		p.cleared = p.cleared or {}
		p.stats = p.stats or { pulls = 0, battles = 0, wins = 0 }
		p.version = 1
	end
	return p
end

-- concessões únicas -----------------------------------------------------------------------------

function Profile.hasGrant(p: any, grantId: string): boolean
	return p.grants[grantId] ~= nil
end

local function recordGrant(p: any, grantId: string, at: number)
	p.grants[grantId] = at
	table.insert(p.grantOrder, grantId)
	-- mantém o histórico limitado; IDs de primeira vitória ficam também em p.cleared
	while #p.grantOrder > Profile.MAX_GRANT_LOG do
		local old = table.remove(p.grantOrder, 1)
		p.grants[old] = nil
	end
end

-- moedas ----------------------------------------------------------------------------------------

function Profile.canSpend(p: any, currency: string, amount: number): boolean
	return (currency == "gems" or currency == "gold") and amount >= 0 and amount % 1 == 0 and p[currency] >= amount
end

-- equipe ----------------------------------------------------------------------------------------

function Profile.setTeam(p: any, slots: { any }, petId: any): (boolean, string?)
	if type(slots) ~= "table" then
		return false, "equipe inválida"
	end
	local seenUnit, seenInst = {}, {}
	local clean = {}
	for slot = 1, 4 do
		local iid = slots[slot]
		if iid ~= nil then
			if type(iid) ~= "string" then
				return false, "instância inválida"
			end
			local inst = p.units[iid]
			if not inst then
				return false, "instância não pertence ao jogador"
			end
			if inst.transactionState ~= "none" then
				return false, "unidade reservada em outra operação"
			end
			if seenInst[iid] then
				return false, "mesma cópia em dois slots"
			end
			if seenUnit[inst.unitId] then
				return false, "a equipe não pode repetir o mesmo personagem"
			end
			if not Units.isPlayable(inst.unitId) then
				return false, "unidade ainda sem kit de combate"
			end
			seenInst[iid] = true
			seenUnit[inst.unitId] = true
			clean[slot] = iid
		end
	end
	if next(clean) == nil then
		return false, "equipe vazia"
	end
	if petId ~= nil and (type(petId) ~= "string" or not p.pets[petId] or not (Pets.defs :: any)[petId]) then
		return false, "pet inválido"
	end
	p.team.slots = clean
	p.team.pet = petId
	return true, nil
end

function Profile.teamSetup(p: any): { any }
	local heroes = {}
	for slot = 1, 4 do
		local iid = p.team.slots[slot]
		local inst = iid and p.units[iid]
		if inst then
			table.insert(heroes, {
				unitId = inst.unitId,
				instanceId = inst.instanceId,
				slot = slot,
				level = inst.level,
				awakened = inst.awakened,
				enhancement = inst.enhancementLevel,
			})
		end
	end
	return heroes
end

-- invocação -------------------------------------------------------------------------------------

-- Gasto e resultado numa única operação: verifica saldo do pacote inteiro antes de sortear.
function Profile.summon(p: any, bannerId: any, count: any, rng: any, pool: { string }, pullId: string): (any, string?)
	local banner = (Summons.banners :: any)[bannerId]
	if type(bannerId) ~= "string" or not banner or not banner.enabled then
		return nil, "banner indisponível"
	end
	if type(count) ~= "number" or count % 1 ~= 0 or count < 1 or count > Summons.maxMulti then
		return nil, "quantidade inválida"
	end
	if Profile.hasGrant(p, "pull:" .. pullId) then
		return nil, "invocação repetida"
	end
	local cost = banner.cost * count
	if not Profile.canSpend(p, banner.currency, cost) then
		return nil, "gemas insuficientes"
	end
	local odds = SummonOdds.compute(bannerId, pool)
	local pityLimit = (Summons.pity :: any)[bannerId]
	p[banner.currency] -= cost
	local results = {}
	for i = 1, count do
		p.pity[bannerId] = (p.pity[bannerId] or 0) + 1
		local guaranteed = pityLimit ~= nil and p.pity[bannerId] >= pityLimit
		local unitId, tier = SummonOdds.roll(odds, rng, guaranteed)
		if Units.rarityRank(unitId) >= 3 then
			p.pity[bannerId] = 0
		end
		local inst = newInstance(p, unitId, ("invocacao:%s:%s:%d"):format(bannerId, pullId, i))
		table.insert(results, { instanceId = inst.instanceId, unitId = unitId, tier = tier, pity = guaranteed })
	end
	p.stats.pulls += count
	recordGrant(p, "pull:" .. pullId, 0)
	return { results = results, spent = cost, currency = banner.currency, pity = p.pity[bannerId], pityLimit = pityLimit }, nil
end

-- progressão ------------------------------------------------------------------------------------

function Profile.addUnitXp(inst: any, amount: number): number
	local levels = 0
	inst.xp += amount
	while inst.level < Combat.levelCap and inst.xp >= Progression.xpToNext(inst.level) do
		inst.xp -= Progression.xpToNext(inst.level)
		inst.level += 1
		levels += 1
	end
	if inst.level >= Combat.levelCap then
		inst.xp = 0
	end
	inst.revision += 1
	return levels
end

function Profile.addAccountXp(p: any, amount: number)
	p.accountXp += amount
	while p.accountXp >= Progression.accountXpToNext(p.accountLevel) do
		p.accountXp -= Progression.accountXpToNext(p.accountLevel)
		p.accountLevel += 1
	end
end

-- Recompensa de batalha: concede uma única vez por battleId.
function Profile.applyBattleResult(p: any, battleId: string, encounterId: string, won: boolean, teamIids: { string }, now: number): any
	local grantId = "battle:" .. battleId
	if Profile.hasGrant(p, grantId) then
		return nil
	end
	local enc = (Encounters :: any)[encounterId]
	assert(enc, "encontro desconhecido")
	p.stats.battles += 1
	local reward = { gems = 0, gold = 0, unitXp = 0, accountXp = 0, firstClear = false, levelUps = {} }
	if won then
		p.stats.wins += 1
		reward.gems = enc.rewards.gems
		reward.gold = enc.rewards.gold
		reward.unitXp = enc.rewards.unitXp
		reward.accountXp = enc.rewards.accountXp
		if not p.cleared[encounterId] then
			p.cleared[encounterId] = now
			reward.firstClear = true
			reward.gems += enc.firstClear.gems
			reward.gold += enc.firstClear.gold
		end
	else
		-- derrota preserva o que já foi conquistado e concede uma fração de XP
		reward.unitXp = math.floor(enc.rewards.unitXp * 0.25)
		reward.accountXp = math.floor(enc.rewards.accountXp * 0.25)
	end
	p.gems += reward.gems
	p.gold += reward.gold
	Profile.addAccountXp(p, reward.accountXp)
	for _, iid in teamIids do
		local inst = p.units[iid]
		if inst then
			local up = Profile.addUnitXp(inst, reward.unitXp)
			if up > 0 then
				reward.levelUps[iid] = inst.level
			end
		end
	end
	recordGrant(p, grantId, now)
	return reward
end

-- aprimoramento por cópias (+0 a +5) ------------------------------------------------------------

function Profile.isInTeam(p: any, iid: string): boolean
	for _, v in p.team.slots do
		if v == iid then
			return true
		end
	end
	return false
end

-- Consome exatamente uma cópia +0 do mesmo unitId por etapa. Valida tudo antes de alterar.
function Profile.enhance(p: any, mainIid: any, materialIids: any, opId: string): (any, string?)
	if type(mainIid) ~= "string" or type(materialIids) ~= "table" then
		return nil, "pedido inválido"
	end
	if Profile.hasGrant(p, "enh:" .. opId) then
		return nil, "operação repetida"
	end
	local main = p.units[mainIid]
	if not main then
		return nil, "unidade principal não encontrada"
	end
	if main.transactionState ~= "none" then
		return nil, "unidade principal reservada"
	end
	local n = #materialIids
	if n < 1 then
		return nil, "nenhum material"
	end
	if main.enhancementLevel + n > Combat.enhancementMax then
		return nil, "limite +5"
	end
	local seen = {}
	for _, iid in materialIids do
		if type(iid) ~= "string" or seen[iid] then
			return nil, "material repetido ou inválido"
		end
		seen[iid] = true
		if iid == mainIid then
			return nil, "a principal não pode ser material"
		end
		local m = p.units[iid]
		if not m then
			return nil, "material não encontrado"
		end
		if m.unitId ~= main.unitId then
			return nil, "material de outro personagem"
		end
		if m.enhancementLevel ~= 0 then
			return nil, "cópias +1 a +5 não podem ser material"
		end
		if m.locked then
			return nil, "material favorito/bloqueado"
		end
		if m.transactionState ~= "none" then
			return nil, "material reservado"
		end
		if Profile.isInTeam(p, iid) then
			return nil, "material equipado"
		end
	end
	local before = main.enhancementLevel
	for _, iid in materialIids do
		p.units[iid] = nil
	end
	main.enhancementLevel += n
	main.revision += 1
	recordGrant(p, "enh:" .. opId, 0)
	return { instanceId = mainIid, from = before, to = main.enhancementLevel, consumed = materialIids }, nil
end

-- Visão pública do perfil para o cliente.
function Profile.view(p: any): any
	local units = {}
	for _, inst in p.units do
		table.insert(units, inst)
	end
	table.sort(units, function(a, b)
		local ra, rb = Units.rarityRank(a.unitId), Units.rarityRank(b.unitId)
		if ra ~= rb then
			return ra > rb
		end
		return a.instanceId < b.instanceId
	end)
	return {
		gems = p.gems,
		gold = p.gold,
		accountLevel = p.accountLevel,
		accountXp = p.accountXp,
		accountXpToNext = Progression.accountXpToNext(p.accountLevel),
		units = units,
		team = p.team,
		pets = p.pets,
		pity = p.pity,
		cleared = p.cleared,
		stats = p.stats,
	}
end

return Profile
