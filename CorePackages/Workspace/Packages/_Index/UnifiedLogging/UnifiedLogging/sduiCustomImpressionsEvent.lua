local TelemetryService = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("LuaAppItemImpressionsEventThrottlingHundredthsPercent", 10000)

local function sduiCustomImpressionsEvent(eventName: string, eventContext: string, customFields)
	TelemetryService:LogEvent({
		eventName = eventName,
		backends = { "EventIngest", "Points" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 3, 17 },
		description = `SDUI custom impression event: {eventName}`,
	}, {
		eventContext = eventContext,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
	})
end

return sduiCustomImpressionsEvent