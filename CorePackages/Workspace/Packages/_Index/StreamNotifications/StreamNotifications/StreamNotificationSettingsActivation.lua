local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent

local NotificationHelper = require(parent.NotificationsCommon).NotificationHelper
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDownToNotificationSettings = NavigationRodux.Thunks.NavigateDownToNotificationSettings
local EventStream = require(StreamNotifications.analytics.analyticsService).EventStream
local analyticsConstants = require(StreamNotifications.analytics.analyticsConstants)
local constants = require(StreamNotifications.constants)

local function createOnSettingsActivated(flag: boolean, flag2: boolean, callback, callback2)
	return function()
		if not flag then
			return
		end

		NotificationHelper.fireEvent(
			EventStream,
			analyticsConstants.Context.click,
			analyticsConstants.EventNames.goToSettingPage,
			{
				in_app = true,
				sendrVersion = constants.SENDRVersion,
			}
		)

		if flag2 then
			callback(false)
		end
		callback2(NavigateDownToNotificationSettings())
	end
end

return { createOnSettingsActivated = createOnSettingsActivated }