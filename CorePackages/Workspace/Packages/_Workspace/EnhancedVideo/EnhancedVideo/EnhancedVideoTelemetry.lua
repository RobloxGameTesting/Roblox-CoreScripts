local TelemetryService = game:GetService("TelemetryService")

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddPlaceId,
	Enum.TelemetryStandardizedField.AddUniverseId,
	Enum.TelemetryStandardizedField.AddOsInfo,
	Enum.TelemetryStandardizedField.AddSessionInfo,
}

local v = {
	eventName = "ServeEnhancedVideoError",
	backends = { "Points" },
	throttlingPercentage = game:DefineFastInt("ServeEnhancedVideoErrorTelemetryThrottleHundredthsPercent", 0),
	lastUpdated = { 26, 3, 20 },
	description = "        This is fired when there is an error calling /serve-enhanced-video.\n    ",
}

local EnhancedVideoTelemetry = {}

function EnhancedVideoTelemetry.logServeEnhancedVideoError(err: string)
	TelemetryService:LogEvent(v, { standardizedFields = standardizedFields, customFields = { error = err } })
end

return EnhancedVideoTelemetry