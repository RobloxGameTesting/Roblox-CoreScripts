local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local ImageSetComponent = require(parent2.ImageSet.ImageSetComponent)
local validateImage = require(parent2.ImageSet.Validator.validateImage)
local withStyle = require(parent2.Style.withStyle)

local HoverButtonBackground = Roact.PureComponent:extend("HoverButtonBackground")

HoverButtonBackground.validateProps = t.strictInterface({
	sidePadding = t.optional(t.number),

	image = t.optional(validateImage),

	sliceCenter = t.optional(t.Rect),
})

function HoverButtonBackground:render()
	local v = if self.props.sidePadding
		then UDim2.new(self.props.sidePadding, UDim.new()) + UDim2.new(self.props.sidePadding, UDim.new())
		else UDim2.new()

	return withStyle(function(p)
		local backgroundOnHover = p.Theme.BackgroundOnHover

		return Roact.createElement(ImageSetComponent.Label, {
			Size = UDim2.fromScale(1, 1) + v,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = if self.props.image then nil else backgroundOnHover.Color,
			BackgroundTransparency = if self.props.image then 1 else backgroundOnHover.Transparency,
			Image = self.props.image,
			ImageColor3 = backgroundOnHover.Color,
			ImageTransparency = backgroundOnHover.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = self.props.sliceCenter,
		}, {
			corner =
				if self.props.image then nil else Roact.createElement("UICorner", {
					CornerRadius = UDim.new(0, 8),
				}),
		})
	end)
end

return HoverButtonBackground