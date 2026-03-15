local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GamepassConfig = require(ReplicatedStorage.Shared.Configs.GamepassConfig)

local GamepassService = {}
GamepassService.Owned = {}

local function safeOwnsPass(player, passId)
	if not passId or passId == 0 then
		return false
	end

	local ok, result = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)

	if ok then
		return result
	end

	warn(("Gamepass check failed for %s: %s"):format(player.Name, tostring(result)))
	return false
end

function GamepassService:Init()
	Players.PlayerRemoving:Connect(function(player)
		self.Owned[player] = nil
	end)
end

function GamepassService:CachePlayer(player)
	local owned = {}
	for name, passId in pairs(GamepassConfig.Passes) do
		owned[name] = safeOwnsPass(player, passId)
	end
	self.Owned[player] = owned
end

function GamepassService:Has(player, passName)
	local record = self.Owned[player]
	if not record then
		return false
	end
	return record[passName] == true
end

return GamepassService
