--!strict
-- Regras puras dos modos de jogo: monta o encontro de cada modo, valida desbloqueios e calcula
-- recompensas. O servidor usa estas funções; os testes também.
local Config = script.Parent.Parent.Config
local M = require(Config.Modes)
local Enemies = require(Config.Enemies)

local Modes = {}

function Modes.dayKey(now: number): number
	return math.floor(now / 86400)
end

-- progresso salvo no perfil (criado/migrado por Profile)
function Modes.newProgress(): any
	return {
		infinito = { best = 0, milestones = {} },
		historia = { cleared = {}, stars = {} },
		incursao = { day = 0, attempts = 0, best = 0 },
		torre = { floor = 0 },
	}
end

local function stageKey(ch: number, st: number): string
	return ("%d-%d"):format(ch, st)
end
Modes.stageKey = stageKey

-- HISTÓRIA ----------------------------------------------------------------------------------------
function Modes.storyUnlocked(progress: any, ch: number, st: number): boolean
	local H = M.historia
	if ch < 1 or ch > #H.chapters or st < 1 or st > H.stagesPerChapter then
		return false
	end
	if ch == 1 and st == 1 then
		return true
	end
	local prevCh, prevSt = ch, st - 1
	if prevSt < 1 then
		prevCh, prevSt = ch - 1, H.stagesPerChapter
	end
	return progress.historia.cleared[stageKey(prevCh, prevSt)] ~= nil
end

function Modes.storyStage(ch: number, st: number): any
	local H = M.historia
	local chapter = H.chapters[ch]
	assert(chapter, "capítulo inválido")
	local level = H.baseLevel + (ch - 1) * H.levelPerChapter + (st - 1) * H.levelPerStage
	local isBoss = st == H.stagesPerChapter
	local enemies = {}
	if isBoss then
		table.insert(enemies, { enemyId = chapter.boss, slot = 1, level = level })
	else
		local count = st <= 2 and 2 or 3
		for i = 1, count do
			local id = chapter.pool[((st + i - 2) % #chapter.pool) + 1]
			table.insert(enemies, { enemyId = id, slot = i, level = level })
		end
	end
	return {
		name = ("%s — Fase %d-%d"):format(chapter.name, ch, st),
		background = chapter.background,
		enemies = enemies,
		boss = isBoss,
	}
end

-- estrelas: 3 = ninguém caiu, 2 = no máximo um caiu, 1 = vitória
function Modes.storyStars(alive: number, total: number): number
	if alive >= total then
		return 3
	elseif alive >= total - 1 then
		return 2
	end
	return 1
end

-- INFINITO ----------------------------------------------------------------------------------------
function Modes.infiniteWave(n: number, rng: any): any
	local I = M.infinito
	local level = I.baseLevel + (n - 1) * I.levelPerWave
	local enemies = {}
	if n % I.bossEvery == 0 then
		local boss = M.bosses[((n // I.bossEvery - 1) % #M.bosses) + 1]
		table.insert(enemies, { enemyId = boss, slot = 1, level = level, hpMult = I.bossHpMult })
	else
		local count = n >= 10 and I.enemiesFromWave10 or I.enemiesPerWave
		local elements = { "agua", "fogo", "terra", "luz", "escuridao" }
		for i = 1, count do
			local el = elements[rng:nextInt(1, #elements)]
			local pool = (M.commonByElement :: any)[el]
			table.insert(enemies, { enemyId = pool[rng:nextInt(1, #pool)], slot = i, level = level })
		end
	end
	return { name = ("Onda %d"):format(n), background = I.background, enemies = enemies, boss = n % I.bossEvery == 0 }
end

-- recompensa total por N ondas vencidas (sem os marcos de recorde)
function Modes.infiniteReward(waves: number): any
	local R = M.infinito.reward
	local gold = 0
	for n = 1, waves do
		gold += R.goldBase + R.goldPerWave * n
	end
	return {
		gold = gold,
		gems = R.gems * (waves // R.gemsEvery),
		unitXp = R.unitXpPerWave * waves,
		accountXp = R.accountXpPerWave * waves,
	}
end

-- INCURSÃO ----------------------------------------------------------------------------------------
function Modes.raidBossForDay(day: number): string
	return M.bosses[(day % #M.bosses) + 1]
end

function Modes.raidAttemptsLeft(progress: any, now: number): number
	local r = progress.incursao
	if r.day ~= Modes.dayKey(now) then
		return M.incursao.attemptsPerDay
	end
	return math.max(0, M.incursao.attemptsPerDay - r.attempts)
end

function Modes.raidTier(damage: number): any
	local best = M.incursao.tiers[1]
	for _, t in M.incursao.tiers do
		if damage >= t.damage then
			best = t
		end
	end
	return best
end

function Modes.raidEncounter(now: number): any
	local R = M.incursao
	local boss = Modes.raidBossForDay(Modes.dayKey(now))
	return {
		name = "Incursão — " .. (Enemies.defs :: any)[boss].name,
		background = R.background,
		enemies = { { enemyId = boss, slot = 1, level = R.bossLevel, hpMult = R.hpMult } },
		maxRounds = R.maxRounds,
		boss = true,
	}
end

-- TORRE -------------------------------------------------------------------------------------------
function Modes.towerElement(floor: number): string
	local cyc = M.torre.elementCycle
	return cyc[((floor - 1) % #cyc) + 1]
end

function Modes.towerFloor(floor: number): any
	local T = M.torre
	assert(floor >= 1 and floor <= T.maxFloor, "andar inválido")
	local level = T.baseLevel + (floor - 1) * T.levelPerFloor
	local el = Modes.towerElement(floor)
	local enemies = {}
	local isBoss = floor % T.bossEvery == 0
	if isBoss then
		-- chefe do andar: o primeiro cujo elemento combina; senão, rodízio
		local pick = M.bosses[((floor // T.bossEvery - 1) % #M.bosses) + 1]
		for _, b in M.bosses do
			if (Enemies.defs :: any)[b].element == el then
				pick = b
			end
		end
		table.insert(enemies, { enemyId = pick, slot = 1, level = level, hpMult = T.bossHpMult })
	else
		local pool = (M.commonByElement :: any)[el]
		local count = floor < 5 and 2 or (floor < 30 and 3 or 4)
		for i = 1, count do
			table.insert(enemies, { enemyId = pool[((i - 1) % #pool) + 1], slot = i, level = level })
		end
	end
	return { name = ("Torre — Andar %d"):format(floor), background = T.background, enemies = enemies, element = el, boss = isBoss }
end

-- MONTAGEM ----------------------------------------------------------------------------------------
-- params: historia {chapter, stage}; torre {floor}; infinito/incursao sem parâmetros.
function Modes.build(mode: string, params: any, progress: any, now: number, rng: any): (any, string?)
	params = params or {}
	if mode == "infinito" then
		return Modes.infiniteWave(1, rng), nil
	elseif mode == "historia" then
		local ch, st = tonumber(params.chapter), tonumber(params.stage)
		if not ch or not st or not Modes.storyUnlocked(progress, ch, st) then
			return nil, "fase bloqueada"
		end
		return Modes.storyStage(ch, st), nil
	elseif mode == "incursao" then
		if Modes.raidAttemptsLeft(progress, now) <= 0 then
			return nil, "sem tentativas hoje"
		end
		return Modes.raidEncounter(now), nil
	elseif mode == "torre" then
		local floor = tonumber(params.floor) or (progress.torre.floor + 1)
		if floor ~= progress.torre.floor + 1 or floor > M.torre.maxFloor then
			return nil, "andar bloqueado"
		end
		return Modes.towerFloor(floor), nil
	end
	return nil, "modo desconhecido"
end

return Modes
