local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)
local FFlagFixResaleDisplayPrice = require(PurchasePrompt.Flags.FFlagFixResaleDisplayPrice)
local selectCartPricingOverride = require(script.Parent.selectCartPricingOverride)

local function selectPrice(p)
	local productInfo = p.productInfo

	local priceInRobux = productInfo.price or 0
	local basePriceInRobux = productInfo.basePrice or priceInRobux
	local priceDiscountDetails = productInfo.priceDiscountDetails or {}

	if FFlagFixResaleDisplayPrice and p.promptRequest then
		local collectibleItemInstanceId = p.promptRequest.collectibleItemInstanceId
		if collectibleItemInstanceId and collectibleItemInstanceId ~= "" then
			local expectedPrice = p.promptRequest.expectedPrice
			if expectedPrice ~= nil then
				priceInRobux = expectedPrice
				basePriceInRobux = expectedPrice
			end
		end
	end

	local cartPricingOverride = selectCartPricingOverride(p)
	if cartPricingOverride ~= nil then
		priceInRobux = cartPricingOverride.priceInRobux
		if cartPricingOverride.basePriceInRobux ~= nil then
			basePriceInRobux = cartPricingOverride.basePriceInRobux
		end
	end

	return {
		priceInRobux = priceInRobux,
		basePriceInRobux = basePriceInRobux,
		discounts = priceDiscountDetails,
		savingsSummaryOverride = productInfo.savingsSummaryOverride,
	}
end

return selectPrice