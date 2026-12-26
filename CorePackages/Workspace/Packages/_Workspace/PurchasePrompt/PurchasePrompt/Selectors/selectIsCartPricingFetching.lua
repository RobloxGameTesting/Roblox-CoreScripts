local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local CartPricingReducer = require(PurchasePrompt.Reducers.CartPricingReducer)

local function selectIsCartPricingFetching(p): boolean
	local cartPricing = p.cartPricing
	if cartPricing == nil then
		return false
	end
	return cartPricing.isFetching == true
end

return selectIsCartPricingFetching