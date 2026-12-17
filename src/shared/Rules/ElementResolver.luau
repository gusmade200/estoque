--!strict
-- Resolvedor único de afinidade elemental (combate e prévia da interface).
local Elements = require(script.Parent.Parent.Config.Elements)

local ElementResolver = {}

function ElementResolver.isValid(element: any): boolean
	return type(element) == "string" and Elements.matrix[element] ~= nil
end

function ElementResolver.assertValid(element: any, context: string?)
	if not ElementResolver.isValid(element) then
		error(("tipo elemental inválido %q em %s"):format(tostring(element), context or "?"), 2)
	end
end

function ElementResolver.multiplier(attacker: string, defender: string): number
	ElementResolver.assertValid(attacker, "atacante")
	ElementResolver.assertValid(defender, "defensor")
	return (Elements.matrix :: any)[attacker][defender]
end

function ElementResolver.hasAdvantage(attacker: string, defender: string): boolean
	return ElementResolver.multiplier(attacker, defender) > Elements.NEUTRAL
end

function ElementResolver.label(element: string): string
	local info = (Elements.info :: any)[element]
	return info and info.label or "?"
end

-- Elemento recomendado contra um defensor (para a corrida elemental e a tela de formação).
function ElementResolver.counters(defender: string): { string }
	local out = {}
	for _, atk in Elements.order do
		if ElementResolver.hasAdvantage(atk, defender) then
			table.insert(out, atk)
		end
	end
	return out
end

return ElementResolver
