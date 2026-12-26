local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)

local function selectCartPricingResponse(p)
	local cartPricing = p.cartPricing
	if cartPricing == nil then
		return nil
	end
	return cartPricing.response
end

return selectCartPricingResponse