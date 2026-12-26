local InputUi = script:FindFirstAncestor("InputUi")
local parent = InputUi.Parent
local React = require(parent.React)
local useInputType = require(parent.RoactUtils).Hooks.useInputType
local InputTypeConstants = require(parent.InputType).InputTypeConstants
local useIsGamepad = require(parent.RoactUtils).Hooks.useIsGamepad
local useGamepadConnectedEvent = require(script.Parent.useGamepadConnectedEvent)

local defineFastFlag = game:DefineFastFlag("EnableGamepadHookForCorescriptGlobalEffects", false)

local function useGamepadDisconnectOverlayEffect(callback, callback2, object, value: string?)
	local isGamepad = if defineFastFlag then useIsGamepad() else useInputType() == InputTypeConstants.Gamepad

	local ref = React.useRef(false)

	local callback3 = React.useCallback(function()
		if ref.current then
			local v = { connectionEvent = "gamepadReconnected" }
			object:sendEventDeferred(value or "", "gamepadConnectionEvent", v)

			ref.current = false
			callback2()
		end
	end, { callback2 })

	local callback4 = React.useCallback(function()
		if not isGamepad then
			return
		end

		if not ref.current then
			local v = { connectionEvent = "gamepadDisconnected" }
			object:sendEventDeferred(value or "", "gamepadConnectionEvent", v)

			ref.current = true
			callback()
		end
	end, { isGamepad, callback })

	useGamepadConnectedEvent(callback3, callback4)
end

return useGamepadDisconnectOverlayEffect