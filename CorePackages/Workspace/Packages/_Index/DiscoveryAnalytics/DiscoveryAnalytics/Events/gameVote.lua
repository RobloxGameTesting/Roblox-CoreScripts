local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local throttlingPercentage = game:DefineFastInt("GameVoteThrottleHundrethsPercent", 0)

local strictInterface = t.strictInterface({
	placeId = t.string,
	vote = t.union(t.literal("UpVoted"), t.literal("DownVoted"), t.literal("NotVoted")),
	prevVote = t.union(t.literal("UpVoted"), t.literal("DownVoted"), t.literal("NotVoted")),
	uid = t.string,
	targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then t.optional(t.string) else nil,
})

return function(customFields, eventContext: string)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameVoteInvalidInterface", result)
	end

	local v = {
		eventName = "vote",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 11, 11 },
		description = "User has voted on a game",
	}

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end