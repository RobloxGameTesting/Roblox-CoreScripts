local MessageBusService = game:GetService("MessageBusService")

local Players = game:GetService("Players")
local parent = script.Parent
local parent2 = parent.Parent

local ToastNotificationProtocolTypes = require(parent.ToastNotificationProtocolTypes)
local ToastNotificationProtocolConstants = require(parent.ToastNotificationProtocolConstants)
local getPlatformTarget = require(parent2.Analytics).getPlatformTarget

local ToastNotificationProtocol = ({})
ToastNotificationProtocol.__index = ToastNotificationProtocol

game:DefineFastFlag("LuaAppInitializeToastNotificationEventParams2", false)

function ToastNotificationProtocol.new()
	return setmetatable({}, ToastNotificationProtocol)
end

function ToastNotificationProtocol:setupNotifications(channels)
	if #channels > 0 then
		local userId, platformTarget
		if game:GetFastFlag("LuaAppInitializeToastNotificationEventParams2") then
			platformTarget = getPlatformTarget()
			userId = if Players.LocalPlayer then tostring(Players.LocalPlayer.UserId) else ""
		end

		MessageBusService:Publish(ToastNotificationProtocolConstants.MESSAGE_INIT_TOAST_NOTIF, {
			channels = channels,
			userId = userId,
			platform = platformTarget,
		})
	end
end

function ToastNotificationProtocol:updateNotification(notificationId: string, stateName: string)
	if notificationId and stateName then
		MessageBusService:Publish(ToastNotificationProtocolConstants.MESSAGE_UPDATE_TOAST_NOTIF, {
			notificationId = notificationId,
			stateName = stateName,
		})
	end
end

function ToastNotificationProtocol:voltronBroadcast(p: string?, p2)
	if p then
		MessageBusService:Publish(p, p2)
	end
end

function ToastNotificationProtocol:dismissNotification(notificationId: string)
	if notificationId then
		MessageBusService:Publish(ToastNotificationProtocolConstants.MESSAGE_DISMISS_TOAST_NOTIF, {
			notificationId = notificationId,
		})
	end
end

function ToastNotificationProtocol:listenToDisplayNotification(callback)
	return MessageBusService:Subscribe(
		ToastNotificationProtocolConstants.MESSAGE_DISPLAY_TOAST_NOTIF,
		callback,
		false,
		true
	)
end

function ToastNotificationProtocol:listenToDismissNotification(callback)
	return MessageBusService:Subscribe(
		ToastNotificationProtocolConstants.MESSAGE_DISMISS_TOAST_NOTIF,
		callback,
		false,
		true
	)
end

ToastNotificationProtocol.default = ToastNotificationProtocol.new()

return ToastNotificationProtocol