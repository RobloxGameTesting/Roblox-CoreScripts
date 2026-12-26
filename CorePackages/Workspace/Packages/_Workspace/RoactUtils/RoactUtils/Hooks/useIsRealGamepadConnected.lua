local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local useExternalEvent = require(script.Parent.useExternalEvent)
local TvRemoteUtils = require(RoactUtils.TvRemoteUtils)

local function useIsRealGamepadConnected()
	local state, setState = React.useState(TvRemoteUtils.isRealGamepadConnected)

	local callback = React.useCallback(function()
		setState(TvRemoteUtils.isRealGamepadConnected())
	end, {})

	useExternalEvent(UserInputService.GamepadConnected, callback)
	useExternalEvent(UserInputService.GamepadDisconnected, callback)

	React.useEffect(function()
		callback()
	end, { callback })

	return state
end

return useIsRealGamepadConnected