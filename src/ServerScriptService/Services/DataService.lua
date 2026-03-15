local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Configs.GameConfig)
local TableUtil = require(ReplicatedStorage.Shared.Util.TableUtil)

local DataService = {}
DataService.Store = nil
DataService.PlayerData = {}

function DataService:Init()
	self.Store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

	Players.PlayerRemoving:Connect(function(player)
		self:SavePlayer(player)
	end)

	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			self:SavePlayer(player)
		end
	end)
end

function DataService:CreateDefaultData()
	local data = TableUtil.DeepCopy(GameConfig.StartingData)
	data.DataVersion = GameConfig.DataVersion
	return data
end

function DataService:Get(player)
	return self.PlayerData[player]
end

function DataService:LoadPlayer(player)
	local data = self:CreateDefaultData()

	local ok, result = pcall(function()
		return self.Store:GetAsync("player_" .. player.UserId)
	end)

	if ok and result then
		for key, value in pairs(result) do
			data[key] = value
		end
	elseif not ok then
		warn(("Load failed for %s: %s"):format(player.Name, tostring(result)))
	end

	self.PlayerData[player] = data
	return data
end

function DataService:SavePlayer(player)
	local data = self.PlayerData[player]
	if not data then
		return
	end

	local ok, err = pcall(function()
		self.Store:SetAsync("player_" .. player.UserId, data)
	end)

	if not ok then
		warn(("Save failed for %s: %s"):format(player.Name, tostring(err)))
	end
end

function DataService:CleanupPlayer(player)
	self.PlayerData[player] = nil
end

return DataService
