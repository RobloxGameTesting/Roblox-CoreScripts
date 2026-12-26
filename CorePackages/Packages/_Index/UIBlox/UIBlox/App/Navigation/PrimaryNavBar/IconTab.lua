local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object

local useStyle = require(parent3.Core.Style.useStyle)
local Label = require(parent3.Core.ImageSet.ImageSetComponent).Label
local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local Placement = require(parent.Enum.Placement)
local ControlState = require(parent3.Core.Control.Enum.ControlState)
local IconSize = require(parent3.App.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.App.ImageSet.getIconSize)

local HorizontalContainer = require(script.Parent.HorizontalContainer)

local Types = require(script.Parent.Types)

local Constants = require(script.Parent.Constants)

local v = {
	selected = false,
	controlState = ControlState.Default,
	padding = {
		left = Constants.ICON_TAB_ITEM_PADDING_LEFT,
		right = Constants.ICON_TAB_ITEM_PADDING_RIGHT,
	},
}

local function IconTab(p)
	local result = Object.assign({}, v, p)
	local item = result.item
	local isSelectedPressed = result.controlState == ControlState.SelectedPressed
	local selected = result.selected
	local style = useStyle()

	local v2 = if selected then style.Tokens.Color.Content.Emphasis else style.Tokens.Color.Content.Default
	local iconSize = getIconSize(IconSize.Medium, style)
	local yOffset = Constants.ICON_TAB_HEIGHT - Constants.ICON_TAB_PADDING * 2
	assert(item.icon == nil or item.iconComponent == nil, "icon or iconComponent cannot be assigned at same time")
	local ICON_TAB_ITEM_ICON_TITLE_SPACING
	if item.icon ~= nil or item.iconComponent ~= nil then
		ICON_TAB_ITEM_ICON_TITLE_SPACING = Constants.ICON_TAB_ITEM_ICON_TITLE_SPACING
	else
		ICON_TAB_ITEM_ICON_TITLE_SPACING = 0
	end

	return HorizontalContainer({
		size = UDim2.new(0, 0, 0, Constants.ICON_TAB_HEIGHT),
		automaticSize = Enum.AutomaticSize.X,
		roundedBackgroundSize = UDim2.new(1, -(Constants.ICON_TAB_PADDING * 2), 0, yOffset),
		roundedBackgroundPosition = UDim2.fromOffset(Constants.ICON_TAB_PADDING, Constants.ICON_TAB_PADDING),
		roundedBackgroundColor = style.Theme.Divider.Color,
		roundedBackgroundTransparency = Constants.ICON_TAB_SELECTED_TRANSPARENCY,
		spacing = ICON_TAB_ITEM_ICON_TITLE_SPACING,
		padding = result.padding,
		showRoundedBackground = if item.showRoundedBackground ~= nil then item.showRoundedBackground else selected,
		showOverlay = if item.showOverlay ~= nil then item.showOverlay else isSelectedPressed,
	}, {
		Icon = if item.icon ~= nil
			then React.createElement(Label, {
				Size = UDim2.new(0, iconSize, 0, iconSize),
				LayoutOrder = 1,
				Image = item.icon,
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = v2.Color3,
				ImageTransparency = v2.Transparency,
			})
			elseif item.iconComponent ~= nil then React.createElement(
				"Frame",
				{
					Size = UDim2.new(0, iconSize, 0, iconSize),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				},
				React.createElement(item.iconComponent, {
					placement = Placement.Bottom,
					selected = selected,
					pressed = isSelectedPressed,
					hovered = false,
				})
			)
			else nil,

		Title = React.createElement(GenericTextLabel, {
			LayoutOrder = 2,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = item.title,
			fluidSizing = false,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			colorStyle = {
				Color = if selected then style.Theme.TextEmphasis.Color else style.Theme.TextDefault.Color,
				Transparency = 0,
			},
			fontStyle = style.Tokens.Typography.HeadingSmall,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
		}),
	})
end

return IconTab