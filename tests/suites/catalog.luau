return function(H, req)
	local Units = req("Rules", "Units")
	local BondCatalog = req("Config", "BondCatalog")
	local Kits = req("Config", "Kits")
	local Enemies = req("Config", "Enemies")
	local R = req("Rules", "ElementResolver")

	H.test("catálogo tem 36 unidades com tipos e tiers válidos", function()
		H.eq(#Units.all(), 36)
		local errors, counts = Units.validate()
		H.eq(#errors, 0, table.concat(errors, "; "))
		H.eq(counts.r3, 6, "3 estrelas")
		H.eq(counts.r4, 10, "4 estrelas")
		H.eq(counts.r5, 15, "5 estrelas")
		H.eq(counts.mitico, 2, "míticos")
		H.eq(counts.secreto, 2, "secretos")
		H.eq(counts.divino, 1, "divino")
	end)

	H.test("lançamento: secretos são Jin-Woo e Shanks; divino é Goku", function()
		H.eq(Units.get("jinwoo").rarity, "secreto")
		H.eq(Units.get("shanks").rarity, "secreto")
		H.eq(Units.get("goku").rarity, "divino")
		H.eq(Units.get("garou").rarity, "mitico")
		H.eq(Units.get("gon").rarity, "mitico")
		H.eq(Units.get("saitama").rarity, "r5")
	end)

	H.test("cada unidade tem 4 habilidades, despertar e vínculo", function()
		for _, u in Units.all() do
			H.eq(#u.abilities, 4, u.id)
			H.truthy(#u.bondIds >= 1, u.id .. " sem vínculo")
			H.truthy(u.awakeningName ~= "", u.id)
		end
	end)

	H.test("20 vínculos, dois participantes distintos da mesma franquia", function()
		H.eq(#BondCatalog, 20)
		for _, b in BondCatalog do
			H.eq(#b.unitIds, 2, b.id)
			local a, c = Units.get(b.unitIds[1]), Units.get(b.unitIds[2])
			H.truthy(a.id ~= c.id, b.id)
			H.eq(a.referenceFranchise, c.referenceFranchise, b.id .. " franquias")
			H.truthy(#b.narrativeConnection > 10, b.id .. " sem conexão narrativa")
		end
	end)

	H.test("marco A: as 8 unidades prioritárias têm kit completo", function()
		for _, id in { "asta", "noelle", "naruto", "sasuke", "garou", "saitama", "naofumi", "wendy" } do
			local k = Kits.units[id]
			H.truthy(k, id)
			H.truthy(k.skills.basic and k.skills.active and k.skills.ultimate and k.passive, id)
			H.truthy(Kits.passives[k.passive], id .. " passiva sem parâmetros")
		end
	end)

	H.test("todo inimigo tem tipo elemental válido", function()
		for id, e in Enemies.defs do
			H.truthy(R.isValid(e.element), id)
		end
		H.eq(Enemies.defs.guardian_abyss.element, "terra")
	end)
end
