local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local v = {
	eventName = "showMoreClick",
	backends = { "EventIngest", "Points" },
	throttlingPercentage = game:DefineFastInt("LuaAppShowMoreClickEventThrottlingHundredthsPercent", 10000),

	lastUpdated = { 26, 5, 12 },
	description = "User clicked the show more button to reveal additional rows in a home game grid",
}

local strictInterface = t.strictInterface({
	topicId = t.string,
	sortIndex = t.number,
	previousVisibleRows = t.number,
	newVisibleRows = t.number,
	visibleRowsPerReveal = t.number,
	totalNumberOfRows = t.number,
})

return function(eventContext, customFields)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("ShowMoreClickEventInvalidInterface", result)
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