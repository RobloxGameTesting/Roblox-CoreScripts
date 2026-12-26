local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local BackHandlerContext = require(AppChat.Contexts.BackHandlerContext)
local EnumScreens = require(AppChat.EnumScreens)
local types = require(AppChat.types)
local useAppPolicy = require(AppChat.Hooks.useAppPolicy)
local useIsExternalNavigationAvailable = require(AppChat.Hooks.useIsExternalNavigationAvailable)
local useDisplayOrderAboveFriendsChat = require(AppChat.App.useDisplayOrderAboveFriendsChat)
local Conversation = require(AppChat.Models.Conversation)

local Cryo = require(parent.Cryo)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SharedFlags = require(parent.SharedFlags)
local useGetFriendshipStatus = require(parent.FriendsHydrationReact).useGetFriendshipStatus
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useNavigation = require(parent.Navigation).useNavigation
local SocialCommon = require(parent.SocialCommon)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local NetworkingFriends = require(AppChat.Http.NetworkingFriends)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local FFlagDisableBlockAndReport = SharedFlags.FFlagDisableBlockAndReport
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local memo = React.memo

local GenericDialogType = require(script.Parent.Parent.Dialogs.GenericDialogType)
local ParticipantDialog = require(script.Parent.ParticipantDialog)
local PlayerContextualMenuWrapper = require(script.Parent.PlayerContextualMenuWrapper)
local useTrustedFriendAction = require(script.Parent.useTrustedFriendAction)
local connectAnalytics = require(AppChat.LegacyAnalytics.connectAnalytics)
local RoactChatAnalytics = require(AppChat.LegacyAnalytics.RoactChatAnalytics)
local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local parseCreateConversationErrors = require(AppChat.Conversations.Thunks.parseCreateConversationErrors)
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames
local EnteredChatFromEntryPoint = require(AppChat.Actions).EnteredChatFromEntryPoint
local Logger = require(script.Parent.Logger)

local Sources = SocialLuaAnalytics.Analytics.Enums.Sources

local v = { skipFetch = true }

local v2 = {
	conversationId = nil,
	participantId = nil,
	anchorRef = nil,
	showRemoveUserButton = false,
	isWideMode = false,
	navigateToDialog = function() end,
	viewProfileText = "Feature.Chat.Label.ViewProfile",
	chatText = "CommonUI.Features.Label.Chat",
	reportUserText = "Feature.Chat.Action.ReportUser",
	removeFromGroupText = "Feature.Chat.Action.RemoveFromGroup",

	onDismiss = function() end,
	openBlockingModal = nil,
	analytics = nil,
}

function ParticipantDialogContainer(p)
	local joined = Cryo.Dictionary.join(v2, p)
	local backHandler = React.useContext(BackHandlerContext)
	local ref = React.useRef(joined.onDismiss)
	ref.current = joined.onDismiss
	React.useLayoutEffect(function()
		return backHandler(function()
			ref.current()
		end)
	end, { backHandler })

	local navigation = useNavigation()
	local dispatch = useDispatch()
	local navigateToDialog = joined.navigateToDialog or function() end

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
		if result then nil else v
	) == Enum.FriendStatus.Friend
	local showChatButton = if result and isFriend then true else false

	local localization = useLocalization({
		viewProfileText = joined.viewProfileText,
		chatText = joined.chatText,
		reportUserText = joined.reportUserText,
		removeFromGroupText = joined.removeFromGroupText,
		chatUnavailableWithUser = "Feature.Chat.Message.ChatUnavailableWithUser",
		networkErrorText = "Feature.Toast.NetworkingError.SomethingIsWrong",
	})

	local isExternalNavigationAvailable = useIsExternalNavigationAvailable({ EnumScreens.ViewUserProfile })
	local entry = isExternalNavigationAvailable[EnumScreens.ViewUserProfile]

	local trustedFriendAction = useTrustedFriendAction(joined.participantId)
	local action = trustedFriendAction.action
	local refetch = trustedFriendAction.refetch

	local displayOrderAboveFriendsChat =
		if FFlagKeepSideSheetOpenBesideMenu then useDisplayOrderAboveFriendsChat() else nil

	local isDisabled = action ~= nil and action.isDisabled
	local actionText = trustedFriendAction.actionText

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

	local openRemoveUserDialog = React.useCallback(function(participantId, conversationId)
		Logger:info("User activated removeFromGroup | userId: {}, conversationId: {}", participantId, conversationId)
		joined.onDismiss()
		navigateToDialog(GenericDialogType.RemoveUserDialog, {
			conversationId = conversationId,
			participantId = participantId,
		})
	end, { joined.onDismiss, navigateToDialog })

	local openViewProfile = React.useCallback(function(p)
		local screenProps = navigation.getScreenProps("navigateToLuaAppPages", {})
		local screenProp = screenProps[EnumScreens.ViewUserProfile]

		if screenProp then
			Logger:info("Navigate To UserProfile from {screen}")
			if joined.analytics then
				joined.analytics:navigate(RoactChatAnalytics.NavigationEvents.ChatDetailsProfile)
			end
			joined.onDismiss()
			screenProp(p, {})
		else
			Logger:warning("UserProfile page was not set in navigateToLuaAppPages screenProps")
		end
	end, { navigation, joined.analytics, joined.onDismiss })

	local openTrustedFriend = React.useCallback(
		function()
			if action == nil then
				return
			end

			if action.actionType == "RemoveTrustedConnection" then
				joined.onDismiss()
				dispatch(NetworkingFriends.RemoveTC.API(joined.participantId))
					:andThen(function()
						refetch()
						NotificationModalsManager.SetUIBloxToast({
							sequenceNumber = DateTime.now().UnixTimestamp,
							toastTitle = trustedFriendAction.toastText,
						}, displayOrderAboveFriendsChat)
					end)
					:catch(function(err)
						Logger:warning(
							"Error removing trusted connection for userId {}: {}",
							joined.participantId,
							tostring(err)
						)
					end)
			else
				local modalVariantOverride = action.modalVariantOverride
				joined.onDismiss()

				if action.actionType == "AddIncomingTrustedConnection" then
					local v = {
						userId = joined.participantId,
						onRequestAccepted = refetch,
					}
					navigation.navigate(EnumScreens.TrustedConnectionsUpsell, v)
				else
					local v = {
						userId = joined.participantId,
						source = Sources.ChatDetails,
						modalVariantOverride = modalVariantOverride,
						onRequestSent = refetch,
					}
					navigation.navigate(EnumScreens.TrustedConnectionsUpsell, v)
				end
			end
		end,
		{
			action,
			trustedFriendAction,
			joined.participantId,
			joined.onDismiss,
			dispatch,
			refetch,
			navigation,
			displayOrderAboveFriendsChat,
		}
	)

	local openChat = React.useCallback(
		function(p)
			Logger:info("User activated openChat | userId: {}", p)
			dispatch(EnteredChatFromEntryPoint(ChatEntryPointNames.ChatDetailsParticipantDialog))
			joined.onDismiss()
			dispatch(createConversation("one_to_one", { tostring(p) }))
				:andThen(function(p)
					navigation.navigate(EnumScreens.ChatConversation, { conversationId = p.id })
				end)
				:catch(function(err)
					Logger:warning("Error creating 1:1 conversation for userId {}: {}", p, tostring(err))
					local toastTitle
					if parseCreateConversationErrors(err) == "participant_chat_disabled" then
						toastTitle = localization.chatUnavailableWithUser
					else
						toastTitle = localization.networkErrorText
					end
					navigation.navigate(EnumScreens.RoactChatToast, {
						toastProps = {
							toastContent = { toastTitle = toastTitle },
						},
					})
				end)
		end,
		{
			dispatch,
			navigation,
			joined.onDismiss,
			localization,
		}
	)

	local openReportUser = React.useCallback(function(participantId, conversationId)
		joined.onDismiss()
		navigation.navigate(EnumScreens.AppChatReportAbuse, {
			participantId = participantId,
			conversationId = conversationId,
		})
	end, { navigation, joined.onDismiss })

	local callback = React.useCallback(function(p, conversationId)
		local function openReportUser()
			navigation.pop()
			navigation.navigate(EnumScreens.AppChatReportAbuse, { participantId = p, conversationId = conversationId })
		end

		joined.onDismiss()
		navigation.navigate(EnumScreens.BlockingModal, {
			navProps = {
				userId = p,
				openReportUser = openReportUser,
				disableReportOption = FFlagDisableBlockAndReport,
			},
		})
	end, { navigation, joined.onDismiss })

	local joined2 = Cryo.Dictionary.join(joined, localization, {
		showViewProfileButton = showViewProfileButton,
		showChatButton = showChatButton,
		showTrustedFriendButton = entry and action ~= nil,
		trustedFriendText = actionText,
		isTrustedFriendButtonDisabled = isDisabled,
		openViewProfile = openViewProfile,
		openTrustedFriend = openTrustedFriend,
		openChat = openChat,
		openReportUser = openReportUser,
		openRemoveUserDialog = openRemoveUserDialog,
	})

	if not entry then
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
				openRemoveUserDialog = openRemoveUserDialog,
				removeFromGroupText = localization.removeFromGroupText,
				openReportUser = openReportUser,
				showRemoveUserButton = joined.showRemoveUserButton,
				openBlockingModal = if joined.openBlockingModal then joined.openBlockingModal else callback,
			}),
		})
	end

	return React.createElement(FocusNavigableSurfaceWrapper, {
		customEventHandlers = customEventHandlers,
		isAutoFocusRoot = true,
		isFocusable = true,
		isIsolated = true,
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
	}, { React.createElement(ParticipantDialog, joined2) })
end

ParticipantDialogContainer = connectAnalytics(function(analytics)
	return { analytics = analytics }
end)(ParticipantDialogContainer)

return memo(ParticipantDialogContainer)