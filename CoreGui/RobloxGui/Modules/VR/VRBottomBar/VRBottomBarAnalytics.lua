local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")

local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")

local function sendEventToTelemetryV2(data)
	local v = {
		eventName = "coreui_vr_bottom_bar_action",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("VRBottomBarActionEventThrottleHunderedthsPercent", 0),
		lastUpdated = { 2025, 5, 12 },
		description = "Event fired from the client every time VRBottomBar buttons are clicked",
		links = "https://github.rbx.com/Roblox/proto-schemas/pull/5803",
	}

	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}
	local customFields = {
		integration_id = data.integrationId,
		is_toggle_on = tostring(data.isToggleOn),
		source = data.source,
	}

	if telemetryServicePlaySessionInfoEnabled then
		table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddPlaySessionId)
	else
		customFields.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end
	TelemetryService:LogEvent(v, { standardizedFields = standardizedFields, customFields = customFields })
end

return { sendEventToTelemetryV2 = sendEventToTelemetryV2 }