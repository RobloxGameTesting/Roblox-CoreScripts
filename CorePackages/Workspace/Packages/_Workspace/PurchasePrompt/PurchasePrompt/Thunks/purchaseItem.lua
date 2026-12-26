local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ExperienceAuthService = game:GetService("ExperienceAuthService")

local parent = PurchasePrompt.Parent
local IAPExperience = require(parent.IAPExperience)
local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse
local parseEconomicRestrictionsFailureReason = IAPExperience.Utility.parseEconomicRestrictionsFailureReason

local parseEconomicRestrictionsExpirationTimeInMinutes = IAPExperience.Utility.parseEconomicRestrictionsExpirationTimeInMinutes

local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local StartPurchase = require(PurchasePrompt.Actions.StartPurchase)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local SetEconomicRestrictionError = require(PurchasePrompt.Actions.SetEconomicRestrictionError)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local ItemType = require(PurchasePrompt.Enums.ItemType)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local RequestType = require(PurchasePrompt.Enums.RequestType)
local getToolAsset = require(PurchasePrompt.Network.getToolAsset)
local performPurchase = require(PurchasePrompt.Network.performPurchase)
local performPurchaseV2 = require(PurchasePrompt.Network.performPurchaseV2)
local performCreatorStorePurchase = require(PurchasePrompt.Network.performCreatorStorePurchase)
local Network = require(PurchasePrompt.Services.Network)
local Analytics = require(PurchasePrompt.Services.Analytics)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local isCreatorStoreAssetType = require(PurchasePrompt.Utils.isCreatorStoreAssetType)
local Thunk = require(PurchasePrompt.Thunk)
local Promise = require(PurchasePrompt.Promise)
local types = require(PurchasePrompt.types)
local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local selectProductPrice = require(PurchasePrompt.Selectors.selectProductPrice)
local derivePurchaseOptionsFromCartPricingResponse = require(PurchasePrompt.Utils.derivePurchaseOptionsFromCartPricingResponse)
local mergeOfferIdsIntoPurchasePayload = require(PurchasePrompt.Utils.mergeOfferIdsIntoPurchasePayload)

local performLuaPurchase = require(PurchasePrompt.Thunks.performLuaPurchase)
local handlePriceChangedError = require(PurchasePrompt.Utils.handlePriceChangedError)

local completePurchase = require(script.Parent.completePurchase)
local completeRequest = require(script.Parent.completeRequest)
local hideWindow = require(script.Parent.hideWindow)
local GetFFlagEnableCreatorStorePurchasingCutover = require(PurchasePrompt.Flags.GetFFlagEnableCreatorStorePurchasingCutover)
local logUnifiedPurchaseTelemetryCounter = require(PurchasePrompt.Utils.logUnifiedPurchaseTelemetryCounter)
local reportPurchasePromptNonCollectiblePurchase = require(PurchasePrompt.Telemetry.reportPurchasePromptNonCollectiblePurchase)
local UnifiedPurchaseTelemetry = require(PurchasePrompt.Events.UnifiedPurchaseTelemetry)

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = require(parent.SharedFlags).FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow

local EngineFeatureEnablePurchasePayload = require(parent.SharedFlags).EngineFeatureEnablePurchasePayload
local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs
local FFlagMockDevSubPurchaseInStudio = require(PurchasePrompt.Flags.FFlagMockDevSubPurchaseInStudio)
local FFlagPurchasePromptHandleEngineGcsChallenges = require(PurchasePrompt.Flags.FFlagPurchasePromptHandleEngineGcsChallenges)

local FFlagEnableMarketplacePurchaseDeepLinkAttribution = require(parent.SharedFlags).FFlagEnableMarketplacePurchaseDeepLinkAttribution

local FFlagEnableNonCollectiblePurchaseCountersLua = require(parent.SharedFlags).FFlagEnableNonCollectiblePurchaseCountersLua

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local list = {
	Network,
	Analytics,
	ExternalSettings,
}

function isLuaPurchase(productPayload)
	if productPayload == nil then
		return false
	end

	return productPayload.kind == ProductTypeEnum.Product and productPayload.universeId ~= nil
		or productPayload.kind == ProductTypeEnum.Experience
		or productPayload.kind == ProductTypeEnum.Look
		or FFlagEnableUnifiedPurchaseFlowForDevSubs and productPayload.kind == ProductTypeEnum.DeveloperSubscription
		or FFlagLuaAppsEnablePromptVIPServerPurchase and productPayload.kind == ProductTypeEnum.VIPServer
end

local function closePromptAfterChallengeCancelled(object, purchaseFlow) -- 2 equivalent calls inferred from this helper
	if purchaseFlow == PurchaseFlow.RobuxUpsellV2 or purchaseFlow == PurchaseFlow.LargeRobuxUpsell then
		object:dispatch(completeRequest())
	else
		object:dispatch(hideWindow())
	end
end

local function purchaseItem()
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local externalSettings = networks[ExternalSettings]
		local analytics = networks[Analytics]

		local state = object:getState()
		local purchaseFlow = state.purchaseFlow
		local requestType = state.promptRequest.requestType

		if state.cartPricing ~= nil and state.cartPricing.isFetching then
			local purchaseAnalyticsMetadata = state.purchaseAnalyticsMetadata
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedCartPricingBuyBlockedWhileFetchingCounter,
				purchaseAnalyticsMetadata and purchaseAnalyticsMetadata.surface,
				purchaseAnalyticsMetadata and purchaseAnalyticsMetadata.productType
			)
			return
		end

		local platform = externalSettings.getPlatform()

		object:dispatch(StartPurchase(Workspace.DistributedGameTime))

		if object:getState().isUserEligibleForUnifiedPurchaseFlow then
			logUnifiedPurchaseTelemetryCounter(
				UnifiedPurchaseTelemetry.UnifiedProductPurchaseModalPurchaseAttemptedCounter,
				state.purchaseAnalyticsMetadata.surface,
				state.purchaseAnalyticsMetadata.productType
			)

			if state.purchaseCallbacks and state.purchaseCallbacks.onPurchaseAttempt then
				state.purchaseCallbacks.onPurchaseAttempt()
			end
		end

		if requestType == RequestType.AvatarCreationFee then
			local v = ({})
			v.avatarName = state.productInfo.name
			v.avatarDescription = state.productInfo.description
			v.priceFromToken = state.productInfo.price

			local list = { Enum.ExperienceAuthScope.CreatorAssetsCreate }
			ExperienceAuthService:ScopeCheckUIComplete(
				state.promptRequest.id,
				list,
				Enum.ScopeCheckResult.ConsentAccepted,
				v
			)

			analytics.signalAvatarCreationPurchaseSubmit()

			object:dispatch(completePurchase())
			return
		end

		if purchaseFlow == PurchaseFlow.RobuxUpsellV2 or purchaseFlow == PurchaseFlow.LargeRobuxUpsell then
			object:dispatch(SetPromptState(PromptState.PurchaseInProgress))
		end

		local state2 = object:getState()

		local guid = HttpService:GenerateGUID(false)

		local id = state2.promptRequest.id
		local infoType = state2.promptRequest.infoType
		local equipIfPurchased = state2.promptRequest.equipIfPurchased
		local isRobloxPurchase = state2.promptRequest.isRobloxPurchase
		local purchaseAuthToken = state2.promptRequest.purchaseAuthToken
		local idempotencyKey = state2.promptRequest.idempotencyKey
		local collectibleItemId = state2.promptRequest.collectibleItemId
		local collectibleItemInstanceId = state2.promptRequest.collectibleItemInstanceId
		local collectibleProductId = state2.promptRequest.collectibleProductId
		local productPrice = selectProductPrice(state2)
		local assetTypeId = state2.productInfo.assetTypeId
		local assetType = state2.productInfo.assetType
		local productId = state2.productInfo.productId
		local collectibleItemId2 = state2.productInfo.collectibleItemId
		local collectibleProductId2 = state2.productInfo.collectibleProductId

		local v = derivePurchaseOptionsFromCartPricingResponse(state2.cartPricing and state2.cartPricing.response)

		if FFlagEnableMarketplacePurchaseDeepLinkAttribution then
			local deepLinkId = state2.productPayload and state2.productPayload.deepLinkId
			if deepLinkId ~= nil and deepLinkId ~= "" then
				v = v or {}
				v.DeepLinkId = deepLinkId
			end
		end

		local itemType = state2.productInfo.itemType

		analytics.signalProductPurchaseConfirmed(productId, state2.requestType)

		local isBundle = collectibleItemId and collectibleItemId ~= "" and infoType == Enum.InfoType.Bundle
		if isLuaPurchase(state2.productPayload) then
			if
				FFlagMockDevSubPurchaseInStudio
				and FFlagEnableUnifiedPurchaseFlowForDevSubs
				and state2.productPayload.kind == ProductTypeEnum.DeveloperSubscription
				and externalSettings.isStudio()
			then
				object:dispatch(completePurchase())
				return
			end

			object:dispatch(performLuaPurchase())
			return
		end

		if GetFFlagEnableCreatorStorePurchasingCutover() and isCreatorStoreAssetType(assetType) then
			return performCreatorStorePurchase(network, productId, assetType)
				:andThen(function(p)
					object:dispatch(completePurchase())

					analytics.signalPurchaseSuccess(id, infoType, productPrice, p)

					return Promise.resolve()
				end)
				:catch(function(err)
					object:dispatch(ErrorOccurred(err))
				end)
		elseif isBundle or collectibleItemInstanceId and collectibleItemInstanceId ~= "" then
			return performPurchaseV2(
				network,
				infoType,
				productId,
				productPrice,
				guid,
				isRobloxPurchase,
				collectibleItemId,
				collectibleProductId,
				idempotencyKey,
				purchaseAuthToken,
				collectibleItemInstanceId,
				v
			)
				:andThen(function(p)
					object:dispatch(completePurchase(p))

					analytics.signalPurchaseSuccess(id, infoType, productPrice, p)

					return Promise.resolve()
				end)
				:catch(function(err)
					if FFlagPurchasePromptHandleEngineGcsChallenges and err == PurchaseError.ChallengeCancelled then
						closePromptAfterChallengeCancelled(object, purchaseFlow) -- inferred equivalent call
						return
					end

					if isEconomicRestrictionResponse(err) then
						local economicRestrictionsFailureReason = parseEconomicRestrictionsFailureReason(err)
						local economicRestrictionsExpirationTimeInMinutes = parseEconomicRestrictionsExpirationTimeInMinutes(err)
						object:dispatch(SetEconomicRestrictionError(
							economicRestrictionsFailureReason,
							economicRestrictionsExpirationTimeInMinutes
						))
						object:dispatch(ErrorOccurred(PurchaseError.EconomicRestriction))
						return
					end

					if handlePriceChangedError(object, err, state2.productPayload and state2.productPayload.kind) then
						return
					end

					if err == PurchaseError.TwoFactorNeeded then
						analytics.signalTwoSVSettingsErrorShown(productId, infoType)

						if platform == Enum.Platform.Windows or platform == Enum.Platform.OSX then
							err = PurchaseError.TwoFactorNeededSettings
						end
					end

					object:dispatch(ErrorOccurred(err))
				end)
		end
		if FFlagEnableNonCollectiblePurchaseCountersLua and (collectibleItemId2 == nil or collectibleItemId2 == "") then
			reportPurchasePromptNonCollectiblePurchase(infoType, state2.productInfo)
		end

		local timedOptionDays
		if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow then
			timedOptionDays = state2.productPayload and state2.productPayload.timedOptionDays
		end
		local mergedOfferIds
		if EngineFeatureEnablePurchasePayload then
			mergedOfferIds = mergeOfferIdsIntoPurchasePayload(
				state2.productPayload and state2.productPayload.purchasePayload,
				v
			)
		end
		return performPurchase(
			network,
			infoType,
			productId,
			productPrice,
			guid,
			isRobloxPurchase,
			collectibleItemId2,
			collectibleProductId2,
			idempotencyKey,
			purchaseAuthToken,
			if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow then timedOptionDays else nil,
			if EngineFeatureEnablePurchasePayload then mergedOfferIds else nil,
			v
		)
			:andThen(function(p)
				object:dispatch(completePurchase(p))

				if itemType ~= ItemType.Bundle then
					analytics.signalPurchaseSuccess(id, infoType, productPrice, p)
				end

				if equipIfPurchased and assetTypeId == 19 then
					return getToolAsset(network, id):andThen(function(p)
						if p then
							p.Parent = Players.LocalPlayer.Backpack
						end
					end)
				end

				return Promise.resolve()
			end)
			:catch(function(err)
				if FFlagPurchasePromptHandleEngineGcsChallenges and err == PurchaseError.ChallengeCancelled then
					closePromptAfterChallengeCancelled(object, purchaseFlow) -- inferred equivalent call
					return
				end

				if isEconomicRestrictionResponse(err) then
					local economicRestrictionsFailureReason = parseEconomicRestrictionsFailureReason(err)
					local economicRestrictionsExpirationTimeInMinutes = parseEconomicRestrictionsExpirationTimeInMinutes(err)
					object:dispatch(SetEconomicRestrictionError(
						economicRestrictionsFailureReason,
						economicRestrictionsExpirationTimeInMinutes
					))
					object:dispatch(ErrorOccurred(PurchaseError.EconomicRestriction))
					return
				end

				if handlePriceChangedError(object, err, state2.productPayload and state2.productPayload.kind) then
					return
				end

				if err == PurchaseError.TwoFactorNeeded then
					analytics.signalTwoSVSettingsErrorShown(productId, infoType)

					if platform == Enum.Platform.Windows or platform == Enum.Platform.OSX then
						err = PurchaseError.TwoFactorNeededSettings
					end
				end

				object:dispatch(ErrorOccurred(err))
			end)
	end)
end

return purchaseItem