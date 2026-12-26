local MessageBusService = game:GetService("MessageBusService")

local messageId = MessageBusService:GetMessageId("ToastNotifications", "initializeToastNotifications")
local messageId2 = MessageBusService:GetMessageId("ToastNotifications", "getToastNotification")
local messageId3 = MessageBusService:GetMessageId("ToastNotifications", "updateToastNotificationState")
local messageId4 = MessageBusService:GetMessageId("ToastNotifications", "dismissToastNotification")
local messageId5 = MessageBusService:GetMessageId("ToastNotifications", "displayToastNotification")

return {
	PROTOCOL_NAME = "ToastNotifications",
	MESSAGE_INIT_TOAST_NOTIF = messageId,
	MESSAGE_GET_TOAST_NOTIF = messageId2,
	MESSAGE_UPDATE_TOAST_NOTIF = messageId3,
	MESSAGE_DISMISS_TOAST_NOTIF = messageId4,
	MESSAGE_DISPLAY_TOAST_NOTIF = messageId5,
}