local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Rodux = PurchasePromptDeps.Rodux

local Constants = require(PurchasePrompt.Misc.Constants)
local CompleteRequest = require(PurchasePrompt.Actions.CompleteRequest)
local ProductInfoReceived = require(PurchasePrompt.Actions.ProductInfoReceived)
local BundleProductInfoReceived = require(PurchasePrompt.Actions.BundleProductInfoReceived)
local ItemType = require(PurchasePrompt.Enums.ItemType)
local getPreviewImageUrl = require(PurchasePrompt.getPreviewImageUrl)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(PurchasePrompt.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagUnifiedPurchaseOptimizeTTIMarketplace = require(PurchasePrompt.Parent.SharedFlags).FFlagUnifiedPurchaseOptimizeTTIMarketplace

local GetFFlagFixBundlePromptThumbnail = require(PurchasePrompt.Flags.GetFFlagFixBundlePromptThumbnail)
local GetFFlagEnableCreatorStorePurchasingCutover = require(PurchasePrompt.Flags.GetFFlagEnableCreatorStorePurchasingCutover)
local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local normalizePriceDiscountDetails = require(PurchasePrompt.Utils.normalizePriceDiscountDetails)

local FFlagPurchasePromptFetchCartPricingForLooks = require(PurchasePrompt.Parent.SharedFlags).FFlagPurchasePromptFetchCartPricingForLooks

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(PurchasePrompt.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local reducer = Rodux.createReducer({}, {
	[ProductInfoReceived.name] = function(_, p)
		local productInfo = p.productInfo

		local collectibleItemId = ""
		local collectibleProductId = ""
		local isAsset
		if FFlagUnifiedPurchaseOptimizeTTIMarketplace then
			isAsset = productInfo.ProductType == Constants.ProductType.Asset
				or productInfo.ProductType == Constants.ProductType.Bundle
		end

		if
			productInfo.ProductType == Constants.ProductType.CollectibleItem
			or FFlagUnifiedPurchaseOptimizeTTIMarketplace and isAsset
		then
			collectibleItemId = productInfo.CollectibleItemId
			collectibleProductId = productInfo.CollectibleProductId
		end

		return {
			name = productInfo.DisplayName or productInfo.Name,
			description = productInfo.Description,
			basePrice = productInfo.UserBasePriceInRobux
				or productInfo.BasePriceInRobux
				or productInfo.PriceInRobux
				or 0,

			price = productInfo.PriceInRobux or 0,
			priceDiscountDetails = if normalizePriceDiscountDetails
				then normalizePriceDiscountDetails(productInfo.PriceDiscountDetails)
				else nil,

			savingsSummaryOverride = productInfo.SavingsSummaryOverride,
			premiumPrice = productInfo.PremiumPriceInRobux,
			imageUrl = getPreviewImageUrl(productInfo),
			assetTypeId = productInfo.AssetTypeId,
			assetType = if GetFFlagEnableCreatorStorePurchasingCutover() then productInfo.AssetType else nil,
			productId = productInfo.ProductId,
			productType = productInfo.ProductType,
			membershipTypeRequired = productInfo.MinimumMembershipLevel,
			itemType = productInfo.AssetTypeId,
			collectibleItemId = collectibleItemId,
			collectibleItemIds =
				if FFlagPurchasePromptFetchCartPricingForLooks then productInfo.CollectibleItemIds else nil,

			cartPricingRequestedItems =
				if FFlagPurchasePromptFetchCartPricingForLooks then productInfo.CartPricingRequestedItems else nil,

			collectibleProductId = collectibleProductId,
			productTargetId = if productInfo.TargetId then productInfo.TargetId else nil,
			displayPrice = if FFlagEnableUnifiedPurchaseFlowForDevSubs and productInfo.ProductType == ProductTypeEnum.DeveloperSubscription
				then productInfo.DisplayPrice
				else nil,

			isFreeWithRobloxPlus =
				if FFlagLuaAppsEnablePromptVIPServerPurchase then productInfo.IsFreeWithRobloxPlus else nil,

			isMonthlyPrice = if FFlagLuaAppsEnablePromptVIPServerPurchase then productInfo.IsMonthlyPrice else nil,
		}
	end,

	[BundleProductInfoReceived.name] = function(_, p)
		local bundleProductInfo = p.bundleProductInfo

		local id
		for _, item in ipairs(bundleProductInfo.items) do
			if item.type == "UserOutfit" then
				id = item.id
				if GetFFlagFixBundlePromptThumbnail() then
					break
				end
			end
		end
		bundleProductInfo.costumeId = id
		bundleProductInfo.itemType = ItemType.Bundle

		return {
			name = bundleProductInfo.name
				or (if FFlagUnifiedPurchaseOptimizeTTIMarketplace then bundleProductInfo.Name else nil),
			basePrice = bundleProductInfo.UserBasePriceInRobux
				or bundleProductInfo.BasePriceInRobux
				or bundleProductInfo.PriceInRobux
				or 0,

			price = bundleProductInfo.product.priceInRobux
				or (if FFlagUnifiedPurchaseOptimizeTTIMarketplace then bundleProductInfo.PriceInRobux else nil)
				or 0,

			priceDiscountDetails = if normalizePriceDiscountDetails
				then normalizePriceDiscountDetails(bundleProductInfo.PriceDiscountDetails)
				else nil,

			imageUrl = getPreviewImageUrl(bundleProductInfo),
			assetTypeId = nil,
			productId = bundleProductInfo.product.id,
			membershipTypeRequired = nil,
			itemType = bundleProductInfo.itemType,
		}
	end,

	[CompleteRequest.name] = function(_, _)
		return {}
	end,
})

return reducer