local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Roact = require(parent4.Roact)
local t = require(parent3.Parent.t)
local SlidingDirection = require(parent.Enum.SlidingDirection)
local SpringAnimatedItem = require(parent3.Utility.SpringAnimatedItem)

local springOptions = {
	dampingRatio = 1,
	frequency = 4,
}

local SlidingContainer = Roact.PureComponent:extend("SlidingContainer")

local udims = {
	[SlidingDirection.Up] = UDim2.new(0, 0, 1, 0),

	[SlidingDirection.Down] = UDim2.new(0, 0, -1, 0),

	[SlidingDirection.Left] = UDim2.new(1, 0, 0, 0),

	[SlidingDirection.Right] = UDim2.new(-1, 0, 0, 0),
}

SlidingContainer.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),
	onComplete = t.optional(t.callback),
	show = t.optional(t.boolean),
	slidingDirection = SlidingDirection.isEnumValue,
	springOptions = t.optional(t.table),
	[Roact.Children] = t.optional(t.table),
})

SlidingContainer.defaultProps = { springOptions = springOptions }

function SlidingContainer:render()
	local show = self.props.show
	local slidingDirection = self.props.slidingDirection

	return Roact.createElement(SpringAnimatedItem.AnimatedFrame, {
		springOptions = self.props.springOptions,
		animatedValues = {
			step = if show then 0 else 1,
		},
		mapValuesToProps = function(props)
			local udim = udims[slidingDirection]
			return {
				Position = UDim2.new(udim.X.Scale * props.step, 0, udim.Y.Scale * props.step, 0),
			}
		end,
		regularProps = {
			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,
			Position = show and udims[slidingDirection] or UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
		},
		onComplete = self.props.onComplete,
		[Roact.Children] = self.props[Roact.Children],
	})
end

return SlidingContainer