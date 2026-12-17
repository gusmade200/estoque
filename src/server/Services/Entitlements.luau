--!strict
-- Resolve benefícios: titularidade verificada do passe OU resgate interno de voucher (marco D).
local MarketplaceService = game:GetService("MarketplaceService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Monetization = require(Shared.Config.Monetization)

local Entitlements = {}
local cache: { [string]: boolean } = {}

function Entitlements.has(player: Player, profile: any, benefit: string): boolean
	if profile and profile.entitlements and profile.entitlements[benefit] then
		return true
	end
	for _, pass in Monetization.passes do
		if pass.benefit == benefit and pass.gamePassId then
			local k = player.UserId .. ":" .. pass.gamePassId
			if cache[k] == nil then
				local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.gamePassId)
				if not ok then
					return false -- falha de consulta não libera benefício pago
				end
				cache[k] = owns
			end
			if cache[k] then
				return true
			end
		end
	end
	return false
end

return Entitlements
