local WorldConfig = {}

WorldConfig.Order = {
	"starter_island",
	"shadow_port",
}

WorldConfig.Worlds = {
	starter_island = {
		Id = "starter_island",
		Name = "Starter Island",
		UnlockCost = 0,
		Spawn = Vector3.new(0, 6, 0),
		BaseplateCenter = Vector3.new(0, 0, 0),
		BaseplateSize = Vector3.new(140, 2, 140),
		EggId = "starter_egg",
		EnemyIds = { "training_bandit", "wooden_guard" },
		EnemySpawns = {
			Vector3.new(18, 4, 0),
			Vector3.new(28, 4, 14),
			Vector3.new(26, 4, -18),
		},
	},
	shadow_port = {
		Id = "shadow_port",
		Name = "Shadow Port",
		UnlockCost = 350,
		Spawn = Vector3.new(260, 6, 0),
		BaseplateCenter = Vector3.new(260, 0, 0),
		BaseplateSize = Vector3.new(140, 2, 140),
		EggId = "shadow_egg",
		EnemyIds = { "shadow_raider", "harbor_blade" },
		EnemySpawns = {
			Vector3.new(282, 4, 0),
			Vector3.new(292, 4, 16),
			Vector3.new(296, 4, -18),
		},
	},
}

return WorldConfig
