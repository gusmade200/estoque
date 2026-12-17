--!strict
-- Cliente: em construção nesta etapa (interface da seção 12 no próximo commit).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Push = Remotes:WaitForChild("Push") :: RemoteEvent
Push.OnClientEvent:Connect(function(kind, data)
	if kind == "profile_ready" then
		print("[PixelBonds] perfil carregado; armazenamento:", data.storageMode)
	end
end)
