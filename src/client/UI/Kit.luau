--!strict
-- Kit de interface: tema, escala e componentes básicos (painel, texto, botão, barra, ícone, janela).
-- Coordenadas de referência em 1920×1080, convertidas por Kit.S() conforme a tela real.
local Sprites = require(script.Parent.Parent.Assets.Sprites)

local Kit = {}

Kit.scale = 1
Kit.offsetX = 0
Kit.offsetY = 0

local function rgb(hex: string): Color3
	return Color3.fromRGB(tonumber(hex:sub(1, 2), 16) :: number, tonumber(hex:sub(3, 4), 16) :: number, tonumber(hex:sub(5, 6), 16) :: number)
end
Kit.rgb = rgb

Kit.theme = {
	panel = rgb("2a2350"),
	panelDark = rgb("1c1738"),
	panelLight = rgb("3a3170"),
	inset = rgb("15112b"),
	gold = rgb("e8b84a"),
	goldDark = rgb("8a6420"),
	outline = rgb("0c0a18"),
	text = rgb("f4f0ff"),
	textDim = rgb("a8a0d0"),
	textGold = rgb("ffd56a"),
	hp = rgb("4ad66a"),
	hpBack = rgb("1a3a24"),
	energy = rgb("3a9aff"),
	energyBack = rgb("16284a"),
	shield = rgb("d8e8ff"),
	red = rgb("e0403a"),
	green = rgb("3ab85a"),
	blue = rgb("3a7ae0"),
	purple = rgb("6a4ad0"),
	cyan = rgb("3ad8e8"),
	nav = {
		jogar = rgb("d8502a"),
		herois = rgb("7a4ad0"),
		mochila = rgb("d8922a"),
		pets = rgb("d8b02a"),
		guilda = rgb("3a9a5a"),
		missoes = rgb("2aa8c0"),
		loja = rgb("d03a9a"),
	},
	rarity = {
		r3 = rgb("9aa4b0"),
		r4 = rgb("5aa8f0"),
		r5 = rgb("f0c040"),
		mitico = rgb("ff5a8a"),
		secreto = rgb("3ae0d0"),
		divino = rgb("fff2a8"),
	},
}

Kit.font = Font.new("rbxasset://fonts/families/PressStart2P.json")

function Kit.setScreen(w: number, h: number)
	Kit.scale = math.min(w / 1920, h / 1080)
	Kit.offsetX = math.floor((w - 1920 * Kit.scale) / 2)
	Kit.offsetY = math.floor((h - 1080 * Kit.scale) / 2)
end

function Kit.S(px: number): number
	return math.floor(px * Kit.scale + 0.5)
end

function Kit.new(class: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(class)
	local parent = nil
	for k, v in props or {} do
		if k == "Parent" then
			parent = v
		elseif k == "Attributes" then
			for ak, av in v do
				inst:SetAttribute(ak, av)
			end
		else
			(inst :: any)[k] = v
		end
	end
	for _, c in children or {} do
		c.Parent = inst
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- Retângulo em coordenadas de referência (relativas ao pai, também em referência).
function Kit.rect(x: number, y: number, w: number, h: number): (UDim2, UDim2)
	return UDim2.fromOffset(Kit.S(x), Kit.S(y)), UDim2.fromOffset(Kit.S(w), Kit.S(h))
end

local function place(inst: any, r: { number })
	local pos, size = Kit.rect(r[1], r[2], r[3], r[4])
	inst.Position = pos
	inst.Size = size
end
Kit.place = place

function Kit.corner(inst: Instance, px: number?)
	Kit.new("UICorner", { CornerRadius = UDim.new(0, Kit.S(px or 4)), Parent = inst })
end

function Kit.stroke(inst: Instance, color: Color3?, thickness: number?, transparency: number?)
	Kit.new("UIStroke", {
		Color = color or Kit.theme.outline,
		Thickness = math.max(1, Kit.S(thickness or 3)),
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = inst,
	})
end

function Kit.frame(parent: Instance, r: { number }, color: Color3?, transparency: number?, name: string?): Frame
	local f = Kit.new("Frame", {
		Name = name or "Frame",
		BackgroundColor3 = color or Kit.theme.panel,
		BackgroundTransparency = transparency or 0,
		BorderSizePixel = 0,
		Parent = parent,
	})
	place(f, r)
	return f
end

-- Painel padrão: fundo índigo, borda escura e filete dourado.
function Kit.panel(parent: Instance, r: { number }, opts: any?): Frame
	opts = opts or {}
	local f = Kit.frame(parent, r, opts.color or Kit.theme.panel, opts.transparency, opts.name)
	Kit.corner(f, opts.corner or 4)
	Kit.stroke(f, opts.stroke or Kit.theme.gold, opts.thickness or 3)
	return f
end

function Kit.text(parent: Instance, r: { number }, text: string, opts: any?): TextLabel
	opts = opts or {}
	local t = Kit.new("TextLabel", {
		Name = opts.name or "Text",
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = opts.color or Kit.theme.text,
		TextSize = Kit.S(opts.size or 18),
		FontFace = Kit.font,
		TextXAlignment = opts.align or Enum.TextXAlignment.Left,
		TextYAlignment = opts.valign or Enum.TextYAlignment.Center,
		TextStrokeTransparency = opts.stroke == false and 1 or 0,
		TextStrokeColor3 = Kit.theme.outline,
		TextWrapped = opts.wrap == true,
		Parent = parent,
	})
	place(t, r)
	return t
end

-- Botão com chanfro inferior (aparência de bloco) e texto com contorno.
function Kit.button(parent: Instance, r: { number }, text: string, color: Color3, opts: any?): TextButton
	opts = opts or {}
	local b = Kit.new("TextButton", {
		Name = opts.name or ("Botao_" .. text),
		BackgroundColor3 = color,
		AutoButtonColor = true,
		BorderSizePixel = 0,
		Text = "",
		Parent = parent,
	})
	place(b, r)
	Kit.corner(b, 4)
	Kit.stroke(b, Kit.theme.outline, 3)
	local h = r[4]
	Kit.frame(b, { 0, h - 8, r[3], 8 }, color:Lerp(Color3.new(0, 0, 0), 0.35), 0, "Chanfro")
	Kit.frame(b, { 4, 3, r[3] - 8, 4 }, color:Lerp(Color3.new(1, 1, 1), 0.35), 0, "Brilho")
	local iconW = 0
	if opts.icon then
		local s = opts.iconSize or (h - 18)
		Kit.icon(b, { 12, (h - s) / 2 - 2, s, s }, opts.icon)
		iconW = s + 8
	end
	Kit.text(b, { 8 + iconW, 0, r[3] - 16 - iconW, h - 6 }, text, {
		size = opts.textSize or 18,
		align = opts.align or Enum.TextXAlignment.Center,
		color = opts.textColor,
		name = "Label",
	})
	return b
end

function Kit.icon(parent: Instance, r: { number }, key: string, opts: any?): ImageLabel
	local img = Kit.new(opts and opts.button and "ImageButton" or "ImageLabel", {
		Name = "Icon_" .. key,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Parent = parent,
	})
	place(img, r)
	Sprites.apply(img, key)
	return img
end

-- Recorte de um sprite (ex.: rosto para retratos provisórios).
function Kit.crop(parent: Instance, r: { number }, key: string, crop: { number }): ImageLabel
	local img = Kit.new("ImageLabel", { Name = "Crop_" .. key, BackgroundTransparency = 1, Parent = parent })
	place(img, r)
	Sprites.apply(img, key)
	img.ImageRectOffset = Vector2.new(crop[1], crop[2])
	img.ImageRectSize = Vector2.new(crop[3], crop[4])
	return img
end

-- Barra com fundo, preenchimento e texto opcional. Retorna o frame de preenchimento.
function Kit.bar(parent: Instance, r: { number }, pct: number, fill: Color3, back: Color3, label: string?, textSize: number?): (Frame, TextLabel?)
	local bg = Kit.frame(parent, r, back, 0, "Barra")
	Kit.corner(bg, 2)
	Kit.stroke(bg, Kit.theme.outline, 2)
	local f = Kit.new("Frame", {
		Name = "Fill",
		BackgroundColor3 = fill,
		BorderSizePixel = 0,
		Size = UDim2.new(math.clamp(pct, 0, 1), 0, 1, 0),
		Parent = bg,
	})
	Kit.corner(f, 2)
	local shine = Kit.frame(f, { 0, 0, 0, 0 }, fill:Lerp(Color3.new(1, 1, 1), 0.3), 0.2, "Brilho")
	shine.Size = UDim2.new(1, 0, 0.3, 0)
	local t = nil
	if label then
		t = Kit.text(bg, { 0, 0, r[3], r[4] }, label, { size = textSize or math.floor(r[4] * 0.7), align = Enum.TextXAlignment.Center, name = "Valor" })
	end
	return f, t
end

-- Janela modal no estilo do jogo: placa dourada de título e botão vermelho de fechar.
-- Retorna (janela, área de conteúdo, botão fechar); quem chama conecta os eventos.
function Kit.window(parent: Instance, title: string, r: { number }): (Frame, Frame, TextButton)
	local shade = Kit.frame(parent, { -2000, -2000, 6000, 6000 }, Color3.new(0, 0, 0), 0.45, "Sombra")
	local win = Kit.panel(parent, r, { name = "Janela", color = Kit.theme.panel, thickness = 5 })
	win.ZIndex = 5
	local inner = Kit.frame(win, { 14, 14, r[3] - 28, r[4] - 28 }, Kit.theme.panel, 0, "Conteudo")
	Kit.stroke(inner, Kit.theme.panelLight, 2)
	local plate = Kit.panel(win, { r[3] / 2 - 300, -44, 600, 76 }, { color = Kit.theme.gold, stroke = Kit.theme.outline, thickness = 4, name = "Titulo" })
	Kit.frame(plate, { 6, 58, 588, 12 }, Kit.theme.goldDark, 0, "Chanfro")
	Kit.text(plate, { 0, 0, 600, 64 }, title, { size = 34, align = Enum.TextXAlignment.Center })
	local close = Kit.button(win, { r[3] - 70, -30, 84, 70 }, "X", Kit.theme.red, { textSize = 32, name = "Fechar" })
	return win, inner, close
end

return Kit
