--!strict
-- Probabilidades efetivas de invocação.
-- 1) peso do tier (Config/Rarities.summonWeight), só para tiers com unidades no pool;
-- 2) Ouro/Diamante multiplicam apenas os pesos de 5★, Mítico, Secreto e Divino;
-- 3) normaliza: p(tier) = pesoAjustado / soma; p(unidade) = p(tier) / nº de unidades do tier.
local Config = script.Parent.Parent.Config
local Rarities = require(Config.Rarities)
local Summons = require(Config.Summons)
local Units = require(script.Parent.Units)

local SummonOdds = {}

export type Odds = {
	bannerId: string,
	tiers: { [string]: number },
	units: { [string]: number },
	poolByTier: { [string]: { string } },
	rareGroupProbability: number,
}

function SummonOdds.compute(bannerId: string, pool: { string }): Odds
	local banner = (Summons.banners :: any)[bannerId]
	assert(banner, "banner desconhecido " .. bannerId)
	local poolByTier: { [string]: { string } } = {}
	for _, id in pool do
		local r = Units.get(id).rarity
		poolByTier[r] = poolByTier[r] or {}
		table.insert(poolByTier[r], id)
	end
	for _, list in poolByTier do
		table.sort(list)
	end
	local adjusted: { [string]: number } = {}
	local total = 0
	for _, tier in Rarities.order do
		if poolByTier[tier] then
			local w = (Rarities.summonWeight :: any)[tier]
			if (Rarities.rareTier :: any)[tier] then
				w *= banner.rareWeightFactor
			end
			adjusted[tier] = w
			total += w
		end
	end
	local tiers, units = {}, {}
	local rare = 0
	for tier, w in adjusted do
		local p = w / total
		tiers[tier] = p
		if (Rarities.rareTier :: any)[tier] then
			rare += p
		end
		for _, id in poolByTier[tier] do
			units[id] = p / #poolByTier[tier]
		end
	end
	return { bannerId = bannerId, tiers = tiers, units = units, poolByTier = poolByTier, rareGroupProbability = rare }
end

-- Sorteia uma unidade. guaranteed=true restringe ao grupo raro (pity), com os pesos relativos do grupo.
function SummonOdds.roll(odds: Odds, rng: any, guaranteed: boolean?): (string, string)
	local candidates = {}
	local total = 0
	for _, tier in Rarities.order do
		local p = odds.tiers[tier]
		if p and (not guaranteed or (Rarities.rareTier :: any)[tier]) then
			table.insert(candidates, { tier = tier, p = p })
			total += p
		end
	end
	assert(total > 0, "pool sem unidades elegíveis")
	local x = rng:nextFloat() * total
	local chosenTier = candidates[#candidates].tier
	for _, c in candidates do
		if x < c.p then
			chosenTier = c.tier
			break
		end
		x -= c.p
	end
	local list = odds.poolByTier[chosenTier]
	local unitId = list[rng:nextInt(1, #list)]
	return unitId, chosenTier
end

return SummonOdds
