local App = script:FindFirstAncestor("App")
local parent = App.Parent
local core = parent.Core
local parent2 = parent.Parent

local t = require(parent2.t)
local Roact = require(parent2.Roact)

local ControlState = require(core.Control.Enum.ControlState)
local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local withStyle = require(core.Style.withStyle)
local getContentStyle = require(core.Button.getContentStyle)
local getIconSize = require(App.ImageSet.getIconSize)
local ImageSetComponent = require(parent.Core.ImageSet.ImageSetComponent)
local IconSize = require(App.ImageSet.Enum.IconSize)
local validateFontInfo = require(parent.Core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent.Core.Style.Validator.validateTypographyInfo)
local validateColorInfo = require(parent.Core.Style.Validator.validateColorInfo)

local PlayerContext = Roact.PureComponent:extend("PlayerContext")

local v = { [ControlState.Default] = "TextDefault" }

local v2 = {
	[ControlState.Default] = "IconOnHover",
	[ControlState.Hover] = "IconDefault",
}

local function doesNotUseScale(vector)
	if vector.X.Scale ~= 0 or vector.Y.Scale ~= 0 then
		return false, "Only Offset values are allowed"
	end

	return true
end

PlayerContext.validateProps = t.strictInterface({
	text = t.optional(t.string),

	icon = t.optional(t.union(t.string, t.table)),

	iconSize = t.optional(t.intersection(t.UDim2, doesNotUseScale)),

	iconColor = t.optional(t.Color3),

	iconTransparency = t.optional(t.number),

	onActivated = t.optional(t.callback),

	Selectable = t.optional(t.boolean),

	fontStyle = t.optional(t.union(validateFontInfo, validateTypographyInfo)),

	textHeight = t.optional(t.number),

	textColorStyle = t.optional(validateColorInfo),

	iconPadding = t.optional(t.number),

	iconTextSpacing = t.optional(t.number),

	layoutOrder = t.optional(t.number),

	horizontalAlignment = t.optional(t.EnumItem),

	textXAlignment = t.optional(t.EnumItem),
})

PlayerContext.defaultProps = {
	text = "",
	icon = nil,
	Selectable = true,
	iconSize = UDim2.fromOffset(getIconSize(IconSize.Small), getIconSize(IconSize.Small)),
	textHeight = 28,
	iconPadding = 4,
	iconTextSpacing = 4,
	layoutOrder = 1,
	horizontalAlignment = Enum.HorizontalAlignment.Left,
	textXAlignment = Enum.TextXAlignment.Left,
}

function PlayerContext:init()
	self.state = {}
end

function PlayerContext:render()
	local controlState = self.state.controlState
	local text = self.props.text
	local icon = self.props.icon
	local iconSize = self.props.iconSize
	local horizontalAlignment = self.props.horizontalAlignment

	local onActivated = self.props.onActivated

	return withStyle(function(p)
		local contentStyle = getContentStyle(v2, controlState, p)
		local contentStyle2 = getContentStyle(v, controlState, p)
		local contentStyle3 = onActivated and contentStyle or contentStyle2
		local transparency = self.props.iconTransparency
		if not self.props.iconTransparency then
			if self.props.iconColor then
				transparency = 0
			else
				transparency = contentStyle3.Transparency
			end
		end

		local color = self.props.iconColor
		if not self.props.iconColor then
			color = contentStyle3.Color
		end

		local textHeight = self.props.textHeight

		local textColorStyle = self.props.textColorStyle or (if onActivated then contentStyle else contentStyle2)

		local iconPadding = self.props.iconPadding
		local iconTextSpacing = self.props.iconTextSpacing

		local xOffset = iconSize.X.Offset + iconPadding * 2
		local yOffset = iconSize.Y.Offset + iconPadding * 2

		local fontStyle = self.props.fontStyle or p.Font.CaptionHeader
		return Roact.createElement("ImageButton", {
			Size = UDim2.new(1, 0, 0, textHeight),
			BackgroundTransparency = 1,
			Selectable = self.props.Selectable,
			Active = if onActivated then true else false,
			LayoutOrder = self.props.layoutOrder,
			[Roact.Event.Activated] = onActivated,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = horizontalAlignment,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, iconTextSpacing),
			}),
			IconFrame = icon and Roact.createElement("Frame", {
				Size = UDim2.fromOffset(xOffset, yOffset),
				BackgroundTransparency = 1,
			}, {
				layout = Roact.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				icon = Roact.createElement(ImageSetComponent.Label, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = iconSize,
					BackgroundTransparency = 1,
					Image = icon,
					ImageColor3 = color,
					ImageTransparency = transparency,
				}),
			}),
			Text = text and Roact.createElement(GenericTextLabel, {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, if icon then -(xOffset + iconTextSpacing) else 0, 0, 0),
				Text = text,
				TextWrapped = true,
				TextXAlignment = self.props.textXAlignment,
				fontStyle = fontStyle,
				colorStyle = textColorStyle,
				LayoutOrder = 2,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
		})
	end)
end

return PlayerContext