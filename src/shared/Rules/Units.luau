--!strict
-- Acesso ao catálogo (dados de referência) e aos kits (números de combate) por unitId.
local Config = script.Parent.Parent.Config
local Catalog = require(Config.Catalog)
local Kits = require(Config.Kits)
local Rarities = require(Config.Rarities)
local ElementResolver = require(script.Parent.ElementResolver)

local Units = {}

local byId: { [string]: any } = {}
for _, def in Catalog :: { any } do
	byId[def.id] = def
end

function Units.get(unitId: string): any
	return byId[unitId]
end

function Units.all(): { any }
	return Catalog :: any
end

function Units.kit(unitId: string): any
	return (Kits.units :: any)[unitId]
end

-- Jogável = possui kit de combate implementado. Só unidades jogáveis entram no pool de invocação.
function Units.isPlayable(unitId: string): boolean
	return byId[unitId] ~= nil and (Kits.units :: any)[unitId] ~= nil
end

function Units.playableIds(): { string }
	local out = {}
	for _, def in Catalog :: { any } do
		if (Kits.units :: any)[def.id] then
			table.insert(out, def.id)
		end
	end
	return out
end

function Units.rarityRank(unitId: string): number
	return (Rarities.rank :: any)[byId[unitId].rarity]
end

-- Validação do catálogo: tipos e tiers permitidos, contagem de topo no lançamento.
function Units.validate(): ({ string }, { [string]: number })
	local errors = {}
	local counts: { [string]: number } = {}
	for _, def in Catalog :: { any } do
		if not ElementResolver.isValid(def.element) then
			table.insert(errors, def.id .. ": tipo inválido " .. tostring(def.element))
		end
		if (Rarities.rank :: any)[def.rarity] == nil then
			table.insert(errors, def.id .. ": raridade inválida " .. tostring(def.rarity))
		end
		counts[def.rarity] = (counts[def.rarity] or 0) + 1
	end
	return errors, counts
end

return Units
