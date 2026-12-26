local parent = script.Parent
local parent2 = parent.Parent

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local GamepadService = game:GetService("GamepadService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local SharedFlags = require(parent2.SharedFlags)
local FFlagVirtualCursorForTVRemoteKeycodes = SharedFlags.FFlagVirtualCursorForTVRemoteKeycodes

local Properties = require(parent.Properties)
local Interface = require(parent.Interface)
local getDirectionalMoveVector = require(parent.getDirectionalMoveVector)

local Input = {}

local thumbstickVector = Vector2.new()
local vector2 = Vector2.new()
local flag = false
local flag2 = false
local SelectedObject
local _now = os.clock()
local selectedObjectChangedConnection
local gamepadThumbstick1ChangedConnection
local selectionRect2DChangedConnection
local flag3 = false
local byKeyCode = {}

local function processThumbstickInput(data): Vector2
	local x, v = 0, 0
	if data.Magnitude >= Properties.ThumbstickDeadzone then
		local angle = math.atan2(data.y, data.x)
		local v2 = math.abs(math.cos(angle) * Properties.ThumbstickDeadzone)
		local v3 = math.abs(math.sin(angle) * Properties.ThumbstickDeadzone)

		x = math.max(math.abs(data.x) - v2, 0) / (1 - v2) * math.sign(data.x)
		v = math.max(math.abs(data.y) - v3, 0) / (1 - v3) * math.sign(data.y)
	end
	return Vector2.new(x, -v)
end

local function onThumbstick2Input(_, cancel, p) -- 1 equivalent call inferred from this helper
	if cancel == Enum.UserInputState.Change then
		vector2 = Vector2.new(p.Position.x, p.Position.y * -1)
		return Enum.ContextActionResult.Sink
	end

	vector2 = Vector2.new()
	return Enum.ContextActionResult.Pass
end

local function getRectCenter(selectionRect2D: Rect) -- 4 equivalent calls inferred from this helper
	return (selectionRect2D.Min + selectionRect2D.Max) / 2
end

local function processPreviewEnabled(flag: boolean) -- 1 equivalent call inferred from this helper
	if flag and not flag2 then
		if SelectedObject then
			Interface:EnableUI(getRectCenter(SelectedObject.SelectionRect2D)) -- inferred equivalent call
		else
			Interface:EnableUI(getRectCenter(GuiService.SelectedObject.SelectionRect2D)) -- inferred equivalent call
		end
		flag2 = true
	elseif not flag and flag2 then
		Interface:DisableUI()
		flag2 = false
	end

	if selectionRect2DChangedConnection then
		selectionRect2DChangedConnection:Disconnect()
	end

	if flag2 and GuiService.SelectedObject then
		local selectedObject = GuiService.SelectedObject
		selectionRect2DChangedConnection = selectedObject:GetPropertyChangedSignal("SelectionRect2D")
			:Connect(function()
				if selectedObject and flag2 then
					Interface:TweenCursorPosition(getRectCenter(selectedObject.SelectionRect2D)) -- inferred equivalent call
				end
			end)
	end

	if flag then
		Interface:TweenCursorPosition(getRectCenter(GuiService.SelectedObject.SelectionRect2D)) -- inferred equivalent call
	end
end

local function onThumbstick1Input()
	if GuiService.SelectedObject then
		local gamepadState = UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)

		local vector2 = Vector2.zero
		for _, state in gamepadState do
			if state.KeyCode == Enum.KeyCode.Thumbstick1 then
				vector2 = processThumbstickInput(state.Position)
			end
		end

		if flag3 and vector2 == Vector2.zero then
			flag3 = false
		end

		processPreviewEnabled(
			vector2 ~= Vector2.zero and flag3 and GuiService.SelectedCoreObject == nil
		)
	else
		processPreviewEnabled(false) -- inferred equivalent call
	end
end

local function onDirectionalButtonsInput(_: string, userInputState, input)
	if not FFlagVirtualCursorForTVRemoteKeycodes or not flag then
		return Enum.ContextActionResult.Pass
	end

	local contextActionResult = Enum.ContextActionResult.Pass
	if userInputState == Enum.UserInputState.Begin or userInputState == Enum.UserInputState.Change then
		byKeyCode[input.KeyCode] = input.Position.Z
		contextActionResult = Enum.ContextActionResult.Sink
	else
		byKeyCode[input.KeyCode] = nil
	end

	thumbstickVector = getDirectionalMoveVector(byKeyCode)

	return contextActionResult
end

local function onSelectedObjectChanged()
	flag3 = true

	onThumbstick1Input()

	SelectedObject = GuiService.SelectedObject
end

UserInputService.InputBegan:Connect(function(input)
	if not flag then
		return
	end
	if
		input.UserInputType == Enum.UserInputType.Gamepad1
		and (
			input.KeyCode == Enum.KeyCode.ButtonA
			or FFlagVirtualCursorForTVRemoteKeycodes and input.KeyCode == Enum.KeyCode.ButtonCenter
		)
		and (GuiService.SelectedObject or GuiService.SelectedCoreObject)
	then
		Interface:PlayCursorTweenActivate()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if flag then
		if
			input.UserInputType == Enum.UserInputType.Gamepad1
			and (
				input.KeyCode == Enum.KeyCode.ButtonA
				or FFlagVirtualCursorForTVRemoteKeycodes and input.KeyCode == Enum.KeyCode.ButtonCenter
			)
		then
			Interface:PlayCursorTweenDefault()
		end
	elseif input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick1 then
		onThumbstick1Input()
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if flag then
		return
	end
	if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick1 then
		onThumbstick1Input()
	end
end)

function Input:GetThumbstickVector()
	return thumbstickVector
end

function Input:GetThumbstick2Vector()
	return vector2
end

function Input:EnablePreview()
	selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject")
		:Connect(onSelectedObjectChanged)
end

function Input:DisablePreview()
	if selectedObjectChangedConnection then
		selectedObjectChangedConnection:Disconnect()
		selectedObjectChangedConnection = nil
	end
end

function Input:EnableInput()
	gamepadThumbstick1ChangedConnection = GamepadService.GamepadThumbstick1Changed:Connect(function(data)
		thumbstickVector = processThumbstickInput(data)
	end)

	ContextActionService:BindCoreActionAtPriority(
		"VirtualCursorThumbstick1Movement",
		function(_, _, _) end,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.Thumbstick1
	)

	ContextActionService:BindCoreActionAtPriority(
		"VirtualCursorThumbstick2Movement",
		onThumbstick2Input,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.Thumbstick2
	)

	if FFlagVirtualCursorForTVRemoteKeycodes then
		ContextActionService:BindCoreActionAtPriority(
			"VirtualCursorDirectionalButtonsMovement",
			onDirectionalButtonsInput,
			false,
			Enum.ContextActionPriority.High.Value,
			Enum.KeyCode.ButtonUp,
			Enum.KeyCode.ButtonDown,
			Enum.KeyCode.ButtonLeft,
			Enum.KeyCode.ButtonRight
		)
	end

	flag = true
end

function Input:DisableInput()
	if gamepadThumbstick1ChangedConnection then
		gamepadThumbstick1ChangedConnection:Disconnect()
		gamepadThumbstick1ChangedConnection = nil
	end

	thumbstickVector = Vector2.new()
	vector2 = Vector2.new()

	ContextActionService:UnbindCoreAction("VirtualCursorThumbstick1Movement")
	ContextActionService:UnbindCoreAction("VirtualCursorThumbstick2Movement")
	if FFlagVirtualCursorForTVRemoteKeycodes then
		ContextActionService:UnbindCoreAction("VirtualCursorDirectionalButtonsMovement")
		table.clear(byKeyCode)
	end
	onThumbstick2Input(nil, Enum.UserInputState.Cancel) -- inferred equivalent call

	flag = false
end

return Input