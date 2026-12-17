--!strict
-- Pets de suporte. Família própria: raposas espirituais de 1 a 10 caudas (marco D completa a coleção).
local Pets = {}

local function foxVariant(n: number)
	return {
		id = "fox_" .. n,
		name = n == 1 and "Raposa Espiritual" or ("Raposa de " .. n .. " Caudas"),
		family = "raposa",
		tails = n,
		rarity = n >= 7 and "mitico" or (n >= 4 and "r5" or "r4"),
		teamAtk = 0.03 + 0.015 * n,
		teamHp = 0.02 + 0.01 * n,
		sprite = "fox_" .. math.min(n, 1), -- só a variante de 1 cauda tem sprite provisório
		assetStatus = n == 1 and "placeholder_code" or "pendente",
	}
end

Pets.defs = {} :: { [string]: any }
for n = 1, 10 do
	local v = foxVariant(n)
	Pets.defs[v.id] = v
end

return Pets
