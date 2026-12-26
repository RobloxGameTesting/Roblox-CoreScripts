local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)

local deriveCartPricingView = IAPExperience.deriveCartPricingView

local function deriveSelectedOfferIdsFromCartPricing(p)
	local cartPricingView = deriveCartPricingView(p)
	if cartPricingView == nil then
		return {}
	end
	return cartPricingView.selectedOfferIds
end

return deriveSelectedOfferIdsFromCartPricing