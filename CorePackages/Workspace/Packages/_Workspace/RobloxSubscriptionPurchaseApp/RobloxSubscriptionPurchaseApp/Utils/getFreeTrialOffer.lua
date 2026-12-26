local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)

local function getFreeTrialOffer(p)
	if not p then
		return nil
	end

	local eligibleOffers = p.EligibleOffers
	local eligibleOffer = eligibleOffers and eligibleOffers[1]
	if eligibleOffer ~= nil and eligibleOffer.OfferType == "FreeTrial" then
		return eligibleOffer
	end

	return nil
end

return getFreeTrialOffer