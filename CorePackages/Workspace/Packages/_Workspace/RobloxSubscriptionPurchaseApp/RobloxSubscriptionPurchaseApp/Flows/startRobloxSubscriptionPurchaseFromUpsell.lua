local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local types = require(RobloxSubscriptionPurchaseApp.types)
local createPaymentSession = require(RobloxSubscriptionPurchaseApp.Network.createPaymentSession)
local performRobloxSubscriptionPurchase = require(RobloxSubscriptionPurchaseApp.Actions.performRobloxSubscriptionPurchase)
local RobloxSubscriptionHeadlessOverlayController = require(RobloxSubscriptionPurchaseApp.Flows.RobloxSubscriptionHeadlessOverlayController)
local transitionToError = require(RobloxSubscriptionPurchaseApp.Actions.transitionToError)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local logSubscriptionPurchaseFlowEvent = require(RobloxSubscriptionPurchaseApp.Utils.logSubscriptionPurchaseFlowEvent)

local FFlagEnableSubscriptionPurchaseFlowEventIngest = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableSubscriptionPurchaseFlowEventIngest)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local FFlagEnableBuyRobuxSdui = require(parent.SharedFlags).FFlagEnableBuyRobuxSdui
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local RobloxSubscriptionFlowCompleteReason = require(RobloxSubscriptionPurchaseApp.Enums.RobloxSubscriptionFlowCompleteReason)
local Constants = require(RobloxSubscriptionPurchaseApp.Constants)

local function createProductFromParams(data)
	return {
		EligibleOffers = if data.isFreeTrial then { { Duration = 0, OfferType = "FreeTrial", PeriodType = "" } } else {},
		LocalizedPrice = { CurrencyCode = "", Nanos = 0, Units = 0 },
		LocalizedPriceDisplayString = data.displayPrice,
		PeriodType = "",
		ProductKey = { Id = data.subscriptionProductId, Type = Constants.ROBLOX_SUBSCRIPTION_PRODUCT_TYPE },
		ProductTypeDetails = {
			RobloxSubscriptionProductDetails = {
				FeatureConfig = {
					IsRobuxTransferEnabled = false,
					IsTradingEnabled = false,
					IsUgcPublishingEnabled = false,
				},
			},
		},
	}
end

local function startRobloxSubscriptionPurchaseFromUpsell(data)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local entryContext = data.entryContext

	robloxSubscriptionStore.setRobloxSubscriptionProduct(data.productDetails or createProductFromParams(data))
	robloxSubscriptionStore.setOnFlowComplete(data.onFlowComplete)
	robloxSubscriptionStore.setPurchaseFlowOptions({
		skipWaitingForPurchaseResult = data.skipWaitingForPurchaseResult == true,
	})
	if entryContext then
		robloxSubscriptionStore.setEntryContext(entryContext)
	end

	logRobloxSubscriptionUpsellCounter(RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellModalInitiatedCounter)

	local disableBlackbirdEntrypoints = getAppFeaturePolicies().getDisableBlackbirdEntrypoints()

	local result = RobloxSubscriptionHeadlessOverlayController.render()

	if disableBlackbirdEntrypoints then
		transitionToError(ErrorReason.UnsupportedPlatform, "startRobloxSubscriptionPurchaseFromUpsell")
		return result
	end

	robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseRequested)
	if FFlagEnableSubscriptionPurchaseFlowEventIngest then
		logSubscriptionPurchaseFlowEvent("SubscriptionUpsellModalOpen")
	end

	if FFlagEnableBuyRobuxSdui and data.paymentSessionId ~= nil then
		robloxSubscriptionStore.setPaymentSessionId(data.paymentSessionId)
		performRobloxSubscriptionPurchase()
		return result
	end

	createPaymentSession(entryContext):andThen(function(paymentSessionId: string)
		robloxSubscriptionStore.setPaymentSessionId(paymentSessionId)
		performRobloxSubscriptionPurchase()
	end)

	return result
end

return startRobloxSubscriptionPurchaseFromUpsell