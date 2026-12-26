local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)

local getSubscriptionPurchaseUrl = require(RobloxSubscriptionPurchaseApp.Utils.getSubscriptionPurchaseUrl)
local WebViewServiceWrapper = require(RobloxSubscriptionPurchaseApp.Utils.WebViewServiceWrapper)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local Constants = require(RobloxSubscriptionPurchaseApp.Constants)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local completeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.completeRobloxSubscriptionUpsellFlow)
local transitionToError = require(RobloxSubscriptionPurchaseApp.Actions.transitionToError)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local claimEventSubscription = require(RobloxSubscriptionPurchaseApp.Network.claimEventSubscription)
local RobloxPlusSheetKind = require(RobloxSubscriptionPurchaseApp.Enums.RobloxPlusSheetKind)

local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local logSubscriptionPurchaseFlowEvent = require(RobloxSubscriptionPurchaseApp.Utils.logSubscriptionPurchaseFlowEvent)
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)

local FFlagEnableSubscriptionPurchaseFlowEventIngest = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableSubscriptionPurchaseFlowEventIngest)

local FFlagEnableStudioMockPurchaseRobloxSubscription = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableStudioMockPurchaseRobloxSubscription)
local parent = RobloxSubscriptionPurchaseApp.Parent
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet
local title = game:DefineFastString("FStringBlackbirdWebviewHeaderName", "Black bird")
local enableSubscriptionPurchaseReferrerId = game:GetEngineFeature("EnableSubscriptionPurchaseReferrerId")

local function getPaymentProviderForPlatform(platform): string -- 1 equivalent call inferred from this helper
	if platform == Enum.Platform.IOS then
		return "AppleAppStore"
	elseif platform == Enum.Platform.Android then
		return "GooglePlayStore"
	end
	return "Unknown"
end

function performRobloxSubscriptionPurchase()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local robloxSubscriptionProductId = robloxSubscriptionStore.getRobloxSubscriptionProductId()
	local paymentSessionId = robloxSubscriptionStore.getPaymentSessionId()

	if robloxSubscriptionProductId == nil then
		return
	end

	if FFlagEnableStudioMockPurchaseRobloxSubscription and RunService:IsStudio() then
		MarketplaceService:SignalMockPurchaseRobloxSubscription()
		robloxSubscriptionStore.setDidTryPurchasing(true)
		completeRobloxSubscriptionUpsellFlow()
		return
	end

	if FFlagEnableSubscriptionPurchaseFlowEventIngest then
		logSubscriptionPurchaseFlowEvent("SubscriptionPurchaseAttempted")
	end

	if
		FFlagTTOnboardingSheet
		and robloxSubscriptionStore.getPurchaseUIOptions().sheetKind == RobloxPlusSheetKind.TT
	then
		robloxSubscriptionStore.setIsNativePurchase(false)
		robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseInProgress)

		claimEventSubscription():andThen(function()
			robloxSubscriptionStore.setDidTryPurchasing(true)
			completeRobloxSubscriptionUpsellFlow()
		end, function()
			transitionToError(ErrorReason.GenericError, "performRobloxSubscriptionPurchase")
			logRobloxSubscriptionUpsellCounter(
				RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellPurchaseFailedCounter
			)
		end)
		return
	end

	local platform = UserInputService:GetPlatform()
	local isWindows = platform == Enum.Platform.Windows
		or platform == Enum.Platform.OSX
		or platform == Enum.Platform.Linux

	local referrerId = if FFlagEnablePlusReferralLandingSheet then robloxSubscriptionStore.getReferrerId() else nil

	if isWindows then
		robloxSubscriptionStore.setIsNativePurchase(false)
		robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseUIReady)
		local webViewServiceWrapper = WebViewServiceWrapper.new({
			url = getSubscriptionPurchaseUrl(robloxSubscriptionProductId, paymentSessionId, referrerId),
			title = title,
			closeCallback = function()
				robloxSubscriptionStore.setDidTryPurchasing(true)
				completeRobloxSubscriptionUpsellFlow()
			end,
			onOpenCallback = function()
				robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseInProgress)
			end,
		})
		webViewServiceWrapper:open()
		return
	end

	robloxSubscriptionStore.setPromptState(PromptState.SubscriptionPurchaseInProgress)
	local paymentProvider = getPaymentProviderForPlatform(platform) -- inferred equivalent call
	robloxSubscriptionStore.setIsNativePurchase(true)

	local success = pcall(function()
		if FFlagEnablePlusReferralLandingSheet and enableSubscriptionPurchaseReferrerId and referrerId then
			MarketplaceService:PerformSubscriptionPurchaseV3Async(
				Constants.ROBLOX_SUBSCRIPTION_PRODUCT_TYPE,
				robloxSubscriptionProductId,
				paymentProvider,
				paymentSessionId,
				referrerId
			)
		else
			MarketplaceService:PerformSubscriptionPurchaseV3Async(
				Constants.ROBLOX_SUBSCRIPTION_PRODUCT_TYPE,
				robloxSubscriptionProductId,
				paymentProvider,
				paymentSessionId
			)
		end
	end)

	if not success then
		transitionToError(ErrorReason.GenericError, "performRobloxSubscriptionPurchase")
		logRobloxSubscriptionUpsellCounter(
			RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionUpsellPurchaseFailedCounter
		)
	end
end

return performRobloxSubscriptionPurchase