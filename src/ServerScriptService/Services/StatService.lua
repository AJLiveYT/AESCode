local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Configs.GameConfig)

local StatService = {}
StatService.LastTrain = {}
StatService.LastAttack = {}

function StatService:Init(services)
	self.Services = services
end

function StatService:CanTrain(player)
	local now = os.clock()
	local last = self.LastTrain[player] or 0
	if now - last < GameConfig.Train.Cooldown then
		return false
	end
	self.LastTrain[player] = now
	return true
end

function StatService:Train(player)
	if not self:CanTrain(player) then
		return
	end

	local data = self.Services.DataService:Get(player)
	if not data then
		return
	end

	local gain = math.floor(GameConfig.Train.BaseGain * self.Services.StateService:GetCharacterMultiplier(player))
	data.Power += math.max(1, gain)
	self.Services.StateService:Push(player)
end

function StatService:RewardCoins(player, amount)
	local data = self.Services.DataService:Get(player)
	if not data then
		return
	end
	data.Coins += amount
	self.Services.StateService:Push(player)
end

function StatService:SpendCoins(player, amount)
	local data = self.Services.DataService:Get(player)
	if not data or data.Coins < amount then
		return false
	end
	data.Coins -= amount
	self.Services.StateService:Push(player)
	return true
end

function StatService:GetDamage(player)
	local data = self.Services.DataService:Get(player)
	if not data then
		return 1
	end

	local multiplier = self.Services.StateService:GetCharacterMultiplier(player)
	return math.max(1, math.floor((data.Power / GameConfig.Combat.DamageFromPowerDivisor) + GameConfig.Combat.BaseDamage * multiplier))
end

function StatService:CanAttack(player)
	local now = os.clock()
	local last = self.LastAttack[player] or 0
	if now - last < GameConfig.Combat.AttackCooldown then
		return false
	end
	self.LastAttack[player] = now
	return true
end

return StatService
