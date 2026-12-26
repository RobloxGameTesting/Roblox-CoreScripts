local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local PaginationSize = require(Foundation.Enums.PaginationSize)

local useTokens = require(Foundation.Providers.Style.useTokens)

local Wrappers = require(Foundation.Utility.Wrappers)
local Connection = Wrappers.Connection
local Instance = Wrappers.Instance
local Signal = Wrappers.Signal

local paginationSlotsUtils = require(script.Parent.paginationSlotsUtils)

local function usePaginationAnimatedHighlight(current: string?, p, byCurrent, p2, p3)
	local tokens = useTokens()
	local time_100 = tokens.Time.Time_100

	local highlightPosition, fn = ReactOtter.useAnimatedBinding(0)

	local highlightWidth, fn2 = ReactOtter.useAnimatedBinding(0)

	local activeItemHeight, setActiveItemHeight = React.useBinding(0)
	local isVisible, setIsVisible = React.useBinding(false)

	local ref = React.useRef(current)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)

	local function resetTransitionState(flag: boolean) -- 1 equivalent call inferred from this helper
		if ref4.current then
			task.cancel(ref4.current)
			ref4.current = nil
		end
		ref2.current = false
		if flag then
			ref3.current = false
		end
	end

	local callback = React.useCallback(function()
		if ref4.current then
			task.cancel(ref4.current)
		end

		ref2.current = true
		ref4.current = task.delay(time_100, function()
			ref4.current = nil
			ref2.current = false

			if ref3.current then
				ref3.current = false
				local current = ref5.current
				if current then
					current()
				end
			end
		end)
	end, { time_100 })

	local updateHighlight = React.useCallback(function(p4, flag: boolean?): boolean
		if p4.current and p.current then
			local x = p4.current.AbsolutePosition.X
			local x2 = p.current.AbsolutePosition.X
			local difference = x - x2
			local x3 = p4.current.AbsoluteSize.X
			local y = p4.current.AbsoluteSize.Y

			if x3 <= 0 or y <= 0 then
				setIsVisible(false)
				return false
			end

			if flag and ref2.current then
				ref3.current = true
				return false
			end

			if flag then
				fn2(ReactOtter.instant(x3))
				fn(ReactOtter.instant(difference))
			else
				ref3.current = false
				callback()
				local v = {
					easingStyle = Enum.EasingStyle.Linear,
					duration = time_100,
				}
				fn(ReactOtter.ease(difference, v))
				fn2(ReactOtter.ease(x3, v))
			end

			setActiveItemHeight(y)
			setIsVisible(true)
			return true
		end

		setIsVisible(false)
		return false
	end, { time_100, p, callback })

	local current2 = React.useCallback(function()
		if current then
			local entry = byCurrent[current]
			if entry then
				updateHighlight(entry, true)
			end
		end
	end, { current, byCurrent, updateHighlight })

	React.useLayoutEffect(function()
		if current then
			local entry = byCurrent[current]
			local flag = current == ref.current

			if not flag then
				resetTransitionState(true) -- inferred equivalent call
			end

			if entry and entry.current and p.current then
				updateHighlight(entry, flag)
			else
				setIsVisible(false)
			end

			ref.current = current
		else
			setIsVisible(false)
			ref.current = nil
		end
	end, { current, byCurrent, updateHighlight, p2, p3 })

	React.useEffect(function()
		if current then
			local entry = byCurrent[current]

			if entry and entry.current and p.current then
				local result = Signal.Connect(
					Instance.GetPropertyChangedSignal(entry.current, "AbsoluteSize"),
					current2
				)
				local result2 = Signal.Connect(
					Instance.GetPropertyChangedSignal(entry.current, "AbsolutePosition"),
					current2
				)
				local result3 = Signal.Connect(
					Instance.GetPropertyChangedSignal(p.current, "AbsoluteSize"),
					current2
				)
				local result4 = Signal.Connect(
					Instance.GetPropertyChangedSignal(p.current, "AbsolutePosition"),
					current2
				)

				return function()
					Connection.Disconnect(result)
					Connection.Disconnect(result2)
					Connection.Disconnect(result3)
					Connection.Disconnect(result4)
				end
			end
		end

		return function() end
	end, { current, byCurrent, current2 })

	React.useEffect(function()
		ref5.current = current2
	end, { current2 })

	React.useEffect(function()
		return function()
			if ref4.current then
				task.cancel(ref4.current)
				ref4.current = nil
			end
		end
	end, {})

	return {
		activeItemHeight = activeItemHeight,
		highlightPosition = highlightPosition,
		highlightWidth = highlightWidth,
		isVisible = isVisible,
		updateHighlight = updateHighlight,
	}
end

return usePaginationAnimatedHighlight