local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local TrainRequest = remotes:WaitForChild("TrainRequest")
local RequestInitialData = remotes:WaitForChild("RequestInitialData")
local UIStateRemote = remotes:WaitForChild("UIState")
local HatchRequest = remotes:WaitForChild("HatchRequest")
local EquipCharacterRequest = remotes:WaitForChild("EquipCharacterRequest")
local UnequipCharacterRequest = remotes:WaitForChild("UnequipCharacterRequest")
local EquipBestRequest = remotes:WaitForChild("EquipBestRequest")
local TeleportRequest = remotes:WaitForChild("TeleportRequest")
local UnlockWorldRequest = remotes:WaitForChild("UnlockWorldRequest")
local ToggleSettingRequest = remotes:WaitForChild("ToggleSettingRequest")
local NotifyRemote = remotes:WaitForChild("Notify")

local state = nil
local ui = {}
local currentTab = "Characters"
local autoMoveConnection = nil

local function make(instanceType, props, parent)
	local instance = Instance.new(instanceType)
	for key, value in pairs(props or {}) do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function createUI()
	local screenGui = make("ScreenGui", {Name = "AES_UI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, playerGui)
	ui.ScreenGui = screenGui
	local root = make("Frame", {Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, screenGui)
	local topStats = make("Frame", {Name = "TopStats", Size = UDim2.new(0, 420, 0, 90), Position = UDim2.new(0, 16, 0, 16), BackgroundColor3 = Color3.fromRGB(14, 16, 25), BackgroundTransparency = 0.1}, root)
	make("UICorner", { CornerRadius = UDim.new(0, 16) }, topStats)
	make("UIStroke", { Color = Color3.fromRGB(84, 115, 255), Thickness = 2 }, topStats)
	ui.PowerLabel = make("TextLabel", {Size = UDim2.new(0.5, -8, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = "Power: 0", Font = Enum.Font.GothamBold, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 255, 255)}, topStats)
	ui.CoinsLabel = make("TextLabel", {Size = UDim2.new(0.5, -8, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1, Text = "Coins: 0", Font = Enum.Font.GothamBold, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 214, 89)}, topStats)
	local side = make("Frame", {Name = "SideButtons", Size = UDim2.new(0, 180, 0, 390), Position = UDim2.new(0, 16, 0.5, -145), BackgroundColor3 = Color3.fromRGB(15, 17, 26)}, root)
	make("UICorner", { CornerRadius = UDim.new(0, 18) }, side)
	make("UIStroke", { Color = Color3.fromRGB(255, 85, 170), Thickness = 2 }, side)
	make("UIListLayout", {Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center}, side)
	local buttons = {{ Key = "Train", Text = "Train" },{ Key = "Characters", Text = "Characters" },{ Key = "Teleport", Text = "Teleport" },{ Key = "Eggs", Text = "Eggs" },{ Key = "Passes", Text = "Passes" }}
	ui.NavButtons = {}
	for _, info in ipairs(buttons) do
		local button = make("TextButton", {Name = info.Key, Size = UDim2.new(1, -22, 0, 56), BackgroundColor3 = Color3.fromRGB(35, 38, 55), Text = info.Text, TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(255, 255, 255)}, side)
		make("UICorner", { CornerRadius = UDim.new(0, 14) }, button)
		ui.NavButtons[info.Key] = button
	end
	local panel = make("Frame", {Name = "Panel", Size = UDim2.new(0, 560, 0, 440), Position = UDim2.new(0, 216, 0.5, -170), BackgroundColor3 = Color3.fromRGB(15, 17, 26)}, root)
	make("UICorner", { CornerRadius = UDim.new(0, 18) }, panel)
	make("UIStroke", { Color = Color3.fromRGB(79, 172, 255), Thickness = 2 }, panel)
	ui.Panel = panel
	ui.PanelTitle = make("TextLabel", {Size = UDim2.new(1, -20, 0, 54), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1, Text = "Characters", TextScaled = true, Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(255, 255, 255)}, panel)
	ui.Content = make("Frame", {Size = UDim2.new(1, -20, 1, -74), Position = UDim2.new(0, 10, 0, 62), BackgroundTransparency = 1}, panel)
	ui.Notification = make("TextLabel", {Size = UDim2.new(0, 420, 0, 54), Position = UDim2.new(0.5, -210, 1, -76), BackgroundColor3 = Color3.fromRGB(25, 25, 25), BackgroundTransparency = 0.1, Text = "", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), Visible = false}, root)
	make("UICorner", { CornerRadius = UDim.new(0, 16) }, ui.Notification)
end

local function clearContent() for _, child in ipairs(ui.Content:GetChildren()) do child:Destroy() end end
local function showNotification(text, kind)
	ui.Notification.Visible = true
	ui.Notification.Text = text
	ui.Notification.BackgroundColor3 = kind == "Success" and Color3.fromRGB(28,110,54) or (kind == "Error" and Color3.fromRGB(148,34,34) or Color3.fromRGB(42,48,88))
	ui.Notification.Position = UDim2.new(0.5,-210,1,-20)
	TweenService:Create(ui.Notification, TweenInfo.new(0.25), { Position = UDim2.new(0.5,-210,1,-76) }):Play()
	task.delay(2.5, function()
		if ui.Notification then
			TweenService:Create(ui.Notification, TweenInfo.new(0.25), { Position = UDim2.new(0.5,-210,1,-20) }):Play()
			task.wait(0.26)
			ui.Notification.Visible = false
		end
	end)
end
local function renderTrain()
	clearContent(); ui.PanelTitle.Text = "Train"
	local button = make("TextButton", {Size = UDim2.new(0,320,0,90), Position = UDim2.new(0.5,-160,0.5,-45), BackgroundColor3 = Color3.fromRGB(63,102,255), Text = "TRAIN POWER", TextScaled = true, Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1,1,1)}, ui.Content)
	make("UICorner", { CornerRadius = UDim.new(0,20) }, button)
	make("TextLabel", {Size = UDim2.new(1,0,0,40), Position = UDim2.new(0,0,1,8), BackgroundTransparency = 1, Text = "Click enemies in the world to attack them with your sword.", TextScaled = true, Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(220,220,220)}, button)
	button.MouseButton1Click:Connect(function() TrainRequest:FireServer() end)
end
local function renderCharacters()
	clearContent(); ui.PanelTitle.Text = "Characters"
	local topBar = make("Frame", {Size = UDim2.new(1,0,0,48), BackgroundTransparency = 1}, ui.Content)
	local equipBest = make("TextButton", {Size = UDim2.new(0,180,1,0), BackgroundColor3 = Color3.fromRGB(255,108,154), Text = "Equip Best", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, topBar)
	make("UICorner", { CornerRadius = UDim.new(0,14) }, equipBest)
	equipBest.MouseButton1Click:Connect(function() EquipBestRequest:FireServer() end)
	make("TextLabel", {Size = UDim2.new(0,220,1,0), Position = UDim2.new(1,-220,0,0), BackgroundTransparency = 1, Text = ("Equipped limit: %d"):format(state and state.Stats.MaxEquip or 3), TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Right}, topBar)
	local scroll = make("ScrollingFrame", {Size = UDim2.new(1,0,1,-56), Position = UDim2.new(0,0,0,56), CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ScrollBarThickness = 8}, ui.Content)
	make("UIListLayout", { Padding = UDim.new(0,8) }, scroll)
	for _, item in ipairs(state.Inventory or {}) do
		local row = make("Frame", {Size = UDim2.new(1,-8,0,68), BackgroundColor3 = Color3.fromRGB(28,32,45)}, scroll)
		make("UICorner", { CornerRadius = UDim.new(0,14) }, row)
		make("TextLabel", {Size = UDim2.new(0.5,-12,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = ("%s  x%d  |  %.2fx"):format(item.Name, item.Amount, item.Multiplier), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, row)
		local action = make("TextButton", {Size = UDim2.new(0,130,0,42), Position = UDim2.new(1,-145,0.5,-21), BackgroundColor3 = item.Equipped and Color3.fromRGB(148,74,74) or Color3.fromRGB(77,148,98), Text = item.Equipped and "Unequip" or "Equip", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, row)
		make("UICorner", { CornerRadius = UDim.new(0,12) }, action)
		action.MouseButton1Click:Connect(function() if item.Equipped then UnequipCharacterRequest:FireServer(item.Id) else EquipCharacterRequest:FireServer(item.Id) end end)
	end
end
local function renderTeleport()
	clearContent(); ui.PanelTitle.Text = "Teleport"; local y = 0
	for _, world in ipairs(state.Worlds or {}) do
		local row = make("Frame", {Size = UDim2.new(1,0,0,72), Position = UDim2.new(0,0,0,y), BackgroundColor3 = Color3.fromRGB(28,32,45)}, ui.Content)
		make("UICorner", { CornerRadius = UDim.new(0,14) }, row)
		make("TextLabel", {Size = UDim2.new(0.5,0,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = world.Unlocked and world.Name or (("%s  |  Unlock %d coins"):format(world.Name, world.UnlockCost)), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, row)
		local button = make("TextButton", {Size = UDim2.new(0,170,0,42), Position = UDim2.new(1,-184,0.5,-21), BackgroundColor3 = world.Unlocked and Color3.fromRGB(75,118,255) or Color3.fromRGB(255,168,60), Text = world.Unlocked and "Teleport" or "Unlock", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, row)
		make("UICorner", { CornerRadius = UDim.new(0,12) }, button)
		button.MouseButton1Click:Connect(function() if world.Unlocked then TeleportRequest:FireServer(world.Id) else UnlockWorldRequest:FireServer(world.Id) end end)
		y += 80
	end
end
local function renderEggs()
	clearContent(); ui.PanelTitle.Text = "Eggs"; local egg = state.CurrentEgg
	make("TextLabel", {Size = UDim2.new(1,0,0,70), BackgroundTransparency = 1, Text = (("%s
Coins: %d | Robux later: %d"):format(egg.Name, egg.CostCoins, egg.CostRobux)), TextScaled = true, Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1,1,1)}, ui.Content)
	local single = make("TextButton", {Size = UDim2.new(0,210,0,70), Position = UDim2.new(0.5,-220,0,100), BackgroundColor3 = Color3.fromRGB(90,96,255), Text = "Hatch x1", TextScaled = true, Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1,1,1)}, ui.Content)
	make("UICorner", { CornerRadius = UDim.new(0,16) }, single)
	single.MouseButton1Click:Connect(function() HatchRequest:FireServer("Single") end)
	local triple = make("TextButton", {Size = UDim2.new(0,210,0,70), Position = UDim2.new(0.5,10,0,100), BackgroundColor3 = Color3.fromRGB(255,98,163), Text = "Hatch x3", TextScaled = true, Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1,1,1)}, ui.Content)
	make("UICorner", { CornerRadius = UDim.new(0,16) }, triple)
	triple.MouseButton1Click:Connect(function() HatchRequest:FireServer("Triple") end)
end
local function renderPasses()
	clearContent(); ui.PanelTitle.Text = "Passes"
	local rows = {
		{ Label = "Auto Attack", Setting = "AutoAttackEnabled", Owned = state.Passes.AutoAttack, Enabled = state.Settings.AutoAttackEnabled },
		{ Label = "Auto Train", Setting = "AutoTrainEnabled", Owned = state.Passes.AutoTrain, Enabled = state.Settings.AutoTrainEnabled },
		{ Label = "Triple Hatch", Owned = state.Passes.TripleHatch, Static = true },
		{ Label = "Extra Equip", Owned = state.Passes.ExtraEquip, Static = true },
		{ Label = "Fast Teleport", Owned = state.Passes.FastTeleport, Static = true },
	}
	local y = 0
	for _, rowInfo in ipairs(rows) do
		local row = make("Frame", {Size = UDim2.new(1,0,0,70), Position = UDim2.new(0,0,0,y), BackgroundColor3 = Color3.fromRGB(28,32,45)}, ui.Content)
		make("UICorner", { CornerRadius = UDim.new(0,14) }, row)
		make("TextLabel", {Size = UDim2.new(0.5,0,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = rowInfo.Label, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, row)
		if rowInfo.Static then
			make("TextLabel", {Size = UDim2.new(0,180,0,42), Position = UDim2.new(1,-190,0.5,-21), BackgroundTransparency = 1, Text = rowInfo.Owned and "Owned" or "Not Owned", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = rowInfo.Owned and Color3.fromRGB(120,255,143) or Color3.fromRGB(255,145,145)}, row)
		else
			local button = make("TextButton", {Size = UDim2.new(0,180,0,42), Position = UDim2.new(1,-190,0.5,-21), BackgroundColor3 = rowInfo.Owned and (rowInfo.Enabled and Color3.fromRGB(67,150,96) or Color3.fromRGB(99,107,138)) or Color3.fromRGB(130,62,62), Text = rowInfo.Owned and (rowInfo.Enabled and "Enabled" or "Disabled") or "Locked", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1)}, row)
			make("UICorner", { CornerRadius = UDim.new(0,12) }, button)
			button.MouseButton1Click:Connect(function() if rowInfo.Owned then ToggleSettingRequest:FireServer(rowInfo.Setting, not rowInfo.Enabled) else showNotification("Set your real gamepass IDs first", "Error") end end)
		end
		y += 78
	end
end
local function renderCurrentTab() if not state then return end; if currentTab == "Train" then renderTrain() elseif currentTab == "Characters" then renderCharacters() elseif currentTab == "Teleport" then renderTeleport() elseif currentTab == "Eggs" then renderEggs() elseif currentTab == "Passes" then renderPasses() end end
local function updateStats() if not state then return end; ui.PowerLabel.Text = (("Power: %d | Mult: x%.2f"):format(state.Stats.Power, state.Stats.CharacterMultiplier)); ui.CoinsLabel.Text = (("Coins: %d | World: %s"):format(state.Stats.Coins, state.Stats.CurrentWorld)) end
local function bindNav() for key, button in pairs(ui.NavButtons) do button.MouseButton1Click:Connect(function() currentTab = key; renderCurrentTab() end) end end
local function ensureAutoMove()
	if autoMoveConnection then autoMoveConnection:Disconnect() end
	autoMoveConnection = RunService.RenderStepped:Connect(function()
		if not state or not state.Passes.AutoAttack or not state.Settings.AutoAttackEnabled then return end
		local character = player.Character; local humanoid = character and character:FindFirstChildOfClass("Humanoid"); local hrp = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not hrp then return end
		local nearest, nearestDistance
		for _, model in ipairs(CollectionService:GetTagged("AES_Enemy")) do
			local hitbox = model:FindFirstChild("Hitbox")
			if hitbox then local dist = (hrp.Position - hitbox.Position).Magnitude if not nearestDistance or dist < nearestDistance then nearest = model; nearestDistance = dist end end
		end
		if nearest and nearestDistance and nearestDistance > 8 then humanoid:MoveTo(nearest.Hitbox.Position + Vector3.new(0,0,6)) end
	end)
end
createUI(); bindNav(); ensureAutoMove()
UIStateRemote.OnClientEvent:Connect(function(serverState) state = serverState; updateStats(); renderCurrentTab() end)
NotifyRemote.OnClientEvent:Connect(function(payload) showNotification(payload.Text, payload.Kind) end)
RequestInitialData:FireServer()
