local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppAddUniverseIdToEngagementEvents = require(parent.SharedFlags).FFlagLuaAppAddUniverseIdToEngagementEvents

local throttlingPercentage = game:DefineFastInt("GameShareExperienceLinkThrottleHundrethsPercent", 10000)

local strictInterface = t.strictInterface({
	placeId = t.string,
	uid = t.string,
	ctx = t.string,
	shortShareLinkFailed = t.optional(t.boolean),
	shareToAppsflyer = t.optional(t.boolean),
	stamp = t.optional(t.string),
	linkId = t.optional(t.string),
	targetId = if FFlagLuaAppAddUniverseIdToEngagementEvents then t.optional(t.string) else nil,
})

return function(customFields, eventContext: string)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameShareExperienceLinkInvalidInterface", result)
	end

	local v = {
		eventName = "shareExperienceLink",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 11, 11 },
		description = "User has shared an experience link",
	}

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end