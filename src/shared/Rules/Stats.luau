--!strict
-- Atributos fora de combate. Ordem: base do tier × função → nível → despertar → aprimoramento (+N).
-- Equipamentos, pet, vínculos e buffs entram depois, no combate (Battle/Simulator).
local Config = script.Parent.Parent.Config
local Combat = require(Config.Combat)
local Rarities = require(Config.Rarities)
local Enemies = require(Config.Enemies)
local Units = require(script.Parent.Units)

local Stats = {}

export type StatBlock = {
	hp: number,
	atk: number,
	def: number,
	spd: number,
	crit: number,
	critDmg: number,
	acc: number,
	res: number,
}

function Stats.enhancementMultiplier(level: number): number
	assert(level >= 0 and level <= Combat.enhancementMax and level % 1 == 0, "aprimoramento fora de 0..5")
	return 1 + Combat.enhancementStep * level -- linear: +5 = 1,50×, nunca 1,1^5
end

function Stats.levelMultiplier(level: number): number
	return 1 + Combat.levelGrowth * (level - 1)
end

local function build(base, mods, level: number, extra: number): StatBlock
	local lm = Stats.levelMultiplier(level)
	return {
		hp = math.floor(base.hp * (mods.hp or 1) * lm * extra),
		atk = math.floor(base.atk * (mods.atk or 1) * lm * extra),
		def = math.floor(base.def * (mods.def or 1) * lm * extra),
		-- SPD cresce devagar com o nível e nunca com o aprimoramento
		spd = math.floor(base.spd * (mods.spd or 1) + (level - 1) // 10),
		crit = Combat.critChanceBase,
		critDmg = Combat.critDamageBase,
		acc = 0,
		res = 0,
	}
end

function Stats.forUnit(unitId: string, level: number, awakened: boolean?, enhancement: number?): StatBlock
	local def = Units.get(unitId)
	assert(def, "unidade desconhecida " .. unitId)
	local kit = Units.kit(unitId)
	assert(kit, "unidade sem kit " .. unitId)
	local base = (Rarities.baseStats :: any)[def.rarity]
	local extra = (awakened and Combat.awakeningMultiplier or 1) * Stats.enhancementMultiplier(enhancement or 0)
	return build(base, kit.roleMods, level, extra)
end

function Stats.forEnemy(enemyId: string, level: number): StatBlock
	local e = (Enemies.defs :: any)[enemyId]
	assert(e, "inimigo desconhecido " .. enemyId)
	return build(Enemies.baseStats, e.mods, level, 1)
end

return Stats
