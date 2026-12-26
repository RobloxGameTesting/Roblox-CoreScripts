local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local Foundation = require(parent3.Foundation)
local Text = Foundation.Text
local View = Foundation.View

local formatNumber = require(parent2.Utility.formatNumber)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent3.Localization)
local useLocalization = Localization.Hooks.useLocalization
local useRobuxText = require(parent2.Generic.Hooks.useRobuxText)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(parent2.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements

local PricingTypes = require(parent2.ProductPurchase.PricingTypes)

return function(p)
	local v = if p.itemPrice then p.itemPrice.priceInRobux else p.amount

	local localization = useLocalization({
		Total = "Feature.Catalog.Label.TotalUnformatted",
		TotalPrice = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
			and "IAPExperience.PurchasePrompt.Label.TotalPriceV2"
			or nil,
	})

	local text = React.useMemo(function()
		return utf8.char(57346) .. " " .. formatNumber(LocalizationService.RobloxLocaleId, v or 0)
	end, { v, LocalizationService.RobloxLocaleId })
	if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
		text = useRobuxText(v)
	end

	return React.createElement(
		View,
		{ tag = "size-full-1300 padding-left-xxsmall padding-right-xxsmall padding-top-small padding-bottom-large" },
		{
			BorderContainer = React.createElement(
				View,
				{
					tag = "auto-xy align-y-center align-x-center radius-medium padding-x-large row stroke-default padding-y-xsmall",
				},
				{
					LeftSide = React.createElement(View, {
						LayoutOrder = 1,
						tag = "row gap-small align-y-center align-x-start padding-y-xsmall",
						Size = UDim2.new(0.5, 0, 1, 0),
					}, {
						RobuxAmount = React.createElement(Text, {
							LayoutOrder = 1,
							Text = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
								then localization.TotalPrice
								else localization.Total,
							tag = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
								and "auto-xy text-title-medium content-default text-align-x-left padding-y-xsmall"
								or "auto-xy text-label-medium content-default text-align-x-left padding-y-xsmall",
						}),
					}),

					RightSide = React.createElement(View, {
						LayoutOrder = 2,
						tag = "row align-y-center align-x-right gap-large padding-y-xsmall",
						Size = UDim2.new(0.5, 0, 1, 0),
					}, {
						RobuxPrice = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = text,
								tag = "auto-xy text-title-medium content-emphasis text-align-x-right padding-y-xsmall",
								RichText = true,
							})
							else React.createElement(Text, {
								LayoutOrder = 2,
								Text = text,
								tag = "auto-xy text-label-medium content-emphasis text-align-x-right padding-y-xsmall",
							}),
					}),
				}
			),
		}
	)
end