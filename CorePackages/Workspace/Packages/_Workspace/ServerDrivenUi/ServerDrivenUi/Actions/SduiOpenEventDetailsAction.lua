local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local navigateToEventDetails = require(parent.VirtualEvents).navigateToEventDetails
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local FFlagLuaAppSduiEventDetailsEnabled = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsEnabled
local FFlagSduiActionsInheritPageSource = require(parent.SharedFlags).FFlagSduiActionsInheritPageSource
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local function SduiOpenEventDetailsAction(p, p2, p3, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p3.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "OpenEventDetails", message = "Missing actionParams" },
			p3.appPage
		)
		return
	end

	assert(actionParams, "actionParams must exist")

	local eventId = actionParams.eventId
	if eventId == nil then
		p3.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "OpenEventDetails", message = "Missing eventId", propName = "eventId" },
			p3.appPage
		)
		return
	end

	local universeId = actionParams.universeId or p2 and p2.analyticsData and p2.analyticsData.universeId

	local actionTelemetryFieldValue
	if FFlagSduiActionsInheritPageSource then
		actionTelemetryFieldValue = getActionTelemetryFieldValue(p, p2, "channel")
	end

	local navigation = p3.dependencies.getNavigation()
	if FFlagLuaAppSduiEventDetailsEnabled then
		navigateToEventDetails(
			navigation,
			tostring(eventId),
			if universeId then tostring(universeId) else nil,
			if actionTelemetryFieldValue ~= nil and actionTelemetryFieldValue ~= "" then tostring(actionTelemetryFieldValue) else nil
		)
	else
		navigation.navigate(AppPage.EventDetails, {
			extraProps = {
				currentTime = DateTime.now(),
				virtualEventId = tostring(eventId),
			},
		})
	end
end

return SduiOpenEventDetailsAction