local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local getPlayerPrice = require(PurchasePrompt.Utils.getPlayerPrice)

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = require(parent.SharedFlags).FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow
local selectCartPricingOverride = require(script.Parent.selectCartPricingOverride)

local function selectProductPrice(data)
	local collectibleItemInstanceId = data.promptRequest.collectibleItemInstanceId
	local expectedPrice = data.promptRequest.expectedPrice

	local flag = data.accountInfo.membershipType == 4

	local productPrice = getPlayerPrice(data.productInfo, flag)

	if
		collectibleItemInstanceId and collectibleItemInstanceId ~= ""
		or FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow
			and data.productPayload
			and data.productPayload.timedOptionDays ~= nil
	then
		productPrice = expectedPrice
	end

	local cartPricingOverride = selectCartPricingOverride(data)
	if cartPricingOverride ~= nil then
		productPrice = cartPricingOverride.priceInRobux
	end
	return productPrice
end
return selectProductPrice