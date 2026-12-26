local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("RequestRefundClickThrottleHundredthsPercent", 0)

local strictInterface = t.strictInterface({ placeId = t.string })

local v = {
	eventName = "requestRefundClick",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 26, 4, 24 },
}

return function(customFields, eventContext)
	if type(eventContext) ~= "string" or eventContext == "" then
		DiscoveryEventErrorLogger.reportError(
			"RequestRefundClickInvalidInterface",
			`string eventContext expected, got {type(eventContext)} with value {tostring(eventContext)}`
		)
	end

	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("RequestRefundClickInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end