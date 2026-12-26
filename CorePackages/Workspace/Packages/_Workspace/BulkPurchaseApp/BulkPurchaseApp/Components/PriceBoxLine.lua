local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local PriceBoxLineLayout = require(script.Parent.PriceBoxLineLayout)
local Price = require(script.Parent.Price)
local PriceBoxLineVariantEnum = require(BulkPurchaseApp.Enums.PriceBoxLineVariantEnum)

local function PriceBoxLine(props)
	local tokens = useTokens()
	local fontStyle = {
		LineHeight = tokens.Typography.BodyLarge.LineHeight,
		FontSize = tokens.Typography.BodyLarge.FontSize,
		Font = if props.variant == PriceBoxLineVariantEnum.Danger
			then tokens.Typography.TitleLarge.Font
			else tokens.Typography.BodyLarge.Font,
	}
	local textStyle = tokens.Color.Content.Default
	if props.variant == PriceBoxLineVariantEnum.Highlight then
		textStyle = tokens.Color.Content.Emphasis
	elseif props.variant == PriceBoxLineVariantEnum.Danger then
		textStyle = tokens.Color.System.Alert
	end

	return React.createElement(PriceBoxLineLayout, {
		LayoutOrder = props.LayoutOrder,
		startSlot = React.createElement(Text, {
			fontStyle = fontStyle,
			textStyle = textStyle,
			Text = props.text,
			tag = "auto-xy",
		}),
		endSlot = if props.originalPrice
			then React.createElement(
				View,
				{ tag = "row align-y-center gap-small auto-xy" },
				{
					OriginalPrice = React.createElement(Price, {
						textStyle = textStyle,
						fontStyle = fontStyle,
						amount = props.originalPrice,
						strikethrough = true,
						LayoutOrder = 1,
					}),
					CurrentPrice = React.createElement(Price, {
						textStyle = textStyle,
						fontStyle = fontStyle,
						amount = props.amount,
						LayoutOrder = 2,
					}),
				}
			)
			else React.createElement(Price, { textStyle = textStyle, fontStyle = fontStyle, amount = props.amount }),
	})
end
return PriceBoxLine