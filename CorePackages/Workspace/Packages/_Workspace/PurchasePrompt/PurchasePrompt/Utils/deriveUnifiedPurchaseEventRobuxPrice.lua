local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)

local deriveCartPricingView = IAPExperience.deriveCartPricingView

local FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice = require(parent.SharedFlags).FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice

local function deriveUnifiedPurchaseEventRobuxPrice(player, p: number?)
	if not FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice then
		return p
	end
	local cartPricingView = deriveCartPricingView(player)
	if cartPricingView == nil then
		return p
	end
	return cartPricingView.priceAfterDiscount
end

return deriveUnifiedPurchaseEventRobuxPrice