local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("OpenLeavingRobloxModalThrottleHundrethsPercent", 0)

local strictInterface = t.strictInterface({
	assignment_id = t.number,
	assignment_type = t.string,
	social_link_type = t.string,
	social_link_display_type = t.string,
})

local v = {
	eventName = "openLeavingRobloxModal",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 12, 9 },
	description = "Event fired when a prompt is opened to confirm that the user wants to leave roblox",
}

return function(customFields)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("OpenLeavingRobloxModalInterface", result)
	end

	TelemetryService:LogEvent(v, {
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end