local TelemetryService = game:GetService("TelemetryService")

local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local v = {
	eventName = "playButtonLoadingDuration",
	backends = { "EventIngest", "Points" },
	throttlingPercentage = game:DefineFastInt(
		"LuaAppPlayButtonLoadingDurationTelemetryThrottleHundredthsPercent",
		10000
	),

	lastUpdated = { 26, 5, 12 },
	description = "Fires when a mounted Play Button leaves the Loading state.",
}

local strictInterface = t.strictInterface({
	universeId = t.string,
	durationMs = t.number,
	endReason = t.string,
	endPlayButtonState = t.optional(t.string),
	endPlayabilityStatus = t.optional(t.string),
	pageName = t.optional(t.string),
})

return function(customFields, eventContext: string?)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("PlayButtonLoadingDurationInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
	})
end