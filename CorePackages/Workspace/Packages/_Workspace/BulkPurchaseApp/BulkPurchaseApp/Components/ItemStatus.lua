local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ItemStatusToItemStatusKey = require(BulkPurchaseApp.Enums.ItemStatusToItemStatusKey)
local ItemStatusKeyToLocalizationKey = require(BulkPurchaseApp.Enums.ItemStatusKeyToLocalizationKey)

local function mapTokens(p)
	return {
		successColor = p.Color.System.Success,
		failureColor = p.Color.System.Alert,
		fontStyle = p.Typography.BodySmall,
	}
end

local function ItemStatus(props)
	local designTokens = useDesignTokens(mapTokens)
	local localization = useLocalization(ItemStatusKeyToLocalizationKey)
	local color
	if props.status == Enum.MarketplaceItemPurchaseStatus.Success then
		color = designTokens.successColor
	else
		color = designTokens.failureColor
	end
	local text = localization[ItemStatusToItemStatusKey[props.status]]
	return React.createElement(StyledTextLabel, {
		fontStyle = designTokens.fontStyle,
		colorStyle = color,
		text = text,
		textWrapped = true,
		size = UDim2.fromScale(1, 1),
		textXAlignment = Enum.TextXAlignment.Right,
		textYAlignment = Enum.TextYAlignment.Top,
		lineHeight = designTokens.fontStyle.LineHeight,
	})
end
return ItemStatus