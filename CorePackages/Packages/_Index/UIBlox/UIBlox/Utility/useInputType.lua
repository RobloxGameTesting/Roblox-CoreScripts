local UserInputService = game:GetService("UserInputService")
local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local InputType = require(parent2.Enums.InputType)
local React = require(parent3.React)

local ReactUtils = require(parent3.ReactUtils)
local useEventConnection = ReactUtils.useEventConnection

local dict = {
	[Enum.UserInputType.Gamepad1] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad2] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad3] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad4] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad5] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad6] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad7] = InputType.Gamepad,
	[Enum.UserInputType.Gamepad8] = InputType.Gamepad,

	[Enum.UserInputType.MouseButton1] = InputType.MouseAndKeyboard,
	[Enum.UserInputType.MouseButton2] = InputType.MouseAndKeyboard,
	[Enum.UserInputType.MouseButton3] = InputType.MouseAndKeyboard,
	[Enum.UserInputType.MouseWheel] = InputType.MouseAndKeyboard,
	[Enum.UserInputType.MouseMovement] = InputType.MouseAndKeyboard,
	[Enum.UserInputType.Keyboard] = InputType.MouseAndKeyboard,
	[Enum.UserInputType.TextInput] = InputType.MouseAndKeyboard,

	[Enum.UserInputType.Touch] = InputType.Touch,
}

local function useInputType(input)
	local v = input or UserInputService

	local function getLastInputType() -- 2 equivalent calls inferred from this helper
		local lastInputType = v:GetLastInputType()
		return dict[lastInputType]
	end

	local state, setState = React.useState(getLastInputType()) -- inferred equivalent call

	local callback = React.useCallback(function(key)
		local entry = dict[key]
		if entry ~= nil then
			setState(entry)
		end
	end)

	useEventConnection(v.LastInputTypeChanged, callback)

	React.useEffect(function()
		setState(getLastInputType()) -- inferred equivalent call
	end, {})

	return state
end

return useInputType