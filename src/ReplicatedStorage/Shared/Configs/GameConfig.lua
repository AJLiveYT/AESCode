local GameConfig = {}

GameConfig.DataStoreName = "AESCode_PlayerData_v1"
GameConfig.DataVersion = 1

GameConfig.StartingData = {
	Coins = 0,
	Power = 0,
	Gems = 0,
	CurrentWorld = "starter_island",
	UnlockedWorlds = {
		starter_island = true,
		shadow_port = false,
	},
	OwnedCharacters = {},
	EquippedCharacters = {},
	Settings = {
		AutoAttackEnabled = false,
		AutoTrainEnabled = false,
	},
}

GameConfig.StatCaps = {
	MaxEquippedBase = 3,
	MaxEquippedWithPass = 5,
}

GameConfig.Train = {
	BaseGain = 1,
	Cooldown = 0.15,
	AutoTrainInterval = 0.35,
}

GameConfig.Combat = {
	BaseDamage = 1,
	DamageFromPowerDivisor = 5,
	AttackRange = 11,
	AttackCooldown = 0.6,
	AutoAttackTick = 0.25,
}

GameConfig.Followers = {
	Spacing = 4.5,
	LerpAlpha = 0.2,
	Height = 2.5,
}

GameConfig.UI = {
	ThemeName = "DarkBrightAnime",
}

return GameConfig
