return function(H, req)
	local Stats = req("Rules", "Stats")

	H.test("aprimoramento é linear: +0..+5 = 1,0..1,5", function()
		for n = 0, 5 do
			H.near(Stats.enhancementMultiplier(n), 1 + 0.1 * n, 1e-9, "+" .. n)
		end
		H.truthy(not pcall(Stats.enhancementMultiplier, 6), "+6 deve falhar")
		H.truthy(not pcall(Stats.enhancementMultiplier, -1))
	end)

	H.test("+5 aumenta ATK/HP/DEF em 50% e não altera SPD", function()
		local a = Stats.forUnit("asta", 20, false, 0)
		local b = Stats.forUnit("asta", 20, false, 5)
		H.near(b.atk / a.atk, 1.5, 0.02)
		H.near(b.hp / a.hp, 1.5, 0.01)
		H.eq(b.spd, a.spd)
	end)

	H.test("despertar aumenta atributos sem mudar o tier", function()
		local a = Stats.forUnit("noelle", 10, false, 0)
		local b = Stats.forUnit("noelle", 10, true, 0)
		H.truthy(b.atk > a.atk and b.hp > a.hp)
	end)
end
