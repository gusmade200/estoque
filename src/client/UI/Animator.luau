--!strict
-- Anima os personagens que têm folha de quadros (Assets/SpriteSheets): espera em loop e, quando a
-- unidade age (evento "action" vindo do servidor), a sequência de poder uma vez, voltando à espera.
-- Só troca o quadro exibido (ImageRectOffset); não decide nada da batalha.
local Sprites = require(script.Parent.Parent.Assets.Sprites)

local Animator = {}

type Bound = { img: ImageLabel, key: string, uid: string, flip: boolean }

local bound: { Bound } = {}
local powerStart: { [string]: number } = {}

-- Registra os sprites da arena recém-montada (refs.units de HUD.build).
function Animator.bind(units: { [string]: any })
	table.clear(bound)
	for uid, r in units do
		local img = r.sprite
		local key = img and img:GetAttribute("SheetKey")
		if key and Sprites.sheet(key) then
			table.insert(bound, { img = img, key = key, uid = uid, flip = img.ImageRectSize.X < 0 })
		end
	end
end

function Animator.onEvents(events: { any }?, now: number)
	for _, e in events or {} do
		if e.type == "action" and e.actor then
			powerStart[e.actor] = now
		end
	end
end

-- Quadro a mostrar no instante now (segundos) para a folha key e a unidade uid.
function Animator.frameAt(key: string, uid: string, now: number): number
	local sh = Sprites.sheet(key)
	local start = powerStart[uid]
	if start then
		local i = math.floor((now - start) * 1000 / sh.powerMs)
		if i < #sh.power then
			return sh.power[i + 1]
		end
		powerStart[uid] = nil
	end
	return sh.idle[(math.floor(now * 1000 / sh.idleMs) % #sh.idle) + 1]
end

function Animator.step(now: number)
	for _, b in bound do
		if b.img.Parent then
			Sprites.frame(b.img, b.key, Animator.frameAt(b.key, b.uid, now), b.flip)
		end
	end
end

return Animator
