local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent
local flaggedMutedError = require(parent.Loggers).flaggedMutedError
local t = require(parent.t)

local FFlagLuaAppAddSocialLinkClickTelemetryToEdp = require(parent.SharedFlags).FFlagLuaAppAddSocialLinkClickTelemetryToEdp

local throttlingPercentage
if FFlagLuaAppAddSocialLinkClickTelemetryToEdp then
	throttlingPercentage = game:DefineFastInt("SocialLinkClickTelemetryThrottlePermyriad", 0)
end

local strictInterface = t.strictInterface({
	assignment_id = t.number,
	assignment_type = t.string,
	social_link_type = t.string,
	social_link_url = t.string,
	social_link_display_type = t.string,
})

local v = {
	eventName = "socialLinkClickEvent",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 12, 9 },
	description = "Event fired from the client every time a social link is clicked",
	links = "https://github.rbx.com/Roblox/proto-schemas/blob/master/production/eventstream/usercommunities/social_link_click_event.proto",
}

return function(customFields)
	local success, result = strictInterface(customFields)
	if not success then
		flaggedMutedError("SocialLinkClickEventInterface", result)
	end

	TelemetryService:LogEvent(v, {
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },

		customFields = customFields,
	})
end