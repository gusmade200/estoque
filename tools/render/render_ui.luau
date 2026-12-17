-- Renderizador headless: executa o CÓDIGO REAL da interface (src/client/UI) com as classes do
-- Roblox emuladas pelo Lune, calcula posições absolutas e grava uma lista de desenho em JSON.
-- tools/render/render.py transforma o JSON em PNG. Não é captura do Studio.
-- Uso: lune run tools/render/render_ui <cena> <saida.json> [largura] [altura]
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local H = require("../../tests/harness")
local Instance, UDim2 = roblox.Instance, roblox.UDim2
for _, k in { "Instance", "UDim2", "UDim", "Color3", "Vector2", "Enum", "Font", "ColorSequence", "NumberSequence", "Rect" } do
	H.globals[k] = roblox[k]
end
H.globals.warn = function(...)
	print("[warn]", ...)
end
local sharedRoot = H.root("src/shared")
local clientRoot = H.root("src/client")
H.globals.game = {
	GetService = function(_, name)
		return {
			WaitForChild = function(_, child)
				assert(name == "ReplicatedStorage" and child == "Shared", "serviço não emulado: " .. name)
				return sharedRoot
			end,
		}
	end,
}

local scene = process.args[1] or "battle"
local outPath = process.args[2] or "build/ui.json"
local W = tonumber(process.args[3]) or 1920
local Hh = tonumber(process.args[4]) or 1080

local Sprites = H.require(clientRoot.Assets.Sprites)
Sprites.runtime = false
local Kit = H.require(clientRoot.UI.Kit)
Kit.setScreen(W, Hh)

local root = Instance.new("Frame")
root.Name = "Root"
root.BackgroundTransparency = 1
root.Size = UDim2.fromOffset(W, Hh)

local Scenes = require("./scenes")
Scenes[scene](H, clientRoot, sharedRoot, root, Kit)

-- serialização -------------------------------------------------------------------------------------
local ops = {}
local function color(c)
	return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function walk(inst, px, py, pw, ph, depth, clip)
	if not inst:IsA("GuiObject") then
		return
	end
	if not inst.Visible then
		return
	end
	local size, pos, anchor = inst.Size, inst.Position, inst.AnchorPoint
	local w = size.X.Scale * pw + size.X.Offset
	local h = size.Y.Scale * ph + size.Y.Offset
	local x = px + pos.X.Scale * pw + pos.X.Offset - anchor.X * w
	local y = py + pos.Y.Scale * ph + pos.Y.Offset - anchor.Y * h
	local op = { class = inst.ClassName, name = inst.Name, x = x, y = y, w = w, h = h, clip = clip }
	op.bg = color(inst.BackgroundColor3)
	op.bgT = inst.BackgroundTransparency
	for _, c in inst:GetChildren() do
		if c.ClassName == "UICorner" then
			op.corner = c.CornerRadius.Offset + c.CornerRadius.Scale * math.min(w, h)
		elseif c.ClassName == "UIStroke" then
			local st = { color = color(c.Color), thickness = c.Thickness, t = c.Transparency }
			if c.ApplyStrokeMode.Name == "Contextual" and (inst:IsA("TextLabel") or inst:IsA("TextButton")) then
				op.textStrokeUi = st
			else
				op.stroke = st
			end
		elseif c.ClassName == "UIGradient" then
			local kp = c.Color.Keypoints
			op.gradient = { top = color(kp[1].Value), bottom = color(kp[#kp].Value), rotation = c.Rotation }
		end
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		op.text = inst.Text
		op.textColor = color(inst.TextColor3)
		op.textSize = inst.TextSize
		op.alignX = inst.TextXAlignment.Name
		op.alignY = inst.TextYAlignment.Name
		op.textStroke = inst.TextStrokeTransparency < 1
		op.wrap = inst.TextWrapped
		op.scaled = inst.TextScaled
		local lim = inst:FindFirstChildOfClass("UITextSizeConstraint")
		op.maxSize = lim and lim.MaxTextSize or nil
		op.bold = inst.FontFace.Weight.Name ~= "Regular"
	end
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		op.sprite = inst:GetAttribute("Sprite")
		op.rectOffset = { inst.ImageRectOffset.X, inst.ImageRectOffset.Y }
		op.rectSize = { inst.ImageRectSize.X, inst.ImageRectSize.Y }
		op.imageT = inst.ImageTransparency
		op.scaleType = inst.ScaleType.Name
		op.tint = color(inst.ImageColor3)
		if op.scaleType == "Slice" then
			local sc = inst.SliceCenter
			op.sliceCenter = { sc.Min.X, sc.Min.Y, sc.Max.X, sc.Max.Y }
			op.sliceScale = inst.SliceScale
		end
	end
	table.insert(ops, op)
	local childClip = clip
	if inst.ClipsDescendants then
		childClip = { x, y, w, h }
	end
	local kids = {}
	for i, c in inst:GetChildren() do
		if c:IsA("GuiObject") then
			table.insert(kids, { c = c, i = i })
		end
	end
	table.sort(kids, function(a, b)
		if a.c.ZIndex ~= b.c.ZIndex then
			return a.c.ZIndex < b.c.ZIndex
		end
		return a.i < b.i
	end)
	for _, k in kids do
		walk(k.c, x, y, w, h, depth + 1, childClip)
	end
end

walk(root, Kit.offsetX, Kit.offsetY, W, Hh, 0, nil)
fs.writeFile(outPath, serde.encode("json", { width = W, height = Hh, ops = ops }))
print(("%d elementos → %s"):format(#ops, outPath))
