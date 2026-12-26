local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local UIBloxConfig = require(parent4.UIBloxConfig)

local React = require(parent5.React)
local LuauPolyfill = require(parent5.LuauPolyfill)
local Object = LuauPolyfill.Object
local Foundation = require(parent5.Foundation)

local useStyle = require(parent4.Core.Style.useStyle)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)

local IconSize = require(parent3.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.ImageSet.getIconSize)
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local KeyLabel = require(parent3.Menu.KeyLabel.KeyLabel)

local ProgressIconAnimated = require(script.Parent.ProgressIconAnimated)
local Types = require(script.Parent.Types)

local options = {
	iconLabelGap = 6,
	actionTextSpacingLeading = 12,
	size = UDim2.fromOffset(0, 0),
	automaticSize = Enum.AutomaticSize.XY,
}

local options2 = {
	hasProgress = false,
	animationTriggerTime = 0.3,
	animationKeyHoldingTime = 1.5,
	animationCoolDownTime = 0.75,
}

local function renderIcon(p, style)
	local layoutOrder = p.layoutOrder
	local itemProps = p.itemProps
	local tokens = Foundation.Hooks.useTokens()

	local v
	if UIBloxConfig.useTokenizedShortcutBar then
		v = tokens.Size.Size_600
	else
		v = getIconSize(IconSize.Medium)
	end
	local hasProgress = itemProps.hasProgress

	local props
	if hasProgress then
		props = itemProps
	end

	local icon = itemProps.icon

	local x
	local isEnumItem = typeof(icon) == "EnumItem"
	local flag = typeof(icon) == "table" and #icon > 0

	if isEnumItem or flag then
		x = Enum.AutomaticSize.X
	end

	local element

	if isEnumItem then
		element = React.createElement(KeyLabel, {
			keyCode = icon,
			iconThemeKey = "IconEmphasis",
		})
	elseif flag then
		local children = {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
		}
		for layoutOrder2, keyCode in icon do
			children["KeyLabel" .. layoutOrder2] = React.createElement(KeyLabel, {
				keyCode = keyCode,
				LayoutOrder = layoutOrder2,
				iconThemeKey = "IconEmphasis",
			})
		end
		element = React.createElement("Frame", {
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
		}, children)
	else
		element = React.createElement(ImageSetComponent.Label, {
			Size = UDim2.fromScale(1, 1),
			Image = icon,
			ImageColor3 = style.Theme.TextEmphasis.Color,
			ImageTransparency = style.Theme.TextEmphasis.Transparency,
			BackgroundTransparency = 1,
		})
	end

	return React.createElement("Frame", {
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(v, v),
		AutomaticSize = x,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		ProgressIcon = if hasProgress then React.createElement(ProgressIconAnimated, props) else nil,

		Image = if hasProgress then nil else element,
	})
end

local function Shortcut(p)
	local result = Object.assign({}, options, p)
	local itemProps = Object.assign({}, options2, result.publicProps)

	local style = useStyle()
	local tokens = Foundation.Hooks.useTokens()
	local layoutOrder = result.index

	return React.createElement("Frame", {
		LayoutOrder = layoutOrder,
		Size = if UIBloxConfig.enableShortcutCustomization then result.size else UDim2.fromOffset(0, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutomaticSize = if UIBloxConfig.enableShortcutCustomization then result.automaticSize else Enum.AutomaticSize.XY,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, result.iconLabelGap),
		}),
		ActionText = if itemProps.actionText
			then React.createElement("Frame", {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, result.actionTextSpacingLeading),
				}),
				Label = React.createElement(GenericTextLabel, {
					Size = UDim2.fromOffset(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					Text = itemProps.actionText,
					colorStyle = style.Theme.TextEmphasis,
					fontStyle = style.Font.SubHeader1,
					BackgroundTransparency = 1,
				}),
			})
			else nil,

		Icon = if UIBloxConfig.enableShortcutCustomization and result.renderIcon
			then result.renderIcon({ layoutOrder = 2 })
			else renderIcon({
				layoutOrder = 2,
				itemProps = itemProps,
			}, style),
		LabelText = React.createElement(GenericTextLabel, {
			LayoutOrder = 3,
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			Text = itemProps.text,
			TextSize = if UIBloxConfig.enableShortcutCustomization and result.labelTextSize
				then result.labelTextSize
				elseif UIBloxConfig.useTokenizedShortcutBar then tokens.FontSize.FontSize_50
				else nil,
			colorStyle = if UIBloxConfig.enableShortcutCustomization and result.labelColorStyle
				then result.labelColorStyle
				else style.Theme.TextEmphasis,
			fontStyle = if UIBloxConfig.enableShortcutCustomization and result.labelFontStyle
				then result.labelFontStyle
				else style.Font.SubHeader1,
			BackgroundTransparency = 1,
		}),
	})
end

return Shortcut