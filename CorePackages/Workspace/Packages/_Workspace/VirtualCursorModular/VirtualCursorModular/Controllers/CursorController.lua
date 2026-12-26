local VirtualCursorModular = script:FindFirstAncestor("VirtualCursorModular")
local parent = VirtualCursorModular.Parent

local TweenService = game:GetService("TweenService")

local VRService = game:GetService("VRService")
local CoreGui = game:GetService("CoreGui")
local Properties = require(VirtualCursorModular.Properties)

local CursorController = {}
CursorController.__index = CursorController

local _ = {
	Default = "rbxasset://textures/ui/VirtualCursor/cursorDefault.png",
	Hover = "rbxasset://textures/ui/VirtualCursor/cursorHover.png",
	Pressed = "rbxasset://textures/ui/VirtualCursor/cursorPressed.png",
	Arrow = "rbxasset://textures/ui/VirtualCursor/cursorArrow.png",
}

local byCursorSize = {
	Default = 2,
	Hover = 2,
	Pressed = 1.7,
	Arrow = 2,
}

function CursorController.new()
	local cursorContainer = Instance.new("ScreenGui")
	cursorContainer.Enabled = false
	cursorContainer.IgnoreGuiInset = true
	cursorContainer.DisplayOrder = math.huge
	cursorContainer.OnTopOfCoreBlur = true
	cursorContainer.Name = "CursorContainer"

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Active = false
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Size = UDim2.fromOffset(
		2 * Properties.CursorRadius,
		2 * Properties.CursorRadius
	)
	imageLabel.Image = "rbxasset://textures/ui/VirtualCursor/cursorDefault.png"
	imageLabel.Visible = false
	imageLabel.BackgroundTransparency = 1

	imageLabel.Parent = cursorContainer
	cursorContainer.Parent = CoreGui

	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local tween = TweenService:Create(imageLabel, tweenInfo, {
		Size = UDim2.fromOffset(
			1.7 * Properties.CursorRadius,
			1.7 * Properties.CursorRadius
		),
	})
	local imageLabelTween = TweenService:Create(imageLabel, tweenInfo, {
		Size = UDim2.fromOffset(
			2 * Properties.CursorRadius,
			2 * Properties.CursorRadius
		),
	})

	return setmetatable({
		_cursor = imageLabel,
		_cursorContainer = cursorContainer,
		_activeSelectionTweenIn = tween,
		_activeSelectionTweenOut = imageLabelTween,
		_activePreviewPositionTween = nil,
		_activeOpacityTweenCompletedConnection = nil,
		_enabled = false,
	}, CursorController)
end

function CursorController:Destroy()
	self._cursorContainer:Destroy()

	self._activeSelectionTweenIn:Destroy()
	self._activeSelectionTweenOut:Destroy()

	if self._activePreviewPositionTween then
		self._activePreviewPositionTween:Destroy()
	end

	local activeOpacityTweenCompletedConnection = self._activeOpacityTweenCompletedConnection
	if activeOpacityTweenCompletedConnection then
		activeOpacityTweenCompletedConnection:Disconnect()
		self._activeOpacityTweenCompletedConnection = nil
	end
end

function CursorController:SetCursorSize(cursorSize: string)
	local product = byCursorSize[cursorSize] * Properties.CursorRadius
	self._cursor.Size = UDim2.fromOffset(product, product)
end

function CursorController:PlayTweenActivate()
	self._activeSelectionTweenIn:Play()
end

function CursorController:PlayTweenDefault()
	self._activeSelectionTweenOut:Play()
end

function CursorController:SetHighlight(highlight: boolean)
	if highlight then
		self._cursor.Image = "rbxasset://textures/ui/VirtualCursor/cursorHover.png"
	else
		self._cursor.Image = "rbxasset://textures/ui/VirtualCursor/cursorDefault.png"
	end
end

function CursorController:SetPosition(position: Vector2)
	self._cursor.Position = UDim2.fromOffset(position.X, position.Y)
end

function CursorController:GetCursorScreenGuiOffset()
	return self._cursorContainer.AbsolutePosition
end

function CursorController:TweenPosition(vector: Vector2)
	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	self._activePreviewPositionTween = TweenService:Create(self._cursor, tweenInfo, {
		Position = UDim2.fromOffset(vector.X, vector.Y),
	})
	self._activePreviewPositionTween:Play()
end

function CursorController:TweenOpacity(flag: boolean)
	local activeOpacityTweenCompletedConnection = self._activeOpacityTweenCompletedConnection
	if activeOpacityTweenCompletedConnection then
		activeOpacityTweenCompletedConnection:Disconnect()
		self._activeOpacityTweenCompletedConnection = nil
	end

	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local tween = TweenService:Create(self._cursor, tweenInfo, { ImageTransparency = if flag then 0 else 1 })
	self._activeOpacityTweenCompletedConnection = tween.Completed:Connect(function()
		self._cursor.Visible = flag
		self._cursorContainer.Enabled = flag
	end)

	tween:Play()
end

function CursorController:SetArrow(from: number, to: number)
	if from == -1 and to == 0 then
		self._cursor.Rotation = 90
	elseif to == 0 then
		self._cursor.Rotation = 270
	end

	if from == 0 and to == 1 then
		self._cursor.Rotation = 0
	elseif from == 0 then
		self._cursor.Rotation = 180
	end

	self._cursor.Image = "rbxasset://textures/ui/VirtualCursor/cursorArrow.png"
end

function CursorController:GetEnabled()
	return self._enabled
end

function CursorController:Enable(position: Vector2)
	if VRService.VREnabled then
		return
	end

	local flag = not VRService.VREnabled
	self._cursorContainer.Enabled = flag
	self:SetCursorSize("Default")
	self:SetPosition(position)
	self._cursor.Visible = flag

	self:TweenOpacity(true)

	self._enabled = true
end

function CursorController:Disable()
	self:SetHighlight(false)

	self:TweenOpacity(false)

	self._enabled = false
end

return CursorController