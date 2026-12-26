local TelemetryService = game:GetService("TelemetryService")
local parent = script:FindFirstAncestor("DiscoveryAnalytics").Parent
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("PlayButtonContextualMessageImpressionHundredthsPercent", 10000)

local strictInterface = t.strictInterface({
	universeId = t.string,
	playabilityStatus = t.optional(t.string),
	contextualMessage = t.string,
})

local v = {
	eventName = "playButtonContextualMessageImpression",
	description = "Impressions for play button contextual message",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 26, 5, 6 },
}

local function sendPlayButtonContextualMessageImpressionEvent(customFields, eventContext: string?)
	local success, result = strictInterface(customFields)

	if not success then
		DiscoveryEventErrorLogger.reportError("PlayButtonContextualMessageImpressionInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
	})
end

return sendPlayButtonContextualMessageImpressionEvent