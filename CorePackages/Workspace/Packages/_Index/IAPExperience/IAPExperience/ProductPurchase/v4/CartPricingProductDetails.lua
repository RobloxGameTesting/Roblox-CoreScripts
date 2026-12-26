local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local ProductDetailsContainer = require(Package.Generic.ProductDetailsContainer)
local CartPricingLoading = require(script.Parent.CartPricingLoading)
local useCartPricing = require(script.Parent.useCartPricing)

local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local FFlagUnifiedPurchaseAddSkeleton = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseAddSkeleton

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(Package.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local function CartPricingProductDetails(props)
	local cartPricing = props.cartPricing
	local cartPricingLoading
	if props.isCartPricingLoading then
		cartPricingLoading = React.createElement(CartPricingLoading, {
			LayoutOrder = 2,
			isLoading = props.isCartPricingLoading,
		})
	end

	return React.createElement(
		View,
		{ tag = "col align-x-center align-y-center gap-medium size-full-0 auto-y", LayoutOrder = 1 },
		{
			Details = React.createElement(ProductDetailsContainer, {
				purchaseModalType = props.purchaseModalType,
				product = cartPricing.mergedProductForDetails,
				subtitleView = props.subtitleView,
				priceSuffix = props.priceSuffix,
				includePriceSuffixOnOriginal =
					if FFlagLuaAppsEnablePromptVIPServerPurchase then props.includePriceSuffixOnOriginal else nil,

				priceText = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.priceText else nil,
				isLoading = if FFlagUnifiedPurchaseAddSkeleton then props.isLoading else nil,
				subtotalItemCount = if cartPricing.showCartOfferUi and cartPricing.cartAggregate
					then cartPricing.cartAggregate.itemCount
					else nil,

				hideProductDetails = cartPricing.shouldHideLookProductDetails,
				hideDiscountSummary = props.isCartPricingLoading,
				savingsSummary = cartPricing.cartPricingSavingsSummary,
			}),
			CartPricingLoading = cartPricingLoading,
		}
	)
end

return CartPricingProductDetails