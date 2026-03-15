local Players = game:GetService("Players")

local ServicesFolder = script.Parent:WaitForChild("Services")

local Services = {
	RemoteService = require(ServicesFolder.RemoteService),
	GamepassService = require(ServicesFolder.GamepassService),
	DataService = require(ServicesFolder.DataService),
	StateService = require(ServicesFolder.StateService),
	StatService = require(ServicesFolder.StatService),
	CharacterService = require(ServicesFolder.CharacterService),
	EggService = require(ServicesFolder.EggService),
	WorldService = require(ServicesFolder.WorldService),
	CombatService = require(ServicesFolder.CombatService),
}

Services.RemoteService:Init()
Services.GamepassService:Init()
Services.DataService:Init()
Services.StateService:Init(Services)
Services.StatService:Init(Services)
Services.CharacterService:Init(Services)
Services.EggService:Init(Services)
Services.WorldService:Init(Services)
Services.CombatService:Init(Services)

local TrainRequest = Services.RemoteService:Get("TrainRequest")
local RequestInitialData = Services.RemoteService:Get("RequestInitialData")
local HatchRequest = Services.RemoteService:Get("HatchRequest")
local EquipCharacterRequest = Services.RemoteService:Get("EquipCharacterRequest")
local UnequipCharacterRequest = Services.RemoteService:Get("UnequipCharacterRequest")
local EquipBestRequest = Services.RemoteService:Get("EquipBestRequest")
local TeleportRequest = Services.RemoteService:Get("TeleportRequest")
local UnlockWorldRequest = Services.RemoteService:Get("UnlockWorldRequest")
local ToggleSettingRequest = Services.RemoteService:Get("ToggleSettingRequest")

Players.PlayerAdded:Connect(function(player)
	Services.GamepassService:CachePlayer(player)
	Services.DataService:LoadPlayer(player)

	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		Services.CharacterService:RefreshFollowers(player)
		Services.StateService:Push(player)
	end)

	task.wait(0.25)
	Services.StateService:Push(player)
end)

Players.PlayerRemoving:Connect(function(player)
	Services.CharacterService:ClearFollowers(player)
	Services.DataService:CleanupPlayer(player)
end)

TrainRequest.OnServerEvent:Connect(function(player)
	Services.StatService:Train(player)
end)

RequestInitialData.OnServerEvent:Connect(function(player)
	Services.StateService:Push(player)
end)

HatchRequest.OnServerEvent:Connect(function(player, hatchMode)
	Services.EggService:Hatch(player, hatchMode)
end)

EquipCharacterRequest.OnServerEvent:Connect(function(player, charId)
	local ok, message = Services.CharacterService:Equip(player, charId)
	if message then
		Services.StateService:Notify(player, message, ok and "Success" or "Error")
	end
end)

UnequipCharacterRequest.OnServerEvent:Connect(function(player, charId)
	local ok, message = Services.CharacterService:Unequip(player, charId)
	if message then
		Services.StateService:Notify(player, message, ok and "Success" or "Error")
	end
end)

EquipBestRequest.OnServerEvent:Connect(function(player)
	Services.CharacterService:EquipBest(player)
	Services.StateService:Notify(player, "Equipped best characters", "Success")
end)

TeleportRequest.OnServerEvent:Connect(function(player, worldId)
	local ok, message = Services.WorldService:Teleport(player, worldId)
	if message then
		Services.StateService:Notify(player, message, ok and "Success" or "Error")
	end
end)

UnlockWorldRequest.OnServerEvent:Connect(function(player, worldId)
	local ok, message = Services.WorldService:Unlock(player, worldId)
	if message then
		Services.StateService:Notify(player, message, ok and "Success" or "Error")
	end
end)

ToggleSettingRequest.OnServerEvent:Connect(function(player, settingName, enabled)
	local data = Services.DataService:Get(player)
	if not data then
		return
	end

	if settingName == "AutoAttackEnabled" then
		if not Services.GamepassService:Has(player, "AutoAttack") then
			Services.StateService:Notify(player, "Auto Attack gamepass required", "Error")
			return
		end
	elseif settingName == "AutoTrainEnabled" then
		if not Services.GamepassService:Has(player, "AutoTrain") then
			Services.StateService:Notify(player, "Auto Train gamepass required", "Error")
			return
		end
	end

	data.Settings[settingName] = enabled == true
	Services.StateService:Push(player)
end)

task.spawn(function()
	while task.wait(0.35) do
		for _, player in ipairs(Players:GetPlayers()) do
			local data = Services.DataService:Get(player)
			if data and data.Settings.AutoTrainEnabled and Services.GamepassService:Has(player, "AutoTrain") then
				Services.StatService:Train(player)
			end
		end
	end
end)

_G.AESCodeServices = Services
