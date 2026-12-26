local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName

local formatNumber = require(IAPExperience.Utility.formatNumber)

local LocalizationService = game:GetService("LocalizationService")
local useLocalization = require(parent.Localization).Hooks.useLocalization
local PriceLineItem = require(IAPExperience.Generic.PriceLineItem)

local PricingTypes = require(IAPExperience.ProductPurchase.PricingTypes)
local DiscountType = PricingTypes.DiscountType

local iconRichText = getIconRichText(IconName.Robux)

local function resolveLabel(label: string?, discountLabel: string): string? -- 2 equivalent calls inferred from this helper
	if label ~= nil and label ~= "" then
		return label
	end
	return discountLabel
end

local function RobloxSubscriptionDiscountRow(props)
	local discount = props.discount
	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local amount = React.useMemo(function()
		return string.format("- %s %s", iconRichText, formatNumber(robloxLocaleId, discount.amountInRobux))
	end, { robloxLocaleId, discount.amountInRobux })
	local localization = useLocalization({
		discountLabel = if discount.percent > 0
			then {
				"IAPExperience.PurchasePrompt.Label.BlackbirdDiscountEligibleItems",
				discountPercentage = discount.percent,
			}
			else "IAPExperience.PurchasePrompt.Label.BlackbirdDiscountNoPercent",
	})

	return React.createElement(PriceLineItem, {
		label = resolveLabel(props.label, localization.discountLabel), -- inferred equivalent call
		amount = amount,
		LayoutOrder = props.LayoutOrder,
	})
end

local function GenericDiscountRow(props)
	local discount = props.discount
	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local amount = React.useMemo(function()
		return string.format("- %s %s", iconRichText, formatNumber(robloxLocaleId, discount.amountInRobux))
	end, { robloxLocaleId, discount.amountInRobux })
	local localization = useLocalization({
		discountLabel = if discount.percent > 0
			then {
				"IAPExperience.PurchasePrompt.Label.GenericDiscount",
				discountPercentage = discount.percent,
			}
			else "IAPExperience.PurchasePrompt.Label.GenericDiscountNoPercent",
	})

	return React.createElement(PriceLineItem, {
		label = resolveLabel(props.label, localization.discountLabel), -- inferred equivalent call
		amount = amount,
		LayoutOrder = props.LayoutOrder,
	})
end

local dict = {
	[DiscountType.BlackbirdSubscription] = RobloxSubscriptionDiscountRow,
	[DiscountType.RobloxPlusSubscription] = RobloxSubscriptionDiscountRow,
}

local function DiscountRow(props)
	local v = dict[props.discount.type] or GenericDiscountRow
	return React.createElement(v, props)
end

return DiscountRow