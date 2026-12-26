local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Orientation = require(Foundation.Enums.Orientation)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Wrappers = require(Foundation.Utility.Wrappers)
local Connection = Wrappers.Connection
local Instance = Wrappers.Instance
local Signal = Wrappers.Signal

local function useAnimatedHighlightByOrientation(p, current, p2, byCurrent, options)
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

	local position, fn = ReactOtter.useAnimatedBinding(0, callback)
	local size, fn2 = ReactOtter.useAnimatedBinding(0)
	local crossSize, setCrossSize = React.useBinding(0)

	local callback2 = React.useCallback(function(p3)
		if p3.current and p2.current then
			local offset = p3.current.AbsolutePosition - p2.current.AbsolutePosition
			local absoluteSize = p3.current.AbsoluteSize
			if p == Orientation.Vertical then
				offset = Vector2.new(offset.Y, offset.X)
				absoluteSize = Vector2.new(absoluteSize.Y, absoluteSize.X)
			end

			if current == ref2.current then
				fn2((ReactOtter.instant(absoluteSize.X)))
				fn((ReactOtter.instant(offset.X)))
			else
				fn(ReactOtter.ease(offset.X, result))
				fn2(ReactOtter.ease(absoluteSize.X, result))
			end

			setCrossSize(absoluteSize.Y)
		end
	end, { result, current, p })

	React.useEffect(function()
		if current then
			local entry = byCurrent[current]
			local function animateHighlight()
				if entry then
					callback2(entry)
				end
			end

			if entry and entry.current and p2.current then
				local result = Signal.Connect(
					Instance.GetPropertyChangedSignal(entry.current, "AbsoluteSize"),
					animateHighlight
				)
				local result2 = Signal.Connect(
					Instance.GetPropertyChangedSignal(entry.current, "AbsolutePosition"),
					animateHighlight
				)
				local result3 = Signal.Connect(
					Instance.GetPropertyChangedSignal(p2.current, "AbsoluteSize"),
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
	end, { current, byCurrent, callback2 })

	React.useEffect(function()
		if current then
			local entry = byCurrent[current]
			if entry and entry.current and p2.current then
				callback2(entry)
			end
			ref.current = current
		end
	end, { current, byCurrent, callback2, table.unpack(options or {}) })

	return {
		crossSize = crossSize,
		position = position,
		size = size,
	}
end

return useAnimatedHighlightByOrientation