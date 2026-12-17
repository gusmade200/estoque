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
		H.eq(ids(Bonds.active({ "asta", "noelle", "naruto", "sasuke" })), "B01,B02")
	end)

	H.test("vínculo exige as duas unidades; duplicata não conta", function()
		H.eq(ids(Bonds.active({ "asta", "asta", "naruto", "wendy" })), "")
		H.eq(ids(Bonds.active({ "garou", "saitama" })), "B06")
		H.eq(ids(Bonds.active({ "garou", "garou" })), "")
	end)

	H.test("Naruto com Sasuke e Rock Lee ativa os dois vínculos dele", function()
		H.eq(ids(Bonds.active({ "naruto", "sasuke", "rock_lee" })), "B02,B05")
	end)

	H.test("bônus somam por categoria e respeitam o teto", function()
		local m = Bonds.modsFor({ "garou", "saitama" })
		H.near(m.garou.atk, 0.25, 1e-9)
		H.near(m.garou.skillDmg, 0.15, 1e-9)
		H.eq(m.saitama, nil)
		local m2 = Bonds.modsFor({ "naruto", "sasuke", "rock_lee", "itachi" })
		H.near(m2.naruto.atk, 0.12, 1e-9)
		H.near(m2.naruto.hp, 0.08, 1e-9)
		H.near(m2.sasuke.dmg, 0.10, 1e-9)
	end)

	H.test("vínculos possíveis mostram quem falta", function()
		local p = Bonds.possible({ "asta", "naruto" })
		local found = {}
		for _, x in p do
			found[x.bond.id] = x.missing
		end
		H.eq(found.B01, "noelle")
		H.eq(found.B02, "sasuke")
		H.eq(found.B05, "rock_lee")
	end)
end
