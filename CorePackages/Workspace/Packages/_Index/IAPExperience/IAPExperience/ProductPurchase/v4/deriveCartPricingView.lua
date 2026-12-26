local IAPExperience = script:FindFirstAncestor("IAPExperience")
local cartPricingResponseLineItem = require(script.Parent.cartPricingResponseLineItem)

local SharedFlags = require(IAPExperience.Parent.SharedFlags)
local FFlagPurchasePromptFetchCartPricingForLooks = SharedFlags.FFlagPurchasePromptFetchCartPricingForLooks
local defineFastFlag = game:DefineFastFlag("AXAllowFreeItemsFromOffer", false)

local PricingTypes = require(script.Parent.Parent.PricingTypes)

local function deriveCartPricingView(p)
	if type(p) ~= "table" then
		return nil
	end
	local errors = p.errors
	if type(errors) == "table" and next(errors) ~= nil then
		return nil
	end
	local items = p.items
	if type(items) ~= "table" or next(items) == nil then
		return nil
	end

	local priceAfterDiscount = 0
	local originalPrice = 0
	for _, item in items do
		local cartLineSalePriceInRobux = cartPricingResponseLineItem.getCartLineSalePriceInRobux(item)
		if cartLineSalePriceInRobux == nil then
			return nil
		end
		priceAfterDiscount += cartLineSalePriceInRobux
		originalPrice += cartPricingResponseLineItem.getCartLineRegularPriceInRobux(item, cartLineSalePriceInRobux)
	end
	if not defineFastFlag and priceAfterDiscount <= 0 then
		return nil
	end
	if defineFastFlag and priceAfterDiscount < 0 then
		return nil
	end

	local offers = cartPricingResponseLineItem.extractCartPricingMarketingOffers(p)
	local selectedOfferIds = {}
	for _, offer in offers do
		if offer.selected then
			table.insert(selectedOfferIds, offer.offerId)
		end
	end

	local consolidateRobloxPlusDiscounts
	if FFlagPurchasePromptFetchCartPricingForLooks then
		local discountRowsFromLineItems = cartPricingResponseLineItem.extractDiscountRowsFromLineItems(items)
		consolidateRobloxPlusDiscounts = cartPricingResponseLineItem.consolidateRobloxPlusDiscounts(discountRowsFromLineItems)
	end

	return {
		priceAfterDiscount = priceAfterDiscount,
		originalPrice = originalPrice,
		priceWithoutOffersDiscounts = cartPricingResponseLineItem.computePriceWithoutOffersDiscounts(
			items,
			priceAfterDiscount
		),
		hasSavings = priceAfterDiscount < originalPrice,
		itemCount = #items,
		discounts = if FFlagPurchasePromptFetchCartPricingForLooks
			then consolidateRobloxPlusDiscounts
			else cartPricingResponseLineItem.extractDiscountRowsFromLineItems(items),
		offers = offers,
		selectedOfferIds = selectedOfferIds,
		savingsSummary = cartPricingResponseLineItem.extractCartPricingSavingsSummary(p),
	}
end

return deriveCartPricingView