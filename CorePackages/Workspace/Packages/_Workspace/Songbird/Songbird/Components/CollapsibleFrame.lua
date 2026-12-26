local Songbird = script:FindFirstAncestor("Songbird")

local Foundation = require(Songbird.Parent.Foundation)
local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)
local ReactOtter = require(Songbird.Parent.ReactOtter)

local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local usePrevious = ReactUtils.usePrevious
local useAnimatedBinding = ReactOtter.useAnimatedBinding

local options = {
	stiffness = 300,
	damping = 30,
	mass = 1,
}

local _ = { isCollapsed = false }

local function CollapsibleFrame(props)
	local previous = usePrevious(props.isCollapsed)
	local maxSize, setMaxSize = useBinding(Vector2.new(math.huge, math.huge))
	local alpha, fn = useAnimatedBinding(if props.isCollapsed then 0 else 1)

	local callback = useCallback(function(scrollingFrame)
		setMaxSize(scrollingFrame.AbsoluteCanvasSize)
	end, {})

	useEffect(function()
		if previous ~= nil then
			if not props.isCollapsed and previous then
				fn(ReactOtter.spring(1, options))
			elseif props.isCollapsed and not previous then
				fn(ReactOtter.spring(0, options))
			end
		end
	end, { props.isCollapsed, previous })

	local maxSize2 = React.joinBindings({
		maxSize = maxSize,
		alpha = alpha,
	}):map(function(value): Vector2
		local y = math.max(value.maxSize.Y * value.alpha, 0)

		return Vector2.new(math.huge, y)
	end)

	return React.createElement(Foundation.View, {
		tag = "size-full clip",
		sizeConstraint = { MaxSize = maxSize2 },
	}, {
		ScrollingFrame = React.createElement("ScrollingFrame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			CanvasSize = UDim2.fromScale(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ClipsDescendants = true,
			ScrollingEnabled = false,
			HorizontalScrollBarInset = Enum.ScrollBarInset.None,
			ScrollBarImageTransparency = 1,
			Selectable = false,
			[React.Change.AbsoluteCanvasSize] = callback,
		}, {
			Container = React.createElement(
				Foundation.View,
				{ tag = "auto-y size-full-0" },
				props.children
			),
		}),
	})
end

return CollapsibleFrame