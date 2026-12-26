local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local UserInputService = game:GetService("UserInputService")

local SetPurchaseFlow = require(PurchasePrompt.Actions.SetPurchaseFlow)
local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local ProductInfoReceived = require(PurchasePrompt.Actions.ProductInfoReceived)
local AccountInfoReceived = require(PurchasePrompt.Actions.AccountInfoReceived)
local BalanceInfoRecieved = require(PurchasePrompt.Actions.BalanceInfoRecieved)
local PromptNativeUpsellSuggestions = require(PurchasePrompt.Actions.PromptNativeUpsellSuggestions)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local CompleteRequest = require(PurchasePrompt.Actions.CompleteRequest)

local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local PaymentPlatform = require(PurchasePrompt.Enums.PaymentPlatform)
local RequestType = require(PurchasePrompt.Enums.RequestType)

local RobuxUpsell = require(PurchasePrompt.Models.RobuxUpsell)

local getRobuxUpsellSuggestions = require(PurchasePrompt.Network.getRobuxUpsellSuggestions)

local ABTest = require(PurchasePrompt.Services.ABTest)
local Analytics = require(PurchasePrompt.Services.Analytics)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local Network = require(PurchasePrompt.Services.Network)

local Counter = require(PurchasePrompt.Enums.Counter)
local sendCounter = require(PurchasePrompt.Thunks.sendCounter)
local completeRequest = require(PurchasePrompt.Thunks.completeRequest)

local meetsPrerequisites = require(PurchasePrompt.Utils.meetsPrerequisites)
local isEligibleForRobuxUpsellPlusButton = require(PurchasePrompt.Utils.isEligibleForRobuxUpsellPlusButton)
local getPlayerProductInfoPrice = require(PurchasePrompt.Utils.getPlayerProductInfoPrice)
local getPaymentPlatform = require(PurchasePrompt.Utils.getPaymentPlatform)
local getPaymentFromPlatformLegacy = require(PurchasePrompt.Utils.getPaymentFromPlatformLegacy)
local getHasAmazonUserAgent = require(PurchasePrompt.Utils.getHasAmazonUserAgent)
local hasPendingRequest = require(PurchasePrompt.Utils.hasPendingRequest)
local SetPurchaseAnalyticsMetadata = require(PurchasePrompt.Actions.SetPurchaseAnalyticsMetadata)
local getPurchaseSurface = require(PurchasePrompt.Utils.getPurchaseSurface)
local Thunk = require(PurchasePrompt.Thunk)
local getProductTypeFromRequestType = require(PurchasePrompt.Utils.getProductTypeFromRequestType)
local GetFFlagEnableLuobuInGameUpsell = require(PurchasePrompt.Flags.GetFFlagEnableLuobuInGameUpsell)
local GetFStringLargerRobuxUpsellIxpLayer = require(parent.SharedFlags).GetFStringLargerRobuxUpsellIxpLayer
local LargerRobuxUpsellTest = require(PurchasePrompt.Flags.LargerRobuxUpsellTest)
local SetIsUserEligibleForUnifiedPurchaseFlow = require(PurchasePrompt.Actions.SetIsUserEligibleForUnifiedPurchaseFlow)
local SetPostPurchaseActions = require(PurchasePrompt.Actions.SetPostPurchaseActions)
local FFlagUpdatePriceTelemetry = require(parent.SharedFlags).FFlagUpdatePriceTelemetry
local selectPrice = require(PurchasePrompt.Selectors.selectPrice)

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local SetRobloxSubscriptionProducts = require(PurchasePrompt.Actions.SetRobloxSubscriptionProducts)
local selectCartPricingOverride = require(PurchasePrompt.Selectors.selectCartPricingOverride)

local list = {
	ABTest,
	Analytics,
	ExternalSettings,
	Network,
}

local FFlagEnableUpsellSuggestionsAnalyticsId = require(parent.SharedFlags).FFlagEnableUpsellSuggestionsAnalyticsId

local function handleSuccessfulUpsellSuggestions(object, data)
	if not hasPendingRequest(object:getState()) then
		return
	end
	object:dispatch(
		PromptNativeUpsellSuggestions(
			data.products,
			1,
			data.virtualItemBadgeType,
			data.experimentVariant
		)
	)
	object:dispatch(sendCounter(Counter.UpsellModalShown))
end

local function handleFailedUpsellProduct(object, _)
	if not hasPendingRequest(object:getState()) then
		return
	end

	if object:getState().purchaseFlow == PurchaseFlow.LargeRobuxUpsell then
		object:dispatch(SetPromptState(PromptState.LargeRobuxUpsell))
		object:dispatch(sendCounter(Counter.UpsellModalShown))
	else
		object:dispatch(ErrorOccurred(PurchaseError.NotEnoughRobuxXbox))
		object:dispatch(sendCounter(Counter.UpsellGenericModalShown))
	end
end

local function resolvePromptState(data, p, p2, p3, flag, p4, flag2, p5)
	return Thunk.new(script.Name, list, function(object, abTests)
		local state = object:getState()
		local abTest = abTests[ABTest]
		local analytics = abTests[Analytics]
		local externalSettings = abTests[ExternalSettings]
		local _ = abTests[Network]

		object:dispatch(ProductInfoReceived(data))
		object:dispatch(AccountInfoReceived(p))
		object:dispatch(BalanceInfoRecieved(p2))
		if flag2 then
			object:dispatch(SetIsUserEligibleForUnifiedPurchaseFlow(true))
			local state2 = object:getState()

			object:dispatch(SetPurchaseAnalyticsMetadata({
				purchaseFlowUUID = state2.purchaseFlowUUID,
				surface = getPurchaseSurface(state2.purchaseAnalyticsMetadata),
				productType = getProductTypeFromRequestType(state2.promptRequest.requestType),
				productId = state2.productInfo.productId,
				productTargetId = state2.productInfo.productTargetId,
				saleLocationUniverseId = game.GameId or 0,
				price = if FFlagUpdatePriceTelemetry then selectPrice(state2).priceInRobux
					elseif state2.productInfo.price then state2.productInfo.price
					else p4,
				productUniverseId = state2.purchaseAnalyticsMetadata.productUniverseId,
				userRobuxBalance = state2.accountInfo.balance,
			}))
			if p5 then
				object:dispatch(SetRobloxSubscriptionProducts(p5))
			end
		else
			object:dispatch(SetIsUserEligibleForUnifiedPurchaseFlow(false))
		end

		local luaUseThirdPartyPermissions = (
			not externalSettings.getFlagBypassThirdPartySettingForRobloxPurchase()
			or not flag
		)
			and (externalSettings.getLuaUseThirdPartyPermissions() or externalSettings.getFlagRestrictSales2())

		local success, result = meetsPrerequisites(data, p3, luaUseThirdPartyPermissions, externalSettings, p4)
		if not success then
			if not externalSettings.isStudio() and result == PurchaseError.ThirdPartyDisabled then
				return object:dispatch(CompleteRequest())
			end
			return object:dispatch(ErrorOccurred(result))
		end

		local robux = p2.robux
		local hasFailed = p2.hasFailed
		local isPremium = p.isPremium
		local playerProductInfoPrice = getPlayerProductInfoPrice(data, isPremium)
		if p4 ~= nil then
			playerProductInfoPrice = p4
		end
		local platform = UserInputService:GetPlatform()

		local cartPricingOverride = selectCartPricingOverride((object:getState()))
		local v = if cartPricingOverride ~= nil then cartPricingOverride.priceInRobux else playerProductInfoPrice

		if not hasFailed and robux < v then
			if externalSettings.getFFlagDisableRobuxUpsell() then
				return object:dispatch(ErrorOccurred(PurchaseError.NotEnoughRobuxNoUpsell))
			end

			local paymentPlatform = getPaymentPlatform(platform)

			if flag2 or paymentPlatform ~= PaymentPlatform.Web then
				object:dispatch(SetPurchaseFlow(PurchaseFlow.RobuxUpsellV2))
			end

			if flag2 then
				object:dispatch(SetPostPurchaseActions({}))
			end

			if LargerRobuxUpsellTest.isEnabled() then
				local fStringLargerRobuxUpsellIxpLayer = GetFStringLargerRobuxUpsellIxpLayer()
				local layerData = abTest.getLayerData(fStringLargerRobuxUpsellIxpLayer)
				if layerData then
					abTest.logUserLayerExposure(fStringLargerRobuxUpsellIxpLayer)
					local userEnrolled = LargerRobuxUpsellTest.isUserEnrolled(layerData)
					if userEnrolled then
						object:dispatch(SetPurchaseFlow(PurchaseFlow.LargeRobuxUpsell))
					end
				end
			end

			local gameId = game.GameId
			local productId = data.ProductId
			local displayName = data.DisplayName

			local purchaseFlowUUID = FFlagEnableUpsellSuggestionsAnalyticsId and state.purchaseFlowUUID or nil

			local state2 = object:getState()
			return getRobuxUpsellSuggestions(
				playerProductInfoPrice,
				robux,
				paymentPlatform,
				isEligibleForRobuxUpsellPlusButton(
					state2.isUserEligibleForUnifiedPurchaseFlow,
					state2.robloxSubscriptionProducts,
					state2.productPayload,
					selectPrice(state2),
					state2.promptRequest.requestType
				),
				productId,
				displayName,
				gameId,
				purchaseFlowUUID
			):andThen(
				function(data)
					return handleSuccessfulUpsellSuggestions(object, data)
				end,
				function()
					return handleFailedUpsellProduct(object, state)
				end
			)
		end

		if playerProductInfoPrice <= robux and state.promptRequest.requestType == RequestType.RobuxUpsell then
			return object:dispatch(completeRequest())
		end

		if state.requestType ~= RequestType.AvatarCreationFee then
			analytics.signalProductPurchaseShown(data.productId, state.requestType)
		end

		return object:dispatch(SetPromptState(PromptState.PromptPurchase))
	end)
end

return resolvePromptState