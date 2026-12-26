local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local Text = Foundation.Text
local Icon = Foundation.Icon
local Badge = Foundation.Badge
local IconSize = Foundation.Enums.IconSize
local BadgeVariant = Foundation.Enums.BadgeVariant
local useTokens = Foundation.Hooks.useTokens
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens

local getLocalizedPrice = require(AvatarExperienceUIKit.ItemCard.Utils.getLocalizedPrice)

local FFlagAXDurablesFooter = AvatarExperienceFlags.FFlagAXDurablesFooter
local FFlagAXItemCardComponentsMemo = AvatarExperienceFlags.FFlagAXItemCardComponentsMemo
local FFlagAXIaBPlusExclusiveUpsell = AvatarExperienceFlags.FFlagAXIaBPlusExclusiveUpsell

local function renderIconTextPair(props)
	local children = {}

	if props.iconName then
		children[props.iconKey] = React.createElement(Icon, {
			name = props.iconName,
			style = props.resolvedColorStyle,
			size = IconSize.Small,
			LayoutOrder = props.iconLayoutOrder,
			testId = props.iconKey,
		})
	end

	children[props.textKey] = React.createElement(Text, {
		textStyle = props.resolvedColorStyle,
		fontStyle = props.tokens.Typography.BodyMedium,
		LayoutOrder = props.textLayoutOrder,
		Text = props.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextTruncate = Enum.TextTruncate.SplitWord,
	})

	return children
end

local function renderContentChildren(
	content,
	text: string,
	iconLayoutOrder: number,
	p: number,
	resolvedColorStyle,
	tokens,
	designTokens
)
	local icon, text2, text3, text4

	if content.type == "price" then
		icon = "robux"
		text2 = getLocalizedPrice(content.price)
		text3 = "RobuxIcon"
		text4 = "Amount"
	elseif content.type == "timedOption" then
		icon = content.icon
		text2 = content.text
		text3 = "TimedOptionIcon"
		text4 = "TimedOptionText"
	elseif content.type == "text" then
		icon = if FFlagAXIaBPlusExclusiveUpsell then content.icon else nil
		text2 = content.text
		text3 = FFlagAXIaBPlusExclusiveUpsell and "TextIcon" or "Text"
		text4 = "Text"
	else
		return {}
	end

	return renderIconTextPair({
		iconName = icon,
		text = text2,
		iconKey = `{text}{text3}`,
		textKey = `{text}{text4}`,
		iconLayoutOrder = iconLayoutOrder,
		textLayoutOrder = if icon then p else iconLayoutOrder,
		resolvedColorStyle = resolvedColorStyle,
		tokens = tokens,
		designTokens = designTokens,
	})
end

local function ItemCardPriceLine(props)
	local tokens = useTokens()
	local designTokens = useDesignTokens()

	if props.content.type == "badge" then
		return (React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = props.LayoutOrder,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, tokens.Padding.XSmall),
			}),
			Badge = React.createElement(Badge, {
				text = props.content.text,
				variant = BadgeVariant.Neutral,

				Position = UDim2.new(0, 0, 0, -tokens.Gap.XXSmall),
			}),
		}))
	end

	local v
	if props.content and props.content.colorStyle then
		v = props.content.colorStyle
	else
		v = tokens.Color.Content.Emphasis
	end

	local size
	if props.content and props.content.iconSize then
		size = props.content.iconSize
	else
		size = IconSize.Small
	end

	local fontStyle
	if props.content and props.content.fontStyle then
		fontStyle = props.content.fontStyle
	else
		fontStyle = tokens.Typography.BodyMedium
	end

	if FFlagAXDurablesFooter and props.content.type == "multi" then
		local content = props.content
		local children = {
			ItemCardPriceLineLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, tokens.Gap.XXSmall),
			}),
		}
		local layoutOrder = 1
		for i, content2 in content.contents do
			if i > 1 then
				children[`priceLineSpacer{i}`] = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(tokens.Gap.XSmall, 0),
					LayoutOrder = layoutOrder,
				})
				layoutOrder += 1
			end
			if content2.type == "badge" then
				children[`priceLine{i}Badge`] = React.createElement(Badge, {
					text = content2.text,
					variant = BadgeVariant.Neutral,
					Position = UDim2.new(0, 0, 0, -tokens.Gap.XXSmall),
				})
				layoutOrder += 1
			else
				local resolvedColorStyle
				if content2.colorStyle then
					resolvedColorStyle = content2.colorStyle
				else
					resolvedColorStyle = tokens.Color.Content.Emphasis
				end
				local contentChildren = renderContentChildren(
					content2,
					`priceLine{i}`,
					layoutOrder,
					layoutOrder + 1,
					resolvedColorStyle,
					tokens,
					designTokens
				)
				for k, contentChild in contentChildren do
					children[k] = contentChild
				end
				layoutOrder += 2
			end
		end
		return React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			LayoutOrder = props.LayoutOrder,
		}, children)
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		LayoutOrder = props.LayoutOrder,
	}, {
		ItemCardPriceLineLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, tokens.Gap.XXSmall),
		}),

		ItemCardPriceLineRobuxIcon = if props.content.type == "price"
			then React.createElement(Icon, {
				name = "robux",
				style = v,
				size = size,
				LayoutOrder = 1,
				testId = "priceLineRobuxIcon",
			})
			else nil,

		ItemCardPriceLineTextIcon = if FFlagAXIaBPlusExclusiveUpsell and props.content.type == "text" and props.content.icon
			then React.createElement(Icon, {
				name = props.content.icon,
				style = v,
				size = size,
				LayoutOrder = 1,
				testId = "priceLineTextIcon",
			})
			else nil,

		ItemCardPriceLineAmount = React.createElement(Text, {
			textStyle = v,
			fontStyle = fontStyle,
			LayoutOrder = 2,
			Text = if props.content.type == "price" then getLocalizedPrice(props.content.price) else props.content.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			AutomaticSize = Enum.AutomaticSize.XY,
			TextTruncate = Enum.TextTruncate.SplitWord,
		}),
	})
end
return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardPriceLine) else ItemCardPriceLine