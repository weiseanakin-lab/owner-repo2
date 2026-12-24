local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.GameConfig)
local GameLogic = require(Shared.GameLogic)
local PigeonCatalog = require(Shared.PigeonCatalog)
local WorldCatalog = require(Shared.WorldCatalog)
local ColorUtility = require(Shared.ColorUtility)

local remotes = ReplicatedStorage:WaitForChild("TaubenRemotes")
local dataUpdated = remotes:WaitForChild("DataUpdated")
local actionResult = remotes:WaitForChild("ActionResult")
local throwResult = remotes:WaitForChild("ThrowResult")
local openPanel = remotes:WaitForChild("OpenPanel")
local startThrow = remotes:WaitForChild("StartThrow")
local releaseThrow = remotes:WaitForChild("ReleaseThrow")
local actionEvent = remotes:WaitForChild("Action")

local currentData
local currentPanel = nil
local currentThrow = nil
local panels = {}
local labels = {}
local lists = {}

local OpenPanel
local HandleThrowButton
local PlayCharacterAnimation
local RebuildShop
local RebuildInventory
local UpdateDaily

local function FormatNumber(value)
	local number = math.floor(tonumber(value) or 0)
	local text = string.format("%.0f", number)
	local reversed = text:reverse()
	local grouped = reversed:gsub("(%d%d%d)", "%1.")
	grouped = grouped:reverse():gsub("^%.", "")
	return grouped
end

local function Create(className, parent, properties)
	local instance = Instance.new(className)
	for key, value in pairs(properties or {}) do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function StyleFrame(frame, transparency)
	Create("UICorner", frame, { CornerRadius = UDim.new(0, 14) })
	Create("UIStroke", frame, { Thickness = 1, Color = Color3.fromRGB(255, 255, 255), Transparency = 0.65 })
	frame.BackgroundColor3 = Color3.fromRGB(35, 38, 52)
	frame.BackgroundTransparency = transparency or 0.12
end

local function CreateLabel(parent, name, text, position, size, fontSize)
	return Create("TextLabel", parent, {
		Name = name,
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Font = Enum.Font.Gotham,
		Text = text,
		TextColor3 = Color3.fromRGB(245, 245, 250),
		TextSize = fontSize or 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	})
end

local function CreateButton(parent, name, text, position, size, callback)
	local button = Create("TextButton", parent, {
		Name = name,
		Text = text,
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.fromRGB(85, 110, 220),
		BackgroundTransparency = 0.1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 16,
		AutoButtonColor = true,
	})
	Create("UICorner", button, { CornerRadius = UDim.new(0, 9) })
	if callback then
		button.MouseButton1Click:Connect(callback)
	end
	return button
end

local function ClearChildren(instance)
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local screenGui = Create("ScreenGui", playerGui, {
	Name = "TaubenSimulatorGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
})

local topBar = Create("Frame", screenGui, {
	Name = "TopBar",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.new(1, -20, 0, 56),
})
StyleFrame(topBar)
labels.Coins = CreateLabel(topBar, "Coins", "Münzen: 0", UDim2.new(0, 14, 0, 0), UDim2.new(0.32, 0, 1, 0), 20)
labels.World = CreateLabel(topBar, "World", "Welt 1/100", UDim2.new(0.35, 0, 0, 0), UDim2.new(0.3, 0, 1, 0), 20)
labels.Crystals = CreateLabel(topBar, "Crystals", "Kristalle: 0", UDim2.new(0.68, 0, 0, 0), UDim2.new(0.3, 0, 1, 0), 20)

local messageLabel = CreateLabel(screenGui, "Message", "", UDim2.new(0.5, -250, 0, 74), UDim2.new(0, 500, 0, 40), 18)
messageLabel.TextXAlignment = Enum.TextXAlignment.Center
messageLabel.BackgroundColor3 = Color3.fromRGB(35, 38, 52)
messageLabel.BackgroundTransparency = 0.25
Create("UICorner", messageLabel, { CornerRadius = UDim.new(0, 10) })
messageLabel.Visible = false

local leftMenu = Create("Frame", screenGui, {
	Name = "LeftMenu",
	Position = UDim2.new(0, 10, 0, 80),
	Size = UDim2.new(0, 170, 0, 270),
})
StyleFrame(leftMenu)
CreateLabel(leftMenu, "Title", "Menü", UDim2.new(0, 12, 0, 8), UDim2.new(1, -24, 0, 30), 20)
CreateButton(leftMenu, "ShopButton", "Futter-Shop", UDim2.new(0, 12, 0, 48), UDim2.new(1, -24, 0, 38), function()
	OpenPanel("Shop")
end)
CreateButton(leftMenu, "InventoryButton", "Inventar", UDim2.new(0, 12, 0, 94), UDim2.new(1, -24, 0, 38), function()
	OpenPanel("Inventory")
end)
CreateButton(leftMenu, "DailyButton", "Tagesaufgaben", UDim2.new(0, 12, 0, 140), UDim2.new(1, -24, 0, 38), function()
	OpenPanel("Daily")
end)
CreateButton(leftMenu, "SettingsButton", "Einstellungen", UDim2.new(0, 12, 0, 186), UDim2.new(1, -24, 0, 38), function()
	OpenPanel("Settings")
end)

local rightMenu = Create("Frame", screenGui, {
	Name = "RightMenu",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 80),
	Size = UDim2.new(0, 250, 0, 300),
})
StyleFrame(rightMenu)
labels.Strength = CreateLabel(rightMenu, "Strength", "Stärke: 0", UDim2.new(0, 14, 0, 10), UDim2.new(1, -28, 0, 32), 20)
labels.Training = CreateLabel(rightMenu, "Training", "Trainingslevel: 0/50", UDim2.new(0, 14, 0, 48), UDim2.new(1, -28, 0, 30), 17)
labels.TrainingReward = CreateLabel(rightMenu, "TrainingReward", "+1 pro Training", UDim2.new(0, 14, 0, 80), UDim2.new(1, -28, 0, 30), 17)
labels.TrainingPrice = CreateLabel(rightMenu, "TrainingPrice", "Nächstes Upgrade: 120", UDim2.new(0, 14, 0, 112), UDim2.new(1, -28, 0, 42), 16)
labels.TrainButton = CreateButton(rightMenu, "TrainButton", "Trainieren", UDim2.new(0, 14, 0, 164), UDim2.new(0.45, -18, 0, 42), function()
	PlayCharacterAnimation("Train")
	actionEvent:FireServer("Train", {})
end)
labels.UpgradeButton = CreateButton(rightMenu, "UpgradeButton", "Upgrade", UDim2.new(0.55, 4, 0, 164), UDim2.new(0.45, -18, 0, 42), function()
	actionEvent:FireServer("BuyTraining", {})
end)
labels.EquipBestButton = CreateButton(rightMenu, "EquipBestButton", "Rüste die besten Tauben aus", UDim2.new(0, 14, 0, 220), UDim2.new(1, -28, 0, 48), function()
	actionEvent:FireServer("EquipBest", {})
end)

local bottomBar = Create("Frame", screenGui, {
	Name = "BottomBar",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -10),
	Size = UDim2.new(0, 460, 0, 100),
})
StyleFrame(bottomBar)
labels.Food = CreateLabel(bottomBar, "Food", "Futter: Normale Körner", UDim2.new(0, 14, 0, 8), UDim2.new(1, -28, 0, 34), 17)
labels.ThrowButton = CreateButton(bottomBar, "ThrowButton", "Futter werfen", UDim2.new(0, 14, 0, 48), UDim2.new(1, -28, 0, 42), function()
	HandleThrowButton()
end)

local throwFrame = Create("Frame", screenGui, {
	Name = "ThrowMinigame",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 520, 0, 150),
	Visible = false,
})
StyleFrame(throwFrame, 0.05)
CreateLabel(throwFrame, "Title", "Timing: 0–20 % Bonus", UDim2.new(0, 20, 0, 12), UDim2.new(1, -40, 0, 34), 22).TextXAlignment = Enum.TextXAlignment.Center
local indicatorBackground = Create("Frame", throwFrame, {
	Name = "IndicatorBackground",
	Position = UDim2.new(0, 30, 0, 70),
	Size = UDim2.new(1, -60, 0, 28),
	BackgroundColor3 = Color3.fromRGB(20, 20, 28),
})
Create("UICorner", indicatorBackground, { CornerRadius = UDim.new(0, 8) })
labels.TimingMarker = Create("Frame", indicatorBackground, {
	Name = "TimingMarker",
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0, 8, 1, 0),
	BackgroundColor3 = Color3.fromRGB(255, 210, 60),
})
Create("UICorner", labels.TimingMarker, { CornerRadius = UDim.new(0, 4) })
CreateLabel(throwFrame, "Hint", "Im richtigen Moment erneut tippen", UDim2.new(0, 20, 0, 108), UDim2.new(1, -40, 0, 28), 16).TextXAlignment = Enum.TextXAlignment.Center

local function CreatePanel(name, title)
	local frame = Create("Frame", screenGui, {
		Name = name .. "Panel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 650, 0, 520),
		Visible = false,
	})
	StyleFrame(frame, 0.03)
	CreateLabel(frame, "Title", title, UDim2.new(0, 18, 0, 12), UDim2.new(1, -80, 0, 40), 24)
	CreateButton(frame, "CloseButton", "X", UDim2.new(1, -54, 0, 12), UDim2.new(0, 40, 0, 36), function()
		OpenPanel(nil)
	end)
	panels[name] = frame
	return frame
end

local shopPanel = CreatePanel("Shop", "Futter-Shop")
lists.Shop = Create("ScrollingFrame", shopPanel, {
	Name = "List",
	Position = UDim2.new(0, 14, 0, 64),
	Size = UDim2.new(1, -28, 1, -78),
	BackgroundTransparency = 1,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 6,
})

local inventoryPanel = CreatePanel("Inventory", "Tauben-Inventar")
CreateButton(inventoryPanel, "EquipBest", "Beste Tauben ausrüsten", UDim2.new(0, 14, 0, 58), UDim2.new(0.45, -10, 0, 36), function()
	actionEvent:FireServer("EquipBest", {})
end)
lists.Inventory = Create("ScrollingFrame", inventoryPanel, {
	Name = "List",
	Position = UDim2.new(0, 14, 0, 104),
	Size = UDim2.new(1, -28, 1, -118),
	BackgroundTransparency = 1,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 6,
})

local dailyPanel = CreatePanel("Daily", "Tagesaufgaben")
labels.DailyTrain = CreateLabel(dailyPanel, "DailyTrain", "", UDim2.new(0, 20, 0, 80), UDim2.new(1, -40, 0, 36), 19)
labels.DailyThrow = CreateLabel(dailyPanel, "DailyThrow", "", UDim2.new(0, 20, 0, 122), UDim2.new(1, -40, 0, 36), 19)
labels.DailyDiscover = CreateLabel(dailyPanel, "DailyDiscover", "", UDim2.new(0, 20, 0, 164), UDim2.new(1, -40, 0, 36), 19)
labels.DailyReward = CreateLabel(dailyPanel, "DailyReward", "Belohnung: 1.500 Münzen und 1 Kristall", UDim2.new(0, 20, 0, 214), UDim2.new(1, -40, 0, 36), 18)
labels.ClaimDaily = CreateButton(dailyPanel, "ClaimDaily", "Belohnung abholen", UDim2.new(0, 20, 0, 270), UDim2.new(1, -40, 0, 44), function()
	actionEvent:FireServer("ClaimDaily", {})
end)

local settingsPanel = CreatePanel("Settings", "Einstellungen")
CreateLabel(settingsPanel, "QualityTitle", "Grafikqualität", UDim2.new(0, 20, 0, 80), UDim2.new(1, -40, 0, 34), 20)
local qualities = { "Niedrig", "Mittel", "Hoch", "Ultra" }
for index, quality in ipairs(qualities) do
	CreateButton(settingsPanel, "Quality_" .. quality, quality, UDim2.new(0, 20 + (index - 1) * 150, 0, 126), UDim2.new(0, 140, 0, 42), function()
		actionEvent:FireServer("SetQuality", { Quality = quality })
	end)
end
CreateLabel(settingsPanel, "QualityHint", "Niedrig reduziert Effekte und Animationen. Höhere Stufen zeigen mehr Details.", UDim2.new(0, 20, 0, 190), UDim2.new(1, -40, 0, 60), 17)

local discoveryPanel = CreatePanel("Discovery", "Neue Taube entdeckt")
labels.DiscoveryName = CreateLabel(discoveryPanel, "DiscoveryName", "", UDim2.new(0, 20, 0, 80), UDim2.new(1, -40, 0, 40), 24)
labels.DiscoveryDetails = CreateLabel(discoveryPanel, "DiscoveryDetails", "", UDim2.new(0, 20, 0, 128), UDim2.new(1, -40, 0, 150), 18)
CreateButton(discoveryPanel, "ConfirmDiscovery", "Taube einsammeln", UDim2.new(0, 20, 0, 300), UDim2.new(1, -40, 0, 46), function()
	OpenPanel(nil)
end)

local confirmationPanel = CreatePanel("Confirmation", "Aktion bestätigen")
labels.ConfirmationText = CreateLabel(confirmationPanel, "ConfirmationText", "", UDim2.new(0, 20, 0, 80), UDim2.new(1, -40, 0, 130), 19)
local confirmationCallback
CreateButton(confirmationPanel, "Confirm", "Bestätigen", UDim2.new(0, 20, 0, 230), UDim2.new(0.45, -10, 0, 44), function()
	local callback = confirmationCallback
	confirmationCallback = nil
	OpenPanel(nil)
	if callback then
		callback()
	end
end)
CreateButton(confirmationPanel, "Cancel", "Abbrechen", UDim2.new(0.55, 10, 0, 230), UDim2.new(0.45, -10, 0, 44), function()
	confirmationCallback = nil
	OpenPanel(nil)
end)

OpenPanel = function(name)
	for panelName, panel in pairs(panels) do
		panel.Visible = panelName == name
	end
	currentPanel = name
	if name == "Shop" then
		RebuildShop()
	elseif name == "Inventory" then
		RebuildInventory()
	elseif name == "Daily" then
		UpdateDaily()
	end
end

local function GetFood(foodId)
	for _, food in ipairs(GameConfig.Food) do
		if food.Id == foodId then
			return food
		end
	end
	return nil
end

local function GetEquippedCoop(instanceId)
	if not currentData then
		return nil
	end
	for coop = 1, GameConfig.CoopCount do
		if currentData.Equipped[tostring(coop)] == instanceId then
			return coop
		end
	end
	return nil
end

RebuildShop = function()
	if not currentData or not lists.Shop then
		return
	end
	ClearChildren(lists.Shop)
	local y = 0
	for _, food in ipairs(GameConfig.Food) do
		local row = Create("Frame", lists.Shop, {
			BackgroundColor3 = Color3.fromRGB(48, 52, 70),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, y),
			Size = UDim2.new(1, -8, 0, 72),
		})
		Create("UICorner", row, { CornerRadius = UDim.new(0, 8) })
		local locked = currentData.UnlockedWorld < food.UnlockWorld
		local stock = food.Id == "normal" and "∞" or tostring(currentData.FoodStock[food.Id] or 0)
		local price = food.Id == "normal" and "Kostenlos" or FormatNumber(GameLogic.GetFoodPrice(food))
		CreateLabel(row, "Name", food.Name, UDim2.new(0, 10, 0, 6), UDim2.new(0.42, 0, 0, 26), 17)
		CreateLabel(row, "Details", "Welt " .. tostring(food.UnlockWorld) .. " • Vorrat: " .. stock .. " • Preis: " .. price, UDim2.new(0, 10, 0, 36), UDim2.new(0.55, 0, 0, 26), 14)
		local buyButton = CreateButton(row, "Buy", locked and ("Welt " .. tostring(food.UnlockWorld)) or "Kaufen", UDim2.new(0.58, 0, 0, 16), UDim2.new(0.19, 0, 0, 40), function()
			actionEvent:FireServer("BuyFood", { FoodId = food.Id })
		end)
		buyButton.Active = not locked and food.Id ~= "normal"
		local selectButton = CreateButton(row, "Select", currentData.CurrentFood == food.Id and "Gewählt" or "Wählen", UDim2.new(0.79, 0, 0, 16), UDim2.new(0.19, 0, 0, 40), function()
			actionEvent:FireServer("SelectFood", { FoodId = food.Id })
		end)
		selectButton.Active = not locked and (food.Id == "normal" or (currentData.FoodStock[food.Id] or 0) > 0)
		y = y + 78
	end
	lists.Shop.CanvasSize = UDim2.new(0, 0, 0, y)
end

local function AskConfirmation(text, callback)
	labels.ConfirmationText.Text = text
	confirmationCallback = callback
	OpenPanel("Confirmation")
end

RebuildInventory = function()
	if not currentData or not lists.Inventory then
		return
	end
	ClearChildren(lists.Inventory)
	local y = 0
	for _, instance in ipairs(currentData.Inventory) do
		local definition = PigeonCatalog.Get(instance.DefId)
		if definition then
			local coinsPerSecond = GameLogic.GetPigeonCoinsPerSecond(definition, instance)
			local equippedCoop = GetEquippedCoop(instance.Id)
			local duplicate
			for _, candidate in ipairs(currentData.Inventory) do
				if candidate.Id ~= instance.Id and candidate.DefId == instance.DefId and candidate.Variant == instance.Variant then
					duplicate = candidate
					break
				end
			end
			local row = Create("Frame", lists.Inventory, {
				BackgroundColor3 = Color3.fromRGB(48, 52, 70),
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, y),
				Size = UDim2.new(1, -8, 0, 112),
			})
			Create("UICorner", row, { CornerRadius = UDim.new(0, 8) })
			CreateLabel(row, "Name", definition.Name, UDim2.new(0, 10, 0, 6), UDim2.new(0.55, 0, 0, 26), 17)
			CreateLabel(row, "Details", instance.Variant .. " • " .. definition.Rarity .. " • Level " .. tostring(instance.Level) .. " • Entwicklung " .. tostring(instance.Evolution), UDim2.new(0, 10, 0, 34), UDim2.new(0.7, 0, 0, 24), 14)
			CreateLabel(row, "Income", FormatNumber(coinsPerSecond) .. " Münzen/s" .. (equippedCoop and (" • Gehege " .. tostring(equippedCoop)) or ""), UDim2.new(0, 10, 0, 60), UDim2.new(0.6, 0, 0, 24), 14)
			for coop = 1, GameConfig.CoopCount do
				CreateButton(row, "Coop_" .. tostring(coop), tostring(coop), UDim2.new(0, 10 + (coop - 1) * 44, 0, 88), UDim2.new(0, 38, 0, 20), function()
					actionEvent:FireServer("Equip", { PigeonId = instance.Id, Coop = coop })
				end)
			end
			CreateButton(row, "Sell", "Verkaufen", UDim2.new(0, 200, 0, 84), UDim2.new(0, 90, 0, 24), function()
				local price = GameLogic.GetSalePrice(coinsPerSecond)
				AskConfirmation(definition.Name .. " für " .. FormatNumber(price) .. " Münzen verkaufen?", function()
					actionEvent:FireServer("Sell", { PigeonId = instance.Id, Confirmed = true })
				end)
			end)
			local fuseButton = CreateButton(row, "Fuse", "Fusion", UDim2.new(0, 300, 0, 84), UDim2.new(0, 80, 0, 24), function()
				AskConfirmation(instance.Id .. " + " .. tostring(duplicate and duplicate.Id) .. " fusionieren? " .. instance.Id .. " erhält Level +1.", function()
					actionEvent:FireServer("Fuse", { PigeonId = instance.Id, Confirmed = true })
				end)
			end)
			fuseButton.Active = duplicate ~= nil
			CreateButton(row, "Evolve", "Entwickeln", UDim2.new(0, 390, 0, 84), UDim2.new(0, 100, 0, 24), function()
				local cost = GameLogic.GetEvolutionCost(instance.Evolution)
				local costText = cost and (FormatNumber(cost.Coins) .. " Münzen + " .. tostring(cost.Crystals) .. " Kristalle") or "Maximale Entwicklung"
				AskConfirmation(definition.Name .. " entwickeln? Kosten: " .. costText, function()
					actionEvent:FireServer("Evolve", { PigeonId = instance.Id, Confirmed = true })
				end)
			end)
			if equippedCoop then
				CreateButton(row, "Unequip", "Entfernen", UDim2.new(0, 505, 0, 84), UDim2.new(0, 90, 0, 24), function()
					actionEvent:FireServer("Unequip", { Coop = equippedCoop })
				end)
			end
			y = y + 118
		end
	end
	if #currentData.Inventory == 0 then
		CreateLabel(lists.Inventory, "Empty", "Noch keine Tauben. Wirf Futter in den Korridor!", UDim2.new(0, 10, 0, 10), UDim2.new(1, -20, 0, 50), 18)
	end
	lists.Inventory.CanvasSize = UDim2.new(0, 0, 0, y)
end

UpdateDaily = function()
	if not currentData then
		return
	end
	labels.DailyTrain.Text = "Training: " .. tostring(currentData.Daily.Train) .. "/" .. tostring(GameConfig.Daily.TrainGoal)
	labels.DailyThrow.Text = "Futter werfen: " .. tostring(currentData.Daily.Throw) .. "/" .. tostring(GameConfig.Daily.ThrowGoal)
	labels.DailyDiscover.Text = "Tauben entdecken: " .. tostring(currentData.Daily.Discover) .. "/" .. tostring(GameConfig.Daily.DiscoverGoal)
	labels.ClaimDaily.Text = currentData.Daily.Claimed and "Bereits abgeholt" or (currentData.DailyComplete and "Belohnung abholen" or "Noch nicht vollständig")
	labels.ClaimDaily.Active = not currentData.Daily.Claimed and currentData.DailyComplete
end

local function UpdateMain()
	if not currentData then
		return
	end
	labels.Coins.Text = "Münzen: " .. FormatNumber(currentData.Coins)
	labels.World.Text = "Welt " .. tostring(currentData.UnlockedWorld) .. "/100"
	labels.Crystals.Text = "Kristalle: " .. tostring(currentData.Crystals)
	labels.Strength.Text = "Stärke: " .. FormatNumber(currentData.Strength)
	labels.Training.Text = "Trainingslevel: " .. tostring(currentData.TrainingLevel) .. "/50"
	labels.TrainingReward.Text = "+" .. FormatNumber(currentData.TrainingReward) .. " pro Training"
	labels.TrainingPrice.Text = currentData.TrainingPrice == "MAX LEVEL" and "MAX LEVEL" or ("Nächstes Upgrade: " .. FormatNumber(currentData.TrainingPrice))
	labels.UpgradeButton.Text = currentData.TrainingPrice == "MAX LEVEL" and "MAX LEVEL" or "Upgrade kaufen"
	labels.UpgradeButton.Active = currentData.TrainingPrice ~= "MAX LEVEL"
	local food = GetFood(currentData.CurrentFood)
	local stock = food and (food.Id == "normal" and "∞" or tostring(currentData.FoodStock[food.Id] or 0)) or "?"
	labels.Food.Text = "Futter: " .. (food and food.Name or "?") .. " • Vorrat: " .. stock
	UpdateDaily()
	if currentPanel == "Shop" then
		RebuildShop()
	elseif currentPanel == "Inventory" then
		RebuildInventory()
	end
end

HandleThrowButton = function()
	if currentThrow then
		releaseThrow:FireServer()
		currentThrow = nil
		throwFrame.Visible = false
		labels.ThrowButton.Text = "Futter werfen"
		return
	end
	PlayCharacterAnimation("Throw")
	local success, result, message = pcall(startThrow.InvokeServer, startThrow)
	if not success then
		return
	end
	if type(result) ~= "table" then
		messageLabel.Text = tostring(message or "Wurf nicht möglich")
		messageLabel.Visible = true
		return
	end
	currentThrow = result
	throwFrame.Visible = true
	labels.ThrowButton.Text = "JETZT WURFEN"
	local session = currentThrow
	task.spawn(function()
		while currentThrow == session do
			local elapsed = workspace:GetServerTimeNow() - session.StartTime
			local timing = GameLogic.GetTimingAtElapsed(elapsed, session.Duration)
			labels.TimingMarker.Position = UDim2.new(timing / GameConfig.Throw.MaxTiming, 0, 0, 0)
			if elapsed >= session.Duration then
				releaseThrow:FireServer()
				currentThrow = nil
				throwFrame.Visible = false
				labels.ThrowButton.Text = "Futter werfen"
				break
			end
			task.wait(1 / 60)
		end
	end)
end

PlayCharacterAnimation = function(kind)
	if currentData and currentData.Settings.Quality == "Niedrig" then
		return
	end
	local character = player.Character
	if not character then
		return
	end
	local leftArm = character:FindFirstChild("LeftArm")
	local rightArm = character:FindFirstChild("RightArm")
	if not leftArm or not rightArm then
		return
	end
	local leftOriginal = leftArm.CFrame
	local rightOriginal = rightArm.CFrame
	local angle = kind == "Train" and math.rad(-70) or math.rad(55)
	local leftTween = TweenService:Create(leftArm, TweenInfo.new(0.25), { CFrame = leftOriginal * CFrame.Angles(angle, 0, 0) })
	local rightTween = TweenService:Create(rightArm, TweenInfo.new(0.25), { CFrame = rightOriginal * CFrame.Angles(angle, 0, 0) })
	leftTween:Play()
	rightTween:Play()
	task.delay(0.35, function()
		if leftArm.Parent then
			leftArm.CFrame = leftOriginal
		end
		if rightArm.Parent then
			rightArm.CFrame = rightOriginal
		end
	end)
end

dataUpdated.OnClientEvent:Connect(function(data)
	currentData = data
	UpdateMain()
end)

actionResult.OnClientEvent:Connect(function(success, message)
	messageLabel.Text = tostring(message)
	messageLabel.TextColor3 = success and Color3.fromRGB(130, 240, 150) or Color3.fromRGB(255, 130, 130)
	messageLabel.Visible = true
	task.delay(3, function()
		if messageLabel.Text == tostring(message) then
			messageLabel.Visible = false
		end
	end)
end)

throwResult.OnClientEvent:Connect(function(result)
	local definition = PigeonCatalog.Get(result.Pigeon.DefId)
	if not definition then
		return
	end
	local coinsPerSecond = GameLogic.GetPigeonCoinsPerSecond(definition, result.Pigeon)
	labels.DiscoveryName.Text = definition.Name
	labels.DiscoveryDetails.Text = result.WorldName .. "\n" .. definition.Rarity .. " • " .. result.Pigeon.Variant .. "\n" .. FormatNumber(coinsPerSecond) .. " Münzen/Sekunde\nWurfweite: " .. FormatNumber(result.Distance) .. " • Bonus: " .. string.format("%.1f", result.Timing) .. " %"
	OpenPanel("Discovery")
end)

openPanel.OnClientEvent:Connect(function(name)
	OpenPanel(name)
end)
