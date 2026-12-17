-- Executa os testes de regras: lune run tests/run
local H = require("./harness")
local process = require("@lune/process")

local shared = H.root("src/shared")
local function req(...)
	local n = shared
	for _, name in { ... } do
		n = n[name]
	end
	return H.require(n)
end

local suites = { "elements", "catalog", "bonds", "stats", "summons", "battle", "balance", "profile", "modes" }
local only = process.args[1]
for _, s in suites do
	if not only or only == s then
		print("== " .. s)
		local suite = require("./suites/" .. s)
		suite(H, req)
	end
end

local r = H.results()
print(("\n%d passaram, %d falharam"):format(r.passed, r.failed))
if r.failed > 0 then
	process.exit(1)
end
