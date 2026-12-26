local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)

local deriveCartPricingView = IAPExperience.deriveCartPricingView

local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local RequestType = require(PurchasePrompt.Enums.RequestType)

local function isCartPricingKind(productPayload, requestType: string?): boolean -- 1 equivalent call inferred from this helper
	if type(productPayload) == "table" then
		local kind = productPayload.kind
		if kind == ProductTypeEnum.Asset or kind == ProductTypeEnum.Bundle or kind == ProductTypeEnum.Look then
			return true
		end
	end
	return requestType == RequestType.GamePass or requestType == RequestType.Product
end

local function selectCartPricingOverride(data)
	if data == nil then
		return nil
	elseif not isCartPricingKind(data.productPayload, data.promptRequest and data.promptRequest.requestType) then -- inferred equivalent call
		return nil
	end
	local cartPricing = data.cartPricing
	if cartPricing == nil then
		return nil
	end

	local cartPricingView = deriveCartPricingView(cartPricing.response)
	if cartPricingView == nil then
		return nil
	end

	return {
		priceInRobux = cartPricingView.priceAfterDiscount,
		basePriceInRobux = cartPricingView.originalPrice,
	}
end

return selectCartPricingOverride