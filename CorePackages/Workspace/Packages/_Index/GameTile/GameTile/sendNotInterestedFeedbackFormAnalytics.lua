local TelemetryService = game:GetService("TelemetryService")
local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("NotInterestedFeedbackFormActionThrottleHundredthsPercent", 0)

local strictInterface = t.strictInterface({
	universeId = t.string,
	sortId = t.optional(t.string),
	actionType = t.string,
})

local v = {
	eventName = "notInterestedFeedbackFormAction",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 10, 22 },
	description = "User has taken an action with the Not Interested Feedback Form",
}

return function(customFields, eventContext: string)
	if not eventContext then
		DiscoveryEventErrorLogger.reportError(
			"NotInterestedFeedbackFormActionInvalidInterface",
			"event is missing context"
		)
	end

	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("NotInterestedFeedbackFormActionInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end