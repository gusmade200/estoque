return function(H, req)
	local Elements = req("Config", "Elements")
	local R = req("Rules", "ElementResolver")

	H.test("matriz cobre os 25 pares com os valores do prompt", function()
		local adv = {
			agua = { fogo = true },
			fogo = { terra = true },
			terra = { agua = true },
			luz = { escuridao = true },
			escuridao = { luz = true },
		}
		local count = 0
		for _, a in Elements.order do
			for _, d in Elements.order do
				count += 1
				local expected = adv[a][d] and 1.25 or 1.0
				H.eq(R.multiplier(a, d), expected, a .. "→" .. d)
			end
		end
		H.eq(count, 25)
	end)

	H.test("exemplo verificável: 1000 de Água contra Fogo = 1250; Fogo contra Água = 1000", function()
		H.eq(1000 * R.multiplier("agua", "fogo"), 1250)
		H.eq(1000 * R.multiplier("fogo", "agua"), 1000)
	end)

	H.test("tipos inexistentes são erro de validação, não um sexto elemento", function()
		for _, bad in { "vento", "raio", "natureza", "trevas", nil } do
			H.truthy(not R.isValid(bad), tostring(bad))
		end
		H.truthy(not pcall(R.multiplier, "vento", "agua"))
	end)

	H.test("Fogo é contrariado por Água (recomendação da corrida elemental)", function()
		local c = R.counters("fogo")
		H.eq(#c, 1)
		H.eq(c[1], "agua")
	end)
end
