local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.GameConfig)
local GameLogic = require(Shared.GameLogic)
local PigeonCatalog = require(Shared.PigeonCatalog)
local WorldCatalog = require(Shared.WorldCatalog)
local ColorUtility = require(Shared.ColorUtility)

local Systems = script.Parent:WaitForChild("Systems")
local PlayerStore = require(Systems.PlayerStore)
local PigeonModelFactory = require(Systems.PigeonModelFactory)
local WorldBuilder = require(Systems.WorldBuilder)

local remotes = ReplicatedStorage:FindFirstChild("TaubenRemotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "TaubenRemotes"
	remotes.Parent = ReplicatedStorage
end

local function CreateRemote(className, name)
	local remote = remotes:FindFirstChild(name)
	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = remotes
	end
	return remote
end

local dataUpdated = CreateRemote("RemoteEvent", "DataUpdated")
local actionResult = CreateRemote("RemoteEvent", "ActionResult")
local throwResult = CreateRemote("RemoteEvent", "ThrowResult")
local openPanel = CreateRemote("RemoteEvent", "OpenPanel")
local startThrow = CreateRemote("RemoteFunction", "StartThrow")
local releaseThrow = CreateRemote("RemoteEvent", "ReleaseThrow")
local actionEvent = CreateRemote("RemoteEvent", "Action")

local states = {}

local function GetFood(foodId)
	for _, food in ipairs(GameConfig.Food) do
		if food.Id == foodId then
			return food
		end
	end
	return nil
end

local function ResetDailyIfNeeded(data)
	local today = os.date("%Y-%m-%d")
	if data.Daily.Date ~= today then
		data.Daily = {
			Date = today,
			Train = 0,
			Throw = 0,
			Discover = 0,
			Claimed = false,
		}
	end
end

local function GetPublicData(data)
	ResetDailyIfNeeded(data)
	return {
		Coins = data.Coins,
		Strength = data.Strength,
		TrainingLevel = data.TrainingLevel,
		TrainingReward = GameLogic.GetTrainingReward(data.TrainingLevel),
		TrainingPrice = GameLogic.GetTrainingPrice(data.TrainingLevel) or "MAX LEVEL",
		UnlockedWorld = data.UnlockedWorld,
		CurrentFood = data.CurrentFood,
		UnlockedFood = data.UnlockedFood,
		FoodStock = data.FoodStock,
		Inventory = data.Inventory,
		Equipped = data.Equipped,
		Crystals = data.Crystals,
		EventCoins = data.EventCoins,
		PrestigePoints = data.PrestigePoints,
		Prestige = data.Prestige,
		TotalEarned = data.TotalEarned,
		Daily = data.Daily,
		DailyComplete = GameLogic.IsDailyComplete(data.Daily),
		Settings = data.Settings,
		ServerTime = Workspace:GetServerTimeNow(),
	}
end

local function SendData(player, state)
	if player.Parent then
		dataUpdated:FireClient(player, GetPublicData(state.Data))
	end
end

local function SendAction(player, success, message)
	if player.Parent then
		actionResult:FireClient(player, success, message)
	end
end

local function ScheduleSave(player, state)
	state.SaveCounter = (state.SaveCounter or 0) + 1
	local counter = state.SaveCounter
	task.delay(5, function()
		if states[player] == state and state.SaveCounter == counter then
			PlayerStore.Save(player, state.Data)
		end
	end)
end

local function RebuildPigeons(state)
	for _, model in pairs(state.PigeonModels) do
		if model.Parent then
			model:Destroy()
		end
	end
	state.PigeonModels = {}
	for coop = 1, GameConfig.CoopCount do
		local instanceId = state.Data.Equipped[tostring(coop)]
		if instanceId then
			local instance = PlayerStore.GetInstance(state.Data, instanceId)
			local definition = instance and PigeonCatalog.Get(instance.DefId)
			if definition then
				local model = PigeonModelFactory.Create(definition, instance.Variant)
				local center = WorldBuilder.GetCoopCenter(state.Area, coop)
				PigeonModelFactory.Place(model, center)
				PigeonModelFactory.Animate(model, center)
				state.PigeonModels[coop] = model
			end
		end
	end
end

local function AddXp(instance, amount)
	instance.Xp = instance.Xp + math.max(0, amount)
	while instance.Xp >= GameLogic.GetXpNeeded(instance.Level) do
		instance.Xp = instance.Xp - GameLogic.GetXpNeeded(instance.Level)
		instance.Level = instance.Level + 1
	end
end

local function RemoveInstance(data, instanceId)
	for index, instance in ipairs(data.Inventory) do
		if instance.Id == instanceId then
			table.remove(data.Inventory, index)
			for coop, equippedId in pairs(data.Equipped) do
				if equippedId == instanceId then
					data.Equipped[coop] = nil
				end
			end
			return instance
		end
	end
	return nil
end

local function SelectPigeon(worldIndex, luck)
	local definitions = PigeonCatalog.ForWorld(worldIndex)
	if #definitions == 0 then
		return nil
	end
	local allWeights = GameLogic.GetRarityWeights(luck)
	local weights = {}
	for _, definition in ipairs(definitions) do
		if not weights[definition.Rarity] then
			weights[definition.Rarity] = allWeights[definition.Rarity]
		end
	end
	local rarity = GameLogic.RollWeighted(weights, math.random())
	local candidates = {}
	for _, definition in ipairs(definitions) do
		if definition.Rarity == rarity then
			table.insert(candidates, definition)
		end
	end
	if #candidates == 0 then
		return definitions[math.random(#definitions)]
	end
	return candidates[math.random(#candidates)]
end

local function CreatePigeonInstance(state, definition, variant)
	local data = state.Data
	local instance = {
		Id = "pigeon_" .. tostring(data.NextPigeonId),
		DefId = definition.Id,
		Variant = variant,
		Level = 1,
		Evolution = 1,
		Xp = 0,
		ObtainedAt = os.time(),
	}
	data.NextPigeonId = data.NextPigeonId + 1
	table.insert(data.Inventory, instance)
	return instance
end

local function AnimateThrow(state, food, worldIndex, definition, variant)
	local target = Vector3.new(0, 2, -(worldIndex - 1) * 24)
	local foodPart = Instance.new("Part")
	foodPart.Name = "FlyingFood"
	foodPart.Size = Vector3.new(1.2, 1.2, 1.2)
	foodPart.Color = Color3.fromRGB(230, 190, 90)
	foodPart.Material = Enum.Material.SmoothPlastic
	foodPart.CanCollide = false
	foodPart.CanTouch = false
	foodPart.CanQuery = false
	foodPart.Anchored = true
	foodPart.CFrame = CFrame.new(Vector3.new(0, 3, 12))
	foodPart.Parent = Workspace
	local flight = TweenService:Create(foodPart, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { CFrame = CFrame.new(target) })
	flight:Play()
	task.delay(1.25, function()
		if not foodPart.Parent then
			return
		end
		local model = PigeonModelFactory.Create(definition, variant)
		model.Parent = Workspace
		model:PivotTo(CFrame.new(target + Vector3.new(0, 3, 0)))
		PigeonModelFactory.Flap(model)
		if state.Data.Settings.Quality ~= "Niedrig" then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Rate = 25
			emitter.Lifetime = 0.6
			emitter.Speed = NumberRange.new(2, 5)
			emitter.Size = NumberSequence.new(0.3, 0)
			emitter.Color = ColorSequence.new(Color3.fromRGB(255, 230, 120))
			emitter.Parent = model:FindFirstChild("Body")
		end
		local landing = CFrame.new(target + Vector3.new(0, 1, 0))
		local start = model:GetPrimaryPartCFrame()
		for step = 1, 12 do
			if not model.Parent then
				return
			end
			model:PivotTo(start:Lerp(landing, step / 12))
			task.wait(0.05)
		end
		task.delay(2.5, function()
			if foodPart.Parent then
				foodPart:Destroy()
			end
			if model.Parent then
				model:Destroy()
			end
		end)
	end)
end

local handlers = {}

handlers.Train = function(state)
	local now = Workspace:GetServerTimeNow()
	if now - (state.LastTraining or 0) < 1 then
		return false, "Bitte eine Sekunde warten."
	end
	state.LastTraining = now
	ResetDailyIfNeeded(state.Data)
	local reward = GameLogic.GetTrainingReward(state.Data.TrainingLevel)
	state.Data.Strength = state.Data.Strength + reward
	state.Data.Daily.Train = state.Data.Daily.Train + 1
	return true, "+" .. tostring(reward) .. " Stärke"
end

handlers.BuyTraining = function(state)
	local data = state.Data
	local price = GameLogic.GetTrainingPrice(data.TrainingLevel)
	if not price then
		return false, "MAX LEVEL"
	end
	if data.Coins < price then
		return false, "Nicht genug Münzen."
	end
	data.Coins = data.Coins - price
	data.TrainingLevel = data.TrainingLevel + 1
	return true, "Trainingsstange auf Level " .. tostring(data.TrainingLevel)
end

handlers.BuyFood = function(state, payload)
	local data = state.Data
	local food = GetFood(tostring(payload.FoodId or ""))
	if not food then
		return false, "Futter nicht gefunden."
	end
	if food.Id == "normal" then
		return false, "Normale Körner sind kostenlos und unbegrenzt."
	end
	if data.UnlockedWorld < food.UnlockWorld then
		return false, "Erfordert Welt " .. tostring(food.UnlockWorld)
	end
	local price = GameLogic.GetFoodPrice(food)
	if data.Coins < price then
		return false, "Nicht genug Münzen."
	end
	data.Coins = data.Coins - price
	data.FoodStock[food.Id] = (data.FoodStock[food.Id] or 0) + 1
	data.UnlockedFood[food.Id] = true
	data.CurrentFood = food.Id
	return true, food.Name .. " gekauft"
end

handlers.SelectFood = function(state, payload)
	local data = state.Data
	local food = GetFood(tostring(payload.FoodId or ""))
	if not food then
		return false, "Futter nicht gefunden."
	end
	if food.Id ~= "normal" and (data.FoodStock[food.Id] or 0) <= 0 then
		return false, "Kein Futter dieser Sorte vorhanden."
	end
	data.CurrentFood = food.Id
	return true, food.Name .. " ausgewählt"
end

handlers.Equip = function(state, payload)
	local data = state.Data
	local coop = math.floor(tonumber(payload.Coop) or 0)
	local instance = PlayerStore.GetInstance(data, tostring(payload.PigeonId or ""))
	if coop < 1 or coop > GameConfig.CoopCount or not instance then
		return false, "Ungültige Auswahl."
	end
	for key, equippedId in pairs(data.Equipped) do
		if equippedId == instance.Id then
			data.Equipped[key] = nil
		end
	end
	data.Equipped[tostring(coop)] = instance.Id
	RebuildPigeons(state)
	return true, instance.Id .. " ausgerüstet"
end

handlers.Unequip = function(state, payload)
	local coop = tostring(math.floor(tonumber(payload.Coop) or 0))
	if not state.Data.Equipped[coop] then
		return false, "Gehege ist leer."
	end
	state.Data.Equipped[coop] = nil
	RebuildPigeons(state)
	return true, "Taube entfernt"
end

handlers.EquipBest = function(state)
	local data = state.Data
	table.sort(data.Inventory, function(left, right)
		return PlayerStore.GetCoinsPerSecond(left) > PlayerStore.GetCoinsPerSecond(right)
	end)
	data.Equipped = {}
	for coop = 1, math.min(GameConfig.CoopCount, #data.Inventory) do
		data.Equipped[tostring(coop)] = data.Inventory[coop].Id
	end
	RebuildPigeons(state)
	return true, "Die besten Tauben sind ausgerüstet."
end

handlers.Sell = function(state, payload)
	local data = state.Data
	if payload.Confirmed ~= true then
		return false, "Verkauf bestätigen."
	end
	local instance = PlayerStore.GetInstance(data, tostring(payload.PigeonId or ""))
	if not instance then
		return false, "Taube nicht gefunden."
	end
	local price = GameLogic.GetSalePrice(PlayerStore.GetCoinsPerSecond(instance))
	RemoveInstance(data, instance.Id)
	data.Coins = data.Coins + price
	RebuildPigeons(state)
	return true, "Verkauft für " .. tostring(price) .. " Münzen"
end

handlers.Fuse = function(state, payload)
	local data = state.Data
	local instance = PlayerStore.GetInstance(data, tostring(payload.PigeonId or ""))
	if not instance then
		return false, "Taube nicht gefunden."
	end
	local duplicate
	for _, candidate in ipairs(data.Inventory) do
		if candidate.Id ~= instance.Id and candidate.DefId == instance.DefId and candidate.Variant == instance.Variant then
			duplicate = candidate
			break
		end
	end
	if not duplicate then
		return false, "Eine identische Taube wird benötigt."
	end
	if payload.Confirmed ~= true then
		return false, "Fusion von " .. instance.Id .. " und " .. duplicate.Id .. " bestätigen."
	end
	RemoveInstance(data, duplicate.Id)
	instance.Level = instance.Level + 1
	instance.Xp = 0
	RebuildPigeons(state)
	return true, instance.Id .. " auf Level " .. tostring(instance.Level) .. " fusioniert"
end

handlers.Evolve = function(state, payload)
	local data = state.Data
	local instance = PlayerStore.GetInstance(data, tostring(payload.PigeonId or ""))
	if not instance then
		return false, "Taube nicht gefunden."
	end
	if instance.Level < GameConfig.Evolution.MinLevel then
		return false, "Erfordert Level " .. tostring(GameConfig.Evolution.MinLevel)
	end
	local cost = GameLogic.GetEvolutionCost(instance.Evolution)
	if not cost then
		return false, "Maximale Entwicklung erreicht."
	end
	if payload.Confirmed ~= true then
		return false, "Entwicklung mit " .. tostring(cost.Coins) .. " Münzen und " .. tostring(cost.Crystals) .. " Kristallen bestätigen."
	end
	if data.Coins < cost.Coins or data.Crystals < cost.Crystals then
		return false, "Nicht genug Münzen oder Kristalle."
	end
	data.Coins = data.Coins - cost.Coins
	data.Crystals = data.Crystals - cost.Crystals
	instance.Evolution = instance.Evolution + 1
	RebuildPigeons(state)
	return true, instance.Id .. " entwickelt"
end

handlers.ClaimDaily = function(state)
	local data = state.Data
	ResetDailyIfNeeded(data)
	if data.Daily.Claimed then
		return false, "Tagesbelohnung bereits abgeholt."
	end
	if not GameLogic.IsDailyComplete(data.Daily) then
		return false, "Tagesaufgaben noch nicht erfüllt."
	end
	data.Daily.Claimed = true
	data.Coins = data.Coins + GameConfig.Daily.CoinReward
	data.TotalEarned = data.TotalEarned + GameConfig.Daily.CoinReward
	data.Crystals = data.Crystals + GameConfig.Daily.CrystalReward
	return true, "Tagesbelohnung abgeholt"
end

handlers.SetQuality = function(state, payload)
	local quality = tostring(payload.Quality or "")
	if quality ~= "Niedrig" and quality ~= "Mittel" and quality ~= "Hoch" and quality ~= "Ultra" then
		return false, "Ungültige Grafikqualität."
	end
	state.Data.Settings.Quality = quality
	return true, "Grafikqualität: " .. quality
end

startThrow.OnServerInvoke:Connect(function(player)
	local state = states[player]
	if not state or state.Data._ReadOnly then
		return nil, "Spieldaten sind nicht verfügbar."
	end
	if state.ThrowSession and Workspace:GetServerTimeNow() - state.ThrowSession.StartTime > state.ThrowSession.Duration + 5 then
		state.ThrowSession = nil
	end
	if state.ThrowSession then
		return nil, "Ein Wurf läuft bereits."
	end
	local food = GetFood(state.Data.CurrentFood)
	if not food then
		return nil, "Futter nicht gefunden."
	end
	if food.Id ~= "normal" and (state.Data.FoodStock[food.Id] or 0) <= 0 then
		return nil, "Kein Futter dieser Sorte vorhanden."
	end
	state.ThrowSession = {
		FoodId = food.Id,
		StartTime = Workspace:GetServerTimeNow(),
		Duration = GameConfig.Throw.Duration,
	}
	return {
		StartTime = state.ThrowSession.StartTime,
		Duration = state.ThrowSession.Duration,
	}
end)

releaseThrow.OnServerEvent:Connect(function(player)
	local state = states[player]
	if not state or not state.ThrowSession then
		return
	end
	local session = state.ThrowSession
	state.ThrowSession = nil
	local elapsed = Workspace:GetServerTimeNow() - session.StartTime
	if elapsed > session.Duration + 2 then
		SendAction(player, false, "Wurf abgelaufen.")
		SendData(player, state)
		return
	end
	local food = GetFood(session.FoodId)
	if not food then
		return
	end
	if food.Id ~= "normal" then
		state.Data.FoodStock[food.Id] = math.max(0, (state.Data.FoodStock[food.Id] or 0) - 1)
	end
	local timing = GameLogic.GetTimingAtElapsed(elapsed, session.Duration)
	local distance = GameLogic.CalculateThrow(state.Data.Strength, food.Power, timing)
	local worldIndex = GameLogic.GetWorldForDistance(distance)
	state.Data.UnlockedWorld = math.max(state.Data.UnlockedWorld, worldIndex)
	ResetDailyIfNeeded(state.Data)
	state.Data.Daily.Throw = state.Data.Daily.Throw + 1
	local definition = SelectPigeon(worldIndex, food.Luck)
	local variant = GameLogic.GetVariant(math.random())
	local instance = CreatePigeonInstance(state, definition, variant)
	state.Data.Daily.Discover = state.Data.Daily.Discover + 1
	WorldBuilder.SetActiveWorld(worldIndex)
	AnimateThrow(state, food, worldIndex, definition, variant)
	throwResult:FireClient(player, {
		Distance = distance,
		Timing = timing,
		WorldIndex = worldIndex,
		WorldName = WorldCatalog.Get(worldIndex).Name,
		Pigeon = instance,
	})
	SendData(player, state)
	SendAction(player, true, "Taube entdeckt: " .. definition.Name)
	ScheduleSave(player, state)
end)

actionEvent.OnServerEvent:Connect(function(player, action, payload)
	local state = states[player]
	if not state then
		return
	end
	if state.Data._ReadOnly then
		SendAction(player, false, "Spieldaten konnten nicht geladen werden.")
		return
	end
	local handler = handlers[tostring(action)]
	if not handler then
		SendAction(player, false, "Unbekannte Aktion.")
		return
	end
	local callSuccess, actionSuccess, message = pcall(handler, state, payload or {})
	if not callSuccess then
		warn("Tauben-Simulator Aktion " .. tostring(action) .. ": " .. tostring(actionSuccess))
		SendAction(player, false, "Interner Fehler.")
		return
	end
	SendAction(player, actionSuccess, message)
	if actionSuccess then
		SendData(player, state)
		ScheduleSave(player, state)
	end
end)

WorldBuilder.BuildIsland()
WorldBuilder.BuildCorridor()

local function MoveToArea(character, area)
	task.spawn(function()
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if root and area.Parent then
			root:PivotTo(CFrame.new(WorldBuilder.GetOrigin(area) + Vector3.new(0, 3, 12)))
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(function()
		local area = WorldBuilder.BuildPlayerArea(player)
		local data, loaded = PlayerStore.Load(player)
		local state = {
			Data = data,
			Area = area,
			PigeonModels = {},
			SaveCounter = 0,
		}
		states[player] = state
		player.CharacterAdded:Connect(function(character)
			task.wait(1)
			if states[player] == state then
				MoveToArea(character, area)
			end
		end)
		if player.Character then
			MoveToArea(player.Character, area)
		end
		RebuildPigeons(state)
		SendData(player, state)
		if not loaded then
			SendAction(player, false, "Speicherdaten konnten nicht geladen werden; Aktionen sind gesperrt.")
		end
		local trainingPrompt = area:FindFirstChild("TrainingStation"):FindFirstChild("TrainingPrompt")
		local shopPrompt = area:FindFirstChild("FoodShop"):FindFirstChild("ShopPrompt")
		trainingPrompt.Triggered:Connect(function()
			local success, message = handlers.Train(state)
			SendAction(player, success, message)
			if success then
				SendData(player, state)
				ScheduleSave(player, state)
			end
		end)
		shopPrompt.Triggered:Connect(function()
			openPanel:FireClient(player, "Shop")
		end)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	local state = states[player]
	if state then
		PlayerStore.Save(player, state.Data)
		for _, model in pairs(state.PigeonModels) do
			if model.Parent then
				model:Destroy()
			end
		end
		local area = Workspace:FindFirstChild("PlayerArea_" .. tostring(player.UserId))
		if area then
			area:Destroy()
		end
		states[player] = nil
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		for player, state in pairs(states) do
			local data = state.Data
			ResetDailyIfNeeded(data)
			local earned = 0
			for _, instanceId in pairs(data.Equipped) do
				local instance = PlayerStore.GetInstance(data, instanceId)
				if instance then
					local coinsPerSecond = PlayerStore.GetCoinsPerSecond(instance)
					earned = earned + coinsPerSecond
					AddXp(instance, coinsPerSecond * 0.1)
				end
			end
			if earned > 0 then
				data.Coins = data.Coins + earned
				data.TotalEarned = data.TotalEarned + earned
			end
			SendData(player, state)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(30)
		for player, state in pairs(states) do
			PlayerStore.Save(player, state.Data)
		end
	end
end)

game:BindToClose(function()
	for player, state in pairs(states) do
		PlayerStore.Save(player, state.Data)
	end
end)
