local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Roact = require(parent.Roact)

local UIBlox = require(parent.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local validateImage = UIBlox.Core.ImageSet.Validator.validateImage
local withStyle = UIBlox.Core.Style.withStyle

local t = require(parent.t)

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

		return Roact.createElement(ImageSetLabel, {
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