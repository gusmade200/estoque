--!strict
-- Os cinco tipos elementais do jogo e a matriz de afinidade (linha = atacante, coluna = defensor).
-- Única fonte de verdade: o combate e a prévia da interface usam Rules/ElementResolver.

export type ElementId = "agua" | "fogo" | "terra" | "luz" | "escuridao"

local Elements = {}

Elements.ADVANTAGE = 1.25
Elements.NEUTRAL = 1.0

Elements.order = { "agua", "fogo", "terra", "luz", "escuridao" } :: { ElementId }

-- color/accent em hex para não depender de Color3 nos testes fora do Roblox.
-- icon descreve a forma (não depender só de cor): o cliente desenha o glifo correspondente.
Elements.info = {
	agua = { label = "Água", icon = "gota", glyph = "💧", color = "3a8ee6", accent = "9fd4ff" },
	fogo = { label = "Fogo", icon = "chama", glyph = "🔥", color = "e8562a", accent = "ffb03a" },
	terra = { label = "Terra", icon = "rocha", glyph = "🪨", color = "9a6a3a", accent = "d8a860" },
	luz = { label = "Luz", icon = "estrela", glyph = "⭐", color = "e3b13c", accent = "fff0a0" },
	escuridao = { label = "Escuridão", icon = "lua", glyph = "🌙", color = "7a4ab8", accent = "c8a0ff" },
}

local A, N = Elements.ADVANTAGE, Elements.NEUTRAL
Elements.matrix = {
	agua = { agua = N, fogo = A, terra = N, luz = N, escuridao = N },
	fogo = { agua = N, fogo = N, terra = A, luz = N, escuridao = N },
	terra = { agua = A, fogo = N, terra = N, luz = N, escuridao = N },
	luz = { agua = N, fogo = N, terra = N, luz = N, escuridao = A },
	escuridao = { agua = N, fogo = N, terra = N, luz = A, escuridao = N },
}

return Elements
