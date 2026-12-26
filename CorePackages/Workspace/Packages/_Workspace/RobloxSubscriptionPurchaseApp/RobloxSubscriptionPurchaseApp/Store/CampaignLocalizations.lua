local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local CampaignStringsLoadingStatus = require(RobloxSubscriptionPurchaseApp.Enums.CampaignStringsLoadingStatus)
local FFlagClaimSheetWaitForCampaignStrings = require(RobloxSubscriptionPurchaseApp.Flags.FFlagClaimSheetWaitForCampaignStrings)

local sessionScopedSignal, setCampaignLocalizations = SignalsUtils.createSessionScopedSignal({})

local sessionScopedSignal2
local setStringsLoadingStatus
if FFlagClaimSheetWaitForCampaignStrings then
	sessionScopedSignal2, setStringsLoadingStatus = SignalsUtils.createSessionScopedSignal(CampaignStringsLoadingStatus.Idle)
end

return {
	getCampaignLocalizations = sessionScopedSignal,
	setCampaignLocalizations = setCampaignLocalizations,
	getStringsLoadingStatus = sessionScopedSignal2,
	setStringsLoadingStatus = setStringsLoadingStatus,
}