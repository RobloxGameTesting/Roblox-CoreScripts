local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("SocialLinksImpressionsEventHundredthsPercent", 10000)

local strictInterface = t.strictInterface({
	item_positions = t.string,
	social_link_urls = t.string,
	social_link_types = t.string,
	social_link_display_type = t.string,
	assignment_id = t.number,
	assignment_type = t.string,
	page = t.string,
})

local v = {
	eventName = "EdpSocialLinksImpressions",
	description = "Impressions for social links on EDP",
	lastUpdated = { 25, 12, 10 },
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
}

return function(customFields)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("SocialLinksImpressionsEventInterface", result)
	end

	TelemetryService:LogEvent(v, {
		customFields = customFields,
		standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo },
	})
end