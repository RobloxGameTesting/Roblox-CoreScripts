local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Flags = require(Foundation.Utility.Flags)
local Orientation = require(Foundation.Enums.Orientation)
local Types = require(Foundation.Components.Types)
local useAnimatedHighlightByOrientation = require(Foundation.Utility.useAnimatedHighlightByOrientation)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Wrappers = require(Foundation.Utility.Wrappers)
local Connection = Wrappers.Connection
local Instance = Wrappers.Instance
local Signal = Wrappers.Signal

local function useAnimatedHighlight(current, p, byCurrent, ...)
	if Flags.FoundationAnimatedHighlightByOrientation then
		local animatedHighlightByOrientation = useAnimatedHighlightByOrientation(
			Orientation.Horizontal,
			current,
			p,
			byCurrent,
			{ ... }
		)
		return {
			activeItemHeight = animatedHighlightByOrientation.crossSize,
			highlightPosition = animatedHighlightByOrientation.position,
			highlightWidth = animatedHighlightByOrientation.size,
		}
	end

	local tokens = useTokens()
	local result = React.useMemo(function()
		return {
			easingStyle = tokens.Ease.StandardOut,
			duration = tokens.Time.Time_200,
		}
	end, { tokens })

	local ref = React.useRef(current)
	local ref2 = React.useRef(current)

	local callback = React.useCallback(function()
		ref2.current = ref.current
	end, {})

	local highlightPosition, fn = ReactOtter.useAnimatedBinding(0, callback)
	local highlightWidth, fn2 = ReactOtter.useAnimatedBinding(0)
	local activeItemHeight, setActiveItemHeight = React.useBinding(0)

	local callback2 = React.useCallback(function(p2)
		if p2.current and p.current then
			local x = p2.current.AbsolutePosition.X
			local x2 = p.current.AbsolutePosition.X
			local difference = x - x2
			local x3 = p2.current.AbsoluteSize.X

			if current == ref2.current then
				fn2((ReactOtter.instant(x3)))
				fn((ReactOtter.instant(difference)))
			else
				fn(ReactOtter.ease(difference, result))
				fn2(ReactOtter.ease(x3, result))
			end

			setActiveItemHeight(p2.current.AbsoluteSize.Y)
		end
	end, { result, current })

	React.useEffect(function()
		if current then
			local entry = byCurrent[current]
			local function animateHighlight()
				if entry then
					callback2(entry)
				end
			end

			if entry and entry.current and p.current then
				local result = Signal.Connect(
					Instance.GetPropertyChangedSignal(entry.current, "AbsoluteSize"),
					animateHighlight
				)
				local result2 = Signal.Connect(
					Instance.GetPropertyChangedSignal(entry.current, "AbsolutePosition"),
					animateHighlight
				)
				local result3 = Signal.Connect(
					Instance.GetPropertyChangedSignal(p.current, "AbsoluteSize"),
					animateHighlight
				)

				return function()
					Connection.Disconnect(result)
					Connection.Disconnect(result2)
					Connection.Disconnect(result3)
				end
			end
		end

		return function() end
	end, { current })

	React.useEffect(function()
		if current then
			local entry = byCurrent[current]
			if entry and entry.current and p.current then
				callback2(entry)
			end
			ref.current = current
		end
	end, { current, ... })

	return {
		activeItemHeight = activeItemHeight,
		highlightPosition = highlightPosition,
		highlightWidth = highlightWidth,
	}
end

return useAnimatedHighlight