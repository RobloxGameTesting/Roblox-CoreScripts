local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local InExperienceOffers = require(parent.InExperienceOffers)
local Promise = require(PurchasePrompt.Promise)
local Network = require(PurchasePrompt.Services.Network)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local Thunk = require(PurchasePrompt.Thunk)
local types = require(PurchasePrompt.types)

local postInGameItemCartPricing = require(PurchasePrompt.Network.postInGameItemCartPricing)
local MockPostInGameItemCartPricing = require(PurchasePrompt.Mocks.MockPostInGameItemCartPricing)
local FFlagMockCartPricingResponseInStudio = require(PurchasePrompt.Flags.FFlagMockCartPricingResponseInStudio)
local getInGameItemCartPricingRequestedItems = require(PurchasePrompt.Utils.getInGameItemCartPricingRequestedItems)
local getInGameItemProductIdentifier = require(PurchasePrompt.Utils.getInGameItemProductIdentifier)
local getFeatureKeyForSurface = require(PurchasePrompt.Utils.getFeatureKeyForSurface)
local getProductTypeFromRequestType = require(PurchasePrompt.Utils.getProductTypeFromRequestType)
local logUnifiedPurchaseTelemetryCounter = require(PurchasePrompt.Utils.logUnifiedPurchaseTelemetryCounter)
local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)

local SetCartPricingFetching = require(PurchasePrompt.Actions.SetCartPricingFetching)
local SetCartPricingResponse = require(PurchasePrompt.Actions.SetCartPricingResponse)
local SetCartPricingFetchFailed = require(PurchasePrompt.Actions.SetCartPricingFetchFailed)

local v = if FFlagMockCartPricingResponseInStudio then { Network, ExternalSettings } else { Network }

local function resolveProductIdentifier(state)
	local promptRequest = state.promptRequest
	if promptRequest == nil then
		return nil
	end
	return getInGameItemProductIdentifier(promptRequest.infoType, promptRequest.id)
end

local function fetchInGameItemCartPricing(p)
	return Thunk.new(script.Name, v, function(object, networks)
		local network = networks[Network]
		local state = object:getState()

		local studio = FFlagMockCartPricingResponseInStudio and networks[ExternalSettings].isStudio()
		local postInGameItemCartPricing2
		if studio then
			postInGameItemCartPricing2 = MockPostInGameItemCartPricing
		else
			postInGameItemCartPricing2 = postInGameItemCartPricing
		end

		local result = getInGameItemCartPricingRequestedItems(resolveProductIdentifier(state))
		if result == nil or #result == 0 then
			return Promise.resolve(nil)
		end

		local userId = Players.LocalPlayer.UserId
		local purchaseAnalyticsMetadata = state.purchaseAnalyticsMetadata
		local surface = purchaseAnalyticsMetadata and purchaseAnalyticsMetadata.surface
		local featureKey = getFeatureKeyForSurface(surface)

		if not studio then
			local offers = InExperienceOffers.getOffersStore(false).getOffers(false)
			local offers2 = InExperienceOffers.Utils.getOffersForKey(
				offers,
				featureKey,
				InExperienceOffers.OfferStatuses.Available
			)
			if offers2 == nil then
				return Promise.resolve(nil)
			end
		end

		local productType = getProductTypeFromRequestType(state.promptRequest.requestType)

		local guid = HttpService:GenerateGUID(false)
		object:dispatch(SetCartPricingFetching(guid))

		local function isCurrentRequest(): boolean -- 2 equivalent calls inferred from this helper
			local cartPricing = object:getState().cartPricing
			return cartPricing ~= nil and cartPricing.requestId == guid
		end

		return postInGameItemCartPricing2(network, userId, featureKey, result, p, surface, productType)
			:andThen(function(p)
				if not isCurrentRequest() then -- inferred equivalent call
					return nil
				end

				if p == nil then
					object:dispatch(SetCartPricingFetchFailed())
					return nil
				end

				object:dispatch(SetCartPricingResponse(p))
				return p
			end)
			:catch(function()
				logUnifiedPurchaseTelemetryCounter(
					UnifiedPurchaseTelemetry.UnifiedCartPricingHandlerErrorCounter,
					surface,
					productType
				)

				if isCurrentRequest() then -- inferred equivalent call
					object:dispatch(SetCartPricingFetchFailed())
				end
			end)
	end)
end

return fetchInGameItemCartPricing