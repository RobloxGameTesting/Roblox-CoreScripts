local TelemetryService = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("HelpPageThrottleHundredthsPercent", 0)

local HelpPageTelemetry = ({})
HelpPageTelemetry.__index = HelpPageTelemetry

function HelpPageTelemetry.new()
	local self = {}

	return setmetatable(self, HelpPageTelemetry)
end

HelpPageTelemetry.telemetryConfigs = {
	helpPageInteraction = {
		eventConfig = {
			eventName = "ingame_menu_action",
			backends = { "EventIngest" },
			throttlingPercentage = throttlingPercentage,
			lastUpdated = { 2026, 11, 17 },
			description = "[[Event to track help-page input, orientation, and displayed ability slots.]]",
		},
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddPlaySessionId,
			Enum.TelemetryStandardizedField.AddPlaceId,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		},
	},
}

function HelpPageTelemetry:logHelpPageInteraction(eventContext: string, customFields)
	local eventConfig = HelpPageTelemetry.telemetryConfigs.helpPageInteraction.eventConfig
	local standardizedFields = HelpPageTelemetry.telemetryConfigs.helpPageInteraction.standardizedFields

	TelemetryService:LogEvent(eventConfig, {
		eventContext = eventContext,
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end

HelpPageTelemetry.default = HelpPageTelemetry.new()
return HelpPageTelemetry