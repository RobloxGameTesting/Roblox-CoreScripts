local Package = script.Parent.Parent
local Workspace = game:GetService("Workspace")

local types = require(Package.types)

local SetPromptState = require(Package.Actions.SetPromptState)
local PurchaseCompleteRecieved = require(Package.Actions.PurchaseCompleteRecieved)
local PromptState = require(Package.Enums.PromptState)
local Thunk = require(Package.Thunk)
local completeRequest = require(Package.Thunks.completeRequest)
local FFlagSkipCompletionModalForMarketplace = require(Package.Parent.SharedFlags).FFlagSkipCompletionModalForMarketplace
local logUnifiedPurchaseTelemetryCounter = require(Package.Utils.logUnifiedPurchaseTelemetryCounter)
local UnifiedPurchaseTelemetry = require(Package.Events.UnifiedPurchaseTelemetry)
local sendUnifiedPurchaseEventLog = require(Package.Utils.sendUnifiedPurchaseEventLog)
local UnifiedPurchaseEventNameEnum = require(Package.Enums.UnifiedPurchaseEventNameEnum)
local getFeatureKeyForSurface = require(Package.Utils.getFeatureKeyForSurface)
local FFlagRefetchBothOfferKeysAfterPurchase = require(Package.Flags.FFlagRefetchBothOfferKeysAfterPurchase)
local FFlagCompletePurchaseLogProductUniverseId = require(Package.Flags.FFlagCompletePurchaseLogProductUniverseId)
local InExperienceOffers = require(Package.Parent.InExperienceOffers)

local function completePurchase(player)
	return Thunk.new(script.Name, {}, function(object, _)
		local purchasingStartTime = object:getState().purchasingStartTime
		local difference = Workspace.DistributedGameTime - purchasingStartTime

		object:dispatch(PurchaseCompleteRecieved())

		object:flush()

		local purchaseAnalyticsMetadata = object:getState().purchaseAnalyticsMetadata
		if purchaseAnalyticsMetadata then
			local offersStore = InExperienceOffers.getOffersStore(false)
			local offers = offersStore.getOffers(false)
			local featureKeys = InExperienceOffers.FeatureKeys
			local getOffersForKey = InExperienceOffers.Utils.getOffersForKey
			if FFlagRefetchBothOfferKeysAfterPurchase then
				local shops = { featureKeys.RobloxShop, featureKeys.DeveloperShop }
				if InExperienceOffers.Utils.hasOfferForAnyKey(offers, shops) then
					offersStore.fetchOffers(shops)
				end
			elseif getFeatureKeyForSurface(purchaseAnalyticsMetadata.surface) == featureKeys.RobloxShop then
				if getOffersForKey(offers, featureKeys.RobloxShop) ~= nil then
					offersStore.fetchOffers({ featureKeys.RobloxShop })
				end
			elseif getOffersForKey(offers, featureKeys.DeveloperShop) ~= nil then
				offersStore.fetchOffers({ featureKeys.DeveloperShop })
			end
		end

		if object:getState().isUserEligibleForUnifiedPurchaseFlow then
			local state = object:getState()
			local postPurchaseActions = state.postPurchaseActions
			local postPurchaseActionsState = state.postPurchaseActionsState or {}
			if postPurchaseActions then
				for _, postPurchaseAction in ipairs(postPurchaseActions) do
					if
						postPurchaseAction
						and postPurchaseAction.actionKey
						and postPurchaseAction.isActionSelected ~= nil
					then
						postPurchaseActionsState[postPurchaseAction.actionKey] = postPurchaseAction.isActionSelected
					end
				end
			end

			if state.purchaseCallbacks and state.purchaseCallbacks.onPurchaseSuccess then
				state.purchaseCallbacks.onPurchaseSuccess(player, postPurchaseActionsState)
			end

			if state.purchaseAnalyticsMetadata then
				local purchaseAnalyticsMetadata2 = state.purchaseAnalyticsMetadata

				logUnifiedPurchaseTelemetryCounter(
					UnifiedPurchaseTelemetry.UnifiedProductPurchaseModalPurchaseSuccessCounter,
					purchaseAnalyticsMetadata2.surface,
					purchaseAnalyticsMetadata2.productType
				)

				sendUnifiedPurchaseEventLog({
					event_name = UnifiedPurchaseEventNameEnum.ItemPurchaseSuccess,
					purchase_flow_uuid = purchaseAnalyticsMetadata2.purchaseFlowUUID,
					product_id = purchaseAnalyticsMetadata2.productId,
					product_type = purchaseAnalyticsMetadata2.productType,
					product_target_id = purchaseAnalyticsMetadata2.productTargetId,
					robux_price = purchaseAnalyticsMetadata2.price,
					surface = purchaseAnalyticsMetadata2.surface,
					user_roblox_balance = purchaseAnalyticsMetadata2.userRobuxBalance,
					salelocation_universeid = purchaseAnalyticsMetadata2.saleLocationUniverseId,
					product_universeid = if FFlagCompletePurchaseLogProductUniverseId
						then purchaseAnalyticsMetadata2.productUniverseId
						else nil,
				})
			end
		end

		if FFlagSkipCompletionModalForMarketplace then
			local purchaseOptions = object:getState().purchaseOptions
			if purchaseOptions and purchaseOptions.skipPurchaseSuccessModal then
				object:dispatch(SetPromptState(PromptState.PurchaseComplete))
				return object:dispatch(completeRequest())
			end
		end

		if difference >= 1 then
			return object:dispatch(SetPromptState(PromptState.PurchaseComplete))
		end
		delay(1 - difference, function()
			return object:dispatch(SetPromptState(PromptState.PurchaseComplete))
		end)
	end)
end

return completePurchase