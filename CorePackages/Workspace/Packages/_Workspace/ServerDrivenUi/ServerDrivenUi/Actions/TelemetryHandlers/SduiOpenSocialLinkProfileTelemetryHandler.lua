local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sendSocialLinkClickEvent = DiscoveryAnalytics.Events.sendSocialLinkClickEvent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local list = { "profileId", "profileType", "socialLinkType", "socialLinkUrl", "socialLinkDisplayType" }

local function SduiOpenSocialLinkProfileTelemetryHandler(p, p2, p3)
	local list2 = {}
	for _, item in list do
		if getActionTelemetryFieldValue(p, p2, item) == nil then
			table.insert(list2, item)
		end
	end

	if #list2 > 0 then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "SocialLinkClickTelemetryHandler",
			message = `Missing telemetry fields: {table.concat(list2, ", ")}`,
		}, p3.appPage)
	end

	sendSocialLinkClickEvent({
		assignment_id = tonumber(getActionTelemetryFieldValue(p, p2, "profileId", 0)) or 0,
		assignment_type = getActionTelemetryFieldValue(p, p2, "profileType", ""),
		social_link_type = getActionTelemetryFieldValue(p, p2, "socialLinkType", ""),
		social_link_url = getActionTelemetryFieldValue(p, p2, "socialLinkUrl", ""),
		social_link_display_type = getActionTelemetryFieldValue(
			p,
			p2,
			"socialLinkDisplayType",
			""
		),
	})
end

return SduiOpenSocialLinkProfileTelemetryHandler