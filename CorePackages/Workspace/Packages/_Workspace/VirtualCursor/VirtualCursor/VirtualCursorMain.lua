local parent = script.Parent
local parent2 = parent.Parent

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GamepadService = game:GetService("GamepadService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local SharedFlags = require(parent2.SharedFlags)

local FFlagVCWasDisabledFromMenuOpen = SharedFlags.FFlagVCWasDisabledFromMenuOpen

local Input = require(parent:WaitForChild("Input"))
local Interface = require(parent:WaitForChild("Interface"))
local OnRenderStep = require(parent:WaitForChild("OnRenderStep"))

local v
local lastInputTypeChangedConnection
local menuOpenedConnection
local lastInputTypeChanged = false
local menuOpened = false

local function enableVirtualCursor(mouseLocation)
	if not v then
		return
	end
	mouseLocation = mouseLocation or v.CursorPosition

	v.Enabled = true
	v.CursorPosition = mouseLocation

	Interface:EnableUI(mouseLocation)
	GamepadService:SetGamepadCursorPosition(mouseLocation)
	Input:EnableInput()
	Input:DisablePreview()

	RunService:BindToRenderStep(
		"VirtualCursorStepped",
		Enum.RenderPriority.Input.Value + 1,
		v.OnRenderStep
	)

	menuOpenedConnection = GuiService.MenuOpened:Connect(function()
		if FFlagVCWasDisabledFromMenuOpen then
			menuOpened = true
		end
		GamepadService.GamepadCursorEnabled = false
	end)
end

local function disableVirtualCursor()
	if not v.Enabled then
		return
	end

	menuOpenedConnection:Disconnect()
	menuOpenedConnection = nil
	v.PreviouslySelectedObject = nil

	Interface:DisableUI()
	Input:DisableInput()
	Input:EnablePreview()

	RunService:UnbindFromRenderStep("VirtualCursorStepped")

	if v.SelectedObject then
		if FFlagVCWasDisabledFromMenuOpen and not menuOpened then
			GuiService.SelectedCoreObject = nil
		end
		GuiService.SelectedObject = nil
		if not FFlagVCWasDisabledFromMenuOpen then
			GuiService.SelectedCoreObject = nil
		end
		v.SelectedObject = nil
	end

	if FFlagVCWasDisabledFromMenuOpen then
		menuOpened = false
	end
	v.Enabled = false
end

local class = {}
class.__index = class

function class:GetEnabled()
	return self.Enabled
end

function class.new()
	local self = {
		Enabled = false,
		CursorPosition = Vector2.new(),
		SelectedObject = nil,
		PreviouslySelectedObject = nil,
	}

	function self.OnRenderStep(dt)
		OnRenderStep(self, dt)
	end

	lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
		if
			lastInputType ~= Enum.UserInputType.Gamepad1
			and lastInputType ~= Enum.UserInputType.Focus
			and GamepadService.GamepadCursorEnabled
		then
			GamepadService.GamepadCursorEnabled = false
			lastInputTypeChanged = true
		elseif lastInputType == Enum.UserInputType.Gamepad1 and lastInputTypeChanged then
			GamepadService.GamepadCursorEnabled = true
			lastInputTypeChanged = false
		end
	end)

	Input:EnablePreview()

	setmetatable(self, class)

	v = self

	return self
end

GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled"):Connect(function()
	local gamepadCursorEnabled = GamepadService.GamepadCursorEnabled
	if v then
		if gamepadCursorEnabled then
			local mouseLocation = UserInputService:GetMouseLocation()
			enableVirtualCursor(mouseLocation)
		else
			disableVirtualCursor()
		end
	end
end)

return class.new()