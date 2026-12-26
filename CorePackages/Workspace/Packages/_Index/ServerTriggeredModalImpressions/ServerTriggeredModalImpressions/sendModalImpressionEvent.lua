local TelemetryService = game:GetService("TelemetryService")

local ServerTriggeredModalImpressions = script:FindFirstAncestor("ServerTriggeredModalImpressions")
local parent = ServerTriggeredModalImpressions.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local v = {
	eventName = "ModalImpression",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	throttlingPercentage = game:DefineFastInt("ModalImpressionThrottleHundrethsPercent", 10000),
	lastUpdated = { 25, 9, 9 },
	description = "Sent when a modal is shown",
	links = "",
}

return function(modalId: string, modalType: string)
	TelemetryService:LogEvent(v, {
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },
		customFields = {
			modalId = modalId,
			modalType = modalType,
		},
	})
end