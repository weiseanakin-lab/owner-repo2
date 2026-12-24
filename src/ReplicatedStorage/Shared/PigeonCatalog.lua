local GameConfig = require(script.Parent.GameConfig)
local WorldCatalog = require(script.Parent.WorldCatalog)

local PigeonCatalog = {}

local definitions = {}
local byWorld = {}
local suffixes = { "Pipp", "Nala", "Bruno" }

local function Clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

for worldIndex = 1, WorldCatalog.Count() do
	local world = WorldCatalog.Get(worldIndex)
	byWorld[worldIndex] = {}
	for slot = 1, 3 do
		local rarityIndex
		if slot == 1 then
			rarityIndex = 1 + math.floor((worldIndex - 1) / 15)
		elseif slot == 2 then
			rarityIndex = 2 + math.floor((worldIndex - 1) / 12)
		else
			rarityIndex = 3 + math.floor((worldIndex - 1) / 10)
		end
		rarityIndex = Clamp(rarityIndex, 1, #GameConfig.Rarities)
		local rarity = GameConfig.Rarities[rarityIndex]
		local definition = {
			Id = string.format("%d-%d", worldIndex, slot),
			WorldIndex = worldIndex,
			Name = world.Name .. " " .. suffixes[slot],
			Rarity = rarity.Name,
			BaseCoinsPerSecond = (0.5 + worldIndex * 0.25) * rarity.CoinMultiplier,
			Hue = (world.Hue + slot * 120) % 360,
			AccentHue = (world.Hue + 180) % 360,
			Scale = 0.85 + ((worldIndex * 7 + slot * 3) % 20) / 100,
			Pattern = (worldIndex + slot) % 4,
		}
		definitions[definition.Id] = definition
		table.insert(byWorld[worldIndex], definition)
	end
end

function PigeonCatalog.Get(definitionId)
	return definitions[definitionId]
end

function PigeonCatalog.ForWorld(worldIndex)
	return byWorld[worldIndex] or {}
end

function PigeonCatalog.All()
	return definitions
end

return PigeonCatalog
