local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local HttpService = game:GetService("HttpService")

local Promise = require(PurchasePrompt.Promise)
local Network = require(PurchasePrompt.Services.Network)
local Thunk = require(PurchasePrompt.Thunk)

local postCartPricing = require(PurchasePrompt.Network.postCartPricing)
local getCartPricingRequestedItemsForCartPricing = require(PurchasePrompt.Utils.getCartPricingRequestedItemsForCartPricing)
local getProductTypeFromRequestType = require(PurchasePrompt.Utils.getProductTypeFromRequestType)
local logUnifiedPurchaseTelemetryCounter = require(PurchasePrompt.Utils.logUnifiedPurchaseTelemetryCounter)
local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)

local FFlagEnableFetchCartPricingDuringInExperience = require(PurchasePrompt.Parent.SharedFlags).FFlagEnableFetchCartPricingDuringInExperience
local defineFastFlag = game:DefineFastFlag("DisableInExpMarketplaceOffersTemp", false)

local SetCartPricingFetching = require(PurchasePrompt.Actions.SetCartPricingFetching)
local SetCartPricingResponse = require(PurchasePrompt.Actions.SetCartPricingResponse)
local SetCartPricingFetchFailed = require(PurchasePrompt.Actions.SetCartPricingFetchFailed)

local list = { Network }

local function resolveCollectibleItemId(state) -- 2 equivalent calls inferred from this helper
	local productInfo = state.productInfo
	if
		productInfo ~= nil
		and type(productInfo.collectibleItemId) == "string"
		and productInfo.collectibleItemId ~= ""
	then
		return productInfo.collectibleItemId
	end
	local promptRequest = state.promptRequest
	local collectibleItemId = promptRequest and promptRequest.collectibleItemId
	if type(collectibleItemId) == "string" and collectibleItemId ~= "" then
		return collectibleItemId
	end
	return nil
end

local function fetchCartPricing(p, p2: string?)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local state = object:getState()
		if not FFlagEnableFetchCartPricingDuringInExperience then
			local purchaseOptions = state.purchaseOptions

			if purchaseOptions == nil or not purchaseOptions.shouldFetchCartPricing then
				return nil
			end
		end

		local cartPricingRequestedItems = getCartPricingRequestedItemsForCartPricing(
			if FFlagEnableFetchCartPricingDuringInExperience then p2 or resolveCollectibleItemId(state) else resolveCollectibleItemId(state), -- inferred equivalent call
			state.productPayload,
			state.productInfo
		)
		if cartPricingRequestedItems == nil or #cartPricingRequestedItems == 0 then
			if FFlagEnableFetchCartPricingDuringInExperience then
				return Promise.resolve(nil)
			end
			return nil
		end

		local purchaseAnalyticsMetadata = state.purchaseAnalyticsMetadata
		local surface = purchaseAnalyticsMetadata and purchaseAnalyticsMetadata.surface

		local productType = getProductTypeFromRequestType(state.promptRequest.requestType)

		local guid = HttpService:GenerateGUID(false)
		object:dispatch(SetCartPricingFetching(guid))

		local function isCurrentRequest(): boolean -- 2 equivalent calls inferred from this helper
			local cartPricing = object:getState().cartPricing
			return cartPricing ~= nil and cartPricing.requestId == guid
		end

		return postCartPricing(network, cartPricingRequestedItems, p, surface, productType)
			:andThen(function(p)
				if defineFastFlag and p2 then
					object:dispatch(SetCartPricingFetchFailed())
					return nil
				elseif not isCurrentRequest() then -- inferred equivalent call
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

return fetchCartPricing