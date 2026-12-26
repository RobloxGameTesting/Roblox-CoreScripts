local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Signals = require(parent.Signals)

local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local RobloxSubscriptionFlowCompleteReason = require(RobloxSubscriptionPurchaseApp.Enums.RobloxSubscriptionFlowCompleteReason)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local types = require(RobloxSubscriptionPurchaseApp.types)

local result

local function fn()
	local signal, setPromptState = Signals.createSignal(PromptState.Unspecified)

	local signal2, setRobloxSubscriptionProduct = Signals.createSignal(nil)
	local signal3, setDidTryPurchasing = Signals.createSignal(false)
	local signal4, setPurchaseUIOptions = Signals.createSignal({})
	local signal5, setPaymentSessionId = Signals.createSignal("")
	local signal6, setIsNativePurchase = Signals.createSignal(false)
	local signal7, setEntryContext = Signals.createSignal({})
	local signal8, setPurchaseFlowOptions = Signals.createSignal({})
	local signal9, setErrorReason = Signals.createSignal(nil)
	local signal10, setReferrerId = Signals.createSignal(nil)

	local computed = Signals.createComputed(function(p)
		local result = signal2(p)

		return result and result.ProductKey and result.ProductKey.Id or ""
	end)

	local currentOnFlowComplete
	local currentOnUnmountUI
	local fn2
	local currentOnCtaOverride
	local membershipConfigSnapshot

	local function setOnFlowComplete(onFlowComplete)
		currentOnFlowComplete = onFlowComplete
	end

	local function triggerOnFlowComplete(p)
		if currentOnFlowComplete then
			currentOnFlowComplete(p)
		end
	end

	local function setOnBackButtonActivated(onBackButtonActivated)
		fn2 = onBackButtonActivated
	end

	local function triggerOnBackButtonActivated()
		if fn2 then
			fn2()
		end
	end

	local function setOnCtaOverride(onCtaOverride)
		currentOnCtaOverride = onCtaOverride
	end

	local function getOnCtaOverride()
		return currentOnCtaOverride
	end

	local function setMembershipConfigSnapshot(membershipConfigSnapshot2)
		membershipConfigSnapshot = membershipConfigSnapshot2
	end

	local function getMembershipConfigSnapshot()
		return membershipConfigSnapshot
	end

	local function setOnUnmountUI(onUnmountUI)
		currentOnUnmountUI = onUnmountUI
	end

	local function triggerUnmountUI()
		if currentOnUnmountUI then
			currentOnUnmountUI()
			currentOnUnmountUI = nil
		end
	end

	return {
		getPromptState = signal,
		setPromptState = setPromptState,
		getRobloxSubscriptionProduct = signal2,
		setRobloxSubscriptionProduct = setRobloxSubscriptionProduct,
		getPurchaseFlowOptions = signal8,
		setPurchaseFlowOptions = setPurchaseFlowOptions,
		getDidTryPurchasing = signal3,
		setDidTryPurchasing = setDidTryPurchasing,
		getPaymentSessionId = signal5,
		setPaymentSessionId = setPaymentSessionId,
		getEntryContext = signal7,
		setEntryContext = setEntryContext,
		getErrorReason = signal9,
		setErrorReason = setErrorReason,
		getReferrerId = signal10,
		setReferrerId = setReferrerId,
		setOnFlowComplete = setOnFlowComplete,
		triggerOnFlowComplete = triggerOnFlowComplete,
		getPurchaseUIOptions = signal4,
		setPurchaseUIOptions = setPurchaseUIOptions,
		getIsNativePurchase = signal6,
		setIsNativePurchase = setIsNativePurchase,
		getRobloxSubscriptionProductId = computed,
		setOnUnmountUI = setOnUnmountUI,
		triggerUnmountUI = triggerUnmountUI,
		setOnBackButtonActivated = setOnBackButtonActivated,
		triggerOnBackButtonActivated = triggerOnBackButtonActivated,
		setOnCtaOverride = setOnCtaOverride,
		getOnCtaOverride = getOnCtaOverride,
		setMembershipConfigSnapshot = setMembershipConfigSnapshot,
		getMembershipConfigSnapshot = getMembershipConfigSnapshot,
	}
end

local RobloxSubscriptionStore = {}

function RobloxSubscriptionStore.get()
	if result == nil then
		result = Signals.createComputed(fn)(false)
	end
	return result
end

function RobloxSubscriptionStore.cleanup()
	result = nil
end

return RobloxSubscriptionStore