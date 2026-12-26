local Songbird = script:FindFirstAncestor("Songbird")

local RunService = game:GetService("RunService")

local Cryo = require(Songbird.Parent.Cryo)
local Foundation = require(Songbird.Parent.Foundation)
local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)

local useCallback = React.useCallback
local useBinding = React.useBinding
local useState = React.useState
local useTokens = Foundation.Hooks.useTokens
local useEventConnection = ReactUtils.useEventConnection

local v = {
	speed = 20,
	direction = Enum.TextDirection.LeftToRight,
}

local function calculateInstances(x: number, x2: number): number -- 1 equivalent call inferred from this helper
	if x == 0 then
		return 2
	end

	local clamped = math.max(math.ceil(x2 / x) + 1, 2)
	if clamped ~= clamped then
		return 2
	end

	return clamped
end

local function MarqueeScroller(p)
	local joined = Cryo.Dictionary.join(v, p)

	local tokens = useTokens()
	local offset = if joined.padding then joined.padding else tokens.Margin.Large
	local isLeftToRight = joined.direction == Enum.TextDirection.LeftToRight

	local state, setState = useBinding(0)
	local state2, setState2 = useState(Vector2.new(math.huge, math.huge))
	local state3, setState3 = useState(Vector2.new(math.huge, math.huge))
	local x = state2.X + offset

	local callback = useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize)
	end, {})

	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize)
	end, {})

	local children = {}
	local instances = calculateInstances(state2.X, state3.X) -- inferred equivalent call

	for i = 1, instances do
		children[`Content{i}`] = React.createElement(Foundation.View, {
			tag = "auto-xy",
			onAbsoluteSizeChanged = if i == 1 then callback else nil,
			LayoutOrder = i,
		}, joined.children)
	end

	useEventConnection(RunService.Heartbeat, function(dt)
		if joined.speed > 0 then
			local v = state:getValue() + joined.speed * dt
			if v >= x then
				v -= x
			end
			setState(v)
		end
	end, { joined.speed, x })

	return React.createElement(Foundation.View, {
		tag = "size-full auto-y clip",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		LayoutOrder = joined.LayoutOrder,
	}, {
		Scroller = React.createElement(
			Foundation.View,
			{
				tag = "auto-xy row data-testid=scroller",
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, offset),
				},
				Position = state:map(function(xOffset: number): UDim2
					if isLeftToRight then
						return UDim2.new(0, xOffset * -1, 0, 0)
					end
					return UDim2.new(-1, xOffset, 0, 0)
				end),
			},
			children
		),
	})
end

return MarqueeScroller