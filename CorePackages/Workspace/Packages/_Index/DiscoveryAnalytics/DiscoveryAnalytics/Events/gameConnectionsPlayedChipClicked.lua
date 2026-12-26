local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("GameConnectionsPlayedChipClickedThrottleHundredthsPercent", 10000)

local strictInterface = t.strictInterface({
	universeId = t.string,
	placeId = t.string,
	uid = t.string,
	totalConnections = t.number,
})

return function(customFields, eventContext: string)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameConnectionsPlayedChipClickedInvalidInterface", result)
	end

	local v = {
		eventName = "gameConnectionsPlayedChipClicked",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 2, 10 },
		description = "User has clicked the connections played chip to open the user list",
	}

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end