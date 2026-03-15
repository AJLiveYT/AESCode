local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.Shared.Configs.CharacterConfig)
local GameConfig = require(ReplicatedStorage.Shared.Configs.GameConfig)

local CharacterService = {}
CharacterService.FollowerModels = {}

local function createFollowerModel(characterName, color)
	local model = Instance.new("Model")
	model.Name = characterName

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(2, 2, 1)
	root.Anchored = true
	root.CanCollide = false
	root.Color = color
	root.Material = Enum.Material.Neon
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.Anchored = true
	head.CanCollide = false
	head.Color = Color3.fromRGB(255, 229, 204)
	head.Material = Enum.Material.SmoothPlastic
	head.Parent = model

	local tag = Instance.new("BillboardGui")
	tag.Name = "NameTag"
	tag.Size = UDim2.new(0, 180, 0, 50)
	tag.StudsOffset = Vector3.new(0, 3.5, 0)
	tag.AlwaysOnTop = true
	tag.Parent = root

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.TextScaled = true
	text.Font = Enum.Font.GothamBold
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextStrokeTransparency = 0
	text.Text = characterName
	text.Parent = tag

	model.PrimaryPart = root
	return model
end

function CharacterService:Init(services)
	self.Services = services

	local folder = workspace:FindFirstChild("Followers") or Instance.new("Folder")
	folder.Name = "Followers"
	folder.Parent = workspace
	self.Folder = folder

	RunService.Heartbeat:Connect(function()
		self:UpdateFollowers()
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:ClearFollowers(player)
	end)
end

function CharacterService:GiveCharacter(player, charId, amount)
	local data = self.Services.DataService:Get(player)
	if not data then
		return
	end

	data.OwnedCharacters[charId] = (data.OwnedCharacters[charId] or 0) + (amount or 1)
	self.Services.StateService:Push(player)
end

function CharacterService:Equip(player, charId)
	local data = self.Services.DataService:Get(player)
	if not data then
		return false, "No player data"
	end

	if (data.OwnedCharacters[charId] or 0) <= 0 then
		return false, "You do not own that character"
	end

	if table.find(data.EquippedCharacters, charId) then
		return false, "Already equipped"
	end

	local maxEquip = self.Services.StateService:GetMaxEquip(player)
	if #data.EquippedCharacters >= maxEquip then
		return false, "Equip limit reached"
	end

	table.insert(data.EquippedCharacters, charId)
	self:RefreshFollowers(player)
	self.Services.StateService:Push(player)
	return true
end

function CharacterService:Unequip(player, charId)
	local data = self.Services.DataService:Get(player)
	if not data then
		return false, "No player data"
	end

	for i, equippedId in ipairs(data.EquippedCharacters) do
		if equippedId == charId then
			table.remove(data.EquippedCharacters, i)
			self:RefreshFollowers(player)
			self.Services.StateService:Push(player)
			return true
		end
	end

	return false, "Character not equipped"
end

function CharacterService:EquipBest(player)
	local data = self.Services.DataService:Get(player)
	if not data then
		return
	end

	local candidates = {}
	for charId, amount in pairs(data.OwnedCharacters) do
		if amount > 0 then
			local info = CharacterConfig.Characters[charId]
			if info then
				table.insert(candidates, info)
			end
		end
	end

	table.sort(candidates, function(a, b)
		return a.Multiplier > b.Multiplier
	end)

	data.EquippedCharacters = {}
	for i = 1, math.min(self.Services.StateService:GetMaxEquip(player), #candidates) do
		table.insert(data.EquippedCharacters, candidates[i].Id)
	end

	self:RefreshFollowers(player)
	self.Services.StateService:Push(player)
end

function CharacterService:ClearFollowers(player)
	local models = self.FollowerModels[player]
	if not models then
		return
	end

	for _, model in ipairs(models) do
		if model and model.Parent then
			model:Destroy()
		end
	end

	self.FollowerModels[player] = nil
end

function CharacterService:RefreshFollowers(player)
	self:ClearFollowers(player)

	local data = self.Services.DataService:Get(player)
	if not data then
		return
	end

	self.FollowerModels[player] = {}

	for _, charId in ipairs(data.EquippedCharacters) do
		local info = CharacterConfig.Characters[charId]
		if info then
			local model = createFollowerModel(info.Name, info.Color)
			model.Parent = self.Folder
			table.insert(self.FollowerModels[player], model)
		end
	end
end

function CharacterService:UpdateFollowers()
	for player, models in pairs(self.FollowerModels) do
		local character = player.Character
		if not character then
			continue
		end

		local root = character:FindFirstChild("HumanoidRootPart")
		if not root then
			continue
		end

		local count = #models
		for index, model in ipairs(models) do
			if not model.PrimaryPart then
				continue
			end

			local rowOffset = (index - 1) - ((count - 1) / 2)
			local offset = Vector3.new(rowOffset * GameConfig.Followers.Spacing, GameConfig.Followers.Height, 5)
			local targetPos = (root.CFrame * CFrame.new(offset)).Position

			local current = model.PrimaryPart.Position
			local nextPos = current:Lerp(targetPos, GameConfig.Followers.LerpAlpha)

			model.PrimaryPart.CFrame = CFrame.new(nextPos, root.Position)

			local head = model:FindFirstChild("Head")
			if head then
				head.CFrame = model.PrimaryPart.CFrame * CFrame.new(0, 1.8, 0)
			end
		end
	end
end

return CharacterService
