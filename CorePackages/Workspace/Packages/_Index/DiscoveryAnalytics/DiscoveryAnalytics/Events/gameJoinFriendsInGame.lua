local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("GameJoinFriendsInGameThrottleHundrethsPercent", 10000)

local strictInterface = t.strictInterface({
	placeId = t.string,
	uid = t.string,
	ctx = t.string,
})

local v = {
	eventName = "joinFriendsInGame",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 26, 4, 29 },
	description = "User joined friends in game from experience details overflow",
}

local standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo }

return function(customFields, eventContext: string)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameJoinFriendsInGameInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end