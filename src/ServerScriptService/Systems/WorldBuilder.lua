local Workspace = game:GetService("Workspace")

local Shared = script.Parent.Parent.Parent.ReplicatedStorage.Shared
local ColorUtility = require(Shared.ColorUtility)
local WorldCatalog = require(Shared.WorldCatalog)

local WorldBuilder = {}

local sectionDetails = {}
local activeWorld = 0

local function CreatePart(parent, name, size, position, color, material, canCollide)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = canCollide == true
	part.CanTouch = false
	part.Parent = parent
	return part
end

local function CreateLabel(parent, text, position, width)
	local anchor = Instance.new("Part")
	anchor.Name = "LabelAnchor"
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.Position = position
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.Parent = parent
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Label"
	billboard.Size = UDim2.fromOffset(width or 180, 60)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.MaxDistance = 180
	billboard.Adornee = anchor
	billboard.Parent = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = billboard
	return billboard
end

local function AddTree(parent, position, scale, leafColor)
	local trunk = CreatePart(parent, "TreeTrunk", Vector3.new(1, 5, 1) * scale, position + Vector3.new(0, 2.5 * scale, 0), Color3.fromRGB(110, 75, 45), Enum.Material.Wood)
	trunk.CanCollide = false
	CreatePart(parent, "TreeLeaves", Vector3.new(5, 4, 5) * scale, position + Vector3.new(0, 6 * scale, 0), leafColor, Enum.Material.Grass)
end

local function AddRock(parent, position, scale, color)
	local rock = CreatePart(parent, "Rock", Vector3.new(3, 2, 3) * scale, position + Vector3.new(0, scale, 0), color, Enum.Material.Rock)
	rock.Shape = Enum.PartType.Block
	rock.CFrame = CFrame.new(rock.Position) * CFrame.Angles(0, math.rad(25), math.rad(8))
end

local function AddCrystal(parent, position, scale, color)
	local crystal = CreatePart(parent, "Crystal", Vector3.new(1.5, 5, 1.5) * scale, position + Vector3.new(0, 2.5 * scale, 0), color, Enum.Material.Neon)
	crystal.CFrame = CFrame.new(crystal.Position) * CFrame.Angles(math.rad(12), 0, math.rad(-12))
end

local function AddEffect(parent, world, position)
	local anchor = CreatePart(parent, "EffectAnchor", Vector3.new(0.1, 0.1, 0.1), position, Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, false)
	anchor.Transparency = 1
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "EnvironmentEffect"
	emitter.Rate = 3
	emitter.Lifetime = 2
	emitter.Speed = NumberRange.new(1, 3)
	emitter.Size = NumberSequence.new(0.25, 0.05)
	emitter.Color = ColorSequence.new(ColorUtility.HSVToRGB(world.Hue, 0.5, 1))
	emitter.LightEmission = 0.5
	emitter.Transparency = NumberSequence.new(0.2, 1)
	emitter.Acceleration = Vector3.new(0, world.Effect == "Schnee" and -2 or 1, 0)
	emitter.Parent = anchor
end

local function BuildDetails(worldIndex, parent)
	local world = WorldCatalog.Get(worldIndex)
	local details = Instance.new("Folder")
	details.Name = "Details_" .. tostring(worldIndex)
	details.Parent = parent
	local groundColor = ColorUtility.HSVToRGB(world.Hue, world.Saturation, world.Lightness)
	local accentColor = ColorUtility.HSVToRGB((world.Hue + 150) % 360, 0.65, 0.85)
	local z = -(worldIndex - 1) * 24
	for decoration = 1, 3 do
		local position = Vector3.new(-7 + decoration * 7, 0, z + (decoration % 2 == 0 and -5 or 5))
		if world.Effect == "Laub" or world.Effect == "Blätter" or world.Effect == "Blüten" or world.Effect == "Farn" or world.Effect == "Sporen" then
			AddTree(details, position, 0.7 + decoration * 0.1, groundColor)
		elseif world.Effect == "Funken" or world.Effect == "Goldener Staub" then
			AddCrystal(details, position, 0.8 + decoration * 0.15, accentColor)
		elseif world.Effect == "Schnee" or world.Effect == "Eis" then
			AddCrystal(details, position, 0.6 + decoration * 0.1, Color3.fromRGB(190, 230, 255))
		elseif world.Effect == "Sterne" or world.Effect == "Lichter" or world.Effect == "Magie" or world.Effect == "Geisterlicht" then
			local orb = CreatePart(details, "LightOrb", Vector3.new(1.5, 1.5, 1.5), position + Vector3.new(0, 3, 0), accentColor, Enum.Material.Neon)
			orb.Shape = Enum.PartType.Ball
		else
			AddRock(details, position, 0.7 + decoration * 0.1, groundColor)
		end
	end
	AddEffect(details, world, Vector3.new(0, 5, z))
	return details
end

function WorldBuilder.SetActiveWorld(worldIndex)
	worldIndex = math.max(1, math.min(100, math.floor(tonumber(worldIndex) or 1)))
	for index, details in pairs(sectionDetails) do
		if math.abs(index - worldIndex) > 2 then
			details:Destroy()
			sectionDetails[index] = nil
		end
	end
	for index = math.max(1, worldIndex - 2), math.min(100, worldIndex + 2) do
		if not sectionDetails[index] then
			local parent = Workspace:FindFirstChild("TaubenSimulatorCorridor")
			if parent then
				sectionDetails[index] = BuildDetails(index, parent)
			end
		end
	end
	activeWorld = worldIndex
end

function WorldBuilder.GetActiveWorld()
	return activeWorld
end

function WorldBuilder.BuildIsland()
	if Workspace:FindFirstChild("TaubenSimulatorMap") then
		return
	end
	local island = Instance.new("Folder")
	island.Name = "TaubenSimulatorMap"
	island.Parent = Workspace
	CreatePart(island, "Water", Vector3.new(900, 1, 900), Vector3.new(0, -5, 150), Color3.fromRGB(50, 130, 210), Enum.Material.Water, false)
	CreatePart(island, "Ground", Vector3.new(600, 4, 600), Vector3.new(0, -2, 150), Color3.fromRGB(92, 180, 90), Enum.Material.Grass, true)
	CreatePart(island, "MainPath", Vector3.new(12, 0.2, 420), Vector3.new(0, 0.1, 180), Color3.fromRGB(190, 170, 130), Enum.Material.Slate, false)
	for index = 1, 24 do
		local angle = (index - 1) / 24 * math.pi * 2
		local position = Vector3.new(math.cos(angle) * 275, 0, 150 + math.sin(angle) * 275)
		CreatePart(island, "Mountain", Vector3.new(35, 35 + index % 4 * 8, 35), position + Vector3.new(0, 15, 0), Color3.fromRGB(105, 115, 120), Enum.Material.Rock, true)
		CreatePart(island, "MountainTop", Vector3.new(28, 3, 28), position + Vector3.new(0, 34 + index % 4 * 8, 0), Color3.fromRGB(90, 175, 90), Enum.Material.Grass, false)
	end
	for index = 1, 36 do
		local angle = index * 2.4
		local radius = 80 + (index * 37) % 170
		local position = Vector3.new(math.cos(angle) * radius, 0, 150 + math.sin(angle) * radius)
		AddTree(island, position, 0.8 + index % 3 * 0.2, Color3.fromRGB(60 + index % 40, 150 + index % 60, 70))
	end
	for index = 1, 20 do
		local position = Vector3.new(-220 + index * 22, 0, 300 + index % 3 * 20)
		CreatePart(island, "Flower", Vector3.new(1, 1, 1), position + Vector3.new(0, 0.5, 0), ColorUtility.HSVToRGB(index / 20 * 360, 0.7, 1), Enum.Material.Neon, false)
	end
end

function WorldBuilder.BuildCorridor()
	if Workspace:FindFirstChild("TaubenSimulatorCorridor") then
		return
	end
	local corridor = Instance.new("Folder")
	corridor.Name = "TaubenSimulatorCorridor"
	corridor.Parent = Workspace
	for index = 1, 100 do
		local world = WorldCatalog.Get(index)
		local z = -(index - 1) * 24
		local section = Instance.new("Folder")
		section.Name = "World_" .. tostring(index)
		section.Parent = corridor
		local groundColor = ColorUtility.HSVToRGB(world.Hue, world.Saturation, world.Lightness)
		local accentColor = ColorUtility.HSVToRGB((world.Hue + 150) % 360, 0.65, 0.85)
		CreatePart(section, "Ground", Vector3.new(24, 1, 24), Vector3.new(0, -0.5, z), groundColor, Enum.Material.Slate, true)
		CreatePart(section, "LeftRail", Vector3.new(1, 2, 24), Vector3.new(-12, 1, z), accentColor, Enum.Material.Neon, false)
		CreatePart(section, "RightRail", Vector3.new(1, 2, 24), Vector3.new(12, 1, z), accentColor, Enum.Material.Neon, false)
		CreateLabel(section, tostring(index) .. ". " .. world.Name, Vector3.new(0, 2, z), 240)
	end
	WorldBuilder.SetActiveWorld(1)
end

function WorldBuilder.GetAreaOrigin(player)
	local x = ((player.UserId % 8) - 4) * 55
	local z = 50 + math.floor(player.UserId / 8) % 8 * 45
	return Vector3.new(x, 0, z)
end

function WorldBuilder.BuildPlayerArea(player)
	local existing = Workspace:FindFirstChild("PlayerArea_" .. tostring(player.UserId))
	if existing then
		return existing
	end
	local origin = WorldBuilder.GetAreaOrigin(player)
	local area = Instance.new("Folder")
	area.Name = "PlayerArea_" .. tostring(player.UserId)
	area.Parent = Workspace
	CreatePart(area, "Ground", Vector3.new(54, 1, 42), origin + Vector3.new(0, -0.5, 0), Color3.fromRGB(110, 190, 105), Enum.Material.Grass, true)
	local coopCenters = {}
	for coop = 1, 4 do
		local center = origin + Vector3.new(-12 + (coop - 1) * 8, 0, 0)
		table.insert(coopCenters, center)
		CreatePart(area, "CoopGround_" .. tostring(coop), Vector3.new(7, 0.2, 8), center + Vector3.new(0, 0.1, 0), Color3.fromRGB(190, 160, 110), Enum.Material.Wood, false)
		CreatePart(area, "CoopBack_" .. tostring(coop), Vector3.new(7, 3, 0.5), center + Vector3.new(0, 1.5, -4), Color3.fromRGB(150, 105, 65), Enum.Material.Wood, true)
		CreatePart(area, "CoopLeft_" .. tostring(coop), Vector3.new(0.5, 3, 8), center + Vector3.new(-3.5, 1.5, 0), Color3.fromRGB(150, 105, 65), Enum.Material.Wood, true)
		CreatePart(area, "CoopRight_" .. tostring(coop), Vector3.new(0.5, 3, 8), center + Vector3.new(3.5, 1.5, 0), Color3.fromRGB(150, 105, 65), Enum.Material.Wood, true)
		CreateLabel(area, "Gehege " .. tostring(coop), center + Vector3.new(0, 1, -3), 120)
	end
	local trainingPosition = origin + Vector3.new(23, 0, 0)
	CreatePart(area, "TrainingStation", Vector3.new(4, 5, 4), trainingPosition + Vector3.new(0, 2.5, 0), Color3.fromRGB(80, 120, 210), Enum.Material.Metal, true)
	CreateLabel(area, "Training", trainingPosition + Vector3.new(0, 3, 0), 140)
	local trainingPrompt = Instance.new("ProximityPrompt")
	trainingPrompt.Name = "TrainingPrompt"
	trainingPrompt.ActionText = "Trainieren"
	trainingPrompt.ObjectText = "Trainingsstange"
	trainingPrompt.RequiresLineOfSight = false
	trainingPrompt.Parent = area:FindFirstChild("TrainingStation")
	local shopPosition = origin + Vector3.new(-23, 0, 0)
	CreatePart(area, "FoodShop", Vector3.new(4, 5, 4), shopPosition + Vector3.new(0, 2.5, 0), Color3.fromRGB(220, 150, 60), Enum.Material.Wood, true)
	CreateLabel(area, "Futter-Shop", shopPosition + Vector3.new(0, 3, 0), 140)
	local shopPrompt = Instance.new("ProximityPrompt")
	shopPrompt.Name = "ShopPrompt"
	shopPrompt.ActionText = "Futter kaufen"
	shopPrompt.ObjectText = "Futter-Shop"
	shopPrompt.RequiresLineOfSight = false
	shopPrompt.Parent = area:FindFirstChild("FoodShop")
	area:SetAttribute("OriginX", origin.X)
	area:SetAttribute("OriginY", origin.Y)
	area:SetAttribute("OriginZ", origin.Z)
	for index, center in ipairs(coopCenters) do
		area:SetAttribute("Coop" .. tostring(index) .. "X", center.X)
		area:SetAttribute("Coop" .. tostring(index) .. "Y", center.Y)
		area:SetAttribute("Coop" .. tostring(index) .. "Z", center.Z)
	end
	return area
end

function WorldBuilder.GetCoopCenter(area, coopIndex)
	return Vector3.new(
		area:GetAttribute("Coop" .. tostring(coopIndex) .. "X") or 0,
		area:GetAttribute("Coop" .. tostring(coopIndex) .. "Y") or 0,
		area:GetAttribute("Coop" .. tostring(coopIndex) .. "Z") or 0
	)
end

function WorldBuilder.GetOrigin(area)
	return Vector3.new(
		area:GetAttribute("OriginX") or 0,
		area:GetAttribute("OriginY") or 0,
		area:GetAttribute("OriginZ") or 0
	)
end

return WorldBuilder
