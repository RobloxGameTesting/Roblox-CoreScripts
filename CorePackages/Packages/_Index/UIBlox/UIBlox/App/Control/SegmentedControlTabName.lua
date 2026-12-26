local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local core = parent3.Core
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)

local Interactable = require(core.Control.Interactable)

local ControlState = require(core.Control.Enum.ControlState)
local getContentStyle = require(core.Button.getContentStyle)

local withStyle = require(parent3.Core.Style.withStyle)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local Skeleton = Foundation.Skeleton
local IconSize = require(parent3.App.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.App.ImageSet.getIconSize)
local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local validateFontInfo = require(parent3.Core.Style.Validator.validateFontInfo)

local validateImage = require(core.ImageSet.Validator.validateImage)

local SegmentedControlTabName = Roact.PureComponent:extend("SegmentedControlTabName")

function SegmentedControlTabName:init()
	self.state = { controlState = ControlState.Initialize }

	function self.onStateChanged(p, controlState)
		self:setState({ controlState = controlState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, controlState)
		end
	end
end

local interface = t.interface({ [ControlState.Default] = t.string })

SegmentedControlTabName.validateProps = t.interface({
	icon = t.optional(validateImage),

	text = t.optional(t.string),

	fontStyle = t.optional(validateFontInfo),

	textStateColorMap = t.optional(interface),

	iconStateColorMap = t.optional(interface),

	isDisabled = t.optional(t.boolean),

	isLoading = t.optional(t.boolean),

	onActivated = t.callback,

	onStateChanged = t.optional(t.callback),

	userInteractionEnabled = t.optional(t.boolean),

	isSelectedStyle = t.optional(t.boolean),
})

SegmentedControlTabName.defaultProps = {
	isDisabled = false,
	isLoading = false,
	isSelectedStyle = false,
	SliceCenter = Rect.new(8, 8, 9, 9),
	textStateColorMap = {
		[ControlState.Default] = "TextDefault",
		[ControlState.Hover] = "TextEmphasis",
	},
	buttonStateColorMap = { [ControlState.Default] = "SecondaryContent" },
}

function SegmentedControlTabName:render()
	return withStyle(function(p)
		local controlState = self.state.controlState

		local text = self.props.text
		local icon = self.props.icon
		local isLoading = self.props.isLoading
		local isDisabled = self.props.isDisabled

		local buttonStateColorMap = self.props.buttonStateColorMap
		local contentStateColorMap = self.props.contentStateColorMap
		local textStateColorMap = self.props.textStateColorMap or contentStateColorMap
		local iconStateColorMap = self.props.iconStateColorMap or contentStateColorMap

		if isLoading then
			isDisabled = true
		end

		local currentControlState = controlState
		if self.props.isDisabled then
			currentControlState = ControlState.Disabled
		elseif self.props.isSelectedStyle then
			currentControlState = ControlState.Hover
		end
		local contentStyle = getContentStyle(buttonStateColorMap, controlState, p)
		local contentStyle2 = text and getContentStyle(textStateColorMap, currentControlState, p)
		local contentStyle3 = icon and getContentStyle(iconStateColorMap, controlState, p)
		local fontStyle = self.props.fontStyle or p.Font.Header2

		local children

		if isLoading then
			children = {
				isLoadingShimmer = Roact.createElement(Skeleton, { Size = UDim2.fromScale(1, 1) }),
			}
		else
			local v = self.props[Roact.Children] or {
				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 5),
				}),
				Icon = icon and Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.new(0, getIconSize(IconSize.Medium), 0, getIconSize(IconSize.Medium)),
					BackgroundTransparency = 1,
					Image = icon,
					ImageColor3 = contentStyle3.Color,
					ImageTransparency = contentStyle3.Transparency,
					LayoutOrder = 1,
				}) or nil,
				Text = text and Roact.createElement(GenericTextLabel, {
					AutomaticSize = Enum.AutomaticSize.X,
					TextTruncate = Enum.TextTruncate.AtEnd,
					BackgroundTransparency = 1,
					Text = text,
					fontStyle = fontStyle,
					colorStyle = contentStyle2,
					LayoutOrder = 2,
				}) or nil,
			}
			children = v
		end

		return Roact.createElement(
			Interactable,
			Cryo.Dictionary.join(self.props, {
				icon = Cryo.None,
				text = Cryo.None,
				buttonStateColorMap = Cryo.None,
				contentStateColorMap = Cryo.None,
				textStateColorMap = Cryo.None,
				iconStateColorMap = Cryo.None,
				onActivated = Cryo.None,
				isLoading = Cryo.None,
				isSelectedStyle = Cryo.None,
				[Roact.Children] = Cryo.None,
				isDisabled = isDisabled,
				onStateChanged = self.onStateChanged,
				userInteractionEnabled = self.props.userInteractionEnabled,
				Image = Cryo.None,
				ScaleType = Enum.ScaleType.Slice,
				ImageColor3 = contentStyle.Color,
				ImageTransparency = contentStyle.Transparency,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				[Roact.Event.Activated] = self.props.onActivated,
			}),
			{
				ButtonContent = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
				}, children),
			}
		)
	end)
end

return SegmentedControlTabName