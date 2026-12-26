local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local Types = require(script.Parent.Types)
local ProgressIcon = require(script.Parent.ProgressIcon)

local function useRenderStepped(data, data2, data3)
	local ref = React.useRef(0)
	local ref2 = React.useRef(0)

	local isAnimationRunning = data.isAnimationRunning
	local isKeyPressed = data.isKeyPressed
	local isKeyHolding = data.isKeyHolding

	local onKeyHolding = data2.onKeyHolding
	local onAnimationRunning = data2.onAnimationRunning
	local onComplete = data2.onComplete
	local onReset = data2.onReset

	local animationTriggerTime = data3.animationTriggerTime
	local animationKeyHoldingTime = data3.animationKeyHoldingTime
	local animationCoolDownTime = data3.animationCoolDownTime

	local callback = React.useCallback(function(amount: number)
		ref2.current += amount
		if ref2.current >= animationTriggerTime then
			onKeyHolding()
		end
	end, { onKeyHolding, animationTriggerTime })

	local callback2 = React.useCallback(function(x: number)
		ref.current = math.clamp(ref.current + x / animationKeyHoldingTime, 0, 1)
		onAnimationRunning(ref.current)
		if ref.current >= 1 then
			onComplete()
		end
	end, { onAnimationRunning, animationKeyHoldingTime, onComplete })

	local callback3 = React.useCallback(function(x: number)
		ref.current = math.clamp(ref.current - x / animationCoolDownTime, 0, 1)
		onAnimationRunning(ref.current)
		if ref.current <= 0 then
			onReset()
		end
	end, { onAnimationRunning, animationCoolDownTime, onReset })

	React.useEffect(function()
		local renderSteppedConnection
		local v
		if isKeyHolding then
			ref.current = 0
			v = callback2
		elseif isKeyPressed then
			v = callback
		elseif isAnimationRunning then
			v = callback3
		end

		if v then
			renderSteppedConnection = RunService.RenderStepped:Connect(v)
		end

		if renderSteppedConnection then
			return function()
				if isKeyPressed then
					ref2.current = 0
				end
				renderSteppedConnection:Disconnect()
			end
		end

		return function() end
	end, {
		isKeyPressed,
		isKeyHolding,
		isAnimationRunning,
		callback,
		callback2,
		callback3,
	})
end

local function ProgressIconAnimated(props)
	local isKeyPressed, setIsKeyPressed = React.useState(false)
	local isKeyHolding, setIsKeyHolding = React.useState(false)
	local isAnimationRunning, setIsAnimationRunning = React.useState(false)
	local state, setState = React.useState(false)

	local state2, setState2 = React.useBinding(nil)

	local onKeyHolding = React.useCallback(function()
		setIsKeyHolding(true)
		setIsAnimationRunning(true)
	end, {})

	local onAnimationRunning = React.useCallback(function(p)
		setState2(p)
	end, {})

	local onComplete = React.useCallback(function()
		setIsKeyPressed(false)
		setIsKeyHolding(false)
		setIsAnimationRunning(false)
		setState(true)
		if props.onHoldComplete then
			props.onHoldComplete()
		end
	end, { props.onHoldComplete })

	local onReset = React.useCallback(function()
		setIsAnimationRunning(false)
		setState2(nil)
	end, {})

	useRenderStepped({
		isKeyPressed = isKeyPressed,
		isKeyHolding = isKeyHolding,
		isAnimationRunning = isAnimationRunning,
	}, {
		onKeyHolding = onKeyHolding,
		onAnimationRunning = onAnimationRunning,
		onComplete = onComplete,
		onReset = onReset,
	}, {
		animationTriggerTime = props.animationTriggerTime,
		animationKeyHoldingTime = props.animationKeyHoldingTime,
		animationCoolDownTime = props.animationCoolDownTime,
	})

	local callback = React.useCallback(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.Keyboard
			and input.UserInputType ~= Enum.UserInputType.Gamepad1
		then
			return
		end

		if input.KeyCode == props.keyCode then
			if input.UserInputState == Enum.UserInputState.Begin then
				setIsKeyPressed(true)
				setState(false)
				if isAnimationRunning then
					setIsKeyHolding(true)
				else
					setState2(nil)
				end
			elseif input.UserInputState == Enum.UserInputState.End then
				setIsKeyPressed(false)
				setIsKeyHolding(false)
			end
		end
	end, { props.keyCode, isAnimationRunning })

	React.useEffect(function()
		if props.progress then
			return function() end
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(callback)
		local inputEndedConnection = UserInputService.InputEnded:Connect(callback)
		return function()
			inputBeganConnection:Disconnect()
			inputEndedConnection:Disconnect()
		end
	end, { callback, props.progress })

	local isHolding = false
	if props.progress or isKeyHolding or isAnimationRunning or state then
		isHolding = true
	end

	return React.createElement(ProgressIcon, {
		progress = props.progress or state2,
		icon = props.icon,
		iconHolding = props.iconHolding,
		isHolding = isHolding,
	})
end

return ProgressIconAnimated