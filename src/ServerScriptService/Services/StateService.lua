local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.Shared.Configs.CharacterConfig)
local EggConfig = require(ReplicatedStorage.Shared.Configs.EggConfig)
local WorldConfig = require(ReplicatedStorage.Shared.Configs.WorldConfig)
local GameConfig = require(ReplicatedStorage.Shared.Configs.GameConfig)

local StateService = {}

function StateService:Init(services)
	self.Services = services
end

function StateService:GetCharacterMultiplier(player)
	local data = self.Services.DataService:Get(player)
	if not data then
		return 1
	end

	local total = 1
	for _, charId in ipairs(data.EquippedCharacters) do
		local character = CharacterConfig.Characters[charId]
		if character then
			total += (character.Multiplier - 1)
		end
	end

	return math.max(1, total)
end

function StateService:GetMaxEquip(player)
	if self.Services.GamepassService:Has(player, "ExtraEquip") then
		return GameConfig.StatCaps.MaxEquippedWithPass
	end
	return GameConfig.StatCaps.MaxEquippedBase
end

function StateService:BuildClientState(player)
	local data = self.Services.DataService:Get(player)
	if not data then
		return nil
	end

	local ownedList = {}
	for charId, amount in pairs(data.OwnedCharacters) do
		local char = CharacterConfig.Characters[charId]
		if char then
			table.insert(ownedList, {
				Id = charId,
				Name = char.Name,
				Amount = amount,
				Multiplier = char.Multiplier,
				Rarity = char.Rarity,
				Equipped = table.find(data.EquippedCharacters, charId) ~= nil,
			})
		end
	end

	table.sort(ownedList, function(a, b)
		if a.Multiplier == b.Multiplier then
			return a.Name < b.Name
		end
		return a.Multiplier > b.Multiplier
	end)

	local worldList = {}
	for _, worldId in ipairs(WorldConfig.Order) do
		local world = WorldConfig.Worlds[worldId]
		table.insert(worldList, {
			Id = worldId,
			Name = world.Name,
			Unlocked = data.UnlockedWorlds[worldId] == true,
			UnlockCost = world.UnlockCost,
		})
	end

	local currentWorld = WorldConfig.Worlds[data.CurrentWorld]
	local egg = EggConfig.Eggs[currentWorld.EggId]

	return {
		Stats = {
			Coins = data.Coins,
			Power = data.Power,
			Gems = data.Gems,
			CurrentWorld = data.CurrentWorld,
			CharacterMultiplier = self:GetCharacterMultiplier(player),
			MaxEquip = self:GetMaxEquip(player),
		},
		Inventory = ownedList,
		Worlds = worldList,
		CurrentEgg = {
			Id = egg.Id,
			Name = egg.Name,
			CostCoins = egg.CostCoins,
			CostRobux = egg.CostRobux,
		},
		Settings = data.Settings,
		Passes = {
			AutoAttack = self.Services.GamepassService:Has(player, "AutoAttack"),
			AutoTrain = self.Services.GamepassService:Has(player, "AutoTrain"),
			TripleHatch = self.Services.GamepassService:Has(player, "TripleHatch"),
			ExtraEquip = self.Services.GamepassService:Has(player, "ExtraEquip"),
			FastTeleport = self.Services.GamepassService:Has(player, "FastTeleport"),
		}
	}
end

function StateService:Push(player)
	local state = self:BuildClientState(player)
	if state then
		self.Services.RemoteService:Get("UIState"):FireClient(player, state)
	end
end

function StateService:Notify(player, text, kind)
	self.Services.RemoteService:Get("Notify"):FireClient(player, {
		Text = text,
		Kind = kind or "Info",
	})
end

return StateService
