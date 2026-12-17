--!strict
-- Remotes com esquema, validação de tipos/faixas, limite de frequência e respostas padronizadas.
-- O cliente só pede ações; o servidor decide tudo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Net = {}

local folder = Instance.new("Folder")
folder.Name = "Remotes"
local request = Instance.new("RemoteFunction")
request.Name = "Request"
request.Parent = folder
local push = Instance.new("RemoteEvent")
push.Name = "Push"
push.Parent = folder
folder.Parent = ReplicatedStorage

type Spec = { [string]: any }
local handlers: { [string]: { schema: Spec, perMinute: number, fn: (Player, any) -> any } } = {}
local buckets: { [Player]: { [string]: { tokens: number, last: number } } } = {}

local function checkField(value: any, rule: any): boolean
	if type(rule) == "string" then
		local optional = rule:sub(-1) == "?"
		local kind = optional and rule:sub(1, -2) or rule
		if value == nil then
			return optional
		end
		if kind == "integer" then
			return type(value) == "number" and value % 1 == 0 and value == value and math.abs(value) < 2 ^ 31
		elseif kind == "number" then
			return type(value) == "number" and value == value and math.abs(value) < 1e12
		elseif kind == "string" then
			return type(value) == "string" and #value <= 64
		end
		return type(value) == kind
	elseif type(rule) == "table" then
		if rule.kind == "array" then
			if value == nil then
				return rule.optional == true
			end
			if type(value) ~= "table" or #value > rule.max then
				return false
			end
			for k, v in value do
				if type(k) ~= "number" or not checkField(v, rule.of) then
					return false
				end
			end
			return true
		elseif rule.kind == "range" then
			return type(value) == "number" and value % 1 == 0 and value >= rule.min and value <= rule.max
		elseif rule.kind == "enum" then
			return rule.values[value] == true
		end
	end
	return false
end

local function validate(payload: any, schema: Spec): boolean
	if type(payload) ~= "table" then
		return false
	end
	for k in payload do
		if schema[k] == nil then
			return false -- campos desconhecidos são recusados
		end
	end
	for field, rule in schema do
		if not checkField(payload[field], rule) then
			return false
		end
	end
	return true
end

local function allow(player: Player, action: string, perMinute: number): boolean
	local now = os.clock()
	local pb = buckets[player]
	if not pb then
		pb = {}
		buckets[player] = pb
	end
	local b = pb[action]
	if not b then
		b = { tokens = perMinute, last = now }
		pb[action] = b
	end
	b.tokens = math.min(perMinute, b.tokens + (now - b.last) * perMinute / 60)
	b.last = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

function Net.handle(action: string, schema: Spec, perMinute: number, fn: (Player, any) -> any)
	handlers[action] = { schema = schema, perMinute = perMinute, fn = fn }
end

request.OnServerInvoke = function(player: Player, action: any, payload: any)
	if type(action) ~= "string" then
		return { ok = false, error = "ação inválida" }
	end
	local h = handlers[action]
	if not h then
		return { ok = false, error = "ação desconhecida" }
	end
	if not allow(player, action, h.perMinute) then
		return { ok = false, error = "muitas solicitações, aguarde" }
	end
	payload = payload or {}
	if not validate(payload, h.schema) then
		return { ok = false, error = "dados inválidos" }
	end
	local ok, result, err = pcall(h.fn, player, payload)
	if not ok then
		warn(("[Net] %s falhou para %d: %s"):format(action, player.UserId, tostring(result)))
		return { ok = false, error = "erro no servidor" }
	end
	if result == nil then
		return { ok = false, error = err or "recusado" }
	end
	return { ok = true, data = result }
end

function Net.push(player: Player, kind: string, data: any)
	push:FireClient(player, kind, data)
end

Players.PlayerRemoving:Connect(function(player)
	buckets[player] = nil
end)

-- exportado para testes de esquema
Net._validate = validate

return Net
