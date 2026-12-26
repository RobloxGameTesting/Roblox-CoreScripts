local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local formatNumber = require(Package.Utility.formatNumber)

local GetUpsellSuggestionsTypes = require(Package.Api.PaymentsGateway.GetUpsellSuggestionsTypes)
local BadgeType = require(Package.Enums.BadgeType)
local VirtualItemBadgeType = require(Package.Enums.VirtualItemBadgeType)

local function RobuxUpsellModalUpsellDetailsWithBonus(props)
	local localization = useLocalization({
		MoreRobux = "IAPExperience.RobuxUpsell.Text.MoreRobux",
		Bonus = "IAPExperience.RobuxUpsell.Text.Bonus",
	})
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "flex-x-between\tflex-y-fill size-full-1700 radius-medium padding-x-large padding-y-medium row bg-surface-300 stroke-emphasis stroke-standard",
	}, {
		LeftSide = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "auto-xy col align-y-top align-x-left gap-small" },
			{
				BonusLabel = React.createElement(Text, {
					LayoutOrder = 1,
					Text = localization.MoreRobux,
					tag = "auto-xy text-label-small content-default",
				}),
				RobuxAmount = React.createElement(Text, {
					LayoutOrder = 2,
					Text = utf8.char(57346) .. " "
						.. formatNumber(LocalizationService.RobloxLocaleId, props.robuxAmount) .. " + "
						.. formatNumber(LocalizationService.RobloxLocaleId, props.bonusAmount) .. " "
						.. localization.Bonus,
					tag = "auto-xy text-title-large content-emphasis text-align-x-left",
				}),
			}
		),
		RightSide = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "auto-xy row align-y-center align-x-right" },
			{
				RobuxPrice = React.createElement(Text, {
					Text = props.priceString or "",
					tag = "auto-xy text-title-large content-emphasis text-align-x-right",
				}),
			}
		),
	})
end

return RobuxUpsellModalUpsellDetailsWithBonus