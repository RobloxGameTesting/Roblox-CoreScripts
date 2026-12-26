local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")

local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")

local v = {
	eventName = "playtest_mode_enabled",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	throttlingPercentage = game:DefineFastInt("PlaytestModeEnabledEventThrottleHundredthsPercent", 10000),
	lastUpdated = { 2026, 7, 23 },
	description = "Fires once when playtest mode becomes enabled for the local player",
}

local function _logEventWithStandardizedFields(p, options)
	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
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

local function logPlaytestModeEnabled(reason: string)
	_logEventWithStandardizedFields(v, { reason = reason })
end

return { logPlaytestModeEnabled = logPlaytestModeEnabled }