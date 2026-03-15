local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.Configs.EnemyConfig)
local WorldConfig = require(ReplicatedStorage.Shared.Configs.WorldConfig)
local GameConfig = require(ReplicatedStorage.Shared.Configs.GameConfig)

local CombatService = {}
CombatService.EnemyFolder = nil
CombatService.EnemyState = {}

local function createEnemyModel(enemyId, spawnPosition)
	local info = EnemyConfig.Enemies[enemyId]
	local model = Instance.new("Model")
	model.Name = info.Name

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(3, 4, 2)
	root.Anchored = true
	root.CanCollide = true
	root.Position = spawnPosition
	root.Color = info.Color
	root.Material = Enum.Material.SmoothPlastic
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(2, 2, 2)
	head.Anchored = true
	head.CanCollide = false
	head.Position = spawnPosition + Vector3.new(0, 3, 0)
	head.Color = Color3.fromRGB(255, 220, 190)
	head.Parent = model

	local sword = Instance.new("Part")
	sword.Name = "Sword"
	sword.Size = Vector3.new(0.4, 4, 0.4)
	sword.Anchored = true
	sword.CanCollide = false
	sword.Material = Enum.Material.Metal
	sword.Color = Color3.fromRGB(220, 220, 220)
	sword.Position = spawnPosition + Vector3.new(1.8, 0, 0)
	sword.Parent = model

	local clickPart = Instance.new("Part")
	clickPart.Name = "Hitbox"
	clickPart.Size = Vector3.new(5, 7, 5)
	clickPart.Anchored = true
	clickPart.CanCollide = false
	clickPart.Transparency = 1
	clickPart.Position = spawnPosition + Vector3.new(0, 1.5, 0)
	clickPart.Parent = model

	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 20
	clickDetector.Parent = clickPart

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "EnemyBillboard"
	billboard.Size = UDim2.new(0, 220, 0, 70)
	billboard.StudsOffset = Vector3.new(0, 6, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = root

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0.5, 0)
	title.TextScaled = true
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextStrokeTransparency = 0
	title.Text = info.Name
	title.Parent = billboard

	local hp = Instance.new("TextLabel")
	hp.Name = "HP"
	hp.BackgroundTransparency = 1
	hp.Position = UDim2.new(0, 0, 0.5, 0)
	hp.Size = UDim2.new(1, 0, 0.5, 0)
	hp.TextScaled = true
	hp.Font = Enum.Font.Gotham
	hp.TextColor3 = Color3.fromRGB(120, 255, 143)
	hp.TextStrokeTransparency = 0
	hp.Text = ("HP %d/%d"):format(info.MaxHealth, info.MaxHealth)
	hp.Parent = billboard

	model.PrimaryPart = root
	CollectionService:AddTag(model, "AES_Enemy")
	return model
end

function CombatService:Init(services)
	self.Services = services

	local folder = workspace:FindFirstChild("Enemies") or Instance.new("Folder")
	folder.Name = "Enemies"
	folder.Parent = workspace
	self.EnemyFolder = folder

	self:SpawnPrototypeEnemies()

	RunService.Heartbeat:Connect(function()
		self:AutoAttackTick()
	end)
end

function CombatService:SpawnPrototypeEnemies()
	for _, worldId in ipairs(WorldConfig.Order) do
		local worldInfo = WorldConfig.Worlds[worldId]
		local worldFolder = self.EnemyFolder:FindFirstChild(worldId) or Instance.new("Folder")
		worldFolder.Name = worldId
		worldFolder.Parent = self.EnemyFolder

		for i, spawnPos in ipairs(worldInfo.EnemySpawns) do
			local enemyId = worldInfo.EnemyIds[((i - 1) % #worldInfo.EnemyIds) + 1]
			local model = createEnemyModel(enemyId, spawnPos)
			model.Parent = worldFolder

			local state = {
				Id = enemyId,
				Model = model,
				WorldId = worldId,
				CurrentHealth = EnemyConfig.Enemies[enemyId].MaxHealth,
				Alive = true,
				SpawnPosition = spawnPos,
			}

			self.EnemyState[model] = state

			local clickDetector = model.Hitbox:FindFirstChildOfClass("ClickDetector")
			clickDetector.MouseClick:Connect(function(player)
				self:TryAttackEnemy(player, model)
			end)
		end
	end
end

function CombatService:UpdateEnemyBillboard(model)
	local state = self.EnemyState[model]
	if not state then
		return
	end
	local info = EnemyConfig.Enemies[state.Id]
	local hpLabel = model.HumanoidRootPart.EnemyBillboard.HP
	hpLabel.Text = ("HP %d/%d"):format(math.max(0, state.CurrentHealth), info.MaxHealth)
end

function CombatService:IsEnemyInPlayerWorld(player, enemyModel)
	local data = self.Services.DataService:Get(player)
	local state = self.EnemyState[enemyModel]
	return data and state and data.CurrentWorld == state.WorldId
end

function CombatService:TryAttackEnemy(player, enemyModel)
	local state = self.EnemyState[enemyModel]
	if not state or not state.Alive then
		return false
	end

	if not self:IsEnemyInPlayerWorld(player, enemyModel) then
		return false
	end

	if not self.Services.StatService:CanAttack(player) then
		return false
	end

	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end

	local enemyPos = enemyModel.Hitbox.Position
	if (hrp.Position - enemyPos).Magnitude > GameConfig.Combat.AttackRange then
		self.Services.StateService:Notify(player, "Move closer to attack", "Error")
		return false
	end

	local damage = self.Services.StatService:GetDamage(player)
	state.CurrentHealth -= damage
	self:UpdateEnemyBillboard(enemyModel)

	if state.CurrentHealth <= 0 then
		self:KillEnemy(player, enemyModel)
	end

	return true
end

function CombatService:KillEnemy(player, enemyModel)
	local state = self.EnemyState[enemyModel]
	if not state then
		return
	end

	state.Alive = false
	state.CurrentHealth = 0
	self:UpdateEnemyBillboard(enemyModel)

	local info = EnemyConfig.Enemies[state.Id]
	self.Services.StatService:RewardCoins(player, info.CoinReward)
	self.Services.StateService:Notify(player, ("Defeated %s +%d coins"):format(info.Name, info.CoinReward), "Success")

	enemyModel.HumanoidRootPart.Transparency = 0.5
	enemyModel.Head.Transparency = 0.5
	enemyModel.Sword.Transparency = 0.5

	task.delay(info.RespawnTime, function()
		if enemyModel and enemyModel.Parent then
			state.Alive = true
			state.CurrentHealth = info.MaxHealth
			enemyModel.HumanoidRootPart.Transparency = 0
			enemyModel.Head.Transparency = 0
			enemyModel.Sword.Transparency = 0
			enemyModel:PivotTo(CFrame.new(state.SpawnPosition))
			self:UpdateEnemyBillboard(enemyModel)
		end
	end)
end

function CombatService:GetNearestEnemyInCurrentWorld(player)
	local data = self.Services.DataService:Get(player)
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not data or not hrp then
		return nil
	end

	local nearest, nearestDistance
	for model, state in pairs(self.EnemyState) do
		if state.Alive and state.WorldId == data.CurrentWorld and model.Parent then
			local distance = (hrp.Position - model.Hitbox.Position).Magnitude
			if not nearestDistance or distance < nearestDistance then
				nearest = model
				nearestDistance = distance
			end
		end
	end

	return nearest, nearestDistance
end

function CombatService:AutoAttackTick()
	for _, player in ipairs(Players:GetPlayers()) do
		local data = self.Services.DataService:Get(player)
		if not data then
			continue
		end

		if not data.Settings.AutoAttackEnabled then
			continue
		end

		if not self.Services.GamepassService:Has(player, "AutoAttack") then
			continue
		end

		local enemy, distance = self:GetNearestEnemyInCurrentWorld(player)
		if enemy and distance and distance <= GameConfig.Combat.AttackRange then
			self:TryAttackEnemy(player, enemy)
		end
	end
end

return CombatService
