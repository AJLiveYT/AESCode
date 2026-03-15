local EnemyConfig = {}

EnemyConfig.Enemies = {
	training_bandit = {
		Id = "training_bandit",
		Name = "Training Bandit",
		MaxHealth = 18,
		CoinReward = 18,
		RespawnTime = 5,
		Color = Color3.fromRGB(191, 133, 83),
	},
	wooden_guard = {
		Id = "wooden_guard",
		Name = "Wooden Guard",
		MaxHealth = 24,
		CoinReward = 24,
		RespawnTime = 6,
		Color = Color3.fromRGB(133, 86, 53),
	},
	shadow_raider = {
		Id = "shadow_raider",
		Name = "Shadow Raider",
		MaxHealth = 42,
		CoinReward = 42,
		RespawnTime = 7,
		Color = Color3.fromRGB(76, 76, 99),
	},
	harbor_blade = {
		Id = "harbor_blade",
		Name = "Harbor Blade",
		MaxHealth = 56,
		CoinReward = 54,
		RespawnTime = 7,
		Color = Color3.fromRGB(72, 122, 163),
	},
}

return EnemyConfig
