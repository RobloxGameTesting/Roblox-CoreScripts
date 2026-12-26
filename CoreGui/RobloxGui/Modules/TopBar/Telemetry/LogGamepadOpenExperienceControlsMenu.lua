local TelemetryService = game:GetService("TelemetryService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local parent = script.Parent.Parent

local FFlagLoggingGamepadOpenExpControlsMenu = require(parent.Flags.FFlagLoggingGamepadOpenExpControlsMenu)
local throttlingPercentage = game:DefineFastInt("GamepadOpenExperienceControlsMenuThrottleHundrethsPercent", 0)
local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")

local v = {
	eventName = "coreui_gamepad_toggle_exp_controls",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 4, 25 },
	description = "Event fired from the client every time Experience Controls Menu is toggled open/closed",
	links = "https://github.rbx.com/Roblox/proto-schemas/pull/5750",
}

return function(is_toggle_open: boolean)
	if not FFlagLoggingGamepadOpenExpControlsMenu then
		return
	end

	local standardizedFields, customFields

	if telemetryServicePlaySessionInfoEnabled then
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddPlaceId,
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddPlaySessionId,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		}
		customFields = { is_toggle_open = tostring(is_toggle_open) }
	else
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddPlaceId,
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		}
		customFields = {
			is_toggle_open = tostring(is_toggle_open),
			playsessionid = RbxAnalyticsService:GetPlaySessionId(),
		}
	end

	TelemetryService:LogEvent(v, { standardizedFields = standardizedFields, customFields = customFields })
end