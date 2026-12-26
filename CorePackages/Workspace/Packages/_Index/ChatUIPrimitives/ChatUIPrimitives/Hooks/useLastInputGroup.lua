local UserInputService = game:GetService("UserInputService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local InputType = require(parent.InputType)
local getInputGroup = InputType.getInputGroup
local InputTypeConstants = InputType.InputTypeConstants

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local function getInitialInputGroup(input) -- 1 equivalent call inferred from this helper
	if
		input.PreferredInput == Enum.PreferredInput.Gamepad
		or FFlagLuaSupportMicroGamepadPreferredInput and input.PreferredInput == Enum.PreferredInput.MicroGamepad
	then
		return InputTypeConstants.Gamepad
	elseif input.TouchEnabled then
		return InputTypeConstants.Touch
	end
	return InputTypeConstants.MouseAndKeyboard
end

local function useLastInputGroup(input)
	local v = input or UserInputService
	local state, setState = React.useState(function()
		return getInitialInputGroup(v) -- inferred equivalent call
	end)

	React.useEffect(function()
		local lastInputTypeChangedConnection = v.LastInputTypeChanged:Connect(function(lastInputType)
			setState(getInputGroup(lastInputType))
		end)
		return function()
			lastInputTypeChangedConnection:Disconnect()
		end
	end, { v })

	return state
end

return useLastInputGroup