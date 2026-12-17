--!strict
-- Simulação de combate por turnos, pura e determinística (mesma semente + mesmas decisões = mesmo
-- resultado). Roda no servidor; o cliente só anima os eventos numerados que recebe.
-- Não conhece velocidade de animação: 1×/2×/3× só mudam o ritmo com que o servidor chama advance/act.
--
-- Fluxo: sim = Simulator.new(setup); sim:start(); loop { st = sim:advance(); if st.over then break end
--        sim:act(st.actor.uid, decisão) }
-- Ordem do dano (seção 4 do prompt): ATK × multiplicador → defesa → crítico → bônus → elemento (uma vez)
-- → arredondamento → absorção por escudo → HP.

local Shared = script.Parent.Parent.Parent
local Config = Shared.Config
local Combat = require(Config.Combat)
local Kits = require(Config.Kits)
local Enemies = require(Config.Enemies)
local Pets = require(Config.Pets)
local Rng = require(script.Parent.Parent.Rng)
local Stats = require(script.Parent.Parent.Stats)
local Units = require(script.Parent.Parent.Units)
local Bonds = require(script.Parent.Parent.Bonds)
local ElementResolver = require(script.Parent.Parent.ElementResolver)

local Simulator = {}
Simulator.__index = Simulator

local BUFFS = { atkUp = true, defUp = true, dmgUp = true, spdUp = true, taunt = true }
local DEBUFFS = { atkDown = true, defDown = true, burn = true, poison = true, stun = true }
local DOTS = { burn = true, poison = true }
local CONTROL = { stun = true }

export type Decision = { skill: string, target: number? }

local function clamp(x: number, a: number, b: number): number
	return math.max(a, math.min(b, x))
end

-- Resolve a habilidade efetiva (forma base ou despertada).
local function resolveSkill(skill: any, awakened: boolean): any
	if not skill then
		return nil
	end
	if awakened and skill.awakened then
		local out = table.clone(skill)
		for k, v in skill.awakened do
			out[k] = v
		end
		out.awakened = nil
		return out
	end
	return skill
end

function Simulator.new(setup: any)
	local self = setmetatable({}, Simulator)
	self.rng = Rng.new(setup.seed or 1)
	self.units = {} :: { any }
	self.byUid = {} :: { [number]: any }
	self.events = {} :: { any }
	self.seq = 0
	self.round = 0
	self.queue = {} :: { number }
	self.current = nil :: any
	self.over = false
	self.winner = nil :: string?
	self.reason = nil :: string?
	self.maxRounds = setup.maxRounds or Combat.maxRounds
	self.pet = setup.pet and (Pets.defs :: any)[setup.pet] or nil
	self.bondTriggerState = {} :: { [string]: number }
	self.metrics = { damageBySide = { hero = 0, enemy = 0 }, damageByUid = {}, healing = 0, shields = 0 }

	local heroIds = {}
	for _, h in setup.heroes or {} do
		table.insert(heroIds, h.unitId)
	end
	self.activeBonds = Bonds.active(heroIds)
	local bondMods = Bonds.modsFor(heroIds)

	local uid = 0
	local seenUnit: { [string]: boolean } = {}
	for _, h in setup.heroes or {} do
		assert(not seenUnit[h.unitId], "equipe não pode repetir o mesmo unitId")
		seenUnit[h.unitId] = true
		uid += 1
		local def = Units.get(h.unitId)
		local kit = Kits.units[h.unitId]
		assert(def and kit, "unidade sem kit: " .. tostring(h.unitId))
		local awakened = h.awakened == true
		local stats = Stats.forUnit(h.unitId, h.level or 1, awakened, h.enhancement or 0)
		local mods = bondMods[h.unitId] or {}
		local petHp = self.pet and self.pet.teamHp or 0
		local maxHp = math.floor(stats.hp * (1 + (mods.hp or 0)) * (1 + petHp))
		local u = {
			uid = uid,
			side = "hero",
			slot = h.slot,
			front = Combat.frontSlots[h.slot] == true,
			id = h.unitId,
			instanceId = h.instanceId,
			name = def.displayName,
			element = def.element,
			rarity = def.rarity,
			awakened = awakened,
			enhancement = h.enhancement or 0,
			level = h.level or 1,
			boss = false,
			immune = {},
			stats = stats,
			mods = mods,
			maxHp = maxHp,
			hp = maxHp,
			energy = 0,
			shields = {},
			effects = {},
			cooldowns = { active = 0 },
			alive = true,
			passive = kit.passive,
			pstate = { stacks = 0, intercepts = 0, lastTarget = nil },
			skills = {
				basic = resolveSkill(kit.skills.basic, awakened),
				active = resolveSkill(kit.skills.active, awakened),
				ultimate = resolveSkill(kit.skills.ultimate, awakened),
			},
		}
		ElementResolver.assertValid(u.element, h.unitId)
		-- continuação entre ondas (Modo Infinito): HP e energia herdados da onda anterior
		if h.hpPct ~= nil then
			u.hp = math.clamp(math.floor(maxHp * h.hpPct + 0.5), 0, maxHp)
			if u.hp <= 0 then
				u.alive = false
			end
		end
		if h.energy ~= nil then
			u.energy = math.clamp(h.energy, 0, Combat.energyMax)
		end
		table.insert(self.units, u)
		self.byUid[uid] = u
	end
	for _, e in setup.enemies or {} do
		uid += 1
		local d = (Enemies.defs :: any)[e.enemyId]
		assert(d, "inimigo desconhecido " .. tostring(e.enemyId))
		ElementResolver.assertValid(d.element, e.enemyId)
		local stats = Stats.forEnemy(e.enemyId, e.level or 1)
		if e.hpMult then -- incursão: chefe com vida ampliada
			stats = table.clone(stats)
			stats.hp = math.floor(stats.hp * e.hpMult)
		end
		local u = {
			uid = uid,
			side = "enemy",
			slot = e.slot,
			front = Combat.frontSlots[e.slot] == true,
			id = e.enemyId,
			name = d.name,
			element = d.element,
			boss = d.boss == true,
			immune = d.immune or {},
			level = e.level or 1,
			stats = stats,
			mods = {},
			maxHp = stats.hp,
			hp = stats.hp,
			energy = 0,
			shields = {},
			effects = {},
			cooldowns = { active = 0 },
			alive = true,
			pstate = { stacks = 0 },
			skills = { basic = d.skills.basic, active = d.skills.active, ultimate = d.skills.ultimate },
		}
		table.insert(self.units, u)
		self.byUid[uid] = u
	end
	return self
end

-- eventos -------------------------------------------------------------------------------------------

function Simulator:emit(ev: any)
	self.seq += 1
	ev.seq = self.seq
	ev.round = self.round
	table.insert(self.events, ev)
	return ev
end

function Simulator:drainEvents(): { any }
	local out = self.events
	self.events = {}
	return out
end

-- consultas -----------------------------------------------------------------------------------------

function Simulator:alive(side: string): { any }
	local out = {}
	for _, u in self.units do
		if u.alive and u.side == side then
			table.insert(out, u)
		end
	end
	return out
end

local function opposite(side: string): string
	return side == "hero" and "enemy" or "hero"
end

function Simulator:effectValue(u: any, id: string): number
	local best = 0
	for _, e in u.effects do
		if e.id == id then
			best = math.max(best, e.value)
		end
	end
	return best
end

function Simulator:hasEffect(u: any, id: string): boolean
	for _, e in u.effects do
		if e.id == id then
			return true
		end
	end
	return false
end

function Simulator:shieldTotal(u: any): number
	local t = 0
	for _, s in u.shields do
		t += s.amount
	end
	return t
end

-- Atributos efetivos: base × (1 + vínculos) × (1 + pet) × (1 + buffs − debuffs).
function Simulator:effAtk(u: any): number
	local pet = (u.side == "hero" and self.pet) and self.pet.teamAtk or 0
	local buff = self:effectValue(u, "atkUp") - self:effectValue(u, "atkDown")
	return u.stats.atk * (1 + (u.mods.atk or 0)) * (1 + pet) * math.max(0.1, 1 + buff)
end

function Simulator:effDef(u: any): number
	local buff = self:effectValue(u, "defUp") - self:effectValue(u, "defDown")
	if u.passive == "adaptacao" then
		buff += u.pstate.stacks * Kits.passives.adaptacao.defPerStack
	end
	return u.stats.def * (1 + (u.mods.def or 0)) * math.max(0.1, 1 + buff)
end

function Simulator:effSpd(u: any): number
	return u.stats.spd * (1 + (u.mods.spd or 0)) * (1 + self:effectValue(u, "spdUp"))
end

function Simulator:effRes(u: any): number
	local r = u.stats.res + (u.mods.effectRes or 0)
	if u.passive == "sem_magia" then
		r += Kits.passives.sem_magia.effectRes
	end
	return math.min(r, Combat.effectResistCap)
end

function Simulator:effAcc(u: any): number
	local a = u.stats.acc + (u.mods.accuracy or 0)
	if u.passive == "olhar_analitico" then
		a += u.pstate.stacks * Kits.passives.olhar_analitico.accPerStack
	end
	return math.min(a, Combat.accuracyCap)
end

-- alvos ---------------------------------------------------------------------------------------------

-- Alvos válidos para uma habilidade (lista de uids escolhíveis). Vazio para habilidades sem escolha.
function Simulator:validTargets(actor: any, skill: any): { number }
	local t = skill.target
	local out = {}
	if t == "enemy" or t == "enemy_row" then
		local foes = self:alive(opposite(actor.side))
		local taunters = {}
		for _, f in foes do
			if self:hasEffect(f, "taunt") then
				table.insert(taunters, f)
			end
		end
		local pool = foes
		if #taunters > 0 then
			pool = taunters
		elseif skill.reach == "front" then
			local front = {}
			for _, f in foes do
				if f.front then
					table.insert(front, f)
				end
			end
			if #front > 0 then
				pool = front
			end
		end
		for _, f in pool do
			table.insert(out, f.uid)
		end
	elseif t == "ally" then
		for _, a in self:alive(actor.side) do
			table.insert(out, a.uid)
		end
	end
	return out
end

function Simulator:skillReady(actor: any, slot: string): boolean
	local s = actor.skills[slot]
	if not s then
		return false
	end
	if slot == "ultimate" then
		return actor.energy >= Combat.energyMax
	elseif slot == "active" then
		return (actor.cooldowns.active or 0) <= 0
	end
	return true
end

function Simulator:lowestAlly(side: string): any
	local best, bestPct = nil, math.huge
	for _, a in self:alive(side) do
		local pct = a.hp / a.maxHp
		if pct < bestPct then
			best, bestPct = a, pct
		end
	end
	return best
end

-- Expande a escolha do jogador nos alvos reais da habilidade.
function Simulator:expandTargets(actor: any, skill: any, chosen: any): { any }
	local t = skill.target
	if t == "enemy" or t == "ally" then
		return { chosen }
	elseif t == "enemy_row" then
		local out = {}
		for _, f in self:alive(opposite(actor.side)) do
			if f.front == chosen.front then
				table.insert(out, f)
			end
		end
		return out
	elseif t == "enemy_all" then
		return self:alive(opposite(actor.side))
	elseif t == "ally_all" then
		return self:alive(actor.side)
	elseif t == "self" then
		return { actor }
	end
	error("alvo desconhecido " .. tostring(t))
end

-- efeitos -------------------------------------------------------------------------------------------

function Simulator:applyEffect(src: any, tgt: any, action: any, fresh: boolean)
	local id = action.effect
	if tgt.immune[id] then
		self:emit({ type = "immune", target = tgt.uid, effect = id })
		return
	end
	if src.side ~= tgt.side then
		local chance = (action.chance or 1) * clamp(Combat.effectHitBase + self:effAcc(src) - self:effRes(tgt), 0, 2)
		if not self.rng:chance(math.min(chance, 1)) then
			self:emit({ type = "resisted", target = tgt.uid, effect = id })
			return
		end
		if CONTROL[id] and tgt.passive == "calma_absoluta" and self.rng:chance(Kits.passives.calma_absoluta.controlResist) then
			self:emit({ type = "resisted", target = tgt.uid, effect = id, passive = "calma_absoluta" })
			return
		end
	end
	local duration = action.duration or 1
	local isFresh = fresh and tgt == self.current
	if DOTS[id] then
		local snapshot = math.floor(self:effAtk(src) * action.value)
		local mine = {}
		for _, e in tgt.effects do
			if e.id == id then
				table.insert(mine, e)
			end
		end
		if #mine >= Combat.dotStackMax then
			table.sort(mine, function(a, b)
				return a.dot < b.dot
			end)
			local weakest = mine[1]
			weakest.dot = math.max(weakest.dot, snapshot)
			weakest.turns = math.max(weakest.turns, duration)
			weakest.element = src.element
		else
			table.insert(tgt.effects, { id = id, value = action.value, dot = snapshot, element = src.element, turns = duration, source = src.uid, fresh = isFresh })
		end
	else
		-- buffs e debuffs não acumulam: fica o maior valor e a maior duração
		local existing = nil
		for _, e in tgt.effects do
			if e.id == id then
				existing = e
			end
		end
		if existing then
			existing.value = math.max(existing.value, action.value or 0)
			existing.turns = math.max(existing.turns, duration)
			existing.fresh = existing.fresh or isFresh
		else
			table.insert(tgt.effects, { id = id, value = action.value or 0, turns = duration, source = src.uid, fresh = isFresh })
		end
	end
	self:emit({ type = "effect", target = tgt.uid, effect = id, value = action.value, turns = duration, source = src.uid })
end

function Simulator:addShield(src: any, recipient: any, action: any)
	local scale = action.scale or "atk"
	local basis = scale == "def" and self:effDef(src) or (scale == "maxHp" and src.maxHp or self:effAtk(src))
	local power = 1 + (src.mods.shieldPower or 0)
	local amount = math.floor(basis * action.pct * power)
	table.insert(recipient.shields, { amount = amount, turns = action.duration or 2, source = src.uid, fresh = recipient == self.current })
	self.metrics.shields += amount
	self:emit({ type = "shield", source = src.uid, target = recipient.uid, amount = amount, total = self:shieldTotal(recipient) })
	if src.passive == "orgulho_real" and recipient ~= src then
		local p = Kits.passives.orgulho_real
		self:applyEffect(src, src, { effect = "dmgUp", value = p.dmgUp, duration = p.duration }, true)
	end
end

function Simulator:heal(src: any, recipient: any, action: any)
	local power = 1 + (src.mods.healPower or 0)
	local amount = math.floor(self:effAtk(src) * action.pct * power)
	local before = recipient.hp
	recipient.hp = math.min(recipient.maxHp, recipient.hp + amount)
	self.metrics.healing += recipient.hp - before
	self:emit({ type = "heal", source = src.uid, target = recipient.uid, amount = recipient.hp - before, hp = recipient.hp })
	if src.passive == "apoio_do_vento" and recipient ~= src then
		local p = Kits.passives.apoio_do_vento
		self:applyEffect(src, recipient, { effect = "atkUp", value = p.atkUp, duration = p.duration }, true)
	end
end

-- dano ----------------------------------------------------------------------------------------------

function Simulator:absorb(tgt: any, value: number): (number, number)
	local absorbed = 0
	local i = 1
	while value > 0 and i <= #tgt.shields do
		local s = tgt.shields[i]
		local take = math.min(s.amount, value)
		s.amount -= take
		value -= take
		absorbed += take
		if s.amount <= 0 then
			table.remove(tgt.shields, i)
		else
			i += 1
		end
	end
	return value, absorbed
end

function Simulator:applyHpLoss(src: any?, tgt: any, value: number)
	tgt.hp = math.max(0, tgt.hp - value)
	if tgt.hp <= 0 and tgt.alive then
		tgt.alive = false
		tgt.shields = {}
		tgt.effects = {}
		self:emit({ type = "death", target = tgt.uid, source = src and src.uid })
	end
end

function Simulator:dealDamage(src: any, tgt: any, action: any, slot: string, hitIndex: number, aoe: boolean)
	if not tgt.alive then
		return
	end
	local mult = action.mult * (1 + (action.rampPerHit or 0) * (hitIndex - 1))
	local raw = self:effAtk(src) * mult
	local def = self:effDef(tgt) * (1 - (action.pierce or 0))
	local mitigated = raw * (Combat.defenseK / (Combat.defenseK + def))
	local crit = self.rng:chance(math.min(src.stats.crit, Combat.critChanceCap))
	local critF = crit and src.stats.critDmg or 1
	-- bônus de dano: soma por categoria (vínculos limitados por teto em Bonds.modsFor)
	local bonus = (src.mods.dmg or 0) + self:effectValue(src, "dmgUp")
	if slot ~= "basic" then
		bonus += src.mods.skillDmg or 0
	end
	if slot == "ultimate" then
		bonus += src.mods.ultDmg or 0
	end
	if aoe then
		bonus += src.mods.aoeDmg or 0
	end
	if self:shieldTotal(tgt) > 0 then
		bonus += (src.mods.dmgVsShield or 0) + (action.bonusVsShield or 0)
	end
	if tgt.boss then
		bonus += action.bonusVsBoss or 0
	end
	local elem = ElementResolver.multiplier(src.element, tgt.element)
	local value = math.max(1, math.floor(mitigated * critF * (1 + bonus) * elem + 0.5))
	local rest, absorbed = self:absorb(tgt, value)
	local hpBefore = tgt.hp
	self:applyHpLoss(src, tgt, rest)
	local dealt = hpBefore - tgt.hp
	self.metrics.damageBySide[src.side] += value
	self.metrics.damageByUid[src.uid] = (self.metrics.damageByUid[src.uid] or 0) + value
	self:emit({
		type = "damage",
		source = src.uid,
		target = tgt.uid,
		amount = value,
		absorbed = absorbed,
		hp = tgt.hp,
		crit = crit,
		advantage = elem > 1,
		element = src.element,
		hit = hitIndex,
	})
	if tgt.alive then
		tgt.energy = math.min(Combat.energyMax, tgt.energy + Combat.energyOnHit)
		if tgt.passive == "persistencia" and dealt >= tgt.maxHp * Kits.passives.persistencia.hitPctOfMaxHp then
			tgt.energy = math.min(Combat.energyMax, tgt.energy + Kits.passives.persistencia.energy)
			self:emit({ type = "passive", target = tgt.uid, passive = "persistencia" })
		end
		if tgt.passive == "adaptacao" and tgt.pstate.stacks < Kits.passives.adaptacao.maxStacks then
			tgt.pstate.stacks += 1
		end
	end
end

function Simulator:tickDots(u: any)
	for _, e in table.clone(u.effects) do
		if DOTS[e.id] and u.alive then
			local elem = ElementResolver.multiplier(e.element, u.element)
			local value = math.max(1, math.floor(e.dot * elem + 0.5))
			local rest, absorbed = self:absorb(u, value)
			local src = self.byUid[e.source]
			self:applyHpLoss(src, u, rest)
			if src then
				self.metrics.damageBySide[src.side] += value
				self.metrics.damageByUid[src.uid] = (self.metrics.damageByUid[src.uid] or 0) + value
			end
			self:emit({ type = "dot", effect = e.id, target = u.uid, amount = value, absorbed = absorbed, hp = u.hp, advantage = elem > 1 })
		end
	end
end

-- Durações contam turnos do portador. Efeito aplicado durante o próprio turno do portador
-- (fresh) não perde duração ao fim desse turno.
function Simulator:decrementDurations(u: any)
	local kept = {}
	for _, e in u.effects do
		if e.fresh then
			e.fresh = false
			table.insert(kept, e)
		else
			e.turns -= 1
			if e.turns > 0 then
				table.insert(kept, e)
			else
				self:emit({ type = "expire", target = u.uid, effect = e.id })
			end
		end
	end
	u.effects = kept
	local shields = {}
	for _, s in u.shields do
		if s.fresh then
			s.fresh = false
			table.insert(shields, s)
		else
			s.turns -= 1
			if s.turns > 0 then
				table.insert(shields, s)
			end
		end
	end
	if #shields ~= #u.shields then
		u.shields = shields
		self:emit({ type = "shield_expire", target = u.uid, total = self:shieldTotal(u) })
	end
	if (u.cooldowns.active or 0) > 0 then
		u.cooldowns.active -= 1
	end
end

-- execução de habilidade ----------------------------------------------------------------------------

function Simulator:recipients(actor: any, targets: { any }, to: string?): { any }
	if to == nil or to == "target" then
		return targets
	elseif to == "self" then
		return { actor }
	elseif to == "ally_lowest" then
		return { self:lowestAlly(actor.side) }
	elseif to == "ally_all" then
		return self:alive(actor.side)
	end
	error("destinatário desconhecido " .. tostring(to))
end

function Simulator:runActions(actor: any, slot: string, skill: any, targets: { any })
	local aoe = skill.target == "enemy_all" or skill.target == "enemy_row"
	for _, action in skill.actions do
		local kind = action.kind
		local list = self:recipients(actor, targets, action.to)
		if kind == "damage" then
			for _, tgt in list do
				for hit = 1, action.hits or 1 do
					self:dealDamage(actor, tgt, action, slot, hit, aoe)
				end
			end
		elseif kind == "shield" then
			for _, r in list do
				if r.alive then
					self:addShield(actor, r, action)
				end
			end
		elseif kind == "heal" then
			for _, r in list do
				if r.alive then
					self:heal(actor, r, action)
				end
			end
		elseif kind == "effect" then
			for _, r in list do
				if r.alive then
					self:applyEffect(actor, r, action, true)
				end
			end
		elseif kind == "dispel" then
			for _, r in list do
				local removed = 0
				local kept = {}
				for _, e in r.effects do
					if BUFFS[e.id] and removed < action.count then
						removed += 1
						self:emit({ type = "dispel", target = r.uid, effect = e.id, source = actor.uid })
					else
						table.insert(kept, e)
					end
				end
				r.effects = kept
			end
		elseif kind == "cleanse" then
			for _, r in list do
				local removed = 0
				local kept = {}
				for _, e in r.effects do
					if DEBUFFS[e.id] and removed < action.count then
						removed += 1
						self:emit({ type = "cleanse", target = r.uid, effect = e.id, source = actor.uid })
					else
						table.insert(kept, e)
					end
				end
				r.effects = kept
			end
		elseif kind == "shieldBreak" then
			for _, r in list do
				local total = self:shieldTotal(r)
				if total > 0 then
					local cut = math.floor(total * action.pct)
					self:absorb(r, cut)
					self:emit({ type = "shield_break", target = r.uid, amount = cut, total = self:shieldTotal(r) })
				end
			end
		elseif kind == "energy" then
			for _, r in list do
				r.energy = math.min(Combat.energyMax, r.energy + action.amount)
			end
		else
			error("ação desconhecida " .. tostring(kind))
		end
	end
end

function Simulator:bondTriggers(actor: any, slot: string)
	if slot ~= "ultimate" or actor.side ~= "hero" then
		return
	end
	local Bonds_ = Bonds
	for _, b in self.activeBonds do
		local eff = Bonds_.effects(b.id)
		for _, trig in (eff and eff.triggers) or {} do
			if trig.kind == "ultShieldPartner" and trig.source == actor.id then
				local last = self.bondTriggerState[b.id]
				if last == nil or self.round - last >= trig.everyRounds then
					for _, p in self:alive("hero") do
						if p.id == trig.partner then
							self.bondTriggerState[b.id] = self.round
							self:emit({ type = "bond", bond = b.id, source = actor.uid, target = p.uid })
							self:addShield(actor, p, trig)
						end
					end
				end
			end
		end
	end
end

-- ciclo de turnos ----------------------------------------------------------------------------------

function Simulator:start()
	local snapshot = self:snapshot()
	self:emit({ type = "start", state = snapshot })
	for _, b in self.activeBonds do
		self:emit({ type = "bond_active", bond = b.id, units = b.unitIds })
	end
	if self.pet then
		self:emit({ type = "pet", pet = self.pet.id })
	end
end

function Simulator:checkEnd(): boolean
	if self.over then
		return true
	end
	if #self:alive("enemy") == 0 then
		self.over, self.winner, self.reason = true, "hero", "vitoria"
	elseif #self:alive("hero") == 0 then
		self.over, self.winner, self.reason = true, "enemy", "derrota"
	end
	if self.over then
		self:emit({ type = "end", winner = self.winner, reason = self.reason, rounds = self.round })
	end
	return self.over
end

function Simulator:newRound(): boolean
	self.round += 1
	if self.round > self.maxRounds then
		self.round = self.maxRounds
		self.over, self.winner, self.reason = true, "enemy", "tempo"
		self:emit({ type = "end", winner = "enemy", reason = "tempo", rounds = self.round })
		return false
	end
	local order = {}
	for _, u in self.units do
		if u.alive then
			table.insert(order, u)
			if u.passive == "guardiao" then
				u.pstate.intercepts = Kits.passives.guardiao.interceptsPerRound
			end
		end
	end
	table.sort(order, function(a, b)
		local sa, sb = self:effSpd(a), self:effSpd(b)
		if sa ~= sb then
			return sa > sb
		end
		if a.side ~= b.side then
			return a.side == "hero"
		end
		return a.slot < b.slot
	end)
	self.queue = {}
	for _, u in order do
		table.insert(self.queue, u.uid)
	end
	self:emit({ type = "round", order = table.clone(self.queue) })
	return true
end

-- Avança até o próximo ator que precisa de decisão. Retorna { over = bool, actor = unidade? }.
function Simulator:advance(): any
	assert(self.current == nil, "decisão pendente para o ator atual")
	while not self:checkEnd() do
		if #self.queue == 0 then
			if not self:newRound() then
				break
			end
		end
		local uid = table.remove(self.queue, 1)
		local u = self.byUid[uid]
		if u and u.alive then
			self:emit({ type = "turn", actor = u.uid })
			self:tickDots(u)
			if self:checkEnd() then
				break
			end
			if u.alive then
				if self:hasEffect(u, "stun") then
					self:emit({ type = "stunned", actor = u.uid })
					local kept = {}
					for _, e in u.effects do
						if e.id ~= "stun" then
							table.insert(kept, e)
						end
					end
					u.effects = kept
					self:decrementDurations(u)
				else
					self.current = u
					return { over = false, actor = u }
				end
			end
		end
	end
	return { over = true }
end

-- Executa a decisão do ator atual. Retorna ok, erro.
function Simulator:act(actorUid: number, decision: Decision): (boolean, string?)
	local actor = self.current
	if not actor or actor.uid ~= actorUid then
		return false, "não é o turno deste ator"
	end
	local slot = decision.skill
	if slot ~= "basic" and slot ~= "active" and slot ~= "ultimate" then
		return false, "habilidade inválida"
	end
	if not self:skillReady(actor, slot) then
		return false, "habilidade indisponível"
	end
	local skill = actor.skills[slot]
	local chosen = nil
	if skill.target == "enemy" or skill.target == "enemy_row" or skill.target == "ally" then
		local valid = self:validTargets(actor, skill)
		local pick = decision.target
		local ok = false
		for _, v in valid do
			if v == pick then
				ok = true
			end
		end
		if not ok then
			return false, "alvo inválido"
		end
		chosen = self.byUid[pick :: number]
		-- Guardião (Naofumi): intercepta um golpe único direcionado à retaguarda por rodada
		if skill.target == "enemy" and not chosen.front then
			for _, g in self:alive(chosen.side) do
				if g.passive == "guardiao" and g ~= chosen and g.pstate.intercepts > 0 then
					g.pstate.intercepts -= 1
					self:emit({ type = "intercept", target = g.uid, protected = chosen.uid })
					chosen = g
					break
				end
			end
		end
	end
	local targets = self:expandTargets(actor, skill, chosen)
	self:emit({ type = "action", actor = actor.uid, skill = slot, targets = (function()
		local ids = {}
		for _, t in targets do
			table.insert(ids, t.uid)
		end
		return ids
	end)() })
	if slot == "ultimate" then
		actor.energy = 0
	end
	self:runActions(actor, slot, skill, targets)
	if actor.passive == "olhar_analitico" and skill.target == "enemy" then
		if actor.pstate.lastTarget == targets[1].uid then
			actor.pstate.stacks = math.min(actor.pstate.stacks + 1, Kits.passives.olhar_analitico.maxStacks)
		else
			actor.pstate.stacks = 0
		end
		actor.pstate.lastTarget = targets[1].uid
	end
	self:bondTriggers(actor, slot)
	local gain = 0
	if slot == "basic" then
		gain = Combat.energyOnBasic
	elseif slot == "active" then
		gain = Combat.energyOnActive
		actor.cooldowns.active = skill.cooldown or 0
	end
	gain = math.floor(gain * (1 + (actor.mods.energyGain or 0)))
	if actor.alive then
		actor.energy = math.min(Combat.energyMax, actor.energy + gain)
		self:decrementDurations(actor)
	end
	self:emit({ type = "act_end", actor = actor.uid, energy = actor.energy })
	self.current = nil
	self:checkEnd()
	return true, nil
end

-- estado público para o cliente --------------------------------------------------------------------

function Simulator:unitView(u: any): any
	local effects = {}
	for _, e in u.effects do
		table.insert(effects, { id = e.id, turns = e.turns, value = e.value })
	end
	return {
		uid = u.uid,
		side = u.side,
		slot = u.slot,
		front = u.front,
		id = u.id,
		instanceId = u.instanceId,
		name = u.name,
		element = u.element,
		rarity = u.rarity,
		awakened = u.awakened,
		enhancement = u.enhancement,
		level = u.level,
		boss = u.boss,
		hp = u.hp,
		maxHp = u.maxHp,
		spd = self:effSpd(u),
		shield = self:shieldTotal(u),
		energy = u.energy,
		energyMax = Combat.energyMax,
		cooldown = u.cooldowns.active or 0,
		ultReady = u.skills.ultimate ~= nil and u.energy >= Combat.energyMax,
		alive = u.alive,
		effects = effects,
	}
end

function Simulator:snapshot(): any
	local units = {}
	for _, u in self.units do
		table.insert(units, self:unitView(u))
	end
	local bonds = {}
	for _, b in self.activeBonds do
		table.insert(bonds, b.id)
	end
	return {
		round = self.round,
		units = units,
		bonds = bonds,
		pet = self.pet and self.pet.id or nil,
		queue = table.clone(self.queue),
		current = self.current and self.current.uid or nil,
		over = self.over,
		winner = self.winner,
	}
end

return Simulator
