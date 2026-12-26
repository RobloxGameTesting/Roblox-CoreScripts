local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sendOpenLeavingRobloxModalEvent = DiscoveryAnalytics.Events.sendOpenLeavingRobloxModalEvent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local list = { "assignmentId", "assignmentType", "socialLinkType", "socialLinkDisplayType" }

local function SduiLeavingRobloxTelemetryHandler(p, p2, p3)
	local list2 = {}
	for _, item in list do
		if getActionTelemetryFieldValue(p, p2, item) == nil then
			table.insert(list2, item)
		end
	end

	if #list2 > 0 then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "LeavingRobloxTelemetryHandler",
			message = `Missing telemetry fields: {table.concat(list2, ", ")}`,
		}, p3.appPage)
	end

	sendOpenLeavingRobloxModalEvent({
		assignment_id = tonumber(getActionTelemetryFieldValue(p, p2, "assignmentId", 0)) or 0,
		assignment_type = getActionTelemetryFieldValue(p, p2, "assignmentType", ""),
		social_link_type = getActionTelemetryFieldValue(p, p2, "socialLinkType", ""),
		social_link_display_type = getActionTelemetryFieldValue(
			p,
			p2,
			"socialLinkDisplayType",
			""
		),
	})
end

return SduiLeavingRobloxTelemetryHandler