local TelemetryService = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("FIntCrossExperienceEventThrottleHunderedthsPercent", 10000)

function logEvent(eventName: string, customFields)
	local v = {
		eventName = eventName,
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 2025, 6, 30 },
		description = "Cross Experience Analytics Events",
	}

	TelemetryService:LogEvent(v, { customFields = customFields })
end

return { logEvent = logEvent }