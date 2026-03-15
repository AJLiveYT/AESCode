local EggConfig = {}

EggConfig.Eggs = {
	starter_egg = {
		Id = "starter_egg",
		Name = "Rookie Egg",
		WorldId = "starter_island",
		CostCoins = 75,
		CostRobux = 29,
		Characters = {
			{ Id = "blade_student", Weight = 30 },
			{ Id = "spirit_runner", Weight = 25 },
			{ Id = "sun_apprentice", Weight = 16 },
			{ Id = "forest_slasher", Weight = 12 },
			{ Id = "ember_guard", Weight = 8 },
			{ Id = "moon_duelist", Weight = 5 },
			{ Id = "thunder_heir", Weight = 3 },
			{ Id = "infinity_rookie", Weight = 1 },
		},
	},
	shadow_egg = {
		Id = "shadow_egg",
		Name = "Shadow Egg",
		WorldId = "shadow_port",
		CostCoins = 220,
		CostRobux = 49,
		Characters = {
			{ Id = "harbor_hunter", Weight = 30 },
			{ Id = "mist_striker", Weight = 25 },
			{ Id = "void_pilot", Weight = 16 },
			{ Id = "night_corsair", Weight = 12 },
			{ Id = "abyss_keeper", Weight = 8 },
			{ Id = "star_ronin", Weight = 5 },
			{ Id = "tempest_warlord", Weight = 3 },
			{ Id = "eternal_shade", Weight = 1 },
		},
	},
}

return EggConfig
