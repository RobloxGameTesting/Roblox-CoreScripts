local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local LineItemLayout = require(script.Parent.LineItemLayout)

local function ItemListHeader(props)
	local designTokens = useDesignTokens()
	local fontStyle = {
		LineHeight = designTokens.Typography.BodyLarge.LineHeight,
		Font = designTokens.Typography.TitleLarge.Font,
		FontSize = designTokens.Typography.BodyLarge.FontSize,
		LetterSpacing = designTokens.Typography.BodyLarge.LetterSpacing,
	}
	local emphasis = designTokens.Color.Content.Emphasis

	return React.createElement(LineItemLayout, {
		startSlot = React.createElement(StyledTextLabel, {
			fontStyle = fontStyle,
			colorStyle = emphasis,
			text = props.heading,
		}),
		endSlot = React.createElement(StyledTextLabel, {
			fontStyle = fontStyle,
			colorStyle = emphasis,
			text = props.itemCount,
		}),
		LayoutOrder = props.LayoutOrder,
	})
end

return ItemListHeader