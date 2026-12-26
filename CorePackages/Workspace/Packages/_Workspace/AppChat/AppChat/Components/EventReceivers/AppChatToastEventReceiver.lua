local AppChat = script:FindFirstAncestor("AppChat")
local HttpService = game:GetService("HttpService")

local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ToastNotification = require(parent.ToastNotification)
local default = require(parent.ToastNotificationsProtocol).ToastNotificationProtocol.default

local NotificationGroups = ToastNotification.NotificationGroups

local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local shouldHideFriendsChatToast = require(script.Parent.shouldHideFriendsChatToast)

local LifecycleEvents = ToastNotification.LifecycleEvents
local NotificationTypeEnum = ToastNotification.ToastNotificationTypeModule.NotificationTypeEnum
local ShowNotificationSnoozeMenuSignal = ToastNotification.Signals.ShowNotificationSnoozeMenuSignal
local DismissNotificationSnoozeMenuSignal = ToastNotification.Signals.DismissNotificationSnoozeMenuSignal

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local SharedFlags = require(parent.SharedFlags)
local GetFFlagAppChatInExpToastSnoozeMenuDismissFix = SharedFlags.GetFFlagAppChatInExpToastSnoozeMenuDismissFix
local FFlagAppChatToastChatTerminologyFixEnabled = SharedFlags.FFlagAppChatToastChatTerminologyFixEnabled
local FFlagAppChatEnableReactions = SharedFlags.FFlagAppChatEnableReactions

local v = {
	hideAllChatToasts = false,
	isAppChatVisible = false,
	isInExperience = false,
	navigateToChat = function() end,
}

return function(p)
	local joined = Cryo.Dictionary.join(v, p)

	local localization = useLocalization({
		snoozeDescription = "Feature.Chat.Description.SnoozeDescription",
		snoozeTitle = if FFlagAppChatToastChatTerminologyFixEnabled
			then UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() and "Feature.Chat.Label.MuteInGameChatToastNotifications" or "Feature.Chat.Label.MuteInGamePartyToastNotifications"
			else "Feature.Chat.Label.MuteInGameChatToastNotifications",
	})

	local v2
	if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then
		v2 = joined.isAppChatVisible
	else
		v2 = joined.hideAllChatToasts
	end

	local canSeeChatTab = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTab()

	local isChatEnabled = useIsChatEnabled()
	local v3 = v2 or not isChatEnabled

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.ChatNewMessage,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.eventName == "ChatMessageBody"
					and data.visualItem.actionEventParams
				then
					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)
					default:dismissNotification(data.notificationData.id)
					joined.navigateToChat(decoded.conversationId)
				end

				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.eventName == "ChatMessageSnoozeSingleMetaAction"
				then
					ShowNotificationSnoozeMenuSignal:fire({
						context = "Toast",
						description = localization.snoozeDescription,
						notificationType = NotificationGroups.ChatMessageGroup,
						title = localization.snoozeTitle,
					})
				end
			end
		)
		return function()
			callback()
		end
	end, { joined.navigateToChat, localization })

	React.useEffect(function()
		if not FFlagAppChatEnableReactions then
			return nil
		end
		return LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.ChatMessageReaction,
			function(data)
				if data == nil or data.userActionType ~= "click" or data.visualItem == nil then
					return
				end
				local eventName = data.visualItem.eventName
				local actionEventParams = data.visualItem.actionEventParams
				if eventName == "ChatMessageReactionBody" and data.notificationData and actionEventParams then
					local success, result = pcall(HttpService.JSONDecode, HttpService, actionEventParams)
					if success and type(result) == "table" and type(result.conversationId) == "string" then
						default:dismissNotification(data.notificationData.id)
						joined.navigateToChat(result.conversationId)
					end
				elseif eventName == "ChatMessageReactionSnoozeSingleMetaAction" then
					ShowNotificationSnoozeMenuSignal:fire({
						context = "Toast",
						description = localization.snoozeDescription,
						notificationType = NotificationGroups.ChatMessageGroup,
						title = localization.snoozeTitle,
					})
				end
			end
		)
	end, { joined.navigateToChat, localization })

	React.useEffect(function()
		local connection = default:listenToDisplayNotification(
			function(p)
				local isChatNewMessage = p.notificationType == NotificationTypeEnum.ChatNewMessage
					or FFlagAppChatEnableReactions and p.notificationType == NotificationTypeEnum.ChatMessageReaction

				if isChatNewMessage then
					local v = joined.visibleFriendsConversationId ~= nil
						and shouldHideFriendsChatToast(p, joined.visibleFriendsConversationId)
					if v3 or not canSeeChatTab or v then
						default:dismissNotification(p.notificationId)
					end
				end
			end
		)

		return function()
			connection:Disconnect()
		end
	end, { v3, canSeeChatTab, joined.visibleFriendsConversationId })

	if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then
		React.useEffect(function()
			if not joined.isAppChatVisible and DismissNotificationSnoozeMenuSignal then
				DismissNotificationSnoozeMenuSignal:fire()
			end
		end, { joined.isAppChatVisible })
	end
end