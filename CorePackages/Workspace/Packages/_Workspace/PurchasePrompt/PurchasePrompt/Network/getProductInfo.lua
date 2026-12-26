local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)
local LuauPolyfill = require(Package.Parent.LuauPolyfill)
local IAPExperience = require(Package.Parent.IAPExperience)
local getAssetInfo = require(Package.Network.getAssetInfo)
local getCreatorStoreProductInfo = require(Package.Network.getCreatorStoreProductInfo)
local Constants = require(Package.Misc.Constants)
local isCreatorStoreAssetType = require(Package.Utils.isCreatorStoreAssetType)
local getAssetInfoUtil = require(Package.Utils.getAssetInfoUtil)
local getCreatorStoreProductInfoUtil = require(Package.Utils.getCreatorStoreProductInfoUtil)
local getExperienceProductInfoUtil = require(Package.Utils.getExperienceProductInfoUtil)
local getExperienceProductImageUrl = require(Package.Utils.getExperienceProductImageUrl)
local FFlagExperiencePurchaseFallbackToGameIcon = require(Package.Flags.FFlagExperiencePurchaseFallbackToGameIcon)
local handleLooksProductInfoResult = require(Package.Utils.handleLooksProductInfoResult)
local ProductTypeEnum = require(Package.types).ProductTypeEnum

local FFlagEnableFetchCartPricingDuringInExperience = require(Package.Parent.SharedFlags).FFlagEnableFetchCartPricingDuringInExperience

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(Package.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell = require(Package.Flags.FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell)

local GetFFlagDiscountInfoForSubscriptionPurchaseModalLua = require(Package.Parent.SharedFlags).GetFFlagDiscountInfoForSubscriptionPurchaseModalLua

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(Package.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagRefreshPriceOnRetryAfterUpsell = require(Package.Flags.FFlagRefreshPriceOnRetryAfterUpsell)
local FFlagRefreshLookPriceOnRetryAfterUpsell = require(Package.Flags.FFlagRefreshLookPriceOnRetryAfterUpsell)
local getCatalogItemDetails = require(Package.Network.getCatalogItemDetails)
local getResellers = require(Package.Network.getResellers)
local getUniversePrivateServerSettings = require(Package.Network.getUniversePrivateServerSettings)
local resolveRefreshedExpectedPrice = require(Package.Utils.resolveRefreshedExpectedPrice)
local FFlagFixTimedOptionRefresh = require(Package.Flags.FFlagFixTimedOptionRefresh)
local resolveRefreshedProductInfo = require(Package.Utils.resolveRefreshedProductInfo)

local function fetchRefreshedPrice(data, p, p2: string, data2)
	local collectibleItemId = data2.collectibleItemId
	local collectibleItemInstanceId = data2.collectibleItemInstanceId
	return Promise.all({
		catalogItemDetails = getCatalogItemDetails(data, p, p2):catch(function()
			return nil
		end),
		resellersData = if collectibleItemInstanceId and collectibleItemInstanceId ~= "" and collectibleItemId and collectibleItemId ~= ""
			then getResellers(data, collectibleItemId, 10):catch(function()
				return nil
			end)
			else Promise.resolve(nil),
	}):andThen(function(p)
		if FFlagFixTimedOptionRefresh then
			return resolveRefreshedProductInfo(
				p.catalogItemDetails,
				p.resellersData,
				collectibleItemInstanceId,
				data2.timedOptionDays
			)
		end
		return (resolveRefreshedExpectedPrice(
			p.catalogItemDetails,
			p.resellersData,
			collectibleItemInstanceId,
			data2.timedOptionDays
		))
	end)
end

local function getProductInfo(data, p, infoType, data2, data3, callback)
	if infoType == Enum.InfoType.Asset then
		local productInfo = getAssetInfo(data, p)
			:andThen(function(p2)
				local result
				if p2 and p2.data and p2.data[1] then
					if not getAssetInfoUtil.isAssetValid(p2.data[1]) then
						return Promise.reject(PurchaseError.UnknownFailureNoItemName)
					end
					result = getAssetInfoUtil.fromAsset(p2.data[1])
				end
				local assetType = result and result.type or ""

				if isCreatorStoreAssetType(assetType) then
					return getCreatorStoreProductInfo(data, p, assetType):andThen(function(p)
						local result2 = getCreatorStoreProductInfoUtil.fromProduct(p)
						return {
							AssetId = result.id,
							AssetType = assetType,
							AssetTypeId = result.typeId,
							Creator = {
								CreatorTargetId = result.creator.targetId,
								CreatorType = result.creator.type,
							},
							Description = result.description,
							IsFiatPriced = result2.basePrice
								and result2.basePrice.quantity
								and result2.basePrice.quantity.significand ~= 0,

							IsForSale = result2.purchasable,
							IsPublicDomain = result.isPublicDomainEnabled,
							Name = result.name,
							PriceInRobux = 0,
							ProductId = result.id,
						}
					end)
				end
				if FFlagEnableFetchCartPricingDuringInExperience then
					return data.getProductInfo(p, infoType)
						:andThen(function(p)
							if p.CollectibleItemId and callback then
								return callback(p.CollectibleItemId)
									:andThen(function()
										return p
									end)
									:catch(function()
										return p
									end)
							end
							return p
						end)
						:catch(function(_)
							return Promise.reject(PurchaseError.UnknownFailureNoItemName)
						end)
				end
				return data.getProductInfo(p, infoType):catch(function(_)
					return Promise.reject(PurchaseError.UnknownFailureNoItemName)
				end)
			end)
			:catch(function(_)
				return Promise.reject(PurchaseError.UnknownFailureNoItemName)
			end)

		if FFlagRefreshPriceOnRetryAfterUpsell and data3 then
			return Promise.all({
				productInfo = productInfo,
				refreshedPrice = fetchRefreshedPrice(data, p, "asset", data3),
			}):andThen(function(p)
				local productInfo = p.productInfo
				if FFlagFixTimedOptionRefresh then
					local refreshedPrice = p.refreshedPrice
					if refreshedPrice ~= nil then
						for k, v in pairs(refreshedPrice) do
							productInfo[k] = v
						end
					end
				elseif p.refreshedPrice ~= nil then
					productInfo.refreshedExpectedPrice = p.refreshedPrice
				end

				return productInfo
			end)
		end

		return productInfo
	elseif infoType == ProductTypeEnum.Experience then
		return data.getExperienceProductInfo(p)
			:andThen(function(p2)
				if
					p2
					and p2.data
					and p2.data[1]
					and data2.name
					and (FFlagExperiencePurchaseFallbackToGameIcon or data2.imageUrl)
				then
					local result = getExperienceProductInfoUtil.fromProduct(p2.data[1])
					local imageUrl = data2.imageUrl
					if FFlagExperiencePurchaseFallbackToGameIcon then
						imageUrl = getExperienceProductImageUrl(data2.imageUrl, p)
					end
					return {
						IsForSale = result.isForSale,
						PriceInRobux = result.price,
						ProductId = result.productId,
						SellerId = result.sellerId,
						Name = data2.name,
						ImageUrl = imageUrl,
					}
				end
				return Promise.reject(PurchaseError.UnknownFailureNoItemName)
			end)
			:catch(function(_)
				return Promise.reject(PurchaseError.UnknownFailureNoItemName)
			end)
	elseif infoType == ProductTypeEnum.Look then
		if FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell then
			return data.GetLookDetailsV2ProductInfo(p)
				:andThen(function(p)
					local result = handleLooksProductInfoResult(p, data2)
					if not result then
						return Promise.reject(PurchaseError.UnknownFailureNoItemName)
					end
					if FFlagRefreshLookPriceOnRetryAfterUpsell then
						result.refreshedExpectedPrice = result.PriceInRobux
					end
					return result
				end)
				:catch(function()
					return Promise.reject(PurchaseError.UnknownFailureNoItemName)
				end)
		end
		return Promise.resolve({
			PriceInRobux = data2.expectedPrice,
			IsForSale = true,
			Name = "Looks",
		})
	end
	if FFlagEnableUnifiedPurchaseFlowForDevSubs and infoType == ProductTypeEnum.DeveloperSubscription then
		return data.getSubscriptionProductInfo(p)
			:andThen(function(data)
				if data and data.Name then
					local fFlagDiscountInfo = GetFFlagDiscountInfoForSubscriptionPurchaseModalLua()
					local userBasePriceInRobux = if fFlagDiscountInfo then data.UserBasePriceInRobux else nil
					local priceDiscountDetails = if fFlagDiscountInfo then data.PriceDiscountDetails else nil
					return {
						Name = data.Name,
						Description = data.Description,
						IconImageAssetId = data.IconImageAssetId,
						IsForSale = data.IsForSale,
						DisplayPrice = data.DisplayPrice,
						SubscriptionProviderName = data.SubscriptionProviderName,
						PriceInRobux = data.PriceInRobux,
						PriceTier = data.PriceTier,
						ProductType = ProductTypeEnum.DeveloperSubscription,
						UserBasePriceInRobux = userBasePriceInRobux,
						PriceDiscountDetails = priceDiscountDetails,
					}
				end
				return Promise.reject(PurchaseError.UnknownFailureNoItemName)
			end)
			:catch(function(_)
				return Promise.reject(PurchaseError.UnknownFailureNoItemName)
			end)
	end
	if FFlagLuaAppsEnablePromptVIPServerPurchase and infoType == ProductTypeEnum.VIPServer then
		return getUniversePrivateServerSettings(data, p):andThen(function(p2)
			local privateServerData = p2.privateServerData
			local amountInRobux = 0
			local discounts = privateServerData.discounts or {}
			for _, discount in discounts do
				if discount.source == "RobloxSubscription" and discount.robux > 0 then
					amountInRobux += discount.robux
				end
			end

			local price = privateServerData.price or 0
			local isFreeWithRobloxPlus = price == 0 and amountInRobux > 0
			local userBasePriceInRobux
			local priceDiscountDetails
			if amountInRobux > 0 then
				local sum = price + amountInRobux
				userBasePriceInRobux = sum
				priceDiscountDetails = {
					{
						Type = IAPExperience.DiscountType.RobloxPlusSubscription,
						AmountInRobux = amountInRobux,
						Percent = math.floor(amountInRobux * 100 / sum),
					},
				}
			end

			return data.getProductInfo(p2.rootPlaceId, Enum.InfoType.Asset)
				:andThen(function(p3)
					return {
						IsForSale = true,
						PriceInRobux = privateServerData.price,
						UserBasePriceInRobux = userBasePriceInRobux,
						PriceDiscountDetails = priceDiscountDetails,
						ProductId = privateServerData.privateServerProductId,
						Name = p3.Name,
						ImageUrl = getExperienceProductImageUrl(nil, p),
						IsFreeWithRobloxPlus = isFreeWithRobloxPlus,
						IsMonthlyPrice = true,

						Creator = {
							CreatorType = game.CreatorType == Enum.CreatorType.Group and "Group" or "User",
							CreatorTargetId = game.CreatorId,
						},
					}
				end)
				:catch(function()
					return Promise.reject(PurchaseError.UnknownFailureNoItemName)
				end)
		end)
	end
	return data.getProductInfo(p, infoType):catch(function(_)
		return Promise.reject(PurchaseError.UnknownFailureNoItemName)
	end)
end

return getProductInfo