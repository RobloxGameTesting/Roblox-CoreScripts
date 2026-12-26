local UserInputService = game:GetService("UserInputService")

local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)
local useExternalEvent = require(script.Parent.useExternalEvent)
local doesGamepadSupportKeyCodes = require(script.Parent.doesGamepadSupportKeyCodes)

local function useGamepadSupports(p, p2)
	local callback = React.useCallback(function()
		return doesGamepadSupportKeyCodes(p, UserInputService:GetLastInputType())
	end, { p, p2 })

	local state, setState = React.useState(callback)

	local callback2 = React.useCallback(function()
		setState(callback())
	end, { callback })

	useExternalEvent(UserInputService.GamepadConnected, callback2)
	useExternalEvent(UserInputService.GamepadDisconnected, callback2)

	React.useEffect(function()
		callback2()
	end, { callback2 })

	return state
end

return useGamepadSupports