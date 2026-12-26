local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local VirtualEvents = require(parent.VirtualEvents)
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay

local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local function SduiEnableEventNotificationsAction(p, _, p2)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "EnableEventNotifications", message = "Missing actionParams" },
			p2.appPage
		)
		return
	end

	assert(actionParams, "actionParams must exist")

	local eventId = actionParams.eventId
	local universeId = actionParams.universeId
	local channel = actionParams.channel

	local networking = p2.dependencies.networking

	VirtualEvents.enablePushNotifications(networking):catch(function(err)
		p2.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
			name = "EnableEventNotifications",
			message = "enablePushNotifications failed: " .. SduiParseHelpers.stringifyValue(err),
		}, p2.appPage)
	end)

	VirtualEvents.neverShowNotificationsModalAgain(networking):catch(function(err)
		p2.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
			name = "EnableEventNotifications",
			message = "neverShowNotificationsModalAgain failed: " .. SduiParseHelpers.stringifyValue(err),
		}, p2.appPage)
	end)

	VirtualEvents.fireEventNotificationEnabled({
		virtualEventId = if eventId then tostring(eventId) else nil,
		universeId = if universeId then tostring(universeId) else nil,
		channel = if channel then tostring(channel) else nil,
	})

	p2.dependencies.dispatch(closeCentralOverlay())
end

return SduiEnableEventNotificationsAction