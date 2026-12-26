local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local v = {
	eventName = "openSearchResultsWithQueryDeeplink",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt(
		"OpenSearchResultsWithQueryDeeplinkEventThrottlingHundredthsPercent",
		10000
	),

	lastUpdated = { 26, 6, 17 },
	description = "User opened Search Results via SDUI OpenSearchResultsWithQuery",
}

local strictInterface = t.strictInterface({
	kwd = t.string,
	searchType = t.string,
})

return function(eventContext: string, customFields)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("OpenSearchResultsWithQueryDeeplinkInvalidInterface", result)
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