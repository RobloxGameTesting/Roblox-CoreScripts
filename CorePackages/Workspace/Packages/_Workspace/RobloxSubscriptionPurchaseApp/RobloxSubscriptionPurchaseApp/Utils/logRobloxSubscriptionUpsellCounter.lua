local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local SurfaceName = require(RobloxSubscriptionPurchaseApp.Enums.SurfaceName)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local types = require(RobloxSubscriptionPurchaseApp.types)
local ErrorReason = require(RobloxSubscriptionPurchaseApp.Enums.ErrorReason)
local FFlagEnablePlusReferralTelemetry = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnablePlusReferralTelemetry)

local FFlagEnablePlusReferralEntrypointTelemetry = require(parent.SharedFlags).FFlagEnablePlusReferralEntrypointTelemetry

function logRobloxSubscriptionUpsellCounter(p)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local entryContext = robloxSubscriptionStore.getEntryContext()
	local errorReason = robloxSubscriptionStore.getErrorReason()

	local surface = if entryContext then entryContext.surfaceName else SurfaceName.Unspecified

	local referrerId = if FFlagEnablePlusReferralTelemetry then robloxSubscriptionStore.getReferrerId() else nil
	local referrerId2 = if referrerId and referrerId > 0 then referrerId else nil

	local entrypoint
	if FFlagEnablePlusReferralEntrypointTelemetry and entryContext then
		entrypoint = entryContext.entrypoint
	end

	LoggingProtocol.default:logRobloxTelemetryCounter(p, 1, {
		surface = surface,
		errorReason = errorReason and tostring(errorReason) or nil,
		isReferral = referrerId2 and "true" or nil,
		entrypoint = entrypoint,
	})
end

return logRobloxSubscriptionUpsellCounter