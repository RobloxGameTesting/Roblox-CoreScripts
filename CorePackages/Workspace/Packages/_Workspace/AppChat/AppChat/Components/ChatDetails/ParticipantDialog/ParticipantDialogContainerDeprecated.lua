local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local types = require(AppChat.types)
local useAppPolicy = require(AppChat.Hooks.useAppPolicy)
local useIsExternalNavigationAvailable = require(AppChat.Hooks.useIsExternalNavigationAvailable)
local Conversation = require(AppChat.Models.Conversation)

local Cryo = require(parent.Cryo)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useGetFriendshipStatus = require(parent.FriendsHydrationReact).useGetFriendshipStatus

local memo = React.memo

local ParticipantDialogDeprecated = require(script.Parent.ParticipantDialogDeprecated)
local PlayerContextualMenuWrapper = require(script.Parent.PlayerContextualMenuWrapper)

local v = {
	conversationId = nil,
	participantId = nil,
	showRemoveUserButton = false,
	isWideMode = false,
	viewProfileText = "Feature.Chat.Label.ViewProfile",
	chatText = "CommonUI.Features.Label.Chat",
	reportUserText = "Feature.Chat.Action.ReportUser",
	removeFromGroupText = "Feature.Chat.Action.RemoveFromGroup",
	cancelText = "Feature.Chat.Action.Cancel",
	openViewProfile = nil,
	openChat = nil,
	openReportUser = nil,
	openRemoveUserDialog = nil,

	onDismiss = function() end,
}

local v2 = { skipFetch = true }

function ParticipantDialogContainerDeprecated(p)
	local joined = Cryo.Dictionary.join(v, p)
	local showViewProfileButton = useAppPolicy(function(p)
		return p.getChatViewProfileOption()
	end)

	local result = useSelector(function(p)
		local conversations = p.ChatAppReducer and p.ChatAppReducer.Conversations
		local conversation = conversations and conversations[joined.conversationId]
		return conversation and conversation.conversationType == Conversation.Type.MULTI_USER_CONVERSATION
	end)

	local isFriend = useGetFriendshipStatus(
		joined.participantId,
		if result then nil else v2
	) == Enum.FriendStatus.Friend
	local showChatButton = if result and isFriend then true else false

	local localization = useLocalization({
		viewProfileText = joined.viewProfileText,
		chatText = joined.chatText,
		reportUserText = joined.reportUserText,
		removeFromGroupText = joined.removeFromGroupText,
		cancelText = joined.cancelText,
	})

	local isExternalNavigationAvailable = useIsExternalNavigationAvailable({ EnumScreens.ViewUserProfile })

	local customEventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				joined.onDismiss()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { joined.onDismiss })
	local joined2 = Cryo.Dictionary.join(joined, localization, {
		showViewProfileButton = showViewProfileButton,
		showChatButton = showChatButton,
		isWideMode = joined.isWideMode,
	})

	if not isExternalNavigationAvailable[EnumScreens.ViewUserProfile] then
		return React.createElement(AppFocusRoot, {
			customEventHandlers = customEventHandlers,
			isAutoFocusRoot = true,
			isFocusable = true,
			isIsolated = true,
			shouldRestoreFocus = false,
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		}, {
			React.createElement(PlayerContextualMenuWrapper, {
				conversationId = joined.conversationId,
				participantId = joined.participantId,
				onDismiss = joined.onDismiss,
				openRemoveUserDialog = joined.openRemoveUserDialog,
				removeFromGroupText = localization.removeFromGroupText,
				openReportUser = joined.openReportUser,
				showRemoveUserButton = joined.showRemoveUserButton,
				openBlockingModal = joined.openBlockingModal,
			}),
		})
	end
	return React.createElement(FocusNavigableSurfaceWrapper, {
		customEventHandlers = customEventHandlers,
		isAutoFocusRoot = true,
		isFocusable = true,
		isIsolated = true,
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
	}, { React.createElement(ParticipantDialogDeprecated, joined2) })
end

return memo(ParticipantDialogContainerDeprecated)