local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local IconName = Foundation.Enums.IconName

local PricingTypes = require(parent.ProductPurchase.PricingTypes)

local function useDiscountAccordionConfig(data)
	local itemPrice = data.itemPrice
	local hasSubscriptionDiscount = data.hasSubscriptionDiscount
	local blackbirdSummaryText = data.blackbirdSummaryText
	local savingsSummary = data.savingsSummary

	local showAccordion = itemPrice.basePriceInRobux > itemPrice.priceInRobux
		and (hasSubscriptionDiscount or #itemPrice.discounts >= 2)

	local accordionHeaderText = React.useMemo(function()
		if savingsSummary ~= nil and savingsSummary ~= "" then
			return savingsSummary
		end
		return blackbirdSummaryText
	end, { savingsSummary, blackbirdSummaryText })

	local accordionLeadingIcon = if not hasSubscriptionDiscount then IconName.Tag else IconName.RobloxPlus

	return {
		showAccordion = showAccordion,
		accordionHeaderText = accordionHeaderText,
		accordionLeadingIcon = accordionLeadingIcon,
	}
end

return useDiscountAccordionConfig