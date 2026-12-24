local GameConfig = require(script.Parent.GameConfig)

local GameLogic = {}

local function Clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

function GameLogic.GetTrainingReward(level)
	level = math.floor(tonumber(level) or 0)
	if level <= 0 then
		return GameConfig.Training.BaseReward
	end
	return 2 ^ math.min(level, GameConfig.Training.MaxLevel)
end

function GameLogic.GetTrainingPrice(currentLevel)
	currentLevel = math.floor(tonumber(currentLevel) or 0)
	if currentLevel < 0 or currentLevel >= GameConfig.Training.MaxLevel then
		return nil
	end
	return GameConfig.Training.BasePrice * GameConfig.CoinPriceMultiplier * (2 ^ currentLevel)
end

function GameLogic.GetFoodPrice(food)
	if not food then
		return nil
	end
	return food.BasePrice * GameConfig.CoinPriceMultiplier
end

function GameLogic.GetWorldThreshold(worldIndex)
	worldIndex = math.floor(tonumber(worldIndex) or 1)
	worldIndex = Clamp(worldIndex, 1, 100)
	return 5 * worldIndex * (worldIndex - 1)
end

function GameLogic.GetWorldForDistance(distance)
	distance = math.max(0, tonumber(distance) or 0)
	local low = 1
	local high = 100
	while low < high do
		local middle = math.ceil((low + high) / 2)
		if distance >= GameLogic.GetWorldThreshold(middle) then
			low = middle
		else
			high = middle - 1
		end
	end
	return low
end

function GameLogic.CalculateThrow(strength, foodPower, timing)
	strength = math.max(0, tonumber(strength) or 0)
	foodPower = math.max(0.1, tonumber(foodPower) or 1)
	timing = Clamp(tonumber(timing) or 0, 0, GameConfig.Throw.MaxTiming)
	local baseDistance = GameConfig.Throw.BaseDistance + strength
	return baseDistance * foodPower * (1 + timing / 100)
end

function GameLogic.GetTimingAtElapsed(elapsed, duration)
	duration = math.max(0.01, tonumber(duration) or GameConfig.Throw.Duration)
	local progress = Clamp((tonumber(elapsed) or 0) / duration, 0, 1)
	if progress <= 0.5 then
		return progress * GameConfig.Throw.MaxTiming * 2
	end
	return (1 - progress) * GameConfig.Throw.MaxTiming * 2
end

function GameLogic.GetRarityWeights(luck)
	luck = math.max(0, tonumber(luck) or 0)
	local weights = {}
	for index, rarity in ipairs(GameConfig.Rarities) do
		weights[rarity.Name] = rarity.Weight * (1 + luck * (index - 1) * 4)
	end
	return weights
end

function GameLogic.RollWeighted(weights, roll)
	local total = 0
	for _, weight in pairs(weights) do
		total = total + math.max(0, weight)
	end
	local target = (tonumber(roll) or 0) * total
	local cumulative = 0
	for name, weight in pairs(weights) do
		cumulative = cumulative + math.max(0, weight)
		if target <= cumulative then
			return name
		end
	end
	for name, weight in pairs(weights) do
		if weight > 0 then
			return name
		end
	end
	return nil
end

function GameLogic.GetVariant(roll)
	local target = Clamp(tonumber(roll) or 0, 0, 0.999999) * 100
	local cumulative = 0
	for _, variant in ipairs(GameConfig.Variants) do
		cumulative = cumulative + variant.Weight
		if target <= cumulative then
			return variant.Name
		end
	end
	return "Normal"
end

function GameLogic.GetVariantMultiplier(variantName)
	for _, variant in ipairs(GameConfig.Variants) do
		if variant.Name == variantName then
			return variant.CoinMultiplier
		end
	end
	return 1
end

function GameLogic.GetRarityMultiplier(rarityName)
	for _, rarity in ipairs(GameConfig.Rarities) do
		if rarity.Name == rarityName then
			return rarity.CoinMultiplier
		end
	end
	return 1
end

function GameLogic.GetLevelMultiplier(level)
	return 1 + 0.05 * math.max(0, (tonumber(level) or 1) - 1)
end

function GameLogic.GetEvolutionMultiplier(stage)
	return 1 + 0.25 * math.max(0, (tonumber(stage) or 1) - 1)
end

function GameLogic.GetPigeonCoinsPerSecond(definition, instance)
	if not definition or not instance then
		return 0
	end
	local level = math.max(1, math.floor(tonumber(instance.Level) or 1))
	local stage = math.max(1, math.floor(tonumber(instance.Evolution) or 1))
	return definition.BaseCoinsPerSecond
		* GameLogic.GetVariantMultiplier(instance.Variant)
		* GameLogic.GetLevelMultiplier(level)
		* GameLogic.GetEvolutionMultiplier(stage)
end

function GameLogic.GetXpNeeded(level)
	return 100 * math.max(1, math.floor(tonumber(level) or 1))
end

function GameLogic.GetSalePrice(coinsPerSecond)
	return math.floor(math.max(0, tonumber(coinsPerSecond) or 0) * 0.5)
end

function GameLogic.GetEvolutionCost(stage)
	stage = math.max(1, math.floor(tonumber(stage) or 1))
	if stage >= GameConfig.Evolution.MaxStage then
		return nil
	end
	return {
		Coins = GameConfig.Evolution.CoinBase * GameConfig.CoinPriceMultiplier * stage,
		Crystals = GameConfig.Evolution.CrystalBase * stage,
	}
end

function GameLogic.IsDailyComplete(daily)
	if not daily then
		return false
	end
	return daily.Train >= GameConfig.Daily.TrainGoal
		and daily.Throw >= GameConfig.Daily.ThrowGoal
		and daily.Discover >= GameConfig.Daily.DiscoverGoal
end

return GameLogic
