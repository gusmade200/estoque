return function(H, req)
	local Bonds = req("Rules", "Bonds")

	local function ids(list)
		local out = {}
		for _, b in list do
			table.insert(out, b.id)
		end
		table.sort(out)
		return table.concat(out, ",")
	end

	H.test("equipe da demonstração ativa B01 e B02", function()
		H.eq(ids(Bonds.active({ "kael", "lira", "ryo", "brasa" })), "B01,B02")
	end)

	H.test("vínculo exige as duas unidades; duplicata não conta", function()
		H.eq(ids(Bonds.active({ "kael", "kael", "ryo", "brisa" })), "")
		H.eq(ids(Bonds.active({ "varg", "orin" })), "B06")
		H.eq(ids(Bonds.active({ "varg", "varg" })), "")
	end)

	H.test("Ryo com Brasa e Tork ativa os dois vínculos dele", function()
		H.eq(ids(Bonds.active({ "ryo", "brasa", "tork" })), "B02,B05")
	end)

	H.test("bônus somam por categoria e respeitam o teto", function()
		local m = Bonds.modsFor({ "varg", "orin" })
		H.near(m.varg.atk, 0.25, 1e-9)
		H.near(m.varg.skillDmg, 0.15, 1e-9)
		H.eq(m.orin, nil)
		local m2 = Bonds.modsFor({ "ryo", "brasa", "tork", "nyx" })
		H.near(m2.ryo.atk, 0.12, 1e-9)
		H.near(m2.ryo.hp, 0.08, 1e-9)
		H.near(m2.brasa.dmg, 0.10, 1e-9)
	end)

	H.test("vínculos possíveis mostram quem falta", function()
		local p = Bonds.possible({ "kael", "ryo" })
		local found = {}
		for _, x in p do
			found[x.bond.id] = x.missing
		end
		H.eq(found.B01, "lira")
		H.eq(found.B02, "brasa")
		H.eq(found.B05, "tork")
	end)
end
