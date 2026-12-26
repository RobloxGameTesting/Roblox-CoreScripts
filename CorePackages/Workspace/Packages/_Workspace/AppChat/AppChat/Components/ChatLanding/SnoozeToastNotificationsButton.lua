local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ToastNotification = require(parent.ToastNotification)
local UIBlox = require(parent.UIBlox)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local NotificationSnoozedSignal = ToastNotification.Signals.NotificationSnoozedSignal
local ShowNotificationSnoozeMenuSignal = ToastNotification.Signals.ShowNotificationSnoozeMenuSignal
local default = ToastNotification.ToastNotificationSnoozeManager.default
local ToastNotificationTypeModule = ToastNotification.ToastNotificationTypeModule
local NotificationGroups = ToastNotification.NotificationGroups

local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images

local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local ChatLanding = script:FindFirstAncestor("ChatLanding")
local ChatLandingTelemetryEvents = require(ChatLanding.ChatLandingTelemetryEvents)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)

local FFlagAppChatToastChatTerminologyFixEnabled = require(parent.SharedFlags).FFlagAppChatToastChatTerminologyFixEnabled
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu
local useDisplayOrderAboveFriendsChat = require(AppChat.App.useDisplayOrderAboveFriendsChat)

local function SnoozeToastNotificationsButton(props)
	local localization = useLocalization({
		chat = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() and "CommonUI.Features.Label.Chat"
			or "Feature.Squads.Label.Party",
		snoozeDescription = "Feature.Chat.Description.SnoozeDescription",

		snoozeTitle = if FFlagAppChatToastChatTerminologyFixEnabled
			then UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() and "Feature.Chat.Label.MuteInGameChatToastNotifications" or "Feature.Chat.Label.MuteInGamePartyToastNotifications"
			else "Feature.Chat.Label.MuteInGameChatToastNotifications",
		unmuteFeedback = "Feature.Notifications.Heading.RemoveSnoozeFeedback",
	})

	local isChatNotificationsMuted, setIsChatNotificationsMuted = React.useState(
		default:isSnoozedNotificationType(
			ToastNotificationTypeModule.NotificationTypeEnum.ChatNewMessage
		)
	)

	React.useEffect(function()
		local connection = NotificationSnoozedSignal:connect(function(p)
			if p.notificationType == ToastNotificationTypeModule.NotificationTypeEnum.ChatNewMessage then
				setIsChatNotificationsMuted(p.actionType == ToastNotificationTypeModule.SnoozeActionEnum.Mute)
			end
		end)

		return function()
			connection:disconnect()
		end
	end, {})

	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)

	local displayOrder = if FFlagKeepSideSheetOpenBesideMenu then useDisplayOrderAboveFriendsChat() else nil

	return React.createElement(IconButton, {
		size = props.size,
		icon = if isChatNotificationsMuted
			then Images["icons/common/snoozeNotificationsOn"]
			else Images["icons/common/snoozeNotificationsOff"],
		layoutOrder = props.layoutOrder,
		onActivated = function()
			if isChatNotificationsMuted then
				local modalMessage = localization.unmuteFeedback:gsub("{title}", localization.chat)
				default:unmuteNotification({
					notificationType = NotificationGroups.ChatLandingNotificationsGroup,
					modalMessage = modalMessage,
					context = "ChatLandingSnoozeToastNotificationsButton",
					displayOrder = displayOrder,
				})
			else
				ShowNotificationSnoozeMenuSignal:fire({
					context = "ChatLandingSnoozeToastNotificationsButton",
					notificationType = NotificationGroups.ChatLandingNotificationsGroup,
					title = localization.snoozeTitle,
					description = localization.snoozeDescription,
					displayOrder = displayOrder,
				})
			end

			telemetry.emit(ChatLandingTelemetryEvents.ChatLandingSnoozeBtnClicked, {
				isChatNotificationsMuted = isChatNotificationsMuted,
			})
		end,
	})
end

return SnoozeToastNotificationsButton