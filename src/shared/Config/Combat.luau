--!strict
-- Constantes do motor de combate. Fórmulas documentadas em docs/GAME_DESIGN.md (seção Combate).
return {
	defenseK = 300, -- mitigação = K / (K + DEF efetiva)
	critChanceBase = 0.05,
	critChanceCap = 0.75,
	critDamageBase = 1.5,
	effectHitBase = 1.0, -- chance de efeito = chanceBase * (1 + precisão - resistência), limitada
	effectResistCap = 0.6,
	accuracyCap = 0.6,
	energyMax = 100,
	energyOnBasic = 30,
	energyOnActive = 15,
	energyOnHit = 10,
	maxRounds = 30,
	dotStackMax = 3,
	-- Slots: 1 e 2 na frente, 3 e 4 na retaguarda (heróis). Inimigos usam a mesma regra.
	frontSlots = { [1] = true, [2] = true },
	-- Tetos das categorias de vínculo (soma dentro da categoria antes de combinar com outras).
	bondCaps = { atk = 0.40, spd = 0.40, def = 0.40, hp = 0.40, dmg = 0.40, skillDmg = 0.40 },
	levelGrowth = 0.04, -- +4% de HP/ATK/DEF por nível acima do 1
	levelCap = 100,
	awakeningMultiplier = 1.15,
	enhancementStep = 0.10, -- +10% linear por etapa (+5 = 1,50×), nunca composto
	enhancementMax = 5,
	-- Duração real (segundos) de cada ação por velocidade. Não afeta turnos nem resultado.
	actionSeconds = { [1] = 1.0, [2] = 0.5, [3] = 0.34 },
	manualDecisionTimeout = 30,
}
