local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("GameDetailsSubpageThrottleHundrethsPercent", 10000)

local strictInterface = t.strictInterface({
	universeId = t.string,
	placeId = t.string,
	subpage = t.string,
	action = t.optional(t.string),
	uid = t.string,
	ctx = t.string,
})

return function(customFields, eventContext: string)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameDetailsSubpageInvalidInterface", result)
	end

	local v = {
		eventName = "gameDetailsSubpage",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 11, 11 },
		description = "User has navigated to a game details subpage",
	}

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end