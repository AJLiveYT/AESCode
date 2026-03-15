local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WorldConfig = require(ReplicatedStorage.Shared.Configs.WorldConfig)

local WorldService = {}

function WorldService:Init(services)
	self.Services = services
	self:BuildPrototypeWorlds()
end

function WorldService:BuildPrototypeWorlds()
	local worldFolder = workspace:FindFirstChild("Worlds") or Instance.new("Folder")
	worldFolder.Name = "Worlds"
	worldFolder.Parent = workspace
	self.WorldFolder = worldFolder

	for _, worldId in ipairs(WorldConfig.Order) do
		local config = WorldConfig.Worlds[worldId]
		if worldFolder:FindFirstChild(worldId) then
			continue
		end

		local model = Instance.new("Model")
		model.Name = worldId
		model.Parent = worldFolder

		local plate = Instance.new("Part")
		plate.Name = "Ground"
		plate.Size = config.BaseplateSize
		plate.Anchored = true
		plate.Position = config.BaseplateCenter
		plate.Material = Enum.Material.SmoothPlastic
		plate.Color = worldId == "starter_island" and Color3.fromRGB(53, 144, 77) or Color3.fromRGB(44, 54, 86)
		plate.Parent = model

		local title = Instance.new("Part")
		title.Name = "WorldMarker"
		title.Anchored = true
		title.CanCollide = false
		title.Transparency = 1
		title.Position = config.Spawn + Vector3.new(0, 8, 0)
		title.Parent = model

		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.new(0, 250, 0, 60)
		billboard.AlwaysOnTop = true
		billboard.Parent = title

		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.Size = UDim2.fromScale(1, 1)
		text.TextScaled = true
		text.Font = Enum.Font.GothamBlack
		text.TextStrokeTransparency = 0
		text.TextColor3 = Color3.new(1, 1, 1)
		text.Text = config.Name
		text.Parent = billboard

		local eggPedestal = Instance.new("Part")
		eggPedestal.Name = "EggPedestal"
		eggPedestal.Anchored = true
		eggPedestal.Size = Vector3.new(6, 8, 6)
		eggPedestal.Position = config.Spawn + Vector3.new(-18, -2, -12)
		eggPedestal.Material = Enum.Material.Neon
		eggPedestal.Color = Color3.fromRGB(255, 175, 60)
		eggPedestal.Parent = model
	end
end

function WorldService:GetConfig(worldId)
	return WorldConfig.Worlds[worldId]
end

function WorldService:Teleport(player, worldId)
	local data = self.Services.DataService:Get(player)
	if not data then
		return false, "No player data"
	end

	if not data.UnlockedWorlds[worldId] then
		return false, "World locked"
	end

	local config = self:GetConfig(worldId)
	if not config then
		return false, "World missing"
	end

	local character = player.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then
		return false, "Character missing"
	end

	character:PivotTo(CFrame.new(config.Spawn))
	data.CurrentWorld = worldId
	self.Services.StateService:Push(player)
	return true
end

function WorldService:Unlock(player, worldId)
	local data = self.Services.DataService:Get(player)
	local config = self:GetConfig(worldId)
	if not data or not config then
		return false, "Invalid world"
	end

	if data.UnlockedWorlds[worldId] then
		return false, "Already unlocked"
	end

	if not self.Services.StatService:SpendCoins(player, config.UnlockCost) then
		return false, "Not enough coins"
	end

	data.UnlockedWorlds[worldId] = true
	self.Services.StateService:Push(player)
	return true
end

return WorldService
