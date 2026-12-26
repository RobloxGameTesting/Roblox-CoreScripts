local TelemetryService = game:GetService("TelemetryService")

local defineFastFlag = game:DefineFastFlag("EnableAppAgeSignalsErrorTelemetry", false)

local config = {
	ErrorCounter = {
		eventName = "AppAgeSignalsErrorCounter",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 3, 4 },
		description = "Error counter for app age signals collection flow",
	},
	ErrorEvent = {
		eventName = "AppAgeSignalsError",
		backends = { "EventIngest" },
		throttlingPercentage = 10000,
		lastUpdated = { 2026, 3, 4 },
		description = "Error event for app age signals collection flow",
	},
}

local AppAgeSignalsTelemetryConfigs = {}

function AppAgeSignalsTelemetryConfigs.reportError(p)
	if not defineFastFlag then
		return
	end

	TelemetryService:LogCounter(config.ErrorCounter, {
		customFields = {
			error = p.error,
			signalSource = p.signalSource,
		},
	}, 1)

	TelemetryService:LogEvent(config.ErrorEvent, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = {
			error = p.error,
			signalSource = p.signalSource,
		},
	})
end

return AppAgeSignalsTelemetryConfigs