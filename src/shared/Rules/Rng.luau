--!strict
-- Gerador determinístico (xorshift32). O servidor cria a semente com Random; os testes injetam a sua.
local Rng = {}
Rng.__index = Rng

export type Rng = typeof(setmetatable({} :: { state: number, draws: number }, Rng))

function Rng.new(seed: number): Rng
	-- embaralha a semente para que sementes vizinhas gerem sequências independentes
	local s = bit32.bxor(bit32.band(math.floor(seed), 0xFFFFFFFF), 0x9E3779B9)
	if s == 0 then
		s = 0x6A09E667
	end
	local r = setmetatable({ state = s, draws = 0 }, Rng)
	for _ = 1, 8 do
		r:nextU32()
	end
	r.draws = 0
	return r
end

function Rng.nextU32(self: Rng): number
	local x = self.state
	x = bit32.bxor(x, bit32.lshift(x, 13))
	x = bit32.bxor(x, bit32.rshift(x, 17))
	x = bit32.bxor(x, bit32.lshift(x, 5))
	self.state = x
	self.draws += 1
	return x
end

-- [0, 1)
function Rng.nextFloat(self: Rng): number
	return self:nextU32() / 4294967296
end

-- inteiro em [a, b]
function Rng.nextInt(self: Rng, a: number, b: number): number
	return a + math.floor(self:nextFloat() * (b - a + 1))
end

function Rng.chance(self: Rng, p: number): boolean
	if p <= 0 then
		return false
	elseif p >= 1 then
		return true
	end
	return self:nextFloat() < p
end

return Rng
