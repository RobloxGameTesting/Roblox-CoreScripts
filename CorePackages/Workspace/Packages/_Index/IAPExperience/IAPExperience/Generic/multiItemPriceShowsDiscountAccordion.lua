local IAPExperience = script:FindFirstAncestor("IAPExperience")
local PricingTypes = require(IAPExperience.ProductPurchase.PricingTypes)

local multiItemPriceQualifiesForDetailsDiscountSummary = require(IAPExperience.Generic.multiItemPriceQualifiesForDetailsDiscountSummary)

local function multiItemPriceShowsDiscountAccordion(p)
	if not p then
		return false
	end

	local basePriceInRobux = p.basePriceInRobux
	local priceInRobux = p.priceInRobux
	if typeof(basePriceInRobux) ~= "number" or typeof(priceInRobux) ~= "number" or basePriceInRobux <= priceInRobux then
		return false
	end

	return multiItemPriceQualifiesForDetailsDiscountSummary(p)
end

return multiItemPriceShowsDiscountAccordion