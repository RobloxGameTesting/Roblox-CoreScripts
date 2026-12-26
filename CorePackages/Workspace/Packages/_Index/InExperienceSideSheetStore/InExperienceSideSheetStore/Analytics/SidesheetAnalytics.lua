local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")

local InExperienceSideSheetStore = script:FindFirstAncestor("InExperienceSideSheetStore")
local parent = InExperienceSideSheetStore.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")

local v = {
	eventName = "sidesheet_closed",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	throttlingPercentage = game:DefineFastInt("SidesheetClosedEventThrottleHundredthsPercent", 10000),
	lastUpdated = { 2026, 4, 8 },
	description = "Fires when the sidesheet is closed",
}

function _logEventWithStandardizedFields(p, options)
	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddOsInfo,
		Enum.TelemetryStandardizedField.AddMemoryInfo,
	}
	local customFields = options or {}

	if telemetryServicePlaySessionInfoEnabled then
		table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddPlaySessionId)
	else
		customFields.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	TelemetryService:LogEvent(p, {
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end

function logSidesheetClosed(source: string)
	_logEventWithStandardizedFields(v, { source = source })
end

return { logSidesheetClosed = logSidesheetClosed }