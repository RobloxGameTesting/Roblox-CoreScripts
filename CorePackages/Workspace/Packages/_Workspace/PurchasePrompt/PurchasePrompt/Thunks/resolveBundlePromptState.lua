local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local BundleProductInfoReceived = require(PurchasePrompt.Actions.BundleProductInfoReceived)
local AccountInfoReceived = require(PurchasePrompt.Actions.AccountInfoReceived)
local BalanceInfoRecieved = require(PurchasePrompt.Actions.BalanceInfoRecieved)
local PromptNativeUpsellSuggestions = require(PurchasePrompt.Actions.PromptNativeUpsellSuggestions)
local SetPurchaseFlow = require(PurchasePrompt.Actions.SetPurchaseFlow)

local PromptState = require(PurchasePrompt.Enums.PromptState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)

local RobuxUpsell = require(PurchasePrompt.Models.RobuxUpsell)

local getRobuxUpsellSuggestions = require(PurchasePrompt.Network.getRobuxUpsellSuggestions)

local Analytics = require(PurchasePrompt.Services.Analytics)
local Network = require(PurchasePrompt.Services.Network)

local getPaymentPlatform = require(PurchasePrompt.Utils.getPaymentPlatform)
local getPaymentFromPlatformLegacy = require(PurchasePrompt.Utils.getPaymentFromPlatformLegacy)
local getHasAmazonUserAgent = require(PurchasePrompt.Utils.getHasAmazonUserAgent)
local isEligibleForRobuxUpsellPlusButton = require(PurchasePrompt.Utils.isEligibleForRobuxUpsellPlusButton)

local GetFFlagRespectBalanceInfoForBundleUpsellInStudio = require(PurchasePrompt.Flags.GetFFlagRespectBalanceInfoForBundleUpsellInStudio)
local Thunk = require(PurchasePrompt.Thunk)
local getPurchaseSurface = require(PurchasePrompt.Utils.getPurchaseSurface)

local GetFFlagEnableLuobuInGameUpsell = require(PurchasePrompt.Flags.GetFFlagEnableLuobuInGameUpsell)
local SetIsUserEligibleForUnifiedPurchaseFlow = require(PurchasePrompt.Actions.SetIsUserEligibleForUnifiedPurchaseFlow)
local SetPurchaseAnalyticsMetadata = require(PurchasePrompt.Actions.SetPurchaseAnalyticsMetadata)

local AppContext = require(PurchasePrompt.Utils.AppContext)
local getProductTypeFromRequestType = require(PurchasePrompt.Utils.getProductTypeFromRequestType)
local meetsBundlePrerequisites = require(PurchasePrompt.Utils.meetsBundlePrerequisites)

local FFlagEnableRestrictedBundleSaleLocationPurchasePrompt = require(PurchasePrompt.Flags.FFlagEnableRestrictedBundleSaleLocationPurchasePrompt)
local SetPostPurchaseActions = require(PurchasePrompt.Actions.SetPostPurchaseActions)
local FFlagUpdatePriceTelemetry = require(PurchasePrompt.Parent.SharedFlags).FFlagUpdatePriceTelemetry
local selectPrice = require(PurchasePrompt.Selectors.selectPrice)
local selectCartPricingOverride = require(PurchasePrompt.Selectors.selectCartPricingOverride)

local RobloxSubscriptionPurchaseApp = require(PurchasePrompt.Parent.RobloxSubscriptionPurchaseApp)
local SetRobloxSubscriptionProducts = require(PurchasePrompt.Actions.SetRobloxSubscriptionProducts)

local function getBundlePriceFromProductInfo(player, isPremium) -- 1 equivalent call inferred from this helper
	if player and player.product ~= nil then
		if isPremium and player.product.premiumPricing ~= nil then
			return player.product.premiumPricing.premiumPriceInRobux or 0
		end
		return player.product.priceInRobux or 0
	end

	return 0
end

local list = {
	Analytics,
	Network,
}

local function resolveBundlePromptState(_, p, p2, p3, p4, p5, flag, p6)
	return Thunk.new(script.Name, list, function(object, analytics)
		local _state = object:getState()
		local _ = analytics[Analytics]
		local _ = analytics[Network]

		object:dispatch(BundleProductInfoReceived(p))
		object:dispatch(AccountInfoReceived(p2))
		object:dispatch(BalanceInfoRecieved(p3))
		if flag then
			object:dispatch(SetIsUserEligibleForUnifiedPurchaseFlow(true))
			local state = object:getState()

			object:dispatch(SetPurchaseAnalyticsMetadata({
				purchaseFlowUUID = state.purchaseFlowUUID,
				surface = getPurchaseSurface(state.purchaseAnalyticsMetadata),
				productType = getProductTypeFromRequestType(state.promptRequest.requestType),
				productId = state.productInfo.productId,
				productTargetId = state.productInfo.productTargetId,
				saleLocationUniverseId = game.GameId or 0,
				price = if FFlagUpdatePriceTelemetry then selectPrice(state).priceInRobux
					elseif state.productInfo.price then state.productInfo.price
					else p4,
				productUniverseId = state.purchaseAnalyticsMetadata.productUniverseId,
				userRobuxBalance = state.accountInfo.balance,
			}))
			if p6 then
				object:dispatch(SetRobloxSubscriptionProducts(p6))
			end
		else
			object:dispatch(SetIsUserEligibleForUnifiedPurchaseFlow(false))
		end

		if p4 == nil then
			p4 = getBundlePriceFromProductInfo(p, p2.isPremium) -- inferred equivalent call
		end

		local cartPricingOverride = selectCartPricingOverride(object:getState())
		local v = if cartPricingOverride ~= nil then cartPricingOverride.priceInRobux else p4

		local v2, v3 = meetsBundlePrerequisites(
			p,
			p3,
			v,
			p5,
			if FFlagEnableRestrictedBundleSaleLocationPurchasePrompt and AppContext.get() == AppContext.Enum.IN_EXPERIENCE then {
				universeId = game.GameId,
			} else nil
		)

		local v4 = p4
		local platform = UserInputService:GetPlatform()
		local isNotEnoughRobux = v3 == PurchaseError.NotEnoughRobux

		if RunService:IsStudio() and GetFFlagRespectBalanceInfoForBundleUpsellInStudio() and isNotEnoughRobux then
			isNotEnoughRobux = v4 > p3.robux

			if not v2 then
				v2 = not isNotEnoughRobux
			end
		end

		if not v2 then
			if isNotEnoughRobux then
				if flag then
					object:dispatch(SetPurchaseFlow(PurchaseFlow.RobuxUpsellV2))
				end

				if flag then
					object:dispatch(SetPostPurchaseActions({}))
				end

				local _ = v4 - p3.robux
				local _isPremium = p2.isPremium

				local paymentPlatform = getPaymentPlatform(platform)

				local robux = p3.robux
				local state = object:getState()

				return getRobuxUpsellSuggestions(
					v4,
					robux,
					paymentPlatform,
					isEligibleForRobuxUpsellPlusButton(
						state.isUserEligibleForUnifiedPurchaseFlow,
						state.robloxSubscriptionProducts,
						state.productPayload,
						selectPrice(state),
						state.promptRequest.requestType
					)
				):andThen(
					function(data)
						object:dispatch(
							PromptNativeUpsellSuggestions(
								data.products,
								1,
								data.virtualItemBadgeType,
								data.experimentVariant
							)
						)
					end,
					function()
						object:dispatch(ErrorOccurred(PurchaseError.NotEnoughRobuxXbox))
					end
				)
			end
			return object:dispatch(ErrorOccurred(v3))
		end

		return object:dispatch(SetPromptState(PromptState.PromptPurchase))
	end)
end

return resolveBundlePromptState