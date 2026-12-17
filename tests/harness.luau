-- Harness de testes em Lune: emula o require estilo Roblox (script.Parent.X) sobre os arquivos
-- do projeto Rojo, para rodar as regras puras fora do Studio.
-- Uso: lune run tests/run
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local Harness = {}
-- globais extras injetadas nos módulos (ex.: classes do Roblox emuladas pelo renderizador)
Harness.globals = {} :: { [string]: any }
local function globalLookup(_, k)
	local v = Harness.globals[k]
	if v ~= nil then
		return v
	end
	return (_G :: any)[k]
end

local cache: { [string]: any } = {}
local nodes: { [string]: any } = {}
local meta: { [any]: { path: string, kind: string } } = {}

-- Índice de arquivos montado antes (fs do Lune não pode ser chamado dentro de metamétodos).
local files: { [string]: boolean } = {}
local dirs: { [string]: boolean } = {}
local function scan(dir: string)
	dirs[dir] = true
	for _, name in fs.readDir(dir) do
		local p = dir .. "/" .. name
		if fs.isDir(p) then
			scan(p)
		else
			files[p] = true
		end
	end
end

local function parentPath(path: string): string
	return path:match("^(.*)/[^/]+$") or "."
end

local node

local function loadModule(path: string, self: any)
	if cache[path] ~= nil then
		return cache[path]
	end
	local file = path
	if meta[self].kind == "dir" then
		file = path .. "/init.luau"
	end
	local source = fs.readFile(file)
	local env = setmetatable({
		script = self,
		require = function(target)
			assert(type(target) == "table" and meta[target], "require recebeu algo que não é um módulo: " .. tostring(target))
			return loadModule(meta[target].path, target)
		end,
	}, { __index = globalLookup })
		for gk, gv in Harness.globals do
			env[gk] = gv
		end
	local chunk = luau.load(source, { debugName = file, environment = env })
	local result = chunk()
	cache[path] = result
	return result
end

node = function(path: string, kind: string)
	local key = kind .. ":" .. path
	if nodes[key] then
		return nodes[key]
	end
	local n = setmetatable({}, {
		__index = function(self, name)
			if name == "Parent" then
				-- arquivo dentro de pasta: o Parent é a pasta; pasta com init: o Parent é a pasta-mãe
				return node(parentPath(path), "dir")
			elseif name == "Name" then
				return path:match("([^/]+)$")
			end
			local base = path
			local f = base .. "/" .. name .. ".luau"
			if files[f] then
				return node(base .. "/" .. name, "file")
			end
			local d = base .. "/" .. name
			if dirs[d] then
				return node(d, "dir")
			end
			error(("%s não é filho de %s"):format(name, path), 2)
		end,
		__tostring = function()
			return path
		end,
	})
	meta[n] = { path = path, kind = kind }
	nodes[key] = n
	return n
end

-- Ajusta arquivos: um nó "file" de caminho X carrega X.luau.
local rawLoad = loadModule
loadModule = function(path: string, self: any)
	if meta[self].kind == "file" then
		if cache[path] ~= nil then
			return cache[path]
		end
		local source = fs.readFile(path .. ".luau")
		local env = setmetatable({
			script = self,
			require = function(target)
				assert(type(target) == "table" and meta[target], "require inválido")
				return loadModule(meta[target].path, target)
			end,
		}, { __index = globalLookup })
		for gk, gv in Harness.globals do
			env[gk] = gv
		end
		local result = luau.load(source, { debugName = path .. ".luau", environment = env })()
		cache[path] = result
		return result
	end
	return rawLoad(path, self)
end

function Harness.root(path: string)
	if not dirs[path] then
		scan(path)
	end
	return node(path, "dir")
end

function Harness.require(target)
	return loadModule(meta[target].path, target)
end

-- mini framework ------------------------------------------------------------------------------------
local results = { passed = 0, failed = 0, failures = {} }

function Harness.test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		results.passed += 1
		print("  ok   " .. name)
	else
		results.failed += 1
		table.insert(results.failures, { name = name, err = err })
		print("  FAIL " .. name .. "\n       " .. tostring(err))
	end
end

function Harness.eq(a, b, msg: string?)
	if a ~= b then
		error(("%sesperado %s, obtido %s"):format(msg and (msg .. ": ") or "", tostring(b), tostring(a)), 2)
	end
end

function Harness.near(a: number, b: number, tol: number, msg: string?)
	if math.abs(a - b) > tol then
		error(("%sesperado %s ± %s, obtido %s"):format(msg and (msg .. ": ") or "", tostring(b), tostring(tol), tostring(a)), 2)
	end
end

function Harness.truthy(v, msg: string?)
	if not v then
		error(msg or "esperado verdadeiro", 2)
	end
end

function Harness.results()
	return results
end

return Harness
