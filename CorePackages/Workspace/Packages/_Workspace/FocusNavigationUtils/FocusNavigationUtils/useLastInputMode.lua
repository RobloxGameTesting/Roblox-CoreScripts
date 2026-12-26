local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local UserInputService = game:GetService("UserInputService")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local useLastInputMethod = require(script.Parent.useLastInputMethod)
local useFocusedTextBox = require(script.Parent.useFocusedTextBox)
local VRService = require(parent.MockableProxyServices).VRService
local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")
local SharedFlags = require(parent.SharedFlags)
local FFlagFixSelectionWithWebViews = SharedFlags.FFlagFixSelectionWithWebViews
local FFlagEnableFocusNavTelemetry = SharedFlags.FFlagEnableFocusNavTelemetry
local FFlagUAFocusEntryArrowsOnly = SharedFlags.FFlagUAFocusEntryArrowsOnly

local dict = {
	Keyboard = "Focus",
	Gamepad = "Focus",
	Mouse = "Cursor",
	Touch = "Cursor",
	None = "None",
}

local v = {
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Down] = true,
	[Enum.KeyCode.Left] = true,
	[Enum.KeyCode.Right] = true,
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,

	[Enum.KeyCode.Escape] = true,
}

local v2 = {
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Down] = true,
	[Enum.KeyCode.Left] = true,
	[Enum.KeyCode.Right] = true,
}

return function()
	local lastInputMethod = useLastInputMethod()

	local current = dict[lastInputMethod]
	local focusedTextBox = useFocusedTextBox()
	local state, setState = React.useState(GamepadService.GamepadCursorEnabled)

	local state2, setState2 = React.useState(false)
	local ref = React.useRef(lastInputMethod == "Keyboard" and "Cursor" or current)
	local ref2
	if FFlagEnableFocusNavTelemetry then
		ref2 = React.useRef(nil)
	end

	React.useEffect(function()
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			local v3 = not FFlagFixSelectionWithWebViews or GuiService.CoreGuiNavigationEnabled

			local v4 = v

			if FFlagUAFocusEntryArrowsOnly and game.GameId == 0 then
				v4 = v2
			end
			if v4[input.KeyCode] and focusedTextBox == nil and v3 then
				if FFlagEnableFocusNavTelemetry and ref2 then
					ref2.current = input.KeyCode
				end
				setState2(true)
			else
				setState2(false)
			end
		end)

		return function()
			inputBeganConnection:Disconnect()
		end
	end, { focusedTextBox })
	React.useEffect(function()
		local gamepadCursorEnabledChangedConnection = GamepadService:GetPropertyChangedSignal("GamepadCursorEnabled")
			:Connect(function()
				setState(GamepadService.GamepadCursorEnabled)
			end)

		return function()
			gamepadCursorEnabledChangedConnection:Disconnect()
		end
	end, {})

	if VRService.VREnabled then
		current = "Cursor"
	elseif lastInputMethod == "Keyboard" then
		if state2 or ref.current == "Focus" then
			current = "Focus"
		else
			current = "Cursor"
		end
	elseif lastInputMethod == "Gamepad" then
		if state then
			current = "Cursor"
		else
			current = "Focus"
		end
	end

	ref.current = current
	if FFlagEnableFocusNavTelemetry and ref2 and current == "Focus" and lastInputMethod == "Keyboard" then
		return current, ref2.current
	end
	return current
end