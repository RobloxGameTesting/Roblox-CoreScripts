local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)

local types = require(PurchasePrompt.types)
local deriveSelectedOfferIdsFromCartPricing = require(script.Parent.deriveSelectedOfferIdsFromCartPricing)

local function derivePurchaseOptionsFromCartPricingResponse(player)
	if player == nil then
		return nil
	end
	local selectedOfferIdsFromCartPricing = deriveSelectedOfferIdsFromCartPricing(player)
	if #selectedOfferIdsFromCartPricing == 0 then
		return nil
	end
	local offers = {}
	for _, id in selectedOfferIdsFromCartPricing do
		table.insert(offers, { Id = id })
	end
	return { Offers = offers }
end

return derivePurchaseOptionsFromCartPricingResponse