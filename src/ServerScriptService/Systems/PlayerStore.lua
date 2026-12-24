local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local Shared = script.Parent.Parent.Parent.ReplicatedStorage.Shared
local GameConfig = require(Shared.GameConfig)
local GameLogic = require(Shared.GameLogic)
local PigeonCatalog = require(Shared.PigeonCatalog)

local PlayerStore = {}
local dataStore = DataStoreService:GetDataStore("TaubenSimulatorPlayersV2")

local qualities = {
	Niedrig = true,
	Mittel = true,
	Hoch = true,
	Ultra = true,
}

local function Today()
	return os.date("%Y-%m-%d")
end

local function DefaultDaily()
	return {
		Date = Today(),
		Train = 0,
		Throw = 0,
		Discover = 0,
		Claimed = false,
	}
end

local function DefaultData()
	return {
		Version = GameConfig.SaveVersion,
		Coins = 0,
		Strength = 0,
		TrainingLevel = 0,
		UnlockedWorld = 1,
		CurrentFood = "normal",
		UnlockedFood = { normal = true },
		FoodStock = {},
		Inventory = {},
		Equipped = {},
		NextPigeonId = 1,
		TotalEarned = 0,
		Crystals = 0,
		EventCoins = 0,
		PrestigePoints = 0,
		Prestige = 0,
		Daily = DefaultDaily(),
		Settings = { Quality = "Hoch" },
		CreatedAt = os.time(),
		LastSeen = os.time(),
	}
end

local function NonNegativeNumber(value, fallback)
	value = tonumber(value) or fallback
	return math.max(0, value)
end

local function NormalizeDaily(daily)
	local normalized = DefaultDaily()
	if type(daily) == "table" and daily.Date == Today() then
		normalized.Train = math.max(0, math.floor(tonumber(daily.Train) or 0))
		normalized.Throw = math.max(0, math.floor(tonumber(daily.Throw) or 0))
		normalized.Discover = math.max(0, math.floor(tonumber(daily.Discover) or 0))
		normalized.Claimed = daily.Claimed == true
	end
	return normalized
end

local function NormalizeVariant(variant)
	if variant == "Gold" or variant == "Rainbow" or variant == "Shadow" then
		return variant
	end
	return "Normal"
end

local function NormalizeInventory(inventory)
	local normalized = {}
	local usedIds = {}
	if type(inventory) ~= "table" then
		return normalized
	end
	for _, instance in ipairs(inventory) do
		if type(instance) == "table" and PigeonCatalog.Get(instance.DefId) then
			local id = tostring(instance.Id or "")
			if id == "" or usedIds[id] then
				id = "pigeon_" .. tostring(#normalized + 1)
				while usedIds[id] do
					id = id .. "_"
				end
			end
			usedIds[id] = true
			table.insert(normalized, {
				Id = id,
				DefId = instance.DefId,
				Variant = NormalizeVariant(instance.Variant),
				Level = math.max(1, math.floor(tonumber(instance.Level) or 1)),
				Evolution = math.max(1, math.min(GameConfig.Evolution.MaxStage, math.floor(tonumber(instance.Evolution) or 1))),
				Xp = NonNegativeNumber(instance.Xp, 0),
				ObtainedAt = math.max(0, tonumber(instance.ObtainedAt) or os.time()),
			})
		end
	end
	return normalized
end

local function NormalizeEquipped(equipped, inventory)
	local normalized = {}
	local used = {}
	local instances = {}
	for _, instance in ipairs(inventory) do
		instances[instance.Id] = instance
	end
	if type(equipped) ~= "table" then
		return normalized
	end
	for coop = 1, GameConfig.CoopCount do
		local id = equipped[tostring(coop)] or equipped[coop]
		if id and instances[id] and not used[id] then
			normalized[tostring(coop)] = id
			used[id] = true
		end
	end
	return normalized
end

local function NormalizeFood(stock, unlocked, currentFood, unlockedWorld)
	local normalizedStock = {}
	local normalizedUnlocked = { normal = true }
	if type(stock) == "table" then
		for _, food in ipairs(GameConfig.Food) do
			local count = math.max(0, math.floor(tonumber(stock[food.Id]) or 0))
			if count > 0 then
				normalizedStock[food.Id] = count
				normalizedUnlocked[food.Id] = true
			end
		end
	end
	if type(unlocked) == "table" then
		for _, food in ipairs(GameConfig.Food) do
			if unlocked[food.Id] and unlockedWorld >= food.UnlockWorld then
				normalizedUnlocked[food.Id] = true
			end
		end
	end
	local normalizedCurrent = currentFood
	if normalizedCurrent ~= "normal" and not normalizedUnlocked[normalizedCurrent] then
		normalizedCurrent = "normal"
	end
	return normalizedStock, normalizedUnlocked, normalizedCurrent or "normal"
end

function PlayerStore.Normalize(loaded)
	local data = DefaultData()
	if type(loaded) ~= "table" then
		return data
	end
	data.Coins = NonNegativeNumber(loaded.Coins, 0)
	data.Strength = NonNegativeNumber(loaded.Strength, 0)
	data.TrainingLevel = math.max(0, math.min(GameConfig.Training.MaxLevel, math.floor(tonumber(loaded.TrainingLevel) or 0)))
	data.UnlockedWorld = math.max(1, math.min(100, math.floor(tonumber(loaded.UnlockedWorld) or 1)))
	data.NextPigeonId = math.max(1, math.floor(tonumber(loaded.NextPigeonId) or 1))
	data.TotalEarned = NonNegativeNumber(loaded.TotalEarned, 0)
	data.Crystals = NonNegativeNumber(loaded.Crystals, 0)
	data.EventCoins = NonNegativeNumber(loaded.EventCoins, 0)
	data.PrestigePoints = NonNegativeNumber(loaded.PrestigePoints, 0)
	data.Prestige = NonNegativeNumber(loaded.Prestige, 0)
	data.CreatedAt = math.max(0, tonumber(loaded.CreatedAt) or os.time())
	data.LastSeen = math.max(0, tonumber(loaded.LastSeen) or os.time())
	data.Inventory = NormalizeInventory(loaded.Inventory)
	data.Equipped = NormalizeEquipped(loaded.Equipped, data.Inventory)
	data.FoodStock, data.UnlockedFood, data.CurrentFood = NormalizeFood(loaded.FoodStock, loaded.UnlockedFood, loaded.CurrentFood, data.UnlockedWorld)
	data.Daily = NormalizeDaily(loaded.Daily)
	if type(loaded.Settings) == "table" and qualities[loaded.Settings.Quality] then
		data.Settings.Quality = loaded.Settings.Quality
	end
	return data
end

function PlayerStore.GetInstance(data, instanceId)
	for _, instance in ipairs(data.Inventory) do
		if instance.Id == instanceId then
			return instance
		end
	end
	return nil
end

function PlayerStore.GetCoinsPerSecond(instance)
	local definition = PigeonCatalog.Get(instance.DefId)
	return GameLogic.GetPigeonCoinsPerSecond(definition, instance)
end

function PlayerStore.ApplyOfflineEarnings(data)
	local now = os.time()
	local elapsed = math.max(0, now - (data.LastSeen or now))
	data.LastSeen = now
	if elapsed < 60 then
		return 0
	end
	local capped = math.min(elapsed, GameConfig.Offline.CapSeconds)
	local coinsPerSecond = 0
	for _, instanceId in pairs(data.Equipped) do
		local instance = PlayerStore.GetInstance(data, instanceId)
		if instance then
			coinsPerSecond = coinsPerSecond + PlayerStore.GetCoinsPerSecond(instance)
		end
	end
	local earnings = math.floor(coinsPerSecond * capped * GameConfig.Offline.Rate)
	data.Coins = data.Coins + earnings
	data.TotalEarned = data.TotalEarned + earnings
	return earnings
end

function PlayerStore.Load(player)
	local key = "Player_" .. tostring(player.UserId)
	local success, stored = pcall(function()
		return dataStore:GetAsync(key)
	end)
	if not success then
		warn("Tauben-Simulator: Spieldaten konnten nicht geladen werden: " .. tostring(stored))
		local data = DefaultData()
		data._ReadOnly = true
		return data, false
	end
	if type(stored) ~= "string" then
		return DefaultData(), true
	end
	local decodeSuccess, decoded = pcall(function()
		return HttpService:JSONDecode(stored)
	end)
	if not decodeSuccess or type(decoded) ~= "table" then
		warn("Tauben-Simulator: Gespeicherte Daten waren ungültig: " .. tostring(decoded))
		local data = DefaultData()
		data._ReadOnly = true
		return data, false
	end
	local data = PlayerStore.Normalize(decoded)
	PlayerStore.ApplyOfflineEarnings(data)
	return data, true
end

function PlayerStore.Save(player, data)
	if data._ReadOnly then
		return false
	end
	data.Version = GameConfig.SaveVersion
	data.LastSeen = os.time()
	local key = "Player_" .. tostring(player.UserId)
	local encoded = HttpService:JSONEncode(data)
	local success, result = pcall(function()
		return dataStore:UpdateAsync(key, function()
			return encoded
		end)
	end)
	if not success then
		warn("Tauben-Simulator: Spielstand konnte nicht gespeichert werden: " .. tostring(result))
		return false
	end
	return true
end

function PlayerStore.DefaultData()
	return DefaultData()
end

return PlayerStore
