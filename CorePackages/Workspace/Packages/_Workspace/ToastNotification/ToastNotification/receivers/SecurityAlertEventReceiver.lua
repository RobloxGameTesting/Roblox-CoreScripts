local Package = script.Parent.Parent
local parent = Package.Parent

local GetFFlagGenerateLinkWithChannel = require(parent.SharedFlags).GetFFlagGenerateLinkWithChannel
local WebViewServiceWrapper = require(Package.utils.WebViewServiceWrapper)

local React = require(parent.React)

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local LifecycleEvents = require(Package.utils.LifecycleEvents)
local NotificationTypeEnum = require(Package.type).NotificationTypeEnum
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)
local default = ToastNotificationsProtocol.ToastNotificationProtocol.default
local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.RobloxAppLocales).Localization

local function SecurityEventReceiver()
	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SecurityAlert,
			function(p)
				if
					not (
						p
						and p.notificationData
						and p.notificationData.notificationType
						and p.notificationData.clientEventsPayload
						and p.notificationData.clientEventsPayload.payload
						and p.notificationData.clientEventsPayload.username
					)
				then
					return
				end

				local payload = p.notificationData.clientEventsPayload.payload
				local username = p.notificationData.clientEventsPayload.username

				local url
				if GetFFlagGenerateLinkWithChannel() then
					url = UrlBuilder.static.securityAlertWithChannel({
						payload = payload,
						username = username,
						channel = "toast",
					})
				else
					url = UrlBuilder.static.securityAlert({
						payload = payload,
						username = username,
					})
				end

				local localization = Localization.new(LocalizationService.RobloxLocaleId)
				local title = localization:Format("Feature.SecurityFeedback.Header.NewLogin")

				local webViewServiceWrapper = WebViewServiceWrapper.new({
					title = title,
					url = url,
				})
				webViewServiceWrapper:open()

				default:dismissNotification(p.notificationData.id)
			end
		)

		return function()
			callback()
		end
	end, {})
end

return SecurityEventReceiver