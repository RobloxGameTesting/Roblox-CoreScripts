local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local HttpService = game:GetService("HttpService")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local logSubscriptionPurchaseFlowEvent = require(RobloxSubscriptionPurchaseApp.Utils.logSubscriptionPurchaseFlowEvent)

local FFlagEnableSubscriptionPurchaseFlowEventIngest = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableSubscriptionPurchaseFlowEventIngest)
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local FFlagPlusMembershipConfigChangeCheck = require(parent.SharedFlags).FFlagPlusMembershipConfigChangeCheck
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local RobloxPlusSheetKind = require(RobloxSubscriptionPurchaseApp.Enums.RobloxPlusSheetKind)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local RobloxSubscriptionLogger = require(RobloxSubscriptionPurchaseApp.Utils.RobloxSubscriptionLogger)

function transitionToError(p, value: string)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	robloxSubscriptionStore.setErrorReason(p)
	robloxSubscriptionStore.setPromptState(PromptState.Error)
	local purchaseUIOptions = if FFlagTTOnboardingSheet then robloxSubscriptionStore.getPurchaseUIOptions() else nil

	RobloxSubscriptionLogger.debug({
		message = "Transitioning to error state",
		errorReason = tostring(p),
		originalContext = value or "Unknown",
	})

	logRobloxSubscriptionUpsellCounter(RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionPurchaseErrorShownCounter)

	if FFlagEnableSubscriptionPurchaseFlowEventIngest then
		logSubscriptionPurchaseFlowEvent("SubscriptionPurchaseErrorShown", {
			event_metadata = HttpService:JSONEncode({
				error_reason = tostring(p),
				original_context = value or "",
				sheet_kind = if FFlagTTOnboardingSheet and purchaseUIOptions and purchaseUIOptions.sheetKind == RobloxPlusSheetKind.TT
					then RobloxPlusSheetKind.TT
					else nil,

				include_upgrades = if FFlagPlusMembershipConfigChangeCheck and robloxSubscriptionStore.getPurchaseFlowOptions().includeUpgrades == true
					then true
					else nil,
			}),
		})
	end
end

return transitionToError