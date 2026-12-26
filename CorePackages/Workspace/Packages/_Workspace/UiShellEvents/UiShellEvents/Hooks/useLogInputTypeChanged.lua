local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local UserInputService = game:GetService("UserInputService")
local parent = UiShellEvents.Parent
local React = require(parent.React)
local logInputTypeChanged = require(UiShellEvents.Analytics.logInputTypeChanged)
local useInputType = require(parent.RoactUtils).Hooks.useInputType
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice

local defineFastFlag = game:DefineFastFlag("LogInputTypeChangedTvRemote1", false)

local function getConnectedGamepadTypes(connectedGamepads)
	if connectedGamepads == nil then
		return nil
	end

	local result = {}
	for _, connectedGamepad in connectedGamepads do
		if UserInputService:GamepadSupports(connectedGamepad, Enum.KeyCode.Return) then
			table.insert(result, "tv_remote")
		else
			table.insert(result, "full_gamepad")
		end
	end

	return result
end

local function anyFullGamepadConnected(connectedGamepads): boolean?
	if connectedGamepads == nil then
		return nil
	end

	for _, connectedGamepad in connectedGamepads do
		if not UserInputService:GamepadSupports(connectedGamepad, Enum.KeyCode.Return) then
			return true
		end
	end
	return false
end

local function useLogInputTypeChanged(input, playSessionId: string?)
	local inputType = useInputType()
	local isTvRemote = if defineFastFlag then useIsTvRemoteDevice() else nil

	local connectedGamepads = if defineFastFlag then UserInputService:GetConnectedGamepads() else nil

	local anyFullGamepadConnected2 = if defineFastFlag then anyFullGamepadConnected(connectedGamepads) else nil

	local connectedGamepadTypes = if defineFastFlag then getConnectedGamepadTypes(connectedGamepads) else nil

	local connectedGamepads2 = if connectedGamepadTypes then table.concat(connectedGamepadTypes, ",") else nil

	React.useEffect(function()
		local gamepadConnected = UserInputService:GetGamepadConnected(Enum.UserInputType.Gamepad1)
		logInputTypeChanged(input, "inputTypeChanged", {
			inputType = inputType,
			gamepadConnected = gamepadConnected,
			anyFullGamepadConnected = anyFullGamepadConnected2,
			connectedGamepads = connectedGamepads2,
			isTvRemote = isTvRemote,
			playSessionId = playSessionId,
		})
	end, { inputType, connectedGamepads2 })
end

return useLogInputTypeChanged