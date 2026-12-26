local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("TopBarToggledThrottleHundredthsPercent", 0)

local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")

local v = {
	eventName = "topbar_toggled",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 6, 10 },
	description = "Event fired every time TopBar is toggled open/close in UI-less mode",
	links = "https://github.rbx.com/Roblox/proto-schemas/pull/6270",
}

return function(is_toggled_on: boolean)
	local standardizedFields, customFields

	if telemetryServicePlaySessionInfoEnabled then
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddPlaceId,
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddPlaySessionId,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		}
		customFields = { is_toggled_on = tostring(is_toggled_on) }
	else
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddPlaceId,
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		}
		customFields = {
			is_toggled_on = tostring(is_toggled_on),
			playsessionid = RbxAnalyticsService:GetPlaySessionId(),
		}
	end

	TelemetryService:LogEvent(v, { standardizedFields = standardizedFields, customFields = customFields })
end