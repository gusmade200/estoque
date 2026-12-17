--!strict
-- Carrega sprites: asset enviado (AssetIds) > pixels embutidos (SpriteData → EditableImage).
-- Sempre marca o atributo "Sprite" no ImageLabel (usado também pelo renderizador headless).
local SpriteData = require(script.Parent.SpriteData)
local AssetIds = require(script.Parent.AssetIds)
local SpriteSheets = require(script.Parent.SpriteSheets)

local Sprites = {}

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local lookup: { [number]: number } = {}
for i = 1, #B64 do
	lookup[string.byte(B64, i)] = i - 1
end

local function b64decode(s: string): buffer
	local clean = s:gsub("=", "")
	local n = math.floor(#clean * 3 / 4)
	local out = buffer.create(n)
	local o = 0
	for i = 1, #clean, 4 do
		local a = lookup[string.byte(clean, i)] or 0
		local b = lookup[string.byte(clean, i + 1) or 65] or 0
		local c = lookup[string.byte(clean, i + 2) or 65] or 0
		local d = lookup[string.byte(clean, i + 3) or 65] or 0
		local v = bit32.bor(bit32.lshift(a, 18), bit32.lshift(b, 12), bit32.lshift(c, 6), d)
		if o < n then
			buffer.writeu8(out, o, bit32.band(bit32.rshift(v, 16), 255))
			o += 1
		end
		if o < n then
			buffer.writeu8(out, o, bit32.band(bit32.rshift(v, 8), 255))
			o += 1
		end
		if o < n then
			buffer.writeu8(out, o, bit32.band(v, 255))
			o += 1
		end
	end
	return out
end

local sizes: { [string]: { number } } = {}

function Sprites.has(key: string): boolean
	return (AssetIds :: any)[key] ~= nil or (SpriteData :: any)[key] ~= nil
end

-- Folha de animação (personagens): metadados ou nil.
function Sprites.sheet(key: string): any
	return (SpriteSheets :: any)[key]
end

-- Pés do sprite (no quadro): folhas trazem o pivô; demais sprites usam o meio da base.
function Sprites.pivot(key: string): (number, number)
	local sh = (SpriteSheets :: any)[key]
	if sh then
		return sh.pivot[1], sh.pivot[2]
	end
	local w, h = Sprites.size(key)
	return w / 2, h
end

-- Recorte {x, y, w, h} do rosto ("face") ou do busto ("bust") no quadro 0, se houver.
function Sprites.crop(key: string, kind: string): { number }?
	local sh = (SpriteSheets :: any)[key]
	return sh and sh[kind] or nil
end

-- Mostra o quadro i (base 0) de uma folha; flip espelha na horizontal.
function Sprites.frame(label: any, key: string, i: number, flip: boolean?)
	local sh = (SpriteSheets :: any)[key]
	if not sh then
		return
	end
	local x = (i % sh.cols) * sh.w
	local y = (i // sh.cols) * sh.h
	if flip then
		label.ImageRectOffset = Vector2.new(x + sh.w, y)
		label.ImageRectSize = Vector2.new(-sh.w, sh.h)
	else
		label.ImageRectOffset = Vector2.new(x, y)
		label.ImageRectSize = Vector2.new(sh.w, sh.h)
	end
end

-- Tamanho de um quadro (folhas) ou da imagem inteira.
function Sprites.size(key: string): (number, number)
	local sh = (SpriteSheets :: any)[key]
	if sh then
		return sh.w, sh.h
	end
	local cached = sizes[key]
	if cached then
		return cached[1], cached[2]
	end
	local data = (SpriteData :: any)[key]
	if not data then
		return 96, 96
	end
	local head = b64decode(data:sub(1, 8))
	local w, h = buffer.readu16(head, 0), buffer.readu16(head, 2)
	sizes[key] = { w, h }
	return w, h
end

-- Decodifica para RGBA (w*h*4 bytes).
function Sprites.decode(key: string): (buffer?, number, number)
	local data = (SpriteData :: any)[key]
	if not data then
		return nil, 0, 0
	end
	local raw = b64decode(data)
	local w, h = buffer.readu16(raw, 0), buffer.readu16(raw, 2)
	local ncol = buffer.readu8(raw, 4)
	local palette = {}
	local p = 5
	for i = 1, ncol do
		palette[i] = { buffer.readu8(raw, p), buffer.readu8(raw, p + 1), buffer.readu8(raw, p + 2) }
		p += 3
	end
	local rgba = buffer.create(w * h * 4)
	local o = 0
	local len = buffer.len(raw)
	while p + 1 < len + 1 and o < w * h * 4 do
		local count = buffer.readu8(raw, p)
		local idx = buffer.readu8(raw, p + 1)
		p += 2
		if idx == 0 then
			o += count * 4 -- buffer novo já é zero (transparente)
		else
			local c = palette[idx]
			for _ = 1, count do
				buffer.writeu8(rgba, o, c[1])
				buffer.writeu8(rgba, o + 1, c[2])
				buffer.writeu8(rgba, o + 2, c[3])
				buffer.writeu8(rgba, o + 3, 255)
				o += 4
			end
		end
	end
	return rgba, w, h
end

local images: { [string]: any } = {}

local function editable(key: string): any
	if images[key] ~= nil then
		return images[key] or nil
	end
	local ok, img = pcall(function()
		local AssetService = game:GetService("AssetService")
		local rgba, w, h = Sprites.decode(key)
		if not rgba then
			return nil
		end
		local image = AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), rgba)
		return image
	end)
	images[key] = (ok and img) or false
	if not ok then
		warn("[Sprites] EditableImage indisponível para " .. key .. ": " .. tostring(img))
	end
	return ok and img or nil
end

-- Aplica o sprite ao ImageLabel/ImageButton.
function Sprites.apply(label: any, key: string)
	label:SetAttribute("Sprite", key)
	label.ResampleMode = Enum.ResamplerMode.Pixelated
	if (SpriteSheets :: any)[key] then
		Sprites.frame(label, key, 0) -- folhas mostram o 1º quadro de espera
	end
	if not Sprites.runtime then
		return
	end
	local id = (AssetIds :: any)[key]
	if id then
		label.Image = "rbxassetid://" .. tostring(id)
		return
	end
	local img = editable(key)
	if img then
		label.ImageContent = Content.fromObject(img)
	end
end

-- false no renderizador headless (Lune); true dentro do Roblox.
Sprites.runtime = true

return Sprites
