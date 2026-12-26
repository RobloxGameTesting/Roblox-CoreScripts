local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local ProductDetailsContainer = require(Package.Generic.ProductDetailsContainer)
local aggregateCartPricingForMultiItem = require(script.Parent.aggregateCartPricingForMultiItem)
local cartPricingResponseLineItem = require(script.Parent.cartPricingResponseLineItem)
local deriveCartPricingView = require(script.Parent.deriveCartPricingView)

local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local PricingTypes = require(Package.ProductPurchase.PricingTypes)

local function useCartPricing(data)
	local cartPricingView = React.useMemo(function()
		return deriveCartPricingView(data.cartPricingResponse)
	end, { data.cartPricingResponse })

	local offers = if cartPricingView ~= nil then cartPricingView.offers else {}

	local cartAggregate = if cartPricingView ~= nil and cartPricingView.hasSavings
		then {
			subtotalRobux = cartPricingView.originalPrice,
			totalRobux = cartPricingView.priceAfterDiscount,
			savingsRobux = cartPricingView.originalPrice - cartPricingView.priceAfterDiscount,
			itemCount = cartPricingView.itemCount,
		}
		else nil

	local priceWithoutOffersDiscounts
	if cartPricingView ~= nil then
		priceWithoutOffersDiscounts = cartPricingView.priceWithoutOffersDiscounts
	end

	local priceAfterDiscount
	if cartPricingView ~= nil then
		priceAfterDiscount = cartPricingView.priceAfterDiscount
	end

	local isMultiItem = data.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem
	local showCartOfferUi = cartAggregate ~= nil or #offers > 0

	local itemPrice = React.useMemo(function()
		if not showCartOfferUi or cartAggregate == nil or cartPricingView == nil then
			return nil
		end
		return {
			basePriceInRobux = cartAggregate.subtotalRobux,
			priceInRobux = cartAggregate.totalRobux,
			discounts = cartPricingView.discounts,
		}
	end, { showCartOfferUi, cartAggregate, cartPricingView })

	local mergedProductForDetails = React.useMemo(function()
		if not showCartOfferUi or cartAggregate == nil then
			return data.product
		end
		return {
			model = data.product.model,
			itemIcon = data.product.itemIcon,
			itemName = data.product.itemName,
			itemRobuxCost = cartAggregate.totalRobux,
			itemPrice = itemPrice or data.product.itemPrice,
			itemDisplayPrice = data.product.itemDisplayPrice,
			badgeType = data.product.badgeType,
		}
	end, { data.product, showCartOfferUi, cartAggregate, itemPrice })

	local itemPrice2 = mergedProductForDetails.itemPrice

	local mergedProductPriceInRobux
	if itemPrice2 then
		mergedProductPriceInRobux = itemPrice2.priceInRobux
	else
		mergedProductPriceInRobux = mergedProductForDetails.itemRobuxCost
	end

	local displayItemPriceForMultiItem
	if showCartOfferUi then
		displayItemPriceForMultiItem = itemPrice or data.product.itemPrice
	else
		displayItemPriceForMultiItem = data.product.itemPrice
	end
	local savingsSummary
	if showCartOfferUi and cartPricingView ~= nil then
		savingsSummary = cartPricingView.savingsSummary
	end

	local toggleCartPricingOffer = React.useCallback(function(offerId: string)
		local onCartOfferAppliedChanged = data.onCartOfferAppliedChanged
		if onCartOfferAppliedChanged == nil then
			return
		end

		local offerIds = {}
		local flag = true
		for _, offer in offers do
			local v = if offer.offerId == offerId then not offer.selected else offer.selected
			if not v then
				table.insert(offerIds, offer.offerId)
				flag = false
			end
		end
		onCartOfferAppliedChanged(flag, offerIds)
	end, { offers, data.onCartOfferAppliedChanged })

	return {
		cartAggregate = cartAggregate,
		priceWithoutOffersDiscounts = priceWithoutOffersDiscounts,
		priceAfterOffersDiscounts = priceAfterDiscount,
		shouldHideLookProductDetails = isMultiItem,
		cartPricingOffers = offers,
		showCartOfferUi = showCartOfferUi,
		mergedProductForDetails = mergedProductForDetails,
		mergedProductItemPrice = itemPrice2,
		mergedProductPriceInRobux = mergedProductPriceInRobux,
		displayItemPriceForMultiItem = displayItemPriceForMultiItem,
		cartPricingSavingsSummary = savingsSummary,
		toggleCartPricingOffer = toggleCartPricingOffer,
	}
end

return useCartPricing