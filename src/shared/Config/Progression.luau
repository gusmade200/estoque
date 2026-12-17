--!strict
local Progression = {}

function Progression.xpToNext(level: number): number
	return 100 + 25 * (level - 1)
end

function Progression.accountXpToNext(level: number): number
	return 200 + 50 * (level - 1)
end

-- Perfil inicial. Valores de desenvolvimento do marco A (configuráveis, não definitivos).
Progression.starter = {
	gems = 3000,
	gold = 500,
	units = { "kael", "lira", "ryo", "brasa" },
	pet = "fox_1",
	-- Lira inicial já despertada para a demonstração visual (seção 12). Valor de desenvolvimento.
	awakened = { lira = true },
	level = 10,
}

return Progression
