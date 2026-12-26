local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local FFlagRobloxPlusBenefitTextWrap = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusBenefitTextWrap)
local FFlagRobloxPlusSheetLayoutOptions = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetLayoutOptions)

local function FeatureRow(props)
	local compact = FFlagRobloxPlusSheetLayoutOptions and props.compact == true

	local v = FFlagRobloxPlusBenefitTextWrap or compact
	local text = React.createElement(Text, {
		Text = props.text,
		tag = v and "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default"
			or "size-full-0 auto-y text-body-medium text-align-x-left content-default",
	})

	return React.createElement(View, {
		tag = compact and "row align-x-left align-y-center gap-small size-full-0 auto-y"
			or "row align-x-left align-y-center gap-medium size-full-0 auto-y",

		LayoutOrder = props.layoutOrder,
	}, {
		Icon = React.createElement(Icon, {
			name = props.iconName,
			size = IconSize.Medium,
		}),
		FeatureText = if v
			then React.createElement(
				View,
				{ tag = "fill auto-y", LayoutOrder = 2 },
				{ Text = text }
			)
			else text,
	})
end

return FeatureRow