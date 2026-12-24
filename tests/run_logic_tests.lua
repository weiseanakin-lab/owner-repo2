local root = arg[1] or "."
local shared = {}

local function LoadModule(name, relativePath)
	local moduleObject = {}
	shared[name] = moduleObject
	local environment = setmetatable({
		script = { Parent = shared },
		require = function(module)
			assert(module and module.value, "Modul nicht geladen: " .. tostring(name))
			return module.value
		end,
	}, { __index = _G })
	local chunk = assert(loadfile(root .. "/" .. relativePath, "t", environment))
	moduleObject.value = chunk()
end

LoadModule("GameConfig", "src/ReplicatedStorage/Shared/GameConfig.lua")
LoadModule("GameLogic", "src/ReplicatedStorage/Shared/GameLogic.lua")
LoadModule("WorldCatalog", "src/ReplicatedStorage/Shared/WorldCatalog.lua")
LoadModule("PigeonCatalog", "src/ReplicatedStorage/Shared/PigeonCatalog.lua")

local GameConfig = shared.GameConfig.value
local GameLogic = shared.GameLogic.value
local WorldCatalog = shared.WorldCatalog.value
local PigeonCatalog = shared.PigeonCatalog.value

local function Equal(actual, expected, message)
	assert(actual == expected, (message or "Werte unterscheiden sich") .. ": erwartet " .. tostring(expected) .. ", erhalten " .. tostring(actual))
end

local function Near(actual, expected, message)
	assert(math.abs(actual - expected) < 0.0001, (message or "Werte unterscheiden sich") .. ": erwartet " .. tostring(expected) .. ", erhalten " .. tostring(actual))
end

Equal(GameConfig.Training.MaxLevel, 50, "Maximales Trainingslevel")
Equal(GameConfig.CoinPriceMultiplier, 3, "Münzpreis-Multiplikator")
Equal(GameLogic.GetTrainingReward(0), 1, "Basis-Trainingsbelohnung")
for level = 1, 10 do
	Equal(GameLogic.GetTrainingReward(level), 2 ^ level, "Trainingsbelohnung Level " .. tostring(level))
	Equal(GameLogic.GetTrainingPrice(level - 1), 120 * (2 ^ (level - 1)), "Trainingspreis Level " .. tostring(level))
end
Equal(GameLogic.GetTrainingReward(50), 2 ^ 50, "Maximale Trainingsbelohnung")
Equal(GameLogic.GetTrainingPrice(49), 120 * (2 ^ 49), "Letzter Upgrade-Preis")
Equal(GameLogic.GetTrainingPrice(50), nil, "Level 50 darf nicht weiter upgraded werden")

Equal(#GameConfig.Food, 24, "Anzahl Futtersorten")
local expectedFoodPrices = { 0, 360, 1080, 3240, 9720 }
for index, price in ipairs(expectedFoodPrices) do
	Equal(GameLogic.GetFoodPrice(GameConfig.Food[index]), price, "Futterpreis Index " .. tostring(index))
end
for _, food in ipairs(GameConfig.Food) do
	Equal(GameLogic.GetFoodPrice(food), food.BasePrice * 3, "Verdreifachter Futterpreis " .. food.Id)
end

Equal(WorldCatalog.Count(), 100, "Anzahl Hauptwelten")
local worldNames = {}
for index = 1, WorldCatalog.Count() do
	local world = WorldCatalog.Get(index)
	Equal(world.Index, index, "Weltindex")
	assert(not worldNames[world.Name], "Doppelter Weltname: " .. world.Name)
	worldNames[world.Name] = true
	if index > 1 then
		assert(GameLogic.GetWorldThreshold(index) > GameLogic.GetWorldThreshold(index - 1), "Welt-Schwellenwert muss steigen")
	end
	Equal(GameLogic.GetWorldForDistance(GameLogic.GetWorldThreshold(index)), index, "Welt für Schwellenwert " .. tostring(index))
end

Near(GameLogic.GetTimingAtElapsed(0, 2), 0, "Timing am Start")
Near(GameLogic.GetTimingAtElapsed(1, 2), 20, "Timing in der Mitte")
Near(GameLogic.GetTimingAtElapsed(2, 2), 0, "Timing am Ende")
Near(GameLogic.CalculateThrow(10, 1, 20), 18, "Wurfweite mit Bonus")
Near(GameLogic.CalculateThrow(0, 1, 0), 5, "Basis-Wurfweite")

local baseWeights = GameLogic.GetRarityWeights(0)
local totalWeight = 0
for _, weight in pairs(baseWeights) do
	totalWeight = totalWeight + weight
end
Near(totalWeight, 10000, "Basis-Seltenheitsgewichte")
local luckyWeights = GameLogic.GetRarityWeights(0.2)
assert(luckyWeights.Celestial > baseWeights.Celestial, "Futter muss Celestial-Chance erhöhen")
Equal(GameLogic.GetVariant(0), "Normal", "Normal-Variante")
Equal(GameLogic.GetVariant(0.9), "Gold", "Gold-Variante")
Equal(GameLogic.GetVariant(0.999), "Shadow", "Shadow-Variante")

local definitionCount = 0
local definitionIds = {}
local definitionNames = {}
for worldIndex = 1, 100 do
	local definitions = PigeonCatalog.ForWorld(worldIndex)
	Equal(#definitions, 3, "Tauben pro Welt " .. tostring(worldIndex))
	for _, definition in ipairs(definitions) do
		definitionCount = definitionCount + 1
		assert(not definitionIds[definition.Id], "Doppelte Tauben-ID")
		assert(not definitionNames[definition.Name], "Doppelter Taubenname")
		definitionIds[definition.Id] = true
		definitionNames[definition.Name] = true
		assert(PigeonCatalog.Get(definition.Id) == definition, "Tauben-Lookup")
	end
end
Equal(definitionCount, 300, "Anzahl Taubendefinitionen")

local testDefinition = PigeonCatalog.Get("1-1")
local normalInstance = { Variant = "Normal", Level = 1, Evolution = 1 }
local goldInstance = { Variant = "Gold", Level = 1, Evolution = 1 }
Near(GameLogic.GetPigeonCoinsPerSecond(testDefinition, goldInstance), GameLogic.GetPigeonCoinsPerSecond(testDefinition, normalInstance) * 2, "Gold-Einnahmen")
Equal(GameLogic.GetSalePrice(60), 30, "Verkaufspreis")
Equal(GameLogic.GetEvolutionCost(1).Coins, 3600, "Entwicklungskosten verdreifacht")
Equal(GameLogic.GetEvolutionCost(3), nil, "Maximale Entwicklung")
Equal(GameLogic.IsDailyComplete({ Train = 10, Throw = 5, Discover = 3 }), true, "Tagesaufgaben vollständig")
Equal(GameLogic.IsDailyComplete({ Train = 10, Throw = 5, Discover = 2 }), false, "Tagesaufgaben unvollständig")

print("Logiktests bestanden: Training, Preise, 100 Welten, 300 Tauben, Würfe und Seltenheiten.")
