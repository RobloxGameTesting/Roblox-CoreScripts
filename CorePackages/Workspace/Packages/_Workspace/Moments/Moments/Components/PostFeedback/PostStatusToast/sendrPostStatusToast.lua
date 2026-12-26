local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)

local Constants = require(Moments.Constants)

local default = ToastNotificationsProtocol.ToastNotificationProtocol.default

local function listen(callback)
	local connection = default:listenToDisplayNotification(function(p)
		if type(p) ~= "table" then
			return
		end

		if p.notificationType == Constants.PostStatusToastNotificationType then
			callback(p)
		end
	end)
	return function()
		connection:Disconnect()
	end
end

local function dismiss(p)
	local notificationId = p.notificationId
	if notificationId ~= nil then
		default:dismissNotification(notificationId)
	end
end

local function isFailure(p): boolean
	local content = p.content
	local clientEventsPayload
	if content ~= nil and content.clientEventsPayload ~= nil then
		clientEventsPayload = content.clientEventsPayload
	else
		clientEventsPayload = p.clientEventsPayload
	end
	return type(clientEventsPayload) == "table" and clientEventsPayload.status == "failure"
end

return {
	listen = listen,
	dismiss = dismiss,
	isFailure = isFailure,
}