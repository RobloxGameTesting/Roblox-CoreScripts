local TelemetryService = game:GetService("TelemetryService")

local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local default = LoggingProtocol.default

local throttlingPercentage = game:DefineFastInt("ProgressLoadingTelemetryThrottleHundredthsPercent", 10000)

local v = {
	eventName = "progress_loading_assets_activated",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 4, 8 },
	description = "Counter for deferred asset loading screen activations",
}

local v2 = {
	eventName = "progress_loading_assets_deactivated",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 4, 8 },
	description = "Counter for deferred asset loading screen deactivations",
}

local v3 = {
	eventName = "progress_loading_assets_duration_ms",
	backends = { "RobloxTelemetryStat" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 2026, 4, 8 },
	description = "Duration in ms that the deferred asset loading screen was shown",
}

local startTime

local ProgressLoadingTelemetry = {}

function ProgressLoadingTelemetry.logLoadingAssetsActivated()
	startTime = os.clock()
	TelemetryService:LogCounter(v, {}, 1)
	default:logEvent("progress_loading_assets_activated")
end

function ProgressLoadingTelemetry.logLoadingAssetsDeactivated()
	assert(startTime ~= nil, "logLoadingAssetsDeactivated called without a prior logLoadingAssetsActivated")
	local rounded = math.floor((os.clock() - startTime) * 1000)
	startTime = nil
	TelemetryService:LogCounter(v2, {}, 1)
	TelemetryService:LogStat(v3, {}, rounded)
	default:logEvent("progress_loading_assets_deactivated")
end

return ProgressLoadingTelemetry