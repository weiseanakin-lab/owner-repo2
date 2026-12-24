local GameConfig = {}

GameConfig.SaveVersion = 2
GameConfig.CoinPriceMultiplier = 3
GameConfig.Training = {
	MaxLevel = 50,
	BaseReward = 1,
	BasePrice = 40,
}
GameConfig.Throw = {
	Duration = 2,
	MaxTiming = 20,
	BaseDistance = 5,
}
GameConfig.CoopCount = 4
GameConfig.Daily = {
	TrainGoal = 10,
	ThrowGoal = 5,
	DiscoverGoal = 3,
	CoinReward = 1500,
	CrystalReward = 1,
}
GameConfig.Offline = {
	CapSeconds = 14400,
	Rate = 0.5,
}
GameConfig.Evolution = {
	MinLevel = 5,
	MaxStage = 3,
	CoinBase = 1200,
	CrystalBase = 1,
}

GameConfig.Rarities = {
	{ Name = "Common", Weight = 7000, CoinMultiplier = 1, Color = { 180, 180, 180 } },
	{ Name = "Uncommon", Weight = 2000, CoinMultiplier = 2.5, Color = { 80, 200, 120 } },
	{ Name = "Rare", Weight = 700, CoinMultiplier = 6, Color = { 70, 140, 255 } },
	{ Name = "Epic", Weight = 200, CoinMultiplier = 15, Color = { 170, 90, 255 } },
	{ Name = "Legendary", Weight = 70, CoinMultiplier = 40, Color = { 255, 180, 50 } },
	{ Name = "Mythic", Weight = 20, CoinMultiplier = 100, Color = { 255, 80, 120 } },
	{ Name = "Secret", Weight = 7, CoinMultiplier = 250, Color = { 80, 230, 230 } },
	{ Name = "Divine", Weight = 2.5, CoinMultiplier = 600, Color = { 255, 240, 150 } },
	{ Name = "Celestial", Weight = 0.5, CoinMultiplier = 1500, Color = { 240, 170, 255 } },
}

GameConfig.Variants = {
	{ Name = "Normal", Weight = 85, CoinMultiplier = 1, Color = { 255, 255, 255 } },
	{ Name = "Gold", Weight = 10, CoinMultiplier = 2, Color = { 255, 205, 60 } },
	{ Name = "Rainbow", Weight = 4, CoinMultiplier = 4, Color = { 180, 120, 255 } },
	{ Name = "Shadow", Weight = 1, CoinMultiplier = 3, Color = { 55, 55, 75 } },
}

GameConfig.Food = {
	{ Id = "normal", Name = "Normale Körner", BasePrice = 0, UnlockWorld = 1, Power = 1, Luck = 0 },
	{ Id = "gold", Name = "Goldene Körner", BasePrice = 120, UnlockWorld = 1, Power = 1.15, Luck = 0.02 },
	{ Id = "bread", Name = "Brot", BasePrice = 360, UnlockWorld = 1, Power = 1.3, Luck = 0.03 },
	{ Id = "baguette", Name = "Baguette", BasePrice = 1080, UnlockWorld = 2, Power = 1.45, Luck = 0.04 },
	{ Id = "corn", Name = "Mais", BasePrice = 3240, UnlockWorld = 3, Power = 1.6, Luck = 0.05 },
	{ Id = "sunflower", Name = "Sonnenblumenkerne", BasePrice = 9720, UnlockWorld = 4, Power = 1.8, Luck = 0.06 },
	{ Id = "oat", Name = "Hafer", BasePrice = 29160, UnlockWorld = 5, Power = 2, Luck = 0.07 },
	{ Id = "peanut", Name = "Erdnüsse", BasePrice = 87480, UnlockWorld = 6, Power = 2.2, Luck = 0.08 },
	{ Id = "herb", Name = "Kräutermischung", BasePrice = 262440, UnlockWorld = 8, Power = 2.5, Luck = 0.09 },
	{ Id = "premium", Name = "Premium-Mix", BasePrice = 787320, UnlockWorld = 10, Power = 2.8, Luck = 0.1 },
	{ Id = "berry", Name = "Beerenmix", BasePrice = 2361960, UnlockWorld = 12, Power = 3.1, Luck = 0.11 },
	{ Id = "honey", Name = "Honigkörner", BasePrice = 7085880, UnlockWorld = 15, Power = 3.5, Luck = 0.12 },
	{ Id = "almond", Name = "Mandelmix", BasePrice = 21257640, UnlockWorld = 18, Power = 4, Luck = 0.13 },
	{ Id = "walnut", Name = "Walnussmix", BasePrice = 63772920, UnlockWorld = 22, Power = 4.5, Luck = 0.14 },
	{ Id = "exotic", Name = "Exotische Mischung", BasePrice = 191318760, UnlockWorld = 26, Power = 5, Luck = 0.15 },
	{ Id = "crystal", Name = "Kristallkörner", BasePrice = 573956280, UnlockWorld = 30, Power = 5.5, Luck = 0.16 },
	{ Id = "nebula", Name = "Nebelmix", BasePrice = 1721868840, UnlockWorld = 35, Power = 6, Luck = 0.17 },
	{ Id = "royal", Name = "Königsmix", BasePrice = 5165604520, UnlockWorld = 40, Power = 7, Luck = 0.18 },
	{ Id = "celestial", Name = "Himmelsmix", BasePrice = 15496811560, UnlockWorld = 45, Power = 8, Luck = 0.19 },
	{ Id = "mythic", Name = "Mythenmix", BasePrice = 46490436760, UnlockWorld = 50, Power = 9, Luck = 0.2 },
	{ Id = "void", Name = "Urknallmix", BasePrice = 139471310280, UnlockWorld = 60, Power = 10, Luck = 0.21 },
	{ Id = "star", Name = "Sternenstaub", BasePrice = 418413930840, UnlockWorld = 70, Power = 12, Luck = 0.22 },
	{ Id = "galaxy", Name = "Galaxiemix", BasePrice = 1255241792520, UnlockWorld = 80, Power = 14, Luck = 0.23 },
	{ Id = "ultimate", Name = "Ultimativmix", BasePrice = 3765725377560, UnlockWorld = 90, Power = 16, Luck = 0.24 },
}

return GameConfig
