local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local SharedFlags = require(parent.SharedFlags)

local SetABVariation = require(PurchasePrompt.Actions.SetABVariation)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local RequestAssetPurchase = require(PurchasePrompt.Actions.RequestAssetPurchase)
local RequestGamepassPurchase = require(PurchasePrompt.Actions.RequestGamepassPurchase)
local RequestProductPurchase = require(PurchasePrompt.Actions.RequestProductPurchase)
local SetPurchaseFlowUUID = require(PurchasePrompt.Actions.SetPurchaseFlowUUID)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Constants = require(PurchasePrompt.Misc.Constants)
local Network = require(PurchasePrompt.Services.Network)

local deprecated_GetProductInfo = require(PurchasePrompt.Network.deprecated_GetProductInfo)
local getProductInfo = require(PurchasePrompt.Network.getProductInfo)
local getBalanceInfo = require(PurchasePrompt.Network.getBalanceInfo)
local getIsAlreadyOwned = require(PurchasePrompt.Network.getIsAlreadyOwned)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local hasPendingRequest = require(PurchasePrompt.Utils.hasPendingRequest)
local Promise = require(PurchasePrompt.Promise)
local Thunk = require(PurchasePrompt.Thunk)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local Logging = require(parent.AppCommonLib).Logging
local LoggingProtocol = require(parent.LoggingProtocol)
local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local RequestExperiencePurchase = require(PurchasePrompt.Actions.RequestExperiencePurchase)
local RequestLookPurchase = require(PurchasePrompt.Actions.RequestLookPurchase)
local RequestRobuxUpsellPurchase = require(PurchasePrompt.Actions.RequestRobuxUpsellPurchase)
local RequestDeveloperSubscriptionPurchase = require(PurchasePrompt.Actions.RequestDeveloperSubscriptionPurchase)
local RequestVIPServerPurchase = require(PurchasePrompt.Actions.RequestVIPServerPurchase)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(PurchasePrompt.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs
local SetIsUserEligibleForUnifiedPurchaseFlow = require(PurchasePrompt.Actions.SetIsUserEligibleForUnifiedPurchaseFlow)
local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local PromptState = require(PurchasePrompt.Enums.PromptState)

local SetProductPayload = require(PurchasePrompt.Actions.SetProductPayload)
local resolvePromptState = require(script.Parent.resolvePromptState)
local fetchCartPricing = require(script.Parent.fetchCartPricing)
local fetchInGameItemCartPricing = require(script.Parent.fetchInGameItemCartPricing)
local FFlagMockCartPricingResponseInStudio = require(PurchasePrompt.Flags.FFlagMockCartPricingResponseInStudio)
local buildProductPayloadFromInitiateArgs = require(PurchasePrompt.Utils.buildProductPayloadFromInitiateArgs)

local FFlagEnableFetchCartPricingDuringInExperience = require(PurchasePrompt.Parent.SharedFlags).FFlagEnableFetchCartPricingDuringInExperience

local FFlagAXFetchCartPricingDuringInExperienceExposure = require(PurchasePrompt.Parent.SharedFlags).FFlagAXFetchCartPricingDuringInExperienceExposure

local FStringAXFetchCartPricingDuringInExperienceLayerName = require(PurchasePrompt.Parent.SharedFlags).FStringAXFetchCartPricingDuringInExperienceLayerName
local GetFFlagEnableCreatorStorePurchasingCutover = require(PurchasePrompt.Flags.GetFFlagEnableCreatorStorePurchasingCutover)
local FFlagEnablePurchaseFlowUUIDMigration = require(PurchasePrompt.Flags.FFlagEnablePurchaseFlowUUIDMigration)
local getUnifiedPurchaseFlowEligibility = require(PurchasePrompt.Network.getUnifiedPurchaseFlowEligibility)
local FFlagFixPurchasingErrorCounter = require(PurchasePrompt.Flags.FFlagFixPurchasingErrorCounter)
local FFlagRefreshPriceOnRetryAfterUpsell = require(PurchasePrompt.Flags.FFlagRefreshPriceOnRetryAfterUpsell)
local defineFastFlag = game:DefineFastFlag("RefreshDevSubPriceOnRetryAfterUpsell2", false)
local FFlagRefreshLookPriceOnRetryAfterUpsell = require(PurchasePrompt.Flags.FFlagRefreshLookPriceOnRetryAfterUpsell)

local applyRefreshedPrice = if FFlagRefreshPriceOnRetryAfterUpsell or FFlagRefreshLookPriceOnRetryAfterUpsell
	then require(PurchasePrompt.Utils.applyRefreshedPrice)
	else nil

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = require(PurchasePrompt.Parent.SharedFlags).FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow

local FFlagAddPurchaseOptionForProvidingBalance = require(PurchasePrompt.Parent.SharedFlags).FFlagAddPurchaseOptionForProvidingBalance

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(PurchasePrompt.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagUnifiedPurchaseAddSkeleton = require(PurchasePrompt.Parent.SharedFlags).FFlagUnifiedPurchaseAddSkeleton
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagEnableInExperiencePurchaseModalMetrics = require(PurchasePrompt.Flags.FFlagEnableInExperiencePurchaseModalMetrics)
local trackInExperiencePurchaseStart = require(PurchasePrompt.Utils.trackInExperiencePurchaseStart)
local AppContext = require(PurchasePrompt.Utils.AppContext)

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local getRobloxSubscriptionProducts = RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts

local PurchaseFlowUUIDTelemetry = require(PurchasePrompt.Events.PurchaseFlowUUIDTelemetry)

local list = {
	Network,
	ExternalSettings,
}

local function initiatePurchase(
	subscriptionId,
	infoType,
	p,
	p2,
	p3,
	p4,
	collectibleItemId,
	collectibleItemInstanceId,
	p5,
	p6,
	p7,
	flag
)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local externalSettings = networks[ExternalSettings]

		if hasPendingRequest(object:getState()) and not flag then
			return nil
		end

		if FFlagEnablePurchaseFlowUUIDMigration then
			local guid = HttpService:GenerateGUID(false)
			object:dispatch(SetPurchaseFlowUUID(guid))

			LoggingProtocol.default:logRobloxTelemetryCounter(PurchaseFlowUUIDTelemetry.InitiatePurchaseCounter, 1, {
				method = "initiatePurchase",
			})
		end

		if infoType == Enum.InfoType.Asset then
			object:dispatch(
				RequestAssetPurchase(
					subscriptionId,
					p,
					p2,
					p3,
					p4,
					collectibleItemId,
					collectibleItemInstanceId,
					p5,
					p6
				)
			)
		elseif infoType == Enum.InfoType.GamePass then
			object:dispatch(RequestGamepassPurchase(subscriptionId, p3))
		elseif infoType == Enum.InfoType.Product then
			object:dispatch(RequestProductPurchase(subscriptionId, p, p3))
		elseif infoType == ProductTypeEnum.Experience then
			object:dispatch(RequestExperiencePurchase(subscriptionId))
		elseif infoType == ProductTypeEnum.Look then
			object:dispatch(RequestLookPurchase(subscriptionId))
		elseif FFlagEnableUnifiedPurchaseFlowForDevSubs and infoType == ProductTypeEnum.DeveloperSubscription then
			object:dispatch(RequestDeveloperSubscriptionPurchase(subscriptionId, p6))
		elseif FFlagAXMISWithBlackbird and infoType == ProductTypeEnum.RobuxUpsell then
			object:dispatch(RequestRobuxUpsellPurchase())
		elseif infoType == ProductTypeEnum.VIPServer then
			object:dispatch(RequestVIPServerPurchase())
		else
			assert(false, "Invalid product type")
			return nil
		end

		if externalSettings.getFlagOrder66() then
			object:dispatch(ErrorOccurred(PurchaseError.PurchaseDisabled))
			return nil
		end

		if
			FFlagLuaAppsEnablePromptVIPServerPurchase
			and infoType == ProductTypeEnum.VIPServer
			and externalSettings.isStudio()
		then
			object:dispatch(ErrorOccurred(PurchaseError.UnsupportedInStudio))
			return nil
		end

		if FFlagEnableInExperiencePurchaseModalMetrics and not flag then
			trackInExperiencePurchaseStart(object)
		end

		local v
		local providedRobuxBalance
		local flag2
		if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow then
			local purchaseOptions = object:getState().purchaseOptions
			if purchaseOptions ~= nil and purchaseOptions.shouldSkipOwnershipCheck == true then
				v = true
			end

			if
				FFlagAddPurchaseOptionForProvidingBalance
				and purchaseOptions ~= nil
				and purchaseOptions.providedRobuxBalance ~= nil
			then
				providedRobuxBalance = purchaseOptions.providedRobuxBalance
			end

			if
				FFlagUnifiedPurchaseAddSkeleton
				and purchaseOptions ~= nil
				and purchaseOptions.enablePreloadedPurchaseUI == true
			then
				flag2 = true
			end
		end
		local fetchProductInfo
		local purchaseCallbacks = object:getState().purchaseCallbacks
		if purchaseCallbacks ~= nil and purchaseCallbacks.fetchProductInfo ~= nil then
			fetchProductInfo = purchaseCallbacks.fetchProductInfo
		end
		local v2 = p7
		if FFlagUnifiedPurchaseAddSkeleton and flag2 then
			object:dispatch(SetIsUserEligibleForUnifiedPurchaseFlow(true))
			object:dispatch(SetPromptState(PromptState.InitializingPurchase))
		end

		local v3
		if FFlagRefreshPriceOnRetryAfterUpsell and flag then
			local productPayload = object:getState().productPayload
			v3 = {
				collectibleItemId = collectibleItemId,
				collectibleItemInstanceId = collectibleItemInstanceId,
				timedOptionDays = if productPayload then productPayload.timedOptionDays else nil,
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
			and infoType == Enum.InfoType.Asset
			and not object:getState().purchaseOptions.shouldFetchCartPricing
			and not flag
		then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringAXFetchCartPricingDuringInExperienceLayerName)
		end

		local fn = if FFlagEnableFetchCartPricingDuringInExperience and infoType == Enum.InfoType.Asset and not object:getState().purchaseOptions.shouldFetchCartPricing and not flag
			then function(p)
				return object:dispatch(fetchCartPricing(nil, p))
			end
			else nil

		local studio = FFlagMockCartPricingResponseInStudio and externalSettings.isStudio()
			or AppContext.get() == AppContext.Enum.IN_EXPERIENCE
		local inGameItemCartPricingResponse
		if (infoType == Enum.InfoType.GamePass or infoType == Enum.InfoType.Product) and studio then
			inGameItemCartPricingResponse = object:dispatch(fetchInGameItemCartPricing())
		end

		return Promise.all({
			productInfo = if GetFFlagEnableCreatorStorePurchasingCutover()
				then (if fetchProductInfo ~= nil and not flag then fetchProductInfo() else getProductInfo(
					network,
					subscriptionId,
					infoType,
					v2,
					if FFlagRefreshPriceOnRetryAfterUpsell then v3 else nil,
					if FFlagEnableFetchCartPricingDuringInExperience then fn else nil
				))
				else deprecated_GetProductInfo(network, subscriptionId, infoType),
			accountInfo = Promise.resolve({
				isPremium = Players.LocalPlayer.MembershipType == Enum.MembershipType.Premium,
			}),
			alreadyOwned = getIsAlreadyOwned(network, subscriptionId, infoType, v),
			balanceInfo = getBalanceInfo(
				network,
				externalSettings,
				false,
				true,
				providedRobuxBalance
			),
			isUserEligibleForUnifiedPurchaseFlow = getUnifiedPurchaseFlowEligibility(network, infoType),

			robloxSubscriptionProducts = getRobloxSubscriptionProducts():catch(function()
				return nil
			end),

			cartPricingResponse = cartPricingResponse,
			inGameItemCartPricingResponse = inGameItemCartPricingResponse,
		}):andThen(function(data)
			if
				FFlagEnableUnifiedPurchaseFlowForDevSubs
				and data.productInfo.ProductType == ProductTypeEnum.DeveloperSubscription
				and (object:getState().productPayload == nil or object:getState().productPayload.kind == nil)
			then
				object:dispatch(SetProductPayload({
					subscriptionId = subscriptionId,
					kind = ProductTypeEnum.DeveloperSubscription,
					expectedPrice = data.productInfo.PriceInRobux,
					iconImageAssetId = data.productInfo.IconImageAssetId,
					isSubscriptionInRobux = data.productInfo.PriceInRobux ~= nil and data.productInfo.PriceInRobux > 0,
				}))
			end

			local productPayload = object:getState().productPayload
			if not productPayload or not productPayload.kind then
				local productPayloadFromInitiateArgs = buildProductPayloadFromInitiateArgs(
					subscriptionId,
					infoType,
					p,
					p2,
					p3,
					p4,
					collectibleItemId,
					collectibleItemInstanceId,
					p5,
					p6,
					v2
				)
				if productPayloadFromInitiateArgs then
					object:dispatch(SetProductPayload(productPayloadFromInitiateArgs))
				end
			end

			local v = p6

			if (FFlagRefreshPriceOnRetryAfterUpsell or FFlagRefreshLookPriceOnRetryAfterUpsell) and flag then
				local v4 = data.productInfo.refreshedExpectedPrice

				if
					defineFastFlag
					and FFlagEnableUnifiedPurchaseFlowForDevSubs
					and data.productInfo.ProductType == ProductTypeEnum.DeveloperSubscription
				then
					v4 = data.productInfo.PriceInRobux
				end
				if v4 ~= nil then
					v = v4
					applyRefreshedPrice(object, v4)
				end
			end

			object:dispatch(
				resolvePromptState(
					data.productInfo,
					data.accountInfo,
					data.balanceInfo,
					data.alreadyOwned,
					p2,
					v,
					data.isUserEligibleForUnifiedPurchaseFlow,
					data.robloxSubscriptionProducts
				)
			)
		end)
			:catch(function(err)
				if FFlagFixPurchasingErrorCounter then
					if PurchaseError.isMember(err) then
						object:dispatch(ErrorOccurred(err))
					else
						object:dispatch(ErrorOccurred(PurchaseError.UnknownFailure))
					end
					return
				end
				object:dispatch(ErrorOccurred(err))
			end)
	end)
end

return initiatePurchase