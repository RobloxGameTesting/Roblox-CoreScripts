local script2 = script
local RobloxSubscriptionFlowCompleteReason = require(script2.Enums.RobloxSubscriptionFlowCompleteReason)
local SurfaceName = require(script2.Enums.SurfaceName)
local SurfaceContext = require(script2.Enums.SurfaceContext)
local PurchaseClientSessionIdType = require(script2.Enums.PurchaseClientSessionIdType)
local SubscriptionGrantType = require(script2.Enums.SubscriptionGrantType)
local RobloxPlusSheetKind = require(script2.Enums.RobloxPlusSheetKind)
local CampaignStringsLoadingStatus = require(script2.Enums.CampaignStringsLoadingStatus)
local parent = script2.Parent

local FFlagEnablePlusReferralEntrypointTelemetry = require(parent.SharedFlags).FFlagEnablePlusReferralEntrypointTelemetry
local Entrypoint = if FFlagEnablePlusReferralEntrypointTelemetry then require(script2.Enums.Entrypoint) else nil
local FFlagTTOnboardingSheet = require(script2.Flags.FFlagTTOnboardingSheet)
local BlackbirdUpsellBanner = require(script2.Components.BlackbirdUpsellBanner)
local RobloxPlusUpsellBanner = require(script2.Components.RobloxPlusUpsellBanner)
local getRobloxSubscriptionProducts = require(script2.Network.getRobloxSubscriptionProducts)
local types = require(script2.types)
local RobloxSubscriptionSignals = require(script2.Store.RobloxSubscriptionSignals)

return {
	initiateRobloxSubscriptionPurchase = require(script.Flows.initiateRobloxSubscriptionPurchase),
	resetRobloxSubscriptionPurchaseConfiguration = function()
		require(script.Flows.resetRobloxSubscriptionPurchaseConfiguration)()
	end,
	openTTSheet = if FFlagTTOnboardingSheet then require(script.Flows.openTTSheet) else nil,
	startRobloxSubscriptionPurchaseFromUpsell = require(script.Flows.startRobloxSubscriptionPurchaseFromUpsell),
	SurfaceContext = SurfaceContext,
	SurfaceName = SurfaceName,
	Entrypoint = if FFlagEnablePlusReferralEntrypointTelemetry then Entrypoint else nil,
	PurchaseClientSessionIdType = PurchaseClientSessionIdType,
	RobloxSubscriptionFlowCompleteReason = RobloxSubscriptionFlowCompleteReason,
	SubscriptionGrantType = SubscriptionGrantType,
	RobloxPlusSheetKind = RobloxPlusSheetKind,
	CampaignStringsLoadingStatus = CampaignStringsLoadingStatus,
	Flags = {
		FFlagTTOnboardingSheet = require(script2.Flags.FFlagTTOnboardingSheet),
		FFlagClaimSheetWaitForCampaignStrings = require(script2.Flags.FFlagClaimSheetWaitForCampaignStrings),
		FFlagSubscriptionSheetCampaignLocalizations = require(parent.SharedFlags).FFlagSubscriptionSheetCampaignLocalizations,
		FFlagRobloxPlusSheetLayoutOptions = require(script2.Flags.FFlagRobloxPlusSheetLayoutOptions),
	},

	Components = {
		BlackbirdUpsellBanner = BlackbirdUpsellBanner,
		RobloxPlusUpsellBanner = RobloxPlusUpsellBanner,
	},

	Network = {
		getRobloxSubscriptionProducts = getRobloxSubscriptionProducts,
		claimTrial = require(script2.Network.claimTrial),
	},

	RobloxSubscriptionSignals = RobloxSubscriptionSignals,
	CampaignLocalizations = require(script2.Store.CampaignLocalizations),
	Utils = {
		getSubscriptionPurchaseCloseCallback = require(script2.Utils.getSubscriptionPurchaseCloseCallback),
	},

	["jest.config"] = script["jest.config"],
}