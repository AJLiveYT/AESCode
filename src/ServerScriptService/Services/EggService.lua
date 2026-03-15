local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggConfig = require(ReplicatedStorage.Shared.Configs.EggConfig)
local CharacterConfig = require(ReplicatedStorage.Shared.Configs.CharacterConfig)
local WeightedRandom = require(ReplicatedStorage.Shared.Util.WeightedRandom)

local EggService = {}

function EggService:Init(services)
	self.Services = services
end

function EggService:GetCurrentEgg(player)
	local data = self.Services.DataService:Get(player)
	if not data then
		return nil
	end
	local world = data.CurrentWorld
	for _, egg in pairs(EggConfig.Eggs) do
		if egg.WorldId == world then
			return egg
		end
	end
	return nil
end

function EggService:Hatch(player, hatchMode)
	local egg = self:GetCurrentEgg(player)
	if not egg then
		return
	end

	local amount = 1
	if hatchMode == "Triple" then
		if not self.Services.GamepassService:Has(player, "TripleHatch") then
			self.Services.StateService:Notify(player, "Triple Hatch gamepass required", "Error")
			return
		end
		amount = 3
	end

	local totalCost = egg.CostCoins * amount
	if not self.Services.StatService:SpendCoins(player, totalCost) then
		self.Services.StateService:Notify(player, "Not enough coins", "Error")
		return
	end

	local rewarded = {}
	for _ = 1, amount do
		local rolled = WeightedRandom.Roll(egg.Characters)
		if rolled then
			self.Services.CharacterService:GiveCharacter(player, rolled.Id, 1)
			local info = CharacterConfig.Characters[rolled.Id]
			table.insert(rewarded, info.Name)
		end
	end

	self.Services.StateService:Notify(player, "Hatched: " .. table.concat(rewarded, ", "), "Success")
	self.Services.StateService:Push(player)
end

return EggService
