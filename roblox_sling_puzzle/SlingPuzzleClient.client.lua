local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("SlingPuzzleRemotes")
local launchRemote = remotes:WaitForChild("Launch")
local resetRemote = remotes:WaitForChild("Reset")
local stateRemote = remotes:WaitForChild("State")
local requestStateRemote = remotes:WaitForChild("RequestState")
local scene = Workspace:WaitForChild("SlingPuzzleScene")
local anchor = scene:WaitForChild("SlingAnchor")

local camera = Workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.lookAt(Vector3.new(0, 24, -48), Vector3.new(0, 8, 28))

local gui = Instance.new("ScreenGui")
gui.Name = "SlingPuzzleUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "InfoPanel"
panel.Position = UDim2.fromOffset(18, 54)
panel.Size = UDim2.fromOffset(330, 116)
panel.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 34)
title.Position = UDim2.fromOffset(12, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "弹弓训练场"
title.TextColor3 = Color3.fromRGB(255, 215, 125)
title.TextSize = 22
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Position = UDim2.fromOffset(12, 45)
status.Size = UDim2.new(1, -24, 0, 25)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = "准备中..."
status.TextColor3 = Color3.fromRGB(245, 245, 245)
status.TextSize = 16
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local instructions = Instance.new("TextLabel")
instructions.Position = UDim2.fromOffset(12, 74)
instructions.Size = UDim2.new(1, -24, 0, 30)
instructions.BackgroundTransparency = 1
instructions.Font = Enum.Font.Gotham
instructions.Text = "按住弹弓附近拖动瞄准，松开发射"
instructions.TextColor3 = Color3.fromRGB(210, 216, 226)
instructions.TextSize = 13
instructions.TextXAlignment = Enum.TextXAlignment.Left
instructions.Parent = panel

local resetButton = Instance.new("TextButton")
resetButton.Name = "ResetButton"
resetButton.AnchorPoint = Vector2.new(1, 1)
resetButton.Position = UDim2.new(1, -24, 1, -24)
resetButton.Size = UDim2.fromOffset(150, 44)
resetButton.BackgroundColor3 = Color3.fromRGB(72, 132, 112)
resetButton.BorderSizePixel = 0
resetButton.Font = Enum.Font.GothamBold
resetButton.Text = "重新开始"
resetButton.TextColor3 = Color3.new(1, 1, 1)
resetButton.TextSize = 17
resetButton.Parent = gui

local aimLine = Instance.new("Frame")
aimLine.Name = "AimLine"
aimLine.AnchorPoint = Vector2.new(0, 0.5)
aimLine.Size = UDim2.fromOffset(0, 6)
aimLine.BackgroundColor3 = Color3.fromRGB(255, 224, 138)
aimLine.BorderSizePixel = 0
aimLine.Visible = false
aimLine.Parent = gui

local dragging = false
local dragPosition = Vector2.zero

local function getAnchorScreenPosition()
	camera = Workspace.CurrentCamera
	local screenPosition, visible = camera:WorldToScreenPoint(anchor.Position)
	if not visible then
		return nil
	end
	return Vector2.new(screenPosition.X, screenPosition.Y)
end

local function getInputScreenPosition(input)
	local inset = GuiService:GetGuiInset()
	return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
end

local function updateAimLine()
	if not dragging then
		return
	end

	local anchorPosition = getAnchorScreenPosition()
	if not anchorPosition then
		aimLine.Visible = false
		return
	end

	local delta = dragPosition - anchorPosition
	aimLine.Position = UDim2.fromOffset(anchorPosition.X, anchorPosition.Y)
	aimLine.Size = UDim2.fromOffset(delta.Magnitude, 6)
	aimLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	aimLine.Visible = true
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end

	local anchorPosition = getAnchorScreenPosition()
	if not anchorPosition then
		return
	end

	local pointerPosition = getInputScreenPosition(input)
	if (pointerPosition - anchorPosition).Magnitude > 150 then
		return
	end

	dragging = true
	dragPosition = pointerPosition
	updateAimLine()
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement then
		dragPosition = getInputScreenPosition(input)
		updateAimLine()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if not dragging or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end

	dragPosition = getInputScreenPosition(input)
	local anchorPosition = getAnchorScreenPosition()
	dragging = false
	aimLine.Visible = false

	if not anchorPosition then
		return
	end

	local pull = anchorPosition - dragPosition
	local power = math.clamp(pull.Magnitude, 0, 180)
	if power < 12 then
		return
	end

	local aimDirection = Vector3.new(pull.X, -pull.Y, 130).Unit
	launchRemote:FireServer(aimDirection, power)
end)

RunService.RenderStepped:Connect(updateAimLine)

resetButton.Activated:Connect(function()
	resetRemote:FireServer()
end)

stateRemote.OnClientEvent:Connect(function(score, shots, maxShots, targetsLeft)
	status.Text = string.format(
		"分数：%d    发射：%d/%d    目标：%d",
		score,
		shots,
		maxShots,
		targetsLeft
	)
end)

requestStateRemote:FireServer()
