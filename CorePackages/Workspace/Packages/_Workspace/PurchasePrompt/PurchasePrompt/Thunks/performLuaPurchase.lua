local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local parent = PurchasePrompt.Parent
local IAPExperience = require(parent.IAPExperience)
local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse

local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local SetEconomicRestrictionError = require(PurchasePrompt.Actions.SetEconomicRestrictionError)
local VIPServerCreated = require(PurchasePrompt.Actions.VIPServerCreated)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Network = require(PurchasePrompt.Services.Network)
local Analytics = require(PurchasePrompt.Services.Analytics)
local Thunk = require(PurchasePrompt.Thunk)
local Promise = require(PurchasePrompt.Promise)
local Constants = require(PurchasePrompt.Misc.Constants)
local types = require(PurchasePrompt.types)
local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local completePurchase = require(script.Parent.completePurchase)
local handlePriceChangedError = require(PurchasePrompt.Utils.handlePriceChangedError)

local performDevProductEdpPurchase = require(PurchasePrompt.Network.performDevProductEdpPurchase)
local performExperiencePurchase = require(PurchasePrompt.Network.performExperiencePurchase)
local performLookPurchase = require(PurchasePrompt.Network.performLookPurchase)
local performDeveloperSubscriptionRobuxPurchase = require(PurchasePrompt.Network.performDeveloperSubscriptionRobuxPurchase)
local performDeveloperSubscriptionFiatPurchase = require(PurchasePrompt.Network.performDeveloperSubscriptionFiatPurchase)
local performVIPServerPurchase = require(PurchasePrompt.Network.performVIPServerPurchase)

local deriveSelectedOfferIdsFromCartPricing = require(PurchasePrompt.Utils.deriveSelectedOfferIdsFromCartPricing)
local applyCartPricingOffersToLineItems = require(PurchasePrompt.Utils.applyCartPricingOffersToLineItems)
local selectProductPrice = require(PurchasePrompt.Selectors.selectProductPrice)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagPurchasePromptFetchCartPricingForLooks = require(parent.SharedFlags).FFlagPurchasePromptFetchCartPricingForLooks
local FFlagEnablePriceChangedErrorHandling = require(PurchasePrompt.Flags.FFlagEnablePriceChangedErrorHandling)
local FFlagEnableRequestLocationTypeForSduiPurchase = require(PurchasePrompt.Flags.FFlagEnableRequestLocationTypeForSduiPurchase)

local FFlagSendIdempotencyKeyForEdpDevProductPurchase = require(PurchasePrompt.Flags.FFlagSendIdempotencyKeyForEdpDevProductPurchase)
local FFlagEnableSearchGameItemOwnershipUpdate = require(parent.SharedFlags).FFlagEnableSearchGameItemOwnershipUpdate
local FFlagEnableEdpPreviewPurchaseSurface = require(parent.SharedFlags).FFlagEnableEdpPreviewPurchaseSurface
local FFlagEnableExperienceStoreRequestLocationType = require(PurchasePrompt.Flags.FFlagEnableExperienceStoreRequestLocationType)

local FFlagEnableCampaignGameItemPurchaseLocation = require(parent.SharedFlags).FFlagEnableCampaignGameItemPurchaseLocation
local FFlagAppIaHomeCampaignSubTab = require(parent.SharedFlags).FFlagAppIaHomeCampaignSubTab
local FFlagEnableGameItemDetailsSdui = require(parent.SharedFlags).FFlagEnableGameItemDetailsSdui

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase
local RobloxTranslator = require(parent.RobloxTranslator)

local productPurchaseSurface = require(parent.PurchasePromptLite).Enums.ProductPurchaseSurface

local bySurface = {
	[productPurchaseSurface.EDP] = "ExperienceDetailPage",
	[productPurchaseSurface.EDPPreview] = FFlagEnableEdpPreviewPurchaseSurface and "ExperienceDetailPagePreview" or nil,

	[productPurchaseSurface.ExperienceStore] = FFlagEnableExperienceStoreRequestLocationType and "ExperienceStore"
		or "ExperienceDetailPage",

	[productPurchaseSurface.HomePageGameItemShop] = "HomePageGameItemShop",
	[productPurchaseSurface.SearchPageGameItemShop] = FFlagEnableSearchGameItemOwnershipUpdate
		and "SearchPageGameItemShop"
		or nil,

	[productPurchaseSurface.CampaignPageGameItemShop] = FFlagEnableCampaignGameItemPurchaseLocation
		and "CampaignPageGameItemShop"
		or FFlagAppIaHomeCampaignSubTab and "HomePageGameItemShop"
		or nil,

	[productPurchaseSurface.GameItemDetailsPage] = FFlagEnableGameItemDetailsSdui and "GameItemDetailsPage" or nil,
}

local function decodePurchasePayload(purchasePayload: string?) -- 1 equivalent call inferred from this helper
	if type(purchasePayload) ~= "string" or purchasePayload == "" then
		return nil
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, purchasePayload)
	if not success or type(result) ~= "table" or type(result.surface) ~= "table" then
		return nil
	end

	return result
end

local parseEconomicRestrictionsFailureReason = IAPExperience.Utility.parseEconomicRestrictionsFailureReason

local parseEconomicRestrictionsExpirationTimeInMinutes = IAPExperience.Utility.parseEconomicRestrictionsExpirationTimeInMinutes

local list = {
	Network,
	Analytics,
}

local function handleGenericPurchaseError(node, p, kind: string?)
	if isEconomicRestrictionResponse(p) then
		local economicRestrictionsFailureReason = parseEconomicRestrictionsFailureReason(p)
		local economicRestrictionsExpirationTimeInMinutes = parseEconomicRestrictionsExpirationTimeInMinutes(p)
		node:dispatch(SetEconomicRestrictionError(
			economicRestrictionsFailureReason,
			economicRestrictionsExpirationTimeInMinutes
		))
		node:dispatch(ErrorOccurred(PurchaseError.EconomicRestriction))
		return
	end

	if handlePriceChangedError(node, p, kind) then
		return
	end

	if PurchaseError.isMember(p) then
		node:dispatch(ErrorOccurred(p))
		return
	end

	node:dispatch(ErrorOccurred(PurchaseError.UnknownFailure))
end

local function performLuaPurchase()
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local analytics = networks[Analytics]

		local state = object:getState()
		local productInfo = state.productInfo
		local price = productInfo.price
		local productId = productInfo.productId
		local promptRequest = state.promptRequest
		local id = state.promptRequest.id
		local productPayload = state.productPayload

		if productPayload.kind == "Product" then
			local state2 = {
				expectedCurrency = Constants.Currency.Robux,
				expectedPrice = price,
				saleLocationId = productPayload.universeId,
			}

			if FFlagSendIdempotencyKeyForEdpDevProductPurchase then
				state2.idempotencyKey = promptRequest.idempotencyKey
			end

			if FFlagEnableRequestLocationTypeForSduiPurchase then
				local surface = state.purchaseAnalyticsMetadata and state.purchaseAnalyticsMetadata.surface
				state2.requestLocationType = surface ~= nil and bySurface[surface] or ""
			end

			state2.purchasePayload = decodePurchasePayload(productPayload.purchasePayload) -- inferred equivalent call

			return performDevProductEdpPurchase(network, productId, state2)
				:andThen(function(p)
					object:dispatch(completePurchase(p))

					analytics.signalPurchaseSuccess(id, Enum.InfoType.Product, nil, p)

					return Promise.resolve(p)
				end)
				:catch(function(err)
					handleGenericPurchaseError(
						object,
						err,
						if FFlagEnablePriceChangedErrorHandling then productPayload.kind else nil
					)
				end)
		elseif productPayload.kind == ProductTypeEnum.Experience then
			local v = {
				expectedCurrency = Constants.Currency.Robux,
				expectedPrice = price,
				sellerId = productInfo.sellerId,
			}
			return performExperiencePurchase(network, productId, v)
				:andThen(function(p)
					object:dispatch(completePurchase(p))

					return Promise.resolve(p)
				end)
				:catch(function(err)
					handleGenericPurchaseError(
						object,
						err,
						if FFlagEnablePriceChangedErrorHandling then productPayload.kind else nil
					)
				end)
		elseif productPayload.kind == ProductTypeEnum.Look then
			local expectedPrice = productPayload.expectedPrice
			local selectedOfferIds
			local bulkPurchaseLineItems
			if FFlagPurchasePromptFetchCartPricingForLooks then
				bulkPurchaseLineItems = productPayload.bulkPurchaseLineItems

				local cartPricing = state.cartPricing
				local response = cartPricing and cartPricing.response
				if response ~= nil then
					expectedPrice = selectProductPrice(state) or expectedPrice
					selectedOfferIds = deriveSelectedOfferIdsFromCartPricing(response)

					if bulkPurchaseLineItems ~= nil then
						bulkPurchaseLineItems = applyCartPricingOffersToLineItems(
							bulkPurchaseLineItems,
							response,
							selectedOfferIds
						)
					end
				else
					selectedOfferIds = {}
				end
			end
			local v = {
				lookId = productPayload.id,
				idempotencyKey = HttpService:GenerateGUID(false),
				expectedPrice = expectedPrice,
				salesLocationId = productPayload.salesLocationId,
				excludedAssets = productPayload.excludedAssetIds,
				excludedBundles = productPayload.excludedBundleIds,
				timedOptions = productPayload.timedOptions,
				selectedOfferIds = selectedOfferIds,
				bulkPurchaseLineItems =
					if FFlagPurchasePromptFetchCartPricingForLooks then bulkPurchaseLineItems else nil,
			}

			return performLookPurchase(network, productPayload.id, v)
				:andThen(function(p)
					object:dispatch(completePurchase(p))

					return Promise.resolve(p)
				end)
				:catch(function(err)
					handleGenericPurchaseError(
						object,
						err,
						if FFlagEnablePriceChangedErrorHandling then productPayload.kind else nil
					)
				end)
		end
		if
			FFlagEnableUnifiedPurchaseFlowForDevSubs
			and productPayload.kind == ProductTypeEnum.DeveloperSubscription
		then
			local subscriptionId = productPayload.subscriptionId

			local v
			if productPayload.isSubscriptionInRobux then
				v = performDeveloperSubscriptionRobuxPurchase(network, subscriptionId, productPayload.expectedPrice)
			else
				v = performDeveloperSubscriptionFiatPurchase(network, subscriptionId)
			end

			return v:andThen(function()
				object:dispatch(completePurchase())
				return Promise.resolve()
			end)
				:catch(function(err)
					handleGenericPurchaseError(
						object,
						err,
						if FFlagEnablePriceChangedErrorHandling then productPayload.kind else nil
					)
				end)
		elseif FFlagLuaAppsEnablePromptVIPServerPurchase and productPayload.kind == ProductTypeEnum.VIPServer then
			local v = {
				name = RobloxTranslator:FormatByKey("Feature.PrivateServers.Label.OwnersServer", {
					displayName = Players.LocalPlayer.DisplayName,
				}),
				expectedPrice = price,
				idempotencyKey = promptRequest.idempotencyKey,
			}

			return performVIPServerPurchase(network, productPayload.universeId, v)
				:andThen(function(data)
					local name = if type(data.name) == "string" then data.name else v.name
					local accessCode = if type(data.accessCode) == "string" then data.accessCode else nil
					object:dispatch(VIPServerCreated(data.vipServerId, name, accessCode))
					object:dispatch(completePurchase(data))

					return Promise.resolve(data)
				end)
				:catch(function(err)
					handleGenericPurchaseError(
						object,
						err,
						if FFlagEnablePriceChangedErrorHandling then productPayload.kind else nil
					)
				end)
		end
	end)
end

return performLuaPurchase