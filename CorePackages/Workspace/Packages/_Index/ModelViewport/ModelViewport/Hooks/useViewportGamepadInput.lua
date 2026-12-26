local ModelViewport = script:FindFirstAncestor("ModelViewport")
local parent = ModelViewport.Parent

local React = require(parent.React)

local Constants = require(ModelViewport.Constants)
local RotationMode = require(ModelViewport.Enums.RotationMode)
local Types = require(ModelViewport.Types)
local ViewportGamepadInput = require(ModelViewport.ViewportGamepadInput)
local ViewportGamepadSubscriptions = require(ModelViewport.ViewportGamepadSubscriptions)

local function useViewportGamepadInput(current)
	local state, setState = React.useState(ViewportGamepadSubscriptions.isGamepadEnabled)
	React.useEffect(function()
		local connection = ViewportGamepadSubscriptions.connectGamepadEnabledChanged(setState)
		setState(ViewportGamepadSubscriptions.isGamepadEnabled())
		return function()
			connection:Disconnect()
		end
	end, {})

	local config = current.config
	local v = current.enabled and config ~= nil and state
	local actionName = if config then config.actionName else ""
	local deadzone = config and config.deadzone or Constants.GamepadDeadzone
	local yawDegPerSecond = config and config.yawDegPerSecond or Constants.GamepadYawDegPerSecond
	local pitchDegPerSecond = config and config.pitchDegPerSecond or Constants.GamepadPitchDegPerSecond
	local zoomStepsPerSecond = config and config.zoomStepsPerSecond or Constants.GamepadZoomStepsPerSecond
	local rotation = current.rotation
	local canZoom = current.canZoom

	local ref = React.useRef(current)
	ref.current = current

	React.useEffect(function()
		if not v then
			return
		end

		local vector2 = Vector2.zero
		local z = 0
		local z2 = 0
		local flag = false
		local isGimbal = canZoom and rotation == RotationMode.Gimbal

		local list = { Enum.KeyCode.Thumbstick2 }
		if isGimbal then
			table.insert(list, Enum.KeyCode.ButtonR2)
			table.insert(list, Enum.KeyCode.ButtonL2)
		end

		local function getRates()
			local vector = ViewportGamepadInput.applyStickDeadzone(vector2, deadzone)
			local v = 0
			local v2 = 0
			local v3 = 0

			if rotation ~= RotationMode.None then
				v = -vector.X * yawDegPerSecond
			end
			if rotation == RotationMode.Gimbal then
				v2 = -vector.Y * pitchDegPerSecond
			elseif canZoom and math.abs(vector.Y) >= Constants.GamepadZoomAxisThreshold then
				v3 = vector.Y * zoomStepsPerSecond
			end
			if isGimbal then
				local difference = ViewportGamepadInput.applyTriggerDeadzone(z, deadzone)
					- ViewportGamepadInput.applyTriggerDeadzone(z2, deadzone)
				v3 += difference * zoomStepsPerSecond
			end
			return v, v2, v3
		end

		local function isAtRest(): boolean -- 1 equivalent call inferred from this helper
			local rates, v, v2 = getRates()
			return rates == 0 and v == 0 and v2 == 0
		end

		ViewportGamepadSubscriptions.unbindCoreAction(actionName)
		ViewportGamepadSubscriptions.bindCoreAction(
			actionName,
			function(_: string, userInputState, input)
				local isEnd = userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel
				local keyCode = input.KeyCode
				if keyCode == Enum.KeyCode.Thumbstick2 then
					if isEnd then
						vector2 = Vector2.zero
					else
						vector2 = Vector2.new(input.Position.X, input.Position.Y)
					end
				elseif keyCode == Enum.KeyCode.ButtonR2 then
					z = if isEnd then 0 else input.Position.Z
				elseif keyCode == Enum.KeyCode.ButtonL2 then
					z2 = if isEnd then 0 else input.Position.Z
				end

				if flag and isAtRest() then -- inferred equivalent call
					flag = false
					ref.current.onEnded()
				end
				return Enum.ContextActionResult.Sink
			end,
			list
		)

		local connection = ViewportGamepadSubscriptions.connectRenderStepped(function(x: number)
			local rates, v, v2 = getRates()
			local product = rates * x
			local product2 = v * x
			local product3 = v2 * x

			if product ~= 0 or product2 ~= 0 then
				flag = true
				ref.current.onRotate(product, product2)
			end
			if product3 ~= 0 then
				flag = true
				ref.current.onZoom(product3)
			end
		end)

		return function()
			ViewportGamepadSubscriptions.unbindCoreAction(actionName)
			connection:Disconnect()

			if flag then
				flag = false
				ref.current.onEnded()
			end
		end
	end, { v, actionName, deadzone, yawDegPerSecond, pitchDegPerSecond, zoomStepsPerSecond, rotation, canZoom })
end

return useViewportGamepadInput