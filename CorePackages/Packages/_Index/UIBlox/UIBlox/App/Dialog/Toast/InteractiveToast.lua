local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local Images = require(parent4.App.ImageSet.Images)
local withStyle = require(parent4.Core.Style.withStyle)
local SpringAnimatedItem = require(parent4.Utility.SpringAnimatedItem)
local ButtonType = require(parent3.Button.Enum.ButtonType)

local ToastFrame = require(parent.ToastFrame)
local ToastIcon = require(parent.ToastIcon)
local ToastText = require(parent.ToastText)

local springOptions = {
	dampingRatio = 1,
	frequency = 4,
}

local component_assetscircle_21 = Images["component_assets/circle_21"]
local rect = Rect.new(10, 10, 11, 11)

local InteractiveToast = Roact.PureComponent:extend("InteractiveToast")

InteractiveToast.validateProps = t.strictInterface({
	anchorPoint = t.optional(t.Vector2),

	buttonProps = t.optional(t.strictInterface({
		buttonDimensions = t.Vector2,

		buttonText = t.string,

		onActivated = t.callback,

		buttonType = t.optional(ButtonType.isEnumValue),
	})),
	iconProps = t.optional(ToastIcon.validateProps),

	iconChildren = t.optional(t.table),

	isCompact = t.optional(t.boolean),

	layoutOrder = t.optional(t.integer),
	padding = t.optional(t.numberMin(0)),

	position = t.optional(t.UDim2),
	pressed = t.optional(t.boolean),
	pressedScale = t.number,

	size = t.UDim2,
	subtitleTextProps = t.optional(ToastText.validateProps),
	textFrameSize = t.optional(t.UDim2),
	titleTextProps = ToastText.validateProps,
})

InteractiveToast.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	layoutOrder = 1,
	position = UDim2.new(0.5, 0, 0.5, 0),
	pressedScale = 0.95,
	size = UDim2.new(1, 0, 1, 0),
}

function InteractiveToast:render()
	return withStyle(function(p)
		local theme = p.Theme

		return Roact.createElement(ImageSetComponent.Label, {
			AnchorPoint = self.props.anchorPoint,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = component_assetscircle_21,
			ImageColor3 = theme.BackgroundUIDefault.Color,
			ImageTransparency = theme.BackgroundUIDefault.Transparency,
			LayoutOrder = self.props.layoutOrder,
			Position = self.props.position,
			ScaleType = Enum.ScaleType.Slice,
			Size = self.props.size,
			SliceCenter = rect,
		}, {
			Scaler = Roact.createElement(SpringAnimatedItem.AnimatedUIScale, {
				springOptions = springOptions,
				animatedValues = {
					scale = self.props.pressed and self.props.pressedScale or 1,
				},
				mapValuesToProps = function(props)
					return { Scale = props.scale }
				end,
			}),
			ToastFrame = Roact.createElement(ToastFrame, {
				buttonProps = self.props.buttonProps,
				iconProps = self.props.iconProps,
				iconChildren = self.props.iconChildren,
				isCompact = self.props.isCompact,
				padding = self.props.padding,
				subtitleTextProps = self.props.subtitleTextProps,
				textFrameSize = self.props.textFrameSize,
				titleTextProps = self.props.titleTextProps,
			}),
		})
	end)
end

return InteractiveToast