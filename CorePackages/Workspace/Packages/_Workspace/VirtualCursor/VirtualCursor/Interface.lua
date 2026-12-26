local VirtualCursor = script:FindFirstAncestor("VirtualCursor")
local parent = VirtualCursor.Parent

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local VRService = game:GetService("VRService")
local RobloxGui = CoreGui.RobloxGui
local Properties = require(VirtualCursor.Properties)

local Interface = {}

local config = {
	Default = "rbxasset://textures/ui/VirtualCursor/cursorDefault.png",
	Hover = "rbxasset://textures/ui/VirtualCursor/cursorHover.png",
	Pressed = "rbxasset://textures/ui/VirtualCursor/cursorPressed.png",
	Arrow = "rbxasset://textures/ui/VirtualCursor/cursorArrow.png",
}

local virtualCursorGui
local imageLabel

local tween
local imageLabelTween

local tween2

local tween3
local completedConnection

local dict = {
	Default = 2,
	Activated = 1.7,
}

local function getCursorSize(key): UDim2 -- 4 equivalent calls inferred from this helper
	local product = dict[key] * Properties.CursorRadius
	return UDim2.fromOffset(product, product)
end

local function setCursorHighlight(cursorHighlight)
	if cursorHighlight then
		imageLabel.Image = "rbxasset://textures/ui/VirtualCursor/cursorHover.png"
	else
		imageLabel.Image = "rbxasset://textures/ui/VirtualCursor/cursorDefault.png"
	end
end

local function setCursorPosition(cursorPosition) -- 2 equivalent calls inferred from this helper
	imageLabel.Position = UDim2.fromOffset(cursorPosition.x, cursorPosition.y)
end

local function getOrCreateVirtualCursorContainer()
	if virtualCursorGui == nil then
		virtualCursorGui = Instance.new("ScreenGui")
		virtualCursorGui.Enabled = false
		virtualCursorGui.IgnoreGuiInset = true
		virtualCursorGui.DisplayOrder = math.huge
		virtualCursorGui.OnTopOfCoreBlur = true
		virtualCursorGui.Name = "VirtualCursorGui"

		imageLabel = Instance.new("ImageLabel")
		imageLabel.Active = false
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Size = getCursorSize("Default") -- inferred equivalent call
		imageLabel.Image = "rbxasset://textures/ui/VirtualCursor/cursorDefault.png"
		imageLabel.Visible = false
		imageLabel.BackgroundTransparency = 1
		imageLabel.Transparency = 1

		imageLabel.Parent = virtualCursorGui
		virtualCursorGui.Parent = CoreGui

		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
		tween = TweenService:Create(imageLabel, tweenInfo, { Size = getCursorSize("Activated") }) -- inferred equivalent call
		imageLabelTween = TweenService:Create(imageLabel, tweenInfo, { Size = getCursorSize("Default") }) -- inferred equivalent call
	end
	return virtualCursorGui
end

local function tweenCursorOpacity(p)
	if completedConnection then
		completedConnection:Disconnect()
		completedConnection = nil
	end

	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	tween3 = TweenService:Create(imageLabel, tweenInfo, { ImageTransparency = if p then 0 else 1 })
	completedConnection = tween3.Completed:Connect(function()
		imageLabel.Visible = p
		getOrCreateVirtualCursorContainer().Enabled = p
	end)

	tween3:Play()
end

local function tweenCursorPosition(vector)
	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	tween2 = TweenService:Create(imageLabel, tweenInfo, { Position = UDim2.fromOffset(vector.x, vector.y) })
	tween2:Play()
end

function Interface:GetCursorSize(p)
	return getCursorSize(p)
end

function Interface:PlayCursorTweenActivate()
	tween:Play()
end

function Interface:PlayCursorTweenDefault()
	imageLabelTween:Play()
end

function Interface:SetCursorHighlight(cursorHighlight)
	if cursorHighlight then
		imageLabel.Image = config.Hover
	else
		imageLabel.Image = config.Default
	end
end

function Interface:SetCursorPosition(cursorPosition)
	setCursorPosition(cursorPosition) -- inferred equivalent call
end

function Interface:TweenCursorPosition(vector)
	tweenCursorPosition(vector)
end

function Interface:TweenCursorOpacity(p)
	tweenCursorOpacity(p)
end

function Interface:SetArrow(from, to)
	if from == -1 and to == 0 then
		imageLabel.Rotation = 90
	elseif to == 0 then
		imageLabel.Rotation = 270
	end

	if from == 0 and to == 1 then
		imageLabel.Rotation = 0
	elseif from == 0 then
		imageLabel.Rotation = 180
	end

	imageLabel.Image = "rbxasset://textures/ui/VirtualCursor/cursorArrow.png"
end

function Interface:EnableUI(cursorPosition)
	local flag = not VRService.VREnabled

	getOrCreateVirtualCursorContainer().Enabled = flag
	imageLabel.Size = getCursorSize("Default") -- inferred equivalent call
	setCursorPosition(cursorPosition) -- inferred equivalent call
	imageLabel.Visible = flag

	Interface:TweenCursorOpacity(true)
end

function Interface:DisableUI()
	imageLabel.Image = config.Default

	Interface:TweenCursorOpacity(false)
end

return Interface