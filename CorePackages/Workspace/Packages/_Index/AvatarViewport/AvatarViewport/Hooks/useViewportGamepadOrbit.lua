local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local AvatarViewport = script:FindFirstAncestor("AvatarViewport")
local parent = AvatarViewport.Parent

local React = require(parent.React)

local Constants = require(AvatarViewport.Constants)
local ViewportGamepadInput = require(AvatarViewport.ViewportGamepadInput)

local function useViewportGamepadOrbit(data)
	local v = data.enabled == nil or data.enabled
	local actionName = data.actionName or Constants.GamepadOrbitActionName
	local thumbstickDeadzone = data.thumbstickDeadzone or ViewportGamepadInput.defaultDeadzone
	local yawSpeedDegPerSecond = data.yawSpeedDegPerSecond or ViewportGamepadInput.getDefaultYawSpeedDegPerSecond()
	local zoomGestureSpeedPerSecond = data.zoomGestureSpeedPerSecond
		or ViewportGamepadInput.getDefaultZoomGestureSpeedPerSecond()
	local zoomAxisThreshold = data.zoomAxisThreshold or ViewportGamepadInput.defaultZoomAxisThreshold
	local thumbstickKeyCode = data.thumbstickKeyCode or Enum.KeyCode.Thumbstick2

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(data.applyYawDelta)
	local ref4 = React.useRef(data.applyZoomGesture)
	local ref5 = React.useRef(data.onOrbitEnded)
	ref3.current = data.applyYawDelta
	ref4.current = data.applyZoomGesture
	ref5.current = data.onOrbitEnded

	React.useEffect(
		function()
			if not v or not UserInputService.GamepadEnabled then
				return
			end

			local vector2 = Vector2.zero

			ContextActionService:UnbindCoreAction(actionName)
			ContextActionService:BindCoreAction(
				actionName,
				function(_: string, userInputState, p)
					if userInputState == Enum.UserInputState.Change then
						vector2 = Vector2.new(p.Position.X, p.Position.Y)
						ref.current = ViewportGamepadInput.isRotating(vector2, thumbstickDeadzone)
						if ref.current or math.abs(vector2.Y) > zoomAxisThreshold then
							ref2.current = true
						end
					elseif
						userInputState == Enum.UserInputState.End
						or userInputState == Enum.UserInputState.Cancel
					then
						vector2 = Vector2.zero
						ref.current = false

						if ref2.current and ref5.current then
							ref5.current()
						end
						ref2.current = false
					end
					return Enum.ContextActionResult.Sink
				end,
				false,
				thumbstickKeyCode
			)

			local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
				local yawDeltaDegrees = ViewportGamepadInput.computeYawDeltaDegrees(
					vector2,
					dt,
					yawSpeedDegPerSecond,
					thumbstickDeadzone
				)
				if yawDeltaDegrees ~= 0 and ref3.current then
					ref3.current(yawDeltaDegrees)
				end

				local zoomGestureDelta = ViewportGamepadInput.computeZoomGestureDelta(
					vector2,
					dt,
					zoomGestureSpeedPerSecond,
					thumbstickDeadzone,
					zoomAxisThreshold
				)
				if zoomGestureDelta ~= 0 and ref4.current then
					ref4.current(zoomGestureDelta)
				end
			end)

			return function()
				ContextActionService:UnbindCoreAction(actionName)
				renderSteppedConnection:Disconnect()
				vector2 = Vector2.zero
				ref.current = false
				ref2.current = false
			end
		end,
		{
			v,
			actionName,
			thumbstickDeadzone,
			yawSpeedDegPerSecond,
			zoomGestureSpeedPerSecond,
			zoomAxisThreshold,
			thumbstickKeyCode,
		}
	)
end

return useViewportGamepadOrbit