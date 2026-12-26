local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local initiateRobloxSubscriptionPurchaseInternal = require(RobloxSubscriptionPurchaseApp.Actions.initiateRobloxSubscriptionPurchaseInternal)
local RobloxSubscriptionOverlayController = require(RobloxSubscriptionPurchaseApp.Flows.RobloxSubscriptionOverlayController)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local SurfaceContext = require(RobloxSubscriptionPurchaseApp.Enums.SurfaceContext)
local SurfaceName = require(RobloxSubscriptionPurchaseApp.Enums.SurfaceName)
local types = require(RobloxSubscriptionPurchaseApp.types)
local parent = RobloxSubscriptionPurchaseApp.Parent
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet

local FFlagEnablePlusReferralEntrypointTelemetry = require(parent.SharedFlags).FFlagEnablePlusReferralEntrypointTelemetry

local function initiateRobloxSubscriptionPurchase(
	purchaseUIOptions,
	data,
	universeId: number?,
	surfaceName,
	context,
	purchaseFlowOptions,
	p,
	referrerId: number?
)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	if data then
		if data.onFlowComplete then
			robloxSubscriptionStore.setOnFlowComplete(data.onFlowComplete)
		end
		if data.onBackButtonActivated then
			robloxSubscriptionStore.setOnBackButtonActivated(data.onBackButtonActivated)
		end
		if data.onCtaOverride then
			robloxSubscriptionStore.setOnCtaOverride(data.onCtaOverride)
		end
	end
	if purchaseUIOptions then
		robloxSubscriptionStore.setPurchaseUIOptions(purchaseUIOptions)
	end
	if purchaseFlowOptions then
		robloxSubscriptionStore.setPurchaseFlowOptions(purchaseFlowOptions)
	end
	if FFlagEnablePlusReferralLandingSheet then
		robloxSubscriptionStore.setReferrerId(referrerId)
	end

	local metadata = {}
	if universeId ~= nil then
		metadata.universeId = universeId
	end

	local clientSessionId = if p then p.clientSessionId else nil

	local entrypoint = if FFlagEnablePlusReferralEntrypointTelemetry and p then p.entrypoint else nil

	local entryContext = {
		context = context or SurfaceContext.Unspecified,
		surfaceName = surfaceName or SurfaceName.Unspecified,
		metadata = metadata,
		clientSessionId = clientSessionId,
		entrypoint = entrypoint,
	}
	robloxSubscriptionStore.setEntryContext(entryContext)

	initiateRobloxSubscriptionPurchaseInternal(entryContext)

	return RobloxSubscriptionOverlayController.render()
end

return initiateRobloxSubscriptionPurchase