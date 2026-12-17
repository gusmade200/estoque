--!strict
-- Política do modo automático (heróis) e da IA dos inimigos. Determinística: usa só o estado.
-- Regras: ultimate quando pronta e útil; habilidade quando útil (curar ferido, proteger quem
-- precisa, causar dano); senão ataque básico. Evita gastar ultimate em alvo quase morto.
local ElementResolver = require(script.Parent.Parent.ElementResolver)

local AutoPolicy = {}

AutoPolicy.config = {
	healBelow = 0.70,
	shieldBelow = 0.90,
	selfShieldBelow = 0.80,
	skipUltIfAllBelow = 0.12,
}

local function pickEnemy(sim: any, actor: any, skill: any): number?
	local valid = sim:validTargets(actor, skill)
	local best, bestScore = nil, -math.huge
	for _, uid in valid do
		local t = sim.byUid[uid]
		local score = 0
		if ElementResolver.hasAdvantage(actor.element, t.element) then
			score += 100
		end
		score += (1 - t.hp / t.maxHp) * 50 -- prefere quem já está ferido
		score -= uid * 0.001 -- desempate estável
		if score > bestScore then
			best, bestScore = uid, score
		end
	end
	return best
end

local function isSupport(skill: any): boolean
	for _, a in skill.actions do
		if a.kind == "damage" then
			return false
		end
	end
	return true
end

local function firstKind(skill: any): string
	return skill.actions[1] and skill.actions[1].kind or "damage"
end

function AutoPolicy.decide(sim: any, actor: any): any
	local cfg = AutoPolicy.config
	local lowest = sim:lowestAlly(actor.side)
	local lowestPct = lowest and lowest.hp / lowest.maxHp or 1

	local function decisionFor(slot: string): any?
		local skill = actor.skills[slot]
		if not skill or not sim:skillReady(actor, slot) then
			return nil
		end
		local t = skill.target
		if t == "enemy" or t == "enemy_row" then
			local target = pickEnemy(sim, actor, skill)
			if not target then
				return nil
			end
			return { skill = slot, target = target }
		elseif t == "ally" then
			return { skill = slot, target = lowest and lowest.uid }
		else
			return { skill = slot }
		end
	end

	-- ultimate
	local ult = actor.skills.ultimate
	if ult and sim:skillReady(actor, "ultimate") then
		local useful = true
		if not isSupport(ult) then
			local foes = sim:alive(actor.side == "hero" and "enemy" or "hero")
			local allLow = true
			for _, f in foes do
				if f.hp / f.maxHp > cfg.skipUltIfAllBelow or f.boss then
					allLow = false
				end
			end
			useful = not allLow
		end
		if useful then
			local d = decisionFor("ultimate")
			if d then
				return d
			end
		end
	end

	-- habilidade ativa
	local act = actor.skills.active
	if act and sim:skillReady(actor, "active") then
		local kind = firstKind(act)
		local useful = true
		if kind == "heal" then
			useful = lowestPct < cfg.healBelow
		elseif kind == "shield" then
			local to = act.actions[1].to
			if act.target == "self" and to == nil or to == "self" then
				useful = actor.hp / actor.maxHp < cfg.selfShieldBelow
			else
				useful = lowestPct < cfg.shieldBelow and (lowest and sim:shieldTotal(lowest) == 0)
			end
		end
		if useful then
			local d = decisionFor("active")
			if d then
				return d
			end
		end
	end

	return decisionFor("basic") :: any
end

-- Roda a batalha inteira no automático (testes, simulador de balanceamento e partidas sem jogador).
function AutoPolicy.runToEnd(sim: any, onDecision: ((any, any) -> any)?): any
	sim:start()
	while true do
		local st = sim:advance()
		if st.over then
			break
		end
		local d = onDecision and onDecision(sim, st.actor) or AutoPolicy.decide(sim, st.actor)
		local ok, err = sim:act(st.actor.uid, d)
		if not ok then
			error("decisão automática rejeitada: " .. tostring(err))
		end
	end
	return sim
end

return AutoPolicy
