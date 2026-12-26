local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local UserInputService = require(parent.MockableProxyServices).UserInputService

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local enableMicroGamepadKeycodes = game:GetEngineFeature("EnableMicroGamepadKeycodes")

local v = if enableMicroGamepadKeycodes then Enum.KeyCode.ButtonCenter else Enum.KeyCode.Return

local function isTvRemoteDevice(): boolean
	local isMicroGamepad = FFlagLuaSupportMicroGamepadPreferredInput
		and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad and not isMicroGamepad then
		return false
	end

	for _, connectedGamepad in UserInputService:GetConnectedGamepads() do
		if UserInputService:GamepadSupports(connectedGamepad, v) then
			return true
		end
	end
	return false
end

local function isRealGamepadConnected(): boolean
	for _, connectedGamepad in UserInputService:GetConnectedGamepads() do
		if not UserInputService:GamepadSupports(connectedGamepad, v) then
			return true
		end
	end
	return false
end

return {
	isTvRemoteDevice = isTvRemoteDevice,
	isRealGamepadConnected = isRealGamepadConnected,
}