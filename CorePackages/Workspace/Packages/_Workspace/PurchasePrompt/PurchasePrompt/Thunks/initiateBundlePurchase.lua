local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local RequestBundlePurchase = require(PurchasePrompt.Actions.RequestBundlePurchase)
local SetProductPayload = require(PurchasePrompt.Actions.SetProductPayload)
local buildProductPayloadFromInitiateArgs = require(PurchasePrompt.Utils.buildProductPayloadFromInitiateArgs)
local SetPurchaseFlowUUID = require(PurchasePrompt.Actions.SetPurchaseFlowUUID)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local getBundleDetails = require(PurchasePrompt.Network.getBundleDetails)
local getProductPurchasableDetails = require(PurchasePrompt.Network.getProductPurchasableDetails)
local getBalanceInfo = require(PurchasePrompt.Network.getBalanceInfo)
local getIsAlreadyOwned = require(PurchasePrompt.Network.getIsAlreadyOwned)
local Network = require(PurchasePrompt.Services.Network)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local hasPendingRequest = require(PurchasePrompt.Utils.hasPendingRequest)
local Promise = require(PurchasePrompt.Promise)
local Thunk = require(PurchasePrompt.Thunk)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local Logging = require(parent.AppCommonLib).Logging
local LoggingProtocol = require(parent.LoggingProtocol)

local FFlagEnableFetchCartPricingDuringInExperience = require(PurchasePrompt.Parent.SharedFlags).FFlagEnableFetchCartPricingDuringInExperience

local FFlagAXFetchCartPricingDuringInExperienceExposure = require(PurchasePrompt.Parent.SharedFlags).FFlagAXFetchCartPricingDuringInExperienceExposure

local FStringAXFetchCartPricingDuringInExperienceLayerName = require(PurchasePrompt.Parent.SharedFlags).FStringAXFetchCartPricingDuringInExperienceLayerName
local getUnifiedPurchaseFlowEligibility = require(PurchasePrompt.Network.getUnifiedPurchaseFlowEligibility)

local resolveBundlePromptState = require(script.Parent.resolveBundlePromptState)
local fetchCartPricing = require(script.Parent.fetchCartPricing)
local FFlagEnableInExperiencePurchaseModalMetrics = require(PurchasePrompt.Flags.FFlagEnableInExperiencePurchaseModalMetrics)
local trackInExperiencePurchaseStart = require(PurchasePrompt.Utils.trackInExperiencePurchaseStart)

local FFlagEnablePurchaseFlowUUIDMigration = require(PurchasePrompt.Flags.FFlagEnablePurchaseFlowUUIDMigration)

local FFlagUnifiedPurchaseOptimizeTTIMarketplace = require(PurchasePrompt.Parent.SharedFlags).FFlagUnifiedPurchaseOptimizeTTIMarketplace

local FFlagRefreshPriceOnRetryAfterUpsell = require(PurchasePrompt.Flags.FFlagRefreshPriceOnRetryAfterUpsell)
local applyRefreshedPrice =
	if FFlagRefreshPriceOnRetryAfterUpsell then require(PurchasePrompt.Utils.applyRefreshedPrice) else nil

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local getRobloxSubscriptionProducts = RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts

local PurchaseFlowUUIDTelemetry = require(PurchasePrompt.Events.PurchaseFlowUUIDTelemetry)

local list = {
	Network,
	ExternalSettings,
}

local function initiateBundlePurchase(
	player,
	p,
	p2,
	collectibleItemId,
	collectibleItemInstanceId,
	p3,
	p4,
	flag: boolean?
)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local externalSettings = networks[ExternalSettings]

		if hasPendingRequest(object:getState()) and not flag then
			return nil
		end

		local productPayload = object:getState().productPayload
		if not productPayload or not productPayload.kind then
			local productPayloadFromInitiateArgs = buildProductPayloadFromInitiateArgs(
				player,
				Enum.InfoType.Bundle,
				nil,
				nil,
				p,
				p2,
				collectibleItemId,
				collectibleItemInstanceId,
				p3,
				p4,
				nil
			)
			if productPayloadFromInitiateArgs then
				object:dispatch(SetProductPayload(productPayloadFromInitiateArgs))
			end
		end

		if FFlagEnablePurchaseFlowUUIDMigration then
			local guid = HttpService:GenerateGUID(false)
			object:dispatch(SetPurchaseFlowUUID(guid))

			LoggingProtocol.default:logRobloxTelemetryCounter(PurchaseFlowUUIDTelemetry.InitiatePurchaseCounter, 1, {
				method = "initiateBundlePurchase",
			})
		end

		object:dispatch(
			RequestBundlePurchase(
				player,
				p,
				p2,
				collectibleItemId,
				collectibleItemInstanceId,
				p3,
				p4
			)
		)

		if externalSettings.getFlagOrder66() then
			object:dispatch(ErrorOccurred(PurchaseError.PurchaseDisabled))
			return nil
		end

		if FFlagEnableInExperiencePurchaseModalMetrics and not flag then
			trackInExperiencePurchaseStart(object)
		end

		local v
		local providedRobuxBalance
		local fetchProductInfo
		if FFlagUnifiedPurchaseOptimizeTTIMarketplace then
			local state = object:getState()
			local purchaseOptions = state.purchaseOptions
			local purchaseCallbacks = state.purchaseCallbacks

			if purchaseOptions ~= nil and purchaseOptions.shouldSkipOwnershipCheck == true then
				v = true
			end
			if purchaseOptions ~= nil and purchaseOptions.providedRobuxBalance ~= nil then
				providedRobuxBalance = purchaseOptions.providedRobuxBalance
			end
			if purchaseCallbacks ~= nil and purchaseCallbacks.fetchProductInfo ~= nil then
				fetchProductInfo = purchaseCallbacks.fetchProductInfo
			end
		end

		local v2
		if FFlagRefreshPriceOnRetryAfterUpsell and flag then
			local productPayload2 = object:getState().productPayload
			v2 = {
				collectibleItemId = collectibleItemId,
				collectibleItemInstanceId = collectibleItemInstanceId,
				timedOptionDays = if productPayload2 then productPayload2.timedOptionDays else nil,
			}
		end

		local cartPricingResponse
		if FFlagEnableFetchCartPricingDuringInExperience then
			cartPricingResponse = if object:getState().purchaseOptions.shouldFetchCartPricing
				then object:dispatch(fetchCartPricing())
				else nil
		else
			cartPricingResponse = object:dispatch(fetchCartPricing())
		end

		if
			FFlagAXFetchCartPricingDuringInExperienceExposure
			and not object:getState().purchaseOptions.shouldFetchCartPricing
			and not flag
		then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringAXFetchCartPricingDuringInExperienceLayerName)
		end

		local fn = if FFlagEnableFetchCartPricingDuringInExperience and not object:getState().purchaseOptions.shouldFetchCartPricing and not flag
			then function(p)
				return object:dispatch(fetchCartPricing(nil, p))
			end
			else nil

		return Promise.all({
			bundleDetails = if FFlagUnifiedPurchaseOptimizeTTIMarketplace and fetchProductInfo ~= nil and not flag
				then fetchProductInfo()
				else getBundleDetails(
					network,
					player,
					if FFlagRefreshPriceOnRetryAfterUpsell then v2 else nil,
					if FFlagEnableFetchCartPricingDuringInExperience then fn else nil
				),
			accountInfo = Promise.resolve({
				isPremium = Players.LocalPlayer.MembershipType == Enum.MembershipType.Premium,
			}),
			balanceInfo = getBalanceInfo(
				network,
				externalSettings,
				false,
				nil,
				if FFlagUnifiedPurchaseOptimizeTTIMarketplace then providedRobuxBalance else nil
			),
			alreadyOwned = getIsAlreadyOwned(
				network,
				player,
				Enum.InfoType.Bundle,
				if FFlagUnifiedPurchaseOptimizeTTIMarketplace then v else nil
			),
			isUserEligibleForUnifiedPurchaseFlow = getUnifiedPurchaseFlowEligibility(network),
			robloxSubscriptionProducts = getRobloxSubscriptionProducts(network):catch(function()
				return nil
			end),

			cartPricingResponse = cartPricingResponse,
		}):andThen(function(data)
			local v = p4
			if FFlagRefreshPriceOnRetryAfterUpsell and flag then
				local refreshedExpectedPrice = data.bundleDetails.refreshedExpectedPrice
				if refreshedExpectedPrice ~= nil then
					v = refreshedExpectedPrice
					applyRefreshedPrice(object, refreshedExpectedPrice)
				end
			end

			if data.bundleDetails.product then
				if FFlagUnifiedPurchaseOptimizeTTIMarketplace then
					object:dispatch(
						resolveBundlePromptState(
							nil,
							data.bundleDetails,
							data.accountInfo,
							data.balanceInfo,
							v,
							data.alreadyOwned,
							data.isUserEligibleForUnifiedPurchaseFlow,
							data.robloxSubscriptionProducts
						)
					)
					return
				end
				local id = data.bundleDetails.product.id
				getProductPurchasableDetails(network, id):andThen(function(p)
					object:dispatch(
						resolveBundlePromptState(
							p,
							data.bundleDetails,
							data.accountInfo,
							data.balanceInfo,
							v,
							data.alreadyOwned,
							data.isUserEligibleForUnifiedPurchaseFlow,
							data.robloxSubscriptionProducts
						)
					)
				end)
			else
				object:dispatch(ErrorOccurred(PurchaseError.NotForSale))
			end
		end)
			:catch(function(err)
				object:dispatch(ErrorOccurred(err))
			end)
	end)
end

return initiateBundlePurchase