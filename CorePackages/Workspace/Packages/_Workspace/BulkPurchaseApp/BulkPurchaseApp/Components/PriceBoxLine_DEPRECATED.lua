local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local LineItemLayout = require(script.Parent.LineItemLayout)
local Price_DEPRECATED = require(script.Parent.Price_DEPRECATED)
local PriceBoxLineVariantEnum = require(BulkPurchaseApp.Enums.PriceBoxLineVariantEnum)

local function PriceBoxLine_DEPRECATED(props)
	local designTokens = useDesignTokens()
	local bodyLarge
	if props.variant == PriceBoxLineVariantEnum.Danger then
		bodyLarge = {
			LineHeight = designTokens.Typography.BodyLarge.LineHeight,
			Font = designTokens.Typography.TitleLarge.Font,
			FontSize = designTokens.Typography.BodyLarge.FontSize,
			LetterSpacing = designTokens.Typography.BodyLarge.LetterSpacing,
		}
	else
		bodyLarge = designTokens.Typography.BodyLarge
	end
	local colorStyle = designTokens.Color.Content.Default
	if props.variant == PriceBoxLineVariantEnum.Highlight then
		colorStyle = designTokens.Color.Content.Emphasis
	elseif props.variant == PriceBoxLineVariantEnum.Danger then
		colorStyle = designTokens.Color.System.Alert
	end

	return React.createElement(LineItemLayout, {
		LayoutOrder = props.LayoutOrder,
		startSlot = React.createElement(StyledTextLabel, {
			fontStyle = bodyLarge,
			colorStyle = colorStyle,
			text = props.text,
		}),
		endSlot = React.createElement(Price_DEPRECATED, {
			colorStyle = colorStyle,
			fontStyle = bodyLarge,
			amount = props.amount,
		}),
	})
end
return PriceBoxLine_DEPRECATED