--!strict
-- GERADO por tools/art/build_assets.py. Não editar à mão.
-- Pixels embutidos (paleta + RLE em base64) dos sprites, divididos em partes. Quando houver asset
-- enviado ao Roblox, Assets/AssetIds tem prioridade e estes dados viram apenas reserva.
local all: { [string]: string } = {}
for i = 1, 19 do
	for k, v in require((script :: any)["Part" .. i]) do
		all[k] = v
	end
end
return all
