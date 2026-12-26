local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local RunService = game:GetService("RunService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local createWorldTouchInput = require(BuildExperience.WorldTouchControls.createWorldTouchInput)
local joystickMath = require(BuildExperience.WorldTouchControls.joystickMath)

local function toScreenPoint(input): Vector2
	return Vector2.new(input.Position.X, input.Position.Y)
end

local function isPress(input): boolean -- 2 equivalent calls inferred from this helper
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function useWorldTouchControlsViewModel(data)
	local touchInput = data.touchInput
	local stickRadius = data.stickRadius
	local knobOffset, setKnobOffset = React.useBinding(Vector2.zero)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local opacity, setOpacity = React.useBinding(0)

	React.useEffect(function()
		if not data.isVisible then
			setOpacity(0)
			return nil
		end
		if reducedMotion then
			setOpacity(1)
			return nil
		end
		setOpacity(0)
		local elapsed = 0
		local heartbeatConnection
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			elapsed += dt
			local progress = math.min(elapsed / 0.2, 1)
			setOpacity(1 - (1 - progress) * (1 - progress))
			if progress >= 1 and heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
			end
		end)
		return function()
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
			end
		end
	end, { data.isVisible, reducedMotion, setOpacity })

	local callback = React.useCallback(function()
		ref.current = nil
		touchInput.setMove(Vector2.zero)
		setKnobOffset(Vector2.zero)
	end, { touchInput })
	local callback2 = React.useCallback(function()
		ref2.current = nil
		touchInput.setElevate(0)
	end, { touchInput })

	local function moveStick(screenPoint: Vector2)
		local current = ref.current
		if current == nil or current.center == nil then
			return
		end
		touchInput.setMove(joystickMath.getMoveVector(current.center, screenPoint, stickRadius, 0.15))
		setKnobOffset(joystickMath.getKnobOffset(current.center, screenPoint, stickRadius))
	end

	local function onStickInputBegan(guiObject, input)
		if not data.isVisible or ref.current ~= nil or not isPress(input) then -- inferred equivalent call
			return
		end
		ref.current = { input = input, center = guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2 }
		moveStick(toScreenPoint(input))
	end
	local function beginElevate(elevate: number) -- 2 equivalent calls inferred from this helper
		return function(_, input)
			if not data.isVisible or ref2.current ~= nil or not isPress(input) then -- inferred equivalent call
				return
			end
			ref2.current = { input = input }
			touchInput.setElevate(elevate)
		end
	end

	React.useEffect(function()
		if not data.isVisible then
			callback()
			callback2()
			return nil
		end
		local userInputService = data.userInputService or game:GetService("UserInputService")
		local function isStickMove(input): boolean -- 1 equivalent call inferred from this helper
			local current = ref.current
			if current == nil then
				return false
			end
			return input == current.input
				or current.input.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
		end

		local inputChangedConnection = userInputService.InputChanged:Connect(function(input)
			if isStickMove(input) then -- inferred equivalent call
				moveStick(toScreenPoint(input))
			end
		end)
		local inputEndedConnection = userInputService.InputEnded:Connect(function(input)
			if ref.current ~= nil and ref.current.input == input then
				callback()
			end
			if ref2.current ~= nil and ref2.current.input == input then
				callback2()
			end
		end)
		local windowFocusReleasedConnection = userInputService.WindowFocusReleased:Connect(function()
			callback()
			callback2()
		end)
		return function()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()
			callback()
			callback2()
		end
	end, { data.isVisible, data.userInputService, stickRadius, callback, callback2 })

	return {
		knobOffset = knobOffset,
		opacity = opacity,
		onStickInputBegan = onStickInputBegan,
		onRaiseInputBegan = beginElevate(1), -- inferred equivalent call
		onLowerInputBegan = beginElevate(-1), -- inferred equivalent call
	}
end

return useWorldTouchControlsViewModel