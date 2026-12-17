--!strict
-- Ativação de vínculos por unitId. Só ativa com duas unidades DISTINTAS equipadas;
-- cópias repetidas e auxiliares temporários não contam.
local Config = script.Parent.Parent.Config
local BondCatalog = require(Config.BondCatalog)
local BondEffects = require(Config.BondEffects)
local Combat = require(Config.Combat)

local Bonds = {}

local byId: { [string]: any } = {}
for _, b in BondCatalog :: { any } do
	byId[b.id] = b
end

function Bonds.get(bondId: string): any
	return byId[bondId]
end

function Bonds.effects(bondId: string): any
	return (BondEffects :: any)[bondId]
end

local function uniqueSet(unitIds: { string }): { [string]: boolean }
	local set = {}
	for _, id in unitIds do
		set[id] = true
	end
	return set
end

-- Vínculos ativos para uma equipe (lista de unitIds, pode conter repetidos).
function Bonds.active(unitIds: { string }): { any }
	local set = uniqueSet(unitIds)
	local out = {}
	for _, b in BondCatalog :: { any } do
		local a, c = b.unitIds[1], b.unitIds[2]
		if a ~= c and set[a] and set[c] then
			table.insert(out, b)
		end
	end
	return out
end

-- Vínculos possíveis: um participante presente, o outro faltando.
function Bonds.possible(unitIds: { string }): { { bond: any, missing: string } }
	local set = uniqueSet(unitIds)
	local out = {}
	for _, b in BondCatalog :: { any } do
		local a, c = b.unitIds[1], b.unitIds[2]
		if set[a] and not set[c] then
			table.insert(out, { bond = b, missing = c })
		elseif set[c] and not set[a] then
			table.insert(out, { bond = b, missing = a })
		end
	end
	return out
end

-- Soma os bônus por categoria para cada unitId e aplica o teto da categoria.
function Bonds.modsFor(unitIds: { string }): { [string]: { [string]: number } }
	local result: { [string]: { [string]: number } } = {}
	for _, b in Bonds.active(unitIds) do
		local eff = (BondEffects :: any)[b.id]
		if eff then
			for unitId, mods in eff.mods do
				local acc = result[unitId] or {}
				result[unitId] = acc
				for cat, v in mods do
					acc[cat] = (acc[cat] or 0) + v
				end
			end
		end
	end
	for _, acc in result do
		for cat, v in acc do
			local cap = (Combat.bondCaps :: any)[cat]
			if cap then
				acc[cat] = math.min(v, cap)
			end
		end
	end
	return result
end

return Bonds
