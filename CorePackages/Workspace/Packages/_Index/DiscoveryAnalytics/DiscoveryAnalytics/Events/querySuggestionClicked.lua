local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local v = {
	eventName = "querySuggestionClicked",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("QuerySuggestionClickedEventThrottlingHundredthsPercent", 10000),

	lastUpdated = { 26, 8, 13 },
	description = "User clicked a query suggestion",
}

local strictInterface = t.strictInterface({
	pos = t.optional(t.number),
	sortPos = t.optional(t.number),
	sortId = t.optional(t.string),
	queryText = t.string,
	componentType = t.string,
})

return function(eventContext: string, customFields)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("QuerySuggestionClickedInvalidInterface", result)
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