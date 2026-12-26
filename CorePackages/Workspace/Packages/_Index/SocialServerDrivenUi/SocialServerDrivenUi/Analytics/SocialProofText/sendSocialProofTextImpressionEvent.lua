local TelemetryService = game:GetService("TelemetryService")

local buildSocialProofTextEventParams = require(script.Parent.buildSocialProofTextEventParams)

local v = {
	eventName = "edpSocialProofTextImpression",
	description = "The EDP social proof text (friends who played, with an avatar stack) was shown",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("EdpSocialProofTextImpressionHundredthsPercent", 10000),

	lastUpdated = { 26, 11, 4 },
}

local function sendSocialProofTextImpressionEvent(customFields)
	TelemetryService:LogEvent(v, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
	})
end

return sendSocialProofTextImpressionEvent