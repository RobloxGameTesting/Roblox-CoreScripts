local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local t = require(parent.t)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sendRequestRefundClickEvent = DiscoveryAnalytics.Events.sendRequestRefundClickEvent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local strictInterface = t.strictInterface({
	placeId = t.union(t.string, t.number),
	eventContext = t.string,
})

local function SduiRequestRefundClickTelemetryHandler(p, p2, p3)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(p, p2, "placeId")
	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(p, p2, "eventContext")

	local success, message = strictInterface({
		placeId = actionTelemetryFieldValue,
		eventContext = actionTelemetryFieldValue2,
	})
	if not success then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "SduiRequestRefundClickTelemetryHandler",
			message = message,
		}, p3.appPage)
	end

	sendRequestRefundClickEvent(
		{ placeId = if actionTelemetryFieldValue then tostring(actionTelemetryFieldValue) else "" },
		if actionTelemetryFieldValue2 then tostring(actionTelemetryFieldValue2) else ""
	)
end

return SduiRequestRefundClickTelemetryHandler