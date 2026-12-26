local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Cryo = require(parent.Cryo)
local SwipeDirection = require(AppChat.Enums.SwipeDirection)
local FFlagAppChatSwipeGestureLatestConfig = require(AppChat.Flags.FFlagAppChatSwipeGestureLatestConfig)

local swipeStartThreshold = game:DefineFastInt("AppChatSwipeStartThreshold", 10)
local swipeCompleteThreshold = game:DefineFastInt("AppChatSwipeCompleteThreshold", 50)
local swipeMaxVerticalDrift = game:DefineFastInt("AppChatSwipeMaxVerticalDrift", 35)
local defineFastFlag = game:DefineFastFlag("AppChatGlobalSwipeTracking", false)

local currentCurrent

local options = {
	frequency = 4,
	dampingRatio = 0.8,
}

local v = {
	onSwipeComplete = function() end,
	direction = SwipeDirection.Right,
	swipeStartThreshold = swipeStartThreshold,
	swipeCompleteThreshold = swipeCompleteThreshold,
	swipeMaxVerticalDrift = swipeMaxVerticalDrift,
}

local function useSwipeGesture(p)
	local current = Cryo.Dictionary.union(v, p)
	local ref = React.useRef(current)
	if FFlagAppChatSwipeGestureLatestConfig then
		ref.current = current
	end

	local swipeOffset, fn = ReactOtter.useAnimatedBinding(0)
	local swipeProgress = React.useMemo(function()
		return swipeOffset:map(function(value: number)
			return math.clamp(value / current.swipeCompleteThreshold, 0, 1)
		end)
	end, { swipeOffset, current.swipeCompleteThreshold })

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(Vector2.zero)
	local ref5 = React.useRef(false)

	local result = React.useMemo(function()
		local function getActiveInput()
			return ref2.current
		end
		local function startSwipe(current, callback)
			if defineFastFlag then
				currentCurrent = current
			end
			ref2.current = current
			ref4.current = Vector2.new(current.Position.X, current.Position.Y)
			ref3.current = current.Changed:Connect(function()
				callback()
			end)
		end
		local function disconnectInputListener() -- 1 equivalent call inferred from this helper
			if ref3.current then
				ref3.current:Disconnect()
				ref3.current = nil
			end
		end
		local function resetSwipe()
			if defineFastFlag and currentCurrent == ref2.current then
				currentCurrent = nil
			end
			ref2.current = nil
			ref5.current = false
			disconnectInputListener() -- inferred equivalent call
			fn(ReactOtter.spring(0, options))
		end
		local function isPastCompleteThreshold() -- 2 equivalent calls inferred from this helper
			return ref5.current
		end
		local function setOffset(p: number)
			local current = ref.current
			fn(ReactOtter.spring(p, options))
			if not isPastCompleteThreshold() and current.swipeCompleteThreshold < p then -- inferred equivalent call
				ref5.current = true
				if current.onSwipeThresholdReached then
					current.onSwipeThresholdReached()
				end
			elseif isPastCompleteThreshold() and p <= current.swipeCompleteThreshold then -- inferred equivalent call
				ref5.current = false
			end
		end
		return {
			getActiveInput = getActiveInput,
			setOffset = setOffset,
			isPastCompleteThreshold = isPastCompleteThreshold,
			startSwipe = startSwipe,
			resetSwipe = resetSwipe,
			disconnectInputListener = disconnectInputListener,
		}
	end, { fn })

	local callback = React.useCallback(function()
		local current = ref.current
		local activeInput = result.getActiveInput()
		if not activeInput then
			return
		end

		if
			activeInput.UserInputState == Enum.UserInputState.End
			or activeInput.UserInputState == Enum.UserInputState.Cancel
		then
			if result.isPastCompleteThreshold() then
				current.onSwipeComplete()
			end
			result.resetSwipe()
			return
		end

		local vector2 = Vector2.new(activeInput.Position.X, activeInput.Position.Y)
		local vector = vector2 - ref4.current
		local v = if current.direction == SwipeDirection.Right then vector.X else -vector.X
		local y = math.abs(vector.Y)

		if v < current.swipeStartThreshold or y > current.swipeMaxVerticalDrift then
			result.setOffset(0)
			return
		end

		local offset = math.max(0, v)
		result.setOffset(offset)
	end, { result })

	React.useEffect(function()
		return result.resetSwipe
	end, { result.resetSwipe })

	local onInputBegan = React.useCallback(function(_, input)
		if defineFastFlag and currentCurrent ~= nil then
			return
		end

		if result.getActiveInput() ~= nil then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			result.startSwipe(input, callback)
		end
	end, { result, callback })

	return React.useMemo(function()
		return {
			swipeOffset = swipeOffset,
			swipeProgress = swipeProgress,
			onInputBegan = onInputBegan,
		}
	end, { swipeOffset, swipeProgress, onInputBegan })
end

return useSwipeGesture