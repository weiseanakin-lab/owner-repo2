local TweenService = game:GetService("TweenService")

local Shared = script.Parent.Parent.Parent.ReplicatedStorage.Shared
local ColorUtility = require(Shared.ColorUtility)
local GameConfig = require(Shared.GameConfig)

local PigeonModelFactory = {}

local function CreatePart(parent, name, shape, size, position, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

function PigeonModelFactory.Create(definition, variantName)
	local model = Instance.new("Model")
	model.Name = definition.Name
	local scale = definition.Scale or 1
	local bodyColor = ColorUtility.HSVToRGB(definition.Hue, 0.45, 0.8)
	local accentColor = ColorUtility.HSVToRGB(definition.AccentHue, 0.65, 0.9)
	if variantName == "Gold" then
		bodyColor = Color3.fromRGB(255, 205, 60)
		accentColor = Color3.fromRGB(255, 240, 160)
	elseif variantName == "Rainbow" then
		bodyColor = Color3.fromRGB(190, 120, 255)
		accentColor = Color3.fromRGB(80, 230, 230)
	elseif variantName == "Shadow" then
		bodyColor = Color3.fromRGB(55, 55, 75)
		accentColor = Color3.fromRGB(140, 90, 220)
	end
	for _, rarity in ipairs(GameConfig.Rarities) do
		if rarity.Name == definition.Rarity then
			accentColor = ColorUtility.FromTable(rarity.Color)
			break
		end
	end

	local body = CreatePart(model, "Body", Enum.PartType.Ball, Vector3.new(2, 1.4, 1.4) * scale, Vector3.zero, bodyColor)
	model.PrimaryPart = body
	CreatePart(model, "Head", Enum.PartType.Ball, Vector3.new(1, 1, 1) * scale, Vector3.new(0, 0.8, 0.8) * scale, bodyColor)
	CreatePart(model, "Beak", Enum.PartType.Block, Vector3.new(0.4, 0.3, 0.6) * scale, Vector3.new(0, 0.7, 1.5) * scale, Color3.fromRGB(255, 160, 50))
	CreatePart(model, "LeftWing", Enum.PartType.Block, Vector3.new(0.3, 0.8, 1.2) * scale, Vector3.new(-1, 0.1, 0) * scale, accentColor)
	CreatePart(model, "RightWing", Enum.PartType.Block, Vector3.new(0.3, 0.8, 1.2) * scale, Vector3.new(1, 0.1, 0) * scale, accentColor)
	CreatePart(model, "Tail", Enum.PartType.Block, Vector3.new(0.8, 0.3, 0.8) * scale, Vector3.new(0, 0.2, -1) * scale, accentColor)
	CreatePart(model, "LeftEye", Enum.PartType.Ball, Vector3.new(0.16, 0.16, 0.16) * scale, Vector3.new(-0.3, 1, 1.25) * scale, Color3.fromRGB(20, 20, 20))
	CreatePart(model, "RightEye", Enum.PartType.Ball, Vector3.new(0.16, 0.16, 0.16) * scale, Vector3.new(0.3, 1, 1.25) * scale, Color3.fromRGB(20, 20, 20))
	if definition.Pattern == 0 or definition.Pattern == 2 then
		CreatePart(model, "ChestPattern", Enum.PartType.Ball, Vector3.new(0.8, 0.5, 0.2) * scale, Vector3.new(0, 0.1, 0.75) * scale, accentColor)
	elseif definition.Pattern == 1 then
		CreatePart(model, "HeadPattern", Enum.PartType.Ball, Vector3.new(0.6, 0.3, 0.6) * scale, Vector3.new(0, 1.25, 0.8) * scale, accentColor)
	else
		CreatePart(model, "WingPattern", Enum.PartType.Block, Vector3.new(1.8, 0.15, 0.5) * scale, Vector3.new(0, 0.45, 0) * scale, accentColor)
	end

	local label = Instance.new("BillboardGui")
	label.Name = "NameLabel"
	label.Size = UDim2.fromOffset(180, 50)
	label.StudsOffset = Vector3.new(0, 2.5, 0)
	label.AlwaysOnTop = false
	label.Adornee = body
	label.Parent = model
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.TextColor3 = Color3.fromRGB(255, 255, 255)
	text.TextStrokeTransparency = 0.5
	text.Text = definition.Name .. " • " .. definition.Rarity
	text.Parent = label
	return model
end

function PigeonModelFactory.Place(model, center)
	model.Parent = workspace
	model:PivotTo(CFrame.new(center + Vector3.new(0, 1, 0)))
end

function PigeonModelFactory.Animate(model, center)
	task.spawn(function()
		while model.Parent do
			local start = model:GetPrimaryPartCFrame()
			local target = CFrame.new(center + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2)))
			for step = 1, 16 do
				if not model.Parent then
					return
				end
				model:PivotTo(start:Lerp(target, step / 16))
				task.wait(0.06)
			end
			task.wait(math.random(1, 3))
		end
	end)
end

function PigeonModelFactory.Flap(model)
	local leftWing = model:FindFirstChild("LeftWing")
	local rightWing = model:FindFirstChild("RightWing")
	if not leftWing or not rightWing then
		return
	end
	local leftOriginal = leftWing.CFrame
	local rightOriginal = rightWing.CFrame
	local leftGoal = { CFrame = leftOriginal * CFrame.Angles(0, 0, math.rad(35)) }
	local rightGoal = { CFrame = rightOriginal * CFrame.Angles(0, 0, math.rad(-35)) }
	local leftTween = TweenService:Create(leftWing, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), leftGoal)
	local rightTween = TweenService:Create(rightWing, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), rightGoal)
	leftTween:Play()
	rightTween:Play()
	task.delay(0.2, function()
		if leftWing.Parent then
			leftWing.CFrame = leftOriginal
		end
		if rightWing.Parent then
			rightWing.CFrame = rightOriginal
		end
	end)
end

return PigeonModelFactory
