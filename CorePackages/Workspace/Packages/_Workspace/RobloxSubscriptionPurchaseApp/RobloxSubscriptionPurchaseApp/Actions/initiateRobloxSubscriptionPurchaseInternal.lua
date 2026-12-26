local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local Promise = require(parent.Promise)

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local types = require(RobloxSubscriptionPurchaseApp.types)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local createPaymentSession = require(RobloxSubscriptionPurchaseApp.Network.createPaymentSession)
local getRobloxSubscriptionProducts = require(RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts)
local getRobloxSubscriptionProductsDirect = require(RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProductsDirect)
local FFlagRobloxSubscriptionProductsDirectFetch = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxSubscriptionProductsDirectFetch)
local getAmpFeatureAccess = require(RobloxSubscriptionPurchaseApp.Network.getAmpFeatureAccess)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local logSubscriptionPurchaseFlowEvent = require(RobloxSubscriptionPurchaseApp.Utils.logSubscriptionPurchaseFlowEvent)

local FFlagEnableSubscriptionPurchaseFlowEventIngest = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableSubscriptionPurchaseFlowEventIngest)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local transitionToError = require(RobloxSubscriptionPurchaseApp.Actions.transitionToError)
local FFlagRobloxPlusAmpSubscriptionCheck = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusAmpSubscriptionCheck)
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet

local FFlagPlusSubscribeDeepLinkIncludeUpgrades = require(parent.SharedFlags).FFlagPlusSubscribeDeepLinkIncludeUpgrades
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local RobloxPlusSheetKind = require(RobloxSubscriptionPurchaseApp.Enums.RobloxPlusSheetKind)
local FFlagPlusMembershipConfigChangeCheck = require(parent.SharedFlags).FFlagPlusMembershipConfigChangeCheck
local getRobloxSubscriptionMembershipConfig = require(RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionMembershipConfig)
local resetPerFlowState = require(RobloxSubscriptionPurchaseApp.Actions.resetPerFlowState)
local RobloxSubscriptionSignals = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionSignals)
local fetchReferralEligibility = require(RobloxSubscriptionPurchaseApp.Network.fetchReferralEligibility)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local ReferralIneligibilityReason = require(RobloxSubscriptionPurchaseApp.Enums.ReferralIneligibilityReason)
local AmpAccessResponse = require(RobloxSubscriptionPurchaseApp.Enums.AmpAccessResponse)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local byReason = {
	[ReferralIneligibilityReason.RecipientSelfReferral] = ErrorReason.ReferralSelfReferral,
}

function initiateRobloxSubscriptionPurchaseInternal(player)
	logRobloxSubscriptionUpsellCounter(RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellModalInitiatedCounter)

	local robloxSubscriptionStore = RobloxSubscriptionStore.get()

	if FFlagPlusMembershipConfigChangeCheck then
		resetPerFlowState()
	end

	local purchaseUIOptions = robloxSubscriptionStore.getPurchaseUIOptions()

	local disableBlackbirdEntrypoints = getAppFeaturePolicies().getDisableBlackbirdEntrypoints()
	if purchaseUIOptions ~= nil and purchaseUIOptions.skipGuacPolicy then
		disableBlackbirdEntrypoints = false
	end
	if disableBlackbirdEntrypoints then
		transitionToError(ErrorReason.UnsupportedPlatform, "initiateRobloxSubscriptionPurchaseInternal")
		return
	end

	if FFlagTTOnboardingSheet and purchaseUIOptions and purchaseUIOptions.sheetKind == RobloxPlusSheetKind.TT then
		robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseUIReady)
		return
	end

	robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseRequested)
	if FFlagEnableSubscriptionPurchaseFlowEventIngest then
		logSubscriptionPurchaseFlowEvent("SubscriptionUpsellModalOpen")
	end

	local paymentSession = createPaymentSession(player)

	local referrerId = if FFlagEnablePlusReferralLandingSheet then robloxSubscriptionStore.getReferrerId() else nil
	local referrerId2 = if referrerId and referrerId > 0 then referrerId else nil

	local includeUpgrades
	if FFlagPlusSubscribeDeepLinkIncludeUpgrades and FFlagRobloxSubscriptionProductsDirectFetch then
		includeUpgrades = robloxSubscriptionStore.getPurchaseFlowOptions().includeUpgrades == true
	end

	local v
	if FFlagRobloxSubscriptionProductsDirectFetch then
		v = getRobloxSubscriptionProductsDirect(referrerId2, includeUpgrades)
	else
		v = getRobloxSubscriptionProducts()
	end

	local v2 = FFlagRobloxPlusAmpSubscriptionCheck and not includeUpgrades
	local list = { paymentSession, v }
	if v2 then
		table.insert(list, getAmpFeatureAccess())
	end
	if FFlagEnablePlusReferralLandingSheet and referrerId2 then
		table.insert(list, fetchReferralEligibility(referrerId2))
	end

	local len

	if
		FFlagPlusMembershipConfigChangeCheck
		and includeUpgrades
		and RobloxSubscriptionSignals.get().getHasRobloxSubscription()
	then
		table.insert(list, getRobloxSubscriptionMembershipConfig())
		len = #list
	end

	Promise.all(list):andThen(function(list)
		local paymentSessionId = list[1]
		local robloxSubscriptionProducts = list[2]

		if v2 and list[3] == AmpAccessResponse.Granted then
			transitionToError(ErrorReason.AlreadySubscribed, "initiateRobloxSubscriptionPurchaseInternal")
			return
		end

		if FFlagEnablePlusReferralLandingSheet and referrerId2 then
			local key = if v2 then 4 else 3
			local item = list[key]
			if not item.eligible then
				transitionToError(
					byReason[item.reason] or ErrorReason.ReferralIneligible,
					"initiateRobloxSubscriptionPurchaseInternal"
				)
				return
			end
		end

		if len then
			local membershipConfigSnapshot = list[len]
			if membershipConfigSnapshot == nil then
				transitionToError(ErrorReason.GenericError, "initiateRobloxSubscriptionPurchaseInternal")
				return
			end
			robloxSubscriptionStore.setMembershipConfigSnapshot(membershipConfigSnapshot)
		end

		robloxSubscriptionStore.setPaymentSessionId(paymentSessionId)

		if #robloxSubscriptionProducts > 0 then
			local robloxSubscriptionProduct = robloxSubscriptionProducts[1]
			robloxSubscriptionStore.setRobloxSubscriptionProduct(robloxSubscriptionProduct)
		else
			transitionToError(ErrorReason.AlreadySubscribed, "initiateRobloxSubscriptionPurchaseInternal")
			return
		end

		robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseUIReady)
	end, function(_)
		transitionToError(ErrorReason.GenericError, "initiateRobloxSubscriptionPurchaseInternal")
	end)
end

return initiateRobloxSubscriptionPurchaseInternal