local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local UserInputService = require(parent.MockableProxyServices).UserInputService

local React = require(parent.React)

local defineFastFlag = game:DefineFastFlag("FixIsTvRemoteDeviceOnDisconnect", false)

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local enableMicroGamepadKeycodes = game:GetEngineFeature("EnableMicroGamepadKeycodes")

local v = if enableMicroGamepadKeycodes then Enum.KeyCode.ButtonCenter else Enum.KeyCode.Return

local function useIsTvRemoteDevice()
	local callback = React.useCallback(function(): boolean
		local isMicroGamepad = FFlagLuaSupportMicroGamepadPreferredInput
			and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
		if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad and not isMicroGamepad then
			return false
		end

		for _, connectedGamepad in ipairs(UserInputService:GetConnectedGamepads()) do
			if UserInputService:GamepadSupports(connectedGamepad, v) then
				return true
			end
		end
		return false
	end, {})

	local state, setState = React.useState(function()
		return callback()
	end)

	React.useEffect(function()
		local gamepadConnectedConnection = UserInputService.GamepadConnected:Connect(function()
			setState(callback())
		end)

		local gamepadDisconnectedConnection
		if defineFastFlag then
			gamepadDisconnectedConnection = UserInputService.GamepadDisconnected:Connect(function()
				setState(callback())
			end)
		end

		local preferredInputChangedConnection = UserInputService:GetPropertyChangedSignal("PreferredInput")
			:Connect(function()
				setState(callback())
			end)

		setState(callback())

		return function()
			gamepadConnectedConnection:Disconnect()
			if defineFastFlag then
				gamepadDisconnectedConnection:Disconnect()
			end
			preferredInputChangedConnection:Disconnect()
		end
	end, { callback })

	return state
end

return useIsTvRemoteDevice