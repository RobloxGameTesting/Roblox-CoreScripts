local LocalizationService = game:GetService("LocalizationService")

local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local NumberLocalization = require(parent.Localization).NumberLocalization

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName

local function Price(props)
	local localize = NumberLocalization.localize(props.amount, LocalizationService.RobloxLocaleId)
	local text = `{getIconRichText(IconName.Robux)} {localize}`

	local content = React.createElement(Text, {
		Text = text,
		RichText = true,
		fontStyle = props.fontStyle,
		textStyle = props.textStyle,
		tag = "auto-xy text-align-x-right",
	})

	if props.strikethrough then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "auto-xy",
		}, {
			Content = content,
			Strikethrough = React.createElement(View, {
				backgroundStyle = props.textStyle,
				tag = "position-center-center anchor-center-center size-full-50",
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "auto-xy",
	}, { Content = content })
end

return Price