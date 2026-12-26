local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local throttlingPercentage = game:DefineFastInt("GameFollowThrottleHundrethsPercent", 10000)

local strictInterface = t.strictInterface({
	placeId = t.string,
	state = t.union(t.literal("on"), t.literal("off")),
	ctx = t.string,
	uid = t.string,
	universeId = if FFlagLuaAppAddUniverseIdToEngagementEvents then t.optional(t.string) else nil,
})

return function(customFields, eventContext: string)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameFollowInvalidInterface", result)
	end

	local v = {
		eventName = "follow",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 11, 11 },
		description = "User has followed/unfollowed a game",
	}

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end