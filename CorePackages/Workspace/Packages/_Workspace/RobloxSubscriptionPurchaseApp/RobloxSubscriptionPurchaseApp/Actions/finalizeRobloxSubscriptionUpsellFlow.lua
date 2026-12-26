local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local RobloxSubscriptionFlowCompleteReason = require(RobloxSubscriptionPurchaseApp.Enums.RobloxSubscriptionFlowCompleteReason)
local cleanupSubscriptionFlow = require(RobloxSubscriptionPurchaseApp.Actions.cleanupSubscriptionFlow)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local logSubscriptionPurchaseFlowEvent = require(RobloxSubscriptionPurchaseApp.Utils.logSubscriptionPurchaseFlowEvent)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)

local FFlagEnableSubscriptionPurchaseFlowEventIngest = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableSubscriptionPurchaseFlowEventIngest)
local FFlagBustAvatarCacheAfterSubscriptionPurchase = require(RobloxSubscriptionPurchaseApp.Flags.FFlagBustAvatarCacheAfterSubscriptionPurchase)

local function fn(
	didTryPurchasing: boolean,
	flag: boolean,
	isNativePurchase: boolean,
	skipWaitingForPurchaseResult: boolean
) -- 1 equivalent call inferred from this helper
	if not didTryPurchasing then
		return RobloxSubscriptionFlowCompleteReason.UpsellDismissed
	end

	if flag then
		return RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded
	end

	if isNativePurchase and not skipWaitingForPurchaseResult then
		return RobloxSubscriptionFlowCompleteReason.UpsellPurchaseFailed
	end

	return RobloxSubscriptionFlowCompleteReason.UpsellPurchaseAttempted
end

local function emitCompletionTelemetry(p)
	if p == RobloxSubscriptionFlowCompleteReason.UpsellDismissed then
		if FFlagEnableSubscriptionPurchaseFlowEventIngest then
			logSubscriptionPurchaseFlowEvent("SubscriptionUpsellPurchaseDismissed")
		end
		logRobloxSubscriptionUpsellCounter(RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellDismissedCounter)
	elseif p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded then
		if FFlagEnableSubscriptionPurchaseFlowEventIngest then
			logSubscriptionPurchaseFlowEvent("SubscriptionUpsellPurchaseSucceeded")
		end
		logRobloxSubscriptionUpsellCounter(
			RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellPurchaseSucceededCounter
		)
	elseif p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseFailed then
		if FFlagEnableSubscriptionPurchaseFlowEventIngest then
			logSubscriptionPurchaseFlowEvent("SubscriptionUpsellPurchaseFailed")
		end

		logRobloxSubscriptionUpsellCounter(
			RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellNativePurchasePollingTimeoutCounter
		)
	elseif p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseAttempted then
		logRobloxSubscriptionUpsellCounter(RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionPurchaseAttemptedCounter)
	end

	logRobloxSubscriptionUpsellCounter(RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellFlowCompletedCounter)
end

local function finalizeRobloxSubscriptionUpsellFlow(flag: boolean)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local didTryPurchasing = robloxSubscriptionStore.getDidTryPurchasing()
	local isNativePurchase = robloxSubscriptionStore.getIsNativePurchase()
	local skipWaitingForPurchaseResult = robloxSubscriptionStore.getPurchaseFlowOptions().skipWaitingForPurchaseResult

	local result = fn(didTryPurchasing, flag, isNativePurchase, skipWaitingForPurchaseResult or false) -- inferred equivalent call

	robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseCompleted)

	emitCompletionTelemetry(result)

	if
		FFlagBustAvatarCacheAfterSubscriptionPurchase
		and result == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded
	then
		pcall(function()
			game:GetService("AvatarEditorService"):BustAvatarFetchCache()
		end)
	end

	robloxSubscriptionStore.triggerOnFlowComplete(result)
	cleanupSubscriptionFlow()
end

return finalizeRobloxSubscriptionUpsellFlow