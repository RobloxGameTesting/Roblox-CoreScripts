local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local RunService = game:GetService("RunService")

local parent = AvatarExperienceCommon.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)

local Constants = require(AvatarExperienceCommon.Constants)

local options = {
	dampingRatio = 1,
	frequency = 3.5,
}

local function useArrowNavScrollBehavior(data)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(0)

	if data.defaultUseProps then
		if data.defaultUseProps.buttonRefs ~= nil then
			if data.defaultUseProps.buttonWidth ~= nil then
				error("Cannot set both buttonWidth and buttonRefs")
			end
			if data.defaultUseProps.numButtons ~= nil then
				error("Cannot set both numButtons and buttonRefs")
			end
		end
		if data.defaultUseProps.buttonWidth ~= nil and data.defaultUseProps.numButtons == nil then
			error("If setting buttonWidth must also set numButtons")
		end
		if data.defaultUseProps.buttonWidth == nil and data.defaultUseProps.numButtons ~= nil then
			error("If setting numButtons must also set buttonWidth")
		end

		if
			data.defaultUseProps.buttonRefs == nil
			and data.defaultUseProps.buttonWidth == nil
			and data.defaultUseProps.numButtons == nil
		then
			error("Must set either buttonRefs or (buttonWidth and numButtons)")
		end
	end

	local function disconnectHoldConn() -- 3 equivalent calls inferred from this helper
		if ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
	end

	local function getNewCanvasPosition(x: number) -- 1 equivalent call inferred from this helper
		local current = data.defaultUseProps.scrollingFrameRef.current
		return current.CanvasPosition + Vector2.new(x, 0)
	end

	local function setMotor(motor: number)
		if ref2.current then
			ref2.current:destroy()
		end
		ref2.current = Otter.createSingleMotor(motor)
		if ref2.current then
			ref2.current:onStep(function(x: number)
				data.defaultUseProps.updateCanvasPosition(Vector2.new(x, 0))
			end)
			ref2.current:onComplete(function(x: number)
				data.defaultUseProps.updateCanvasPosition(Vector2.new(x, 0))
			end)
		end
	end

	local function getScrollToLocation(p: string)
		local list = {}
		local buttonRefs = data.defaultUseProps.buttonRefs
		local buttonWidth = data.defaultUseProps.buttonWidth
		local numButtons = data.defaultUseProps.numButtons

		if buttonWidth and numButtons then
			list = table.create(numButtons, buttonWidth)
		elseif buttonRefs then
			for _, buttonRef in buttonRefs do
				if buttonRef and buttonRef.current then
					local offset = buttonRef.current.Size.X.Offset or 0

					if offset == 0 then
						offset = buttonRef.current.AbsoluteSize.X
					end

					table.insert(list, offset)
				end
			end
		end

		local current = data.defaultUseProps.scrollingFrameRef.current
		local buttonPadding = data.defaultUseProps.buttonPadding

		local scrollToLocation

		if p == Constants.NAVIGATION_DIRECTION.IS_LEFT then
			local sum = 0

			for _, item in list do
				if not (sum + item + buttonPadding <= current.CanvasPosition.X) then
					break
				end
				sum = sum + item + buttonPadding
			end

			local currentSum = sum
			local sum2 = 0
			for _, item in list do
				if not (sum2 + item + buttonPadding <= current.AbsoluteSize.X * 0.8) then
					break
				end
				sum2 = sum2 + item + buttonPadding
				currentSum = currentSum - item - buttonPadding
			end

			scrollToLocation = math.max(0, currentSum)
		else
			local sum = 0

			for _, item in list do
				if not (sum + item + buttonPadding <= current.CanvasPosition.X) then
					break
				end
				sum = sum + item + buttonPadding
			end

			local currentSum = sum
			local sum2 = 0
			for _, item in list do
				if not (sum2 + item + buttonPadding <= current.AbsoluteSize.X * 0.8) then
					break
				end
				sum2 = sum2 + item + buttonPadding
				currentSum = currentSum + item + buttonPadding
			end

			scrollToLocation = currentSum
		end

		return scrollToLocation
	end

	local function getGoal(p: string)
		return Otter.spring(getScrollToLocation(p), options)
	end

	local function onPressHoldInputBegan(input, p: string)
		if input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		ref3.current = tick()
		disconnectHoldConn() -- inferred equivalent call
		ref.current = RunService.RenderStepped:Connect(function(dt)
			local elapsed = tick() - ref3.current
			local IS_LEFT = Constants.NAVIGATION_DIRECTION.IS_LEFT
			local sign = if p == IS_LEFT then -1 else 1
			local newCanvasPosition = getNewCanvasPosition(sign * 500 * dt * elapsed ^ 2) -- inferred equivalent call
			data.defaultUseProps.updateCanvasPosition(newCanvasPosition)
		end)
	end

	local function onPressHoldInputEnded(input, p: string)
		if input.UserInputState ~= Enum.UserInputState.End then
			return
		end
		local current = data.defaultUseProps.scrollingFrameRef.current
		if tick() - ref3.current <= 0.5 then
			if ref2.current then
				ref2.current:destroy()
			end
			setMotor(current.CanvasPosition.X)
			if ref2.current then
				ref2.current:setGoal(getGoal(p))
			end
		elseif ref2.current then
			ref2.current:setGoal(Otter.instant(current.CanvasPosition.X))
		end
		disconnectHoldConn() -- inferred equivalent call
	end

	local function handleInputBegan(_, p)
		local onPressHoldInputBegan2 = data.onPressHoldInputBegan or onPressHoldInputBegan
		if onPressHoldInputBegan2 then
			onPressHoldInputBegan2(p, data.navDirection or "")
		end
	end

	local function handleInputEnded(_, p)
		local onPressHoldInputEnded2 = data.onPressHoldInputEnded or onPressHoldInputEnded
		if onPressHoldInputEnded2 then
			onPressHoldInputEnded2(p, data.navDirection or "")
		end
	end

	React.useEffect(function()
		if data.defaultUseProps then
			setMotor(0)
		end

		return function()
			disconnectHoldConn() -- inferred equivalent call
			if ref2.current then
				ref2.current:destroy()
				ref2.current = nil
			end
		end
	end, {})

	return {
		holdConnRef = ref,
		motorRef = ref2,
		timeOfInputBeganRef = ref3,
		handleInputBegan = handleInputBegan,
		handleInputEnded = handleInputEnded,
		disconnectHoldConn = disconnectHoldConn,
	}
end

return useArrowNavScrollBehavior