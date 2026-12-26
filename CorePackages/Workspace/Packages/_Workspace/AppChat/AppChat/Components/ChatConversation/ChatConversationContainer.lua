local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local HttpService = game:GetService("HttpService")
local IXPService = game:GetService("IXPService")

local Logger = require(script.Parent.Logger)
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local RoactNavigation = require(parent.RoactNavigation)
local UniversalAppPolicy = require(parent.UniversalAppPolicy).UniversalAppPolicy
local ChatConversation = require(script.Parent.ChatConversation)
local PendingStateConversationPage = require(script.Parent.PendingState.PendingStateConversationPage)

local RoactChatAnalytics = require(AppChat.LegacyAnalytics.RoactChatAnalytics)
local useAnalytics = require(AppChat.LegacyAnalytics.useAnalytics)

local selectMessagesPure = require(AppChat.Components.ChatConversation.Messages.Selectors.selectMessagesPure)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local Conversation = require(AppChat.Models.Conversation)
local GenericDialogType = require(AppChat.Components.ChatDetails.Dialogs.GenericDialogType)

local AppChatNetworking = require(parent.AppChatNetworking)
local mapDispatchToProps = require(script.Parent.mapDispatchToProps)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useEffect = React.useEffect
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useMapDispatch = require(AppChat.Hooks.useMapDispatch)
local useGetUsers = require(AppChat.Hooks.useGetUsers)
local useGetUsersTyping = require(AppChat.Hooks.useGetUsersTyping)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local GetReplyingToStore = require(AppChat.Stores.GetReplyingToStore)
local GetConversationMessageViewModelStore = require(AppChat.Stores.GetConversationMessageViewModelStore)
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local UserProfiles = require(parent.UserProfiles)
local DataStatus = require(parent.DataHydration).DataStatus
local useProfileNames = require(AppChat.Hooks.useProfileNames)
local getCombinedNameFromProfileNames = require(AppChat.Users.getCombinedNameFromProfileNames)

local getConversationTitle = require(AppChat.Conversations.getConversationTitle)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local useRecipientIds = require(AppChat.Hooks.useRecipientIds)
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local useChatIsVisible = require(AppChat.Hooks.useChatIsVisible)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useIsExternalNavigationAvailable = require(AppChat.Hooks.useIsExternalNavigationAvailable)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local useIsChatUserMessagesEnabled = require(AppChat.Hooks.useIsChatUserMessagesEnabled)
local RoduxNetworking = require(AppChat.Http.RoduxNetworking)
local useChatTimeoutDetailsFromHydration = require(AppChat.Hooks.useChatTimeoutDetailsFromHydration)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local ChatConversationTelemetryState = require(AppChat.Contexts.TelemetryState.ChatConversationTelemetryState)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatConversationTelemetryEvents = require(script.Parent.ChatConversationTelemetryEvents)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local interventionTreatmentShownSignal = require(parent.InterventionShared).Signals.interventionTreatmentShownSignal
local useSignal = require(parent.RoactUtils).Hooks.useSignal
local constants = require(parent.InterventionShared).Utils.Constants
local getAllRemainingOlderMessages = require(script.Parent.Messages.Thunks.getAllRemainingOlderMessages)
local getOlderMessages = require(script.Parent.Messages.NetworkRequests.getOlderMessages)
local useCallbackWithDynamicConversationId = require(AppChat.Hooks.useCallbackWithDynamicConversationId)
local useShouldShowConversationOverlay = require(AppChat.Hooks.useShouldShowConversationOverlay)
local useKeybind = require(AppChat.App.Hooks.useKeybind)
local EnumScreens = require(AppChat.EnumScreens)
local EnumMessageTypes = require(script.Parent.EnumMessageTypes)
local EnumCustomEntryTypes = require(script.Parent.EnumCustomEntryTypes)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)

local GetFFlagEnableAppChatInExperience = require(parent.SharedFlags).GetFFlagEnableAppChatInExperience
local FFlagTCUpsellModalEnabled_DEV = require(parent.SharedFlags).FFlagTCUpsellModalEnabled_DEV
local FFlagDebugEnableTCDoubleOptIn_DEV = require(parent.SharedFlags).FFlagDebugEnableTCDoubleOptIn_DEV
local FFlagAppChatShowOSAOnPageEntry = require(parent.SharedFlags).FFlagAppChatShowOSAOnPageEntry
local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local FIntAppChatGetAllMessagesDepth = require(AppChat.Flags.FIntAppChatGetAllMessagesDepth)

local FFlagAppChatNavigateBackIfOSAUnacknowledged = require(parent.SharedFlags).FFlagAppChatNavigateBackIfOSAUnacknowledged
local shouldShowOSAForConversation = require(AppChat.Utils.shouldShowOSAForConversation)
local SignalsMigrationConfig = require(AppChat.Flags.SignalsMigrationConfig)
local useMessageItemList = require(AppChat.Hooks.useMessageItemList).useMessageItemList
local shouldShowU13ChatOptInForConversation = require(AppChat.Utils.shouldShowU13ChatOptInForConversation)
local navigateWithOsaGate = require(AppChat.Utils).navigateWithOsaGate
local FFlagAppChatConversationLoadingSkeleton = require(AppChat.Flags.FFlagAppChatConversationLoadingSkeleton)

local isSyntheticSystemMessageId = require(script.Parent.Utils.isSyntheticSystemMessageId)
local seedConversationTopModalFromRequest = require(AppChat.Sdui.seedConversationTopModalFromRequest)

local defineFastFlag = game:DefineFastFlag("AppChatConversationPageSyntheticSystemMessageIxpEnabled", false)

local defineFastString = game:DefineFastString(
	"AppChatConversationPageSyntheticSystemMessageIxpLayer",
	"Party.ConversationPage"
)

local function isOverlayNavigation(p) -- 1 equivalent call inferred from this helper
	return p and p.action and p.action.params and p.action.params.isOverlay or false
end

local v = {
	topBarHeight = 0,
	wideMode = false,
	chatInputPlaceholderKey = "Feature.Chat.Label.ChatInputPlaceholder",
	replyChatInputPlaceholderKey = "Feature.Chat.Label.ReplyChatInputPlaceholder",
	replyToYourselfChatInputPlaceholderKey = "Feature.Chat.Label.ReplyToYourselfChatInputPlaceholder",
	messageDefaultNoticeKey = "Feature.Chat.Message.Default",
	messageModeratedNoticeKey = "Feature.Chat.Message.MessageContentModerated",
	newTextKey = "Feature.Chat.Label.New",
	schedulePartyTextKey = "Feature.Squads.Action.ScheduleParty",
	messageHiddenNoticeKey = "Feature.Chat.Label.MessageNotAvailable",
	networkErrorTextKey = "Feature.Toast.NetworkingError.SomethingIsWrong",
	notImplementedMessageTypeKey = "Feature.Chat.Label.NotImplementedMessageType",
	viewProfileOnAvatarPressed = true,
	unknownUserTextKey = "Feature.Chat.Label.UnknownUser",
	oneUserTyping = { "Feature.Chat.Message.OneUserTyping", DISPLAY_NAME = "" },
	twoUsersTyping = { "Feature.Chat.Message.TwoUsersTyping", DISPLAY_NAME_1 = "", DISPLAY_NAME_2 = "" },
	severalUsersTyping = "Feature.Chat.Message.SeveralUsersTyping",
	pendingStateBodyKey = "Feature.Chat.Message.ChatIsUnfiltered",
	connectUnavailableWithUserKey = "Feature.Chat.RobloxConnectUnavailableWithUser",
	chatUnavailableWithUserKey = "Feature.Chat.Message.ChatUnavailableWithUser",
	getReadingMessagesIsEnabled = function() end,
	updateConversationTitle = function(_) end,
	navigateToScreen = function() end,
	inputBarDisabledKey = "Feature.Chat.Label.ChatDisabled",
	navigateToChatLanding = function() end,
	releaseInputBarFocus = function() end,
	navigateToSquadLobby = function() end,
	navigateToConversationOverlay = function() end,
	getCanAccessParty = true,
}

local function isNameSettled(profileNames, otherParticipant): boolean -- 1 equivalent call inferred from this helper
	return profileNames ~= nil
		and (
			profileNames.status ~= DataStatus.NotReady
			or getCombinedNameFromProfileNames(profileNames, otherParticipant) ~= nil
		)
end

local function getOsaState(conversation, localUserId, userProfilesFetch, profileNames)
	local fetchedOldestMessage = conversation and conversation.fetchedOldestMessage

	local flag = not conversation or conversation.conversationType ~= Conversation.Type.MULTI_USER_CONVERSATION

	local isFriends = conversation
		and flag
		and (
			conversation.source == "friends"
			or conversation.osaAcknowledgementStatus == Conversation.OsaAcknowledgementStatus.Unacknowledged
			or conversation.osaAcknowledgementStatus == Conversation.OsaAcknowledgementStatus.Acknowledged
		)

	local isUnacknowledged = conversation
		and conversation.osaAcknowledgementStatus == Conversation.OsaAcknowledgementStatus.Unacknowledged
	local isFriends2 = conversation and conversation.source == "friends"

	local shouldShowOsaCardOnInitialLoad = isFriends and isUnacknowledged and not isFriends2
	local shouldShowOsaCardNow = isFriends and (fetchedOldestMessage or isFriends2)

	local willShowOsaCard, isOsaCardReady
	if FFlagAppChatConversationLoadingSkeleton then
		willShowOsaCard = shouldShowOsaCardOnInitialLoad or shouldShowOsaCardNow
		local otherParticipant = if willShowOsaCard then getOtherParticipants(conversation, localUserId)[1] else nil
		isOsaCardReady = otherParticipant == nil
			or FFlagAppChatUseUserProfileHydration and isNameSettled(profileNames, otherParticipant) -- inferred equivalent call
			or userProfilesFetch ~= nil and userProfilesFetch.error ~= nil
			or userProfilesFetch ~= nil
				and userProfilesFetch.data ~= nil
				and UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, otherParticipant) ~= nil
	end

	return {
		shouldShowOsaCardInConversation = isFriends,
		fetchedOldestMessage = fetchedOldestMessage,
		shouldShowOsaCardOnInitialLoad = shouldShowOsaCardOnInitialLoad,
		shouldShowOsaCardNow = shouldShowOsaCardNow,
		isFriendsConversation = isFriends2,
		willShowOsaCard = willShowOsaCard,
		isOsaCardReady = isOsaCardReady,
	}
end

function ChatConversationContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local analytics = useAnalytics()
	local callback = React.useCallback(function(p)
		analytics:navigate(RoactChatAnalytics.NavigationEvents.ChatConversationProfile)
		joined.openViewProfile(p)
	end, { joined.openViewProfile, analytics })
	local mapDispatch = useMapDispatch(mapDispatchToProps)
	local conversation = useGetConversationFromId(joined.conversationId)

	local recipientIds = useRecipientIds(conversation)
	local success, result = pcall(function()
		return HttpService:JSONEncode(recipientIds)
	end)

	local recipientIdsSerialized = if success then result else "[]"
	local userProfilesFetch
	local profileNames
	local localUserId = useLocalUserId()
	local chatIsVisible = useChatIsVisible()
	local isChatUserMessagesEnabled = useIsChatUserMessagesEnabled()
	local isChatEnabled = useIsChatEnabled()
	local dispatch = useDispatch()

	if FFlagAppChatPerfTracking and FFlagAppChatMessageTTIMilestones and AppChatPerfTracker.Hooks then
		local eventName = AppChatPerfTracker.getEventName(AppChatPerfTracker.Events.ChatConversationTTI) or ""

		AppChatPerfTracker.Hooks.useTTIRenderAndMountedTracking(eventName)
	end

	useEffect(function()
		if not isChatEnabled then
			joined.navigateToChatLanding()
		end
	end, { isChatEnabled, joined.navigateToChatLanding })

	if FFlagAppChatNavigateBackIfOSAUnacknowledged then
		local param = if joined.navigation and joined.navigation.getParam
			then joined.navigation.getParam("isNavigatedFromGroupOSAJoin", false)
			else false

		if FFlagAppChatShowOSAOnPageEntry then
			useEffect(function()
				if not joined.navigation or not joined.navigation.addListener then
					return
				end
				local listener = joined.navigation.addListener(RoactNavigation.Events.WillFocus, function()
					navigateWithOsaGate({
						conversationId = joined.conversationId,
						dispatch = dispatch,
						onAccepted = function() end,
						onDeclined = function()
							joined.navigateToChatLanding()
						end,
					})
				end)
				return function()
					if listener then
						listener:remove()
					end
				end
			end, { joined.navigation, joined.conversationId, dispatch })
		else
			useEffect(function()
				if not param and shouldShowOSAForConversation(conversation) then
					joined.navigateToChatLanding()
				end
			end, { conversation, joined.navigateToChatLanding, param })
		end
	end

	if FFlagAppChatShowOSAOnPageEntry then
		useEffect(
			function()
				if not conversation then
					return
				end
				local result = shouldShowOSAForConversation(conversation)
				local result2 = shouldShowU13ChatOptInForConversation(conversation)
				if result or result2 then
					navigateWithOsaGate({
						conversationId = joined.conversationId,
						dispatch = dispatch,
						onAccepted = function() end,
						onDeclined = function()
							joined.navigateToChatLanding()
						end,
					})
				end
			end,
			{
				conversation,
				joined.conversationId,
				dispatch,
			}
		)
	end
	useSignal(
		interventionTreatmentShownSignal,
		React.useCallback(function(p)
			if
				p == constants.TreatmentType.PartyChatNudgeDialog
				or p == constants.TreatmentType.PartyChatTimeoutDialog
			then
				joined.releaseInputBarFocus()
			end
		end, { joined.releaseInputBarFocus })
	)

	if FFlagAppChatUseUserProfileHydration then
		profileNames = useProfileNames(getOtherParticipants(conversation, localUserId))
	else
		userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = getOtherParticipants(conversation, localUserId),
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
		})
	end

	local conversationTitle = getConversationTitle(conversation)

	local users = useGetUsers()
	local usersTyping = useGetUsersTyping(joined.conversationId)

	local ref = React.useRef({
		itemList = {},
		previousMessagesState = {},
		previousSendingMessagesState = {},
		previousMessagesResult = {},
	})

	local messageItemList
	if SignalsMigrationConfig.shouldReadMessageListFromSignalsStore then
		messageItemList = useMessageItemList(joined.conversationId, users, localUserId, conversation)
	end
	local result2 = React.useMemo(function()
		if SignalsMigrationConfig.shouldReadMessageListFromSignalsStore then
			return messageItemList
		end

		local active = FFlagAppChatPerfTracking
			and FFlagAppChatMessageTTIMilestones
			and AppChatPerfTracker.isActive(AppChatPerfTracker.Events.ChatConversationTTI, {
				conversationId = joined.conversationId,
			})
		if active then
			local v = { conversationId = joined.conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.DataProcessingStarted.Name,
				v
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.DataProcessingStarted.Name,
				AppChatPerfTracker.Milestone.DataProcessingStarted.Subphase.DataUpdate,
				v
			)
		end

		ref.current = selectMessagesPure({
			conversation = conversation,
			conversationId = joined.conversationId,
			Users = users,
			localUserId = localUserId,
		}, ref.current)

		if active then
			local v = { conversationId = joined.conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.DataProcessingCompleted.Name,
				v
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.ChatConversationTTI,
				AppChatPerfTracker.Milestone.DataProcessingCompleted.Name,
				AppChatPerfTracker.Milestone.DataProcessingCompleted.Subphase.DataUpdate,
				v
			)
		end

		return ref.current.itemList
	end, { conversation, joined.conversationId, users, localUserId, messageItemList })

	local osaState = getOsaState(
		conversation,
		localUserId,
		userProfilesFetch,
		if FFlagAppChatUseUserProfileHydration then profileNames else nil
	)

	local itemList = React.useMemo(function()
		local v = {}

		if osaState.shouldShowOsaCardOnInitialLoad and not osaState.fetchedOldestMessage then
			return v
		end

		local clone = table.clone(result2)

		if osaState.shouldShowOsaCardNow then
			table.insert(clone, {
				messageType = EnumMessageTypes.Custom,
				customEntryType = EnumCustomEntryTypes.OsaContextCardOneToOne,
				stable_key = EnumCustomEntryTypes.OsaContextCardOneToOne,
			})
		end

		return clone
	end, {
		result2,
		conversation,
		osaState.shouldShowOsaCardOnInitialLoad,
		osaState.shouldShowOsaCardInConversation,
		osaState.shouldShowOsaCardNow,
		osaState.fetchedOldestMessage,
	})

	local v2 = false
	if FFlagAppChatConversationLoadingSkeleton then
		local result3 = useSelector(function(p)
			return AppChatNetworking.rodux.GetOlderMessages.getStatus(p, joined.conversationId)
		end)

		local v3, v4

		if osaState.isFriendsConversation then
			v3 = osaState.isOsaCardReady
			v4 = osaState.willShowOsaCard
		elseif osaState.shouldShowOsaCardOnInitialLoad then
			v3 = osaState.fetchedOldestMessage == true and osaState.isOsaCardReady
			v4 = true
		else
			v3 = result3 == RoduxNetworking.Enum.NetworkStatus.Done or osaState.fetchedOldestMessage == true
			v4 = result3 == RoduxNetworking.Enum.NetworkStatus.NotStarted
				or result3 == RoduxNetworking.Enum.NetworkStatus.Fetching
		end

		local ref2 = React.useRef({ conversationId = nil, hasLoadedFirstPage = false })
		if ref2.current.conversationId ~= joined.conversationId then
			ref2.current = { conversationId = joined.conversationId, hasLoadedFirstPage = false }
		end
		ref2.current.hasLoadedFirstPage = ref2.current.hasLoadedFirstPage or v3

		v2 = conversation and not ref2.current.hasLoadedFirstPage and v4
	end

	local combinedName
	if FFlagAppChatUseUserProfileHydration then
		combinedName = getCombinedNameFromProfileNames(profileNames, usersTyping[1] and usersTyping[1].id)
	elseif usersTyping[1] and userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(
			userProfilesFetch.data,
			usersTyping[1].id
		)
	end

	local combinedName2
	if FFlagAppChatUseUserProfileHydration then
		combinedName2 = getCombinedNameFromProfileNames(profileNames, usersTyping[2] and usersTyping[2].id)
	elseif usersTyping[2] and userProfilesFetch.data then
		combinedName2 = UserProfiles.Selectors.getCombinedNameFromId(
			userProfilesFetch.data,
			usersTyping[2].id
		)
	end

	local displayNamesAvailable = true
	if #usersTyping == 1 and not combinedName or #usersTyping == 2 and (not combinedName or not combinedName2) then
		displayNamesAvailable = false
	end

	local isInExperience = GetFFlagEnableAppChatInExperience() and useIsInExperience()

	local replyingToStore = GetReplyingToStore(false)
	local conversationMessageStore = GetConversationMessageViewModelStore(false).conversationMessageStore

	local combinedName3
	local v3
	local replyingToMessageId = useSignalState(replyingToStore.getMessageId)
	if replyingToMessageId then
		local entry = conversationMessageStore.messages(false)[replyingToMessageId]
		local sender_user_id = if entry and entry.sender_user_id then tostring(entry.sender_user_id) else nil
		v3 = sender_user_id == localUserId
		if FFlagAppChatUseUserProfileHydration then
			combinedName3 = if v3 then nil else getCombinedNameFromProfileNames(profileNames, sender_user_id)
		elseif not v3 and sender_user_id and userProfilesFetch.data then
			combinedName3 = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, sender_user_id)
		else
			combinedName3 = nil
		end
	end
	local localization = useLocalization({
		chatInputPlaceholder = joined.chatInputPlaceholderKey,
		replyChatInputPlaceholder = {
			joined.replyChatInputPlaceholderKey,
			DISPLAY_NAME = combinedName3,
		},
		replyToYourselfChatInputPlaceholder = joined.replyToYourselfChatInputPlaceholderKey,
		invalidMessageTypeText = joined.notImplementedMessageTypeKey,
		messageDefaultNoticeText = joined.messageDefaultNoticeKey,
		messageModeratedNoticeText = joined.messageModeratedNoticeKey,
		messageHiddenNoticeText = joined.messageHiddenNoticeKey,
		networkErrorText = joined.networkErrorTextKey,
		newText = joined.newTextKey,
		schedulePartyText = joined.schedulePartyTextKey,
		unknownUserText = joined.unknownUserTextKey,
		oneUserTyping = {
			"Feature.Chat.Message.OneUserTyping",
			DISPLAY_NAME = combinedName,
		},
		twoUsersTyping = {
			"Feature.Chat.Message.TwoUsersTyping",
			DISPLAY_NAME_1 = combinedName,
			DISPLAY_NAME_2 = combinedName2,
		},
		severalUsersTyping = joined.severalUsersTyping,
		bottomModalText = joined.chatUnavailableWithUserKey,
		inputBarDisabledText = joined.inputBarDisabledKey,
	})
	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local mergeState = ChatConversationTelemetryState.useMergeState()
	local clearState = ChatConversationTelemetryState.useClearState()

	local v4 = conversation and conversation.moderationType or Cryo.None
	local userPendingStatus = conversation and conversation.userPendingStatus or Cryo.None
	useEffect(function()
		mergeState({
			conversationId = joined.conversationId,
			moderationType = v4,
			userPendingStatus = userPendingStatus,
		})
	end, { mergeState, joined.conversationId, v4, userPendingStatus })

	local isUserPending = useIsUserPending(conversation or {})
	local source = conversation and conversation.source

	local callbackWithDynamicConversationId, v5 = useCallbackWithDynamicConversationId(
		AppChatNetworking.rodux.GetModalSequence.API,
		joined.conversationId
	)
	useEffect(function()
		if not v5 then
			return
		end
		if isUserPending and source == "channels" then
			dispatch(AppChatNetworking.rodux.GetPendingStateModal.API(joined.conversationId, isInExperience)):catch(
				function(err)
					Logger:warning(`GetPendingStateModal error in ChatConversationContainer {tostring(err)}`)
				end
			)
		end
		if not isUserPending then
			local result = dispatch(callbackWithDynamicConversationId({
				modalSequence = AppChatNetworking.Constants.ModalSequence.ConversationTopModal,
				isInExperience = isInExperience,
			}))

			result = seedConversationTopModalFromRequest(result, joined.conversationId)

			result:catch(function(err)
				Logger:warning(
					`GetModalSequence for ConversationTopModal error in ChatConversationContainer {tostring(err)}`
				)
			end)
		end
	end, { joined.conversationId, v5, isInExperience, isUserPending, source })
	local callbackWithDynamicConversationId2, v6 = useCallbackWithDynamicConversationId(
		AppChatNetworking.rodux.GetModalSequence.API,
		joined.conversationId
	)
	useEffect(function()
		if not isUserPending and v6 then
			dispatch(callbackWithDynamicConversationId2({
				modalSequence = AppChatNetworking.Constants.ModalSequence.ConversationOverlay,
				isInExperience = isInExperience,
			})):catch(function(err)
				Logger:warning(`GetModalSequence error in ChatConversationContainer {tostring(err)}`)
			end)
		end
	end, { v6, joined.conversationId, isUserPending, isInExperience, v4 })

	if FFlagDebugEnableTCDoubleOptIn_DEV then
		useKeybind({ keyCode = Enum.KeyCode.O, modifierKey = Enum.ModifierKey.Ctrl }, function()
			Logger:debug("Ctrl + O pressed, showing new TC double opt in banner")
			dispatch({
				type = "DEBUG_ShowNewTopModal",
				conversationId = joined.conversationId,
				modalVariant = AppChatNetworking.Constants.ConversationTopModal.AddTrustedConnection,
			})
		end, { dispatch, joined.conversationId })

		useKeybind({ keyCode = Enum.KeyCode.P, modifierKey = Enum.ModifierKey.Ctrl }, function()
			Logger:debug("Ctrl + P pressed, showing new TC double opt in request banner")
			dispatch({
				type = "DEBUG_ShowNewTopModal",
				conversationId = joined.conversationId,
				modalVariant = AppChatNetworking.Constants.ConversationTopModal.TrustedConnectionRequest,
			})
		end, { dispatch, joined.conversationId })
	end

	if FFlagTCUpsellModalEnabled_DEV then
		useKeybind({ keyCode = Enum.KeyCode.L, modifierKey = Enum.ModifierKey.Ctrl }, function()
			Logger:debug("Ctrl + L pressed, showing new TC created overlay")
			dispatch({
				type = "DEBUG_ShowNewTCOverlay",
				conversationId = joined.conversationId,
				modalVariant = AppChatNetworking.Constants.ConversationOverlay.TrustedConnectionCreated,
			})
		end, { dispatch, joined.conversationId })
	end
	local callbackWithDynamicConversationId3, v7 = useCallbackWithDynamicConversationId(
		AppChatNetworking.rodux.GetModalSequence.API,
		joined.conversationId
	)
	useEffect(
		function()
			if not v7 then
				return
			end

			dispatch(callbackWithDynamicConversationId3({
				modalSequence = AppChatNetworking.Constants.ModalSequence.ConversationBottomModal,
				isInExperience = isInExperience,
			})):catch(function(err)
				Logger:warning(
					`GetModalSequence for ConversationBottomModal error in ChatConversationContainer {tostring(err)}`
				)
			end)
		end,
		{ joined.conversationId, v7, isInExperience, dispatch, callbackWithDynamicConversationId3 }
	)
	local shouldShowConversationOverlay = useShouldShowConversationOverlay(joined.conversationId)
	useEffect(function()
		if shouldShowConversationOverlay then
			joined.navigateToConversationOverlay()
		end
	end, { shouldShowConversationOverlay, joined.conversationId })

	local chatTimeoutDetailsFromHydration = useChatTimeoutDetailsFromHydration({
		conversationId = joined.conversationId,
		conversationModerationType = v4,
	})
	local signalState = useSignalState(chatTimeoutDetailsFromHydration)
	local isTimedOut = signalState.isTimedOut
	local timeoutEndTimestamp = signalState.timeoutEndTimestamp

	useEffect(function()
		telemetry.emit(ChatConversationTelemetryEvents.ScreenRendered, {
			loadedMessageCount = #result2,
		})
	end, { joined.conversationId })

	if defineFastFlag then
		local entry = result2[1]
		local id = if entry then entry.id else nil
		useEffect(function()
			if isSyntheticSystemMessageId(id) then
				IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
			end
		end, { joined.conversationId, id })
	end

	local onConversationUnmount = React.useCallback(function(conversationExitType: string)
		telemetry.emit(ChatConversationTelemetryEvents.ScreenExit, {
			conversationExitType = conversationExitType,
		})

		clearState()
	end, { telemetry, clearState })

	conversation = conversation or {}

	local shouldShowChatInputBar = false
	local participantPendingStatus = conversation.participantPendingStatus
	if participantPendingStatus ~= ConversationChannels.UserPendingStatus.Pending then
		shouldShowChatInputBar = isChatUserMessagesEnabled
	end
	local shouldShowLegacyBottomModal = not shouldShowChatInputBar and isChatUserMessagesEnabled

	local isExternalNavigationAvailable = useIsExternalNavigationAvailable({ EnumScreens.ViewUserProfile })

	local flag = conversation.conversationType == Conversation.Type.MULTI_USER_CONVERSATION
	local result3 = useSelector(function(p)
		return flag and conversation.initiator == p.LocalUserId
	end)

	local function openViewProfile(participantId)
		if isExternalNavigationAvailable[EnumScreens.ViewUserProfile] then
			callback(participantId)
		else
			joined.navigateToScreen(GenericDialogType.ParticipantDialog, {
				conversationId = joined.conversationId,
				participantId = participantId,
				showRemoveUserButton = not isUserPending and flag and result3,
			}, true)
		end
	end

	local chatInputPlaceholder
	if replyingToMessageId then
		chatInputPlaceholder =
			if v3 then localization.replyToYourselfChatInputPlaceholder else localization.replyChatInputPlaceholder
	else
		chatInputPlaceholder = localization.chatInputPlaceholder
	end
	useEffect(function()
		joined.updateConversationTitle(conversationTitle)
	end, { conversationTitle, joined.updateConversationTitle })

	local onDisabledInputBarActivated = React.useCallback(function()
		local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)
		local showFeatureRestriction = require(parent.UniversalFeatureRestrictions.showFeatureRestriction)
		local v = {
			onShown = joined.releaseInputBarFocus,
			onAppeal = function() end,
		}
		if FFlagAppChatReactiveFeatureRestrictions then
			local partyChatTimeoutReceivedSignal = require(parent.InterventionShared).Signals.partyChatTimeoutReceivedSignal
			function v.onAcknowledgementSuccess()
				partyChatTimeoutReceivedSignal:fire(nil)
			end
		end
		showFeatureRestriction(AbuseVector.PartyChat, v)
	end, { joined.releaseInputBarFocus })

	local state, setState = React.useState(
		joined.navigation and joined.navigation.isFocused and joined.navigation.isFocused()
	)

	local v8
	local v9
	if FFlagAppChatPerfTracking then
		v8 = state
		if joined.isFocused and not joined.isFocused() then
			v8 = false
		end

		v9 = v8 and not isUserPending
	end
	local callback2
	if FFlagAppChatPerfTracking then
		local ref2 = React.useRef(false)

		React.useEffect(function()
			ref2.current = not shouldShowChatInputBar
		end, { joined.conversationId, shouldShowChatInputBar })

		local callback3 = React.useCallback(function(p: string)
			if
				not AppChatPerfTracker.isActive(AppChatPerfTracker.Events.ChatConversationTTI, {
					conversationId = joined.conversationId,
				})
				or not v9
			then
				return
			end

			if not ref2.current then
				Logger:debug(
					"TTI: Messages ready but waiting for input bar (chatInputBarReady={}, reason={})",
					ref2.current,
					p
				)
				return
			end

			AppChatPerfTracker.finish(AppChatPerfTracker.Events.ChatConversationTTI, {
				conversationId = joined.conversationId,
				numElementsRendered = #result2,
			})
		end, { joined.conversationId, state, isUserPending, #result2 })

		React.useEffect(function()
			callback3("messages_ready")
		end, { callback3, #result2, joined.conversationId })

		callback2 = React.useCallback(function()
			ref2.current = true
			callback3("input_bar_ready")
		end, { callback3 })
	end

	if FFlagAppChatPerfTracking then
		local ref2 = React.useRef(nil)

		React.useEffect(function()
			Logger:debug("Perf: Resetting message perf tracking for conversation {}", joined.conversationId)

			ref2.current = nil

			local v = { conversationId = joined.conversationId }
			if FFlagAppChatMessageTTIMilestones then
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageSendTTI, v)
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageReceiveTTI, v)
			else
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageSendToPendingRender, v)
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageSendResponseToFinalRender, v)
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageSendToFinalRender, v)
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageReceiveToRender, v)
			end
		end, { joined.conversationId })

		React.useEffect(function()
			local entry = result2[1]
			if not entry or not entry.id then
				return
			end

			local v = { conversationId = joined.conversationId }
			local flag = entry.senderTargetId == localUserId

			local isSystem = not entry.isSending and (entry.senderType == "system" or not flag)

			if isSystem then
				if entry.id ~= ref2.current then
					ref2.current = entry.id
					if FFlagAppChatMessageTTIMilestones then
						AppChatPerfTracker.finish(AppChatPerfTracker.Events.MessageReceiveTTI, v)
					else
						AppChatPerfTracker.finish(AppChatPerfTracker.Events.MessageReceiveToRender, v)
					end
				end
			elseif FFlagAppChatMessageTTIMilestones then
				if AppChatPerfTracker.isActive(AppChatPerfTracker.Events.MessageReceiveTTI, v) then
					AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageReceiveTTI, v)
				end
			elseif AppChatPerfTracker.isActive(AppChatPerfTracker.Events.MessageReceiveToRender, v) then
				AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageReceiveToRender, v)
			end

			if not flag then
				return
			end

			if FFlagAppChatMessageTTIMilestones then
				if entry.isSending then
					AppChatPerfTracker.trackMilestone(
						AppChatPerfTracker.Events.MessageSendTTI,
						AppChatPerfTracker.Milestone.FunctionallyReady,
						v
					)
					return
				end
				AppChatPerfTracker.finish(AppChatPerfTracker.Events.MessageSendTTI, v)
			else
				if entry.isSending then
					AppChatPerfTracker.finish(AppChatPerfTracker.Events.MessageSendToPendingRender, v)
					return
				end
				AppChatPerfTracker.finish(AppChatPerfTracker.Events.MessageSendResponseToFinalRender, v)
				AppChatPerfTracker.finish(AppChatPerfTracker.Events.MessageSendToFinalRender, v)
			end
		end, { result2, localUserId, joined.conversationId })
	end

	useEffect(function()
		local listener = joined.navigation
			and joined.navigation.addListener
			and joined.navigation.addListener(RoactNavigation.Events.WillBlur, function(p)
				if FFlagAppChatPerfTracking then
					local overlayNavigation = isOverlayNavigation(p) -- inferred equivalent call
					setState(overlayNavigation)
					if overlayNavigation then
						return
					end

					if AppChatPerfTracker.isActive(AppChatPerfTracker.Events.ChatConversationTTI, {
						conversationId = joined.conversationId,
					}) then
						AppChatPerfTracker.cancel(AppChatPerfTracker.Events.ChatConversationTTI, {
							conversationId = joined.conversationId,
						})
					end
				elseif p and p.action and p.action.params and p.action.params.isOverlay then
					setState(true)
				else
					setState(false)
				end
			end)

		local listener2 = joined.navigation
			and joined.navigation.addListener
			and joined.navigation.addListener(RoactNavigation.Events.WillFocus, function(_)
				setState(true)
			end)

		return function()
			if listener then
				listener.remove()
			end
			if listener2 then
				listener2.remove()
			end
		end
	end, { joined.navigation, joined.conversationId })

	useEffect(function()
		if osaState.shouldShowOsaCardOnInitialLoad then
			dispatch(
				getAllRemainingOlderMessages(getOlderMessages, joined.conversationId, FIntAppChatGetAllMessagesDepth)
			):catch(function()
				joined.navigateToToast({
					toastProps = {
						toastContent = { toastTitle = localization.networkErrorText },
					},
				})
			end)
		end
	end, { osaState.shouldShowOsaCardOnInitialLoad })

	local getCanAccessParty = joined.getCanAccessParty
	if FFlagAppChatPerfTracking then
		if not v8 then
			return nil
		elseif isUserPending then
			return React.createElement(PendingStateConversationPage, {
				conversationId = joined.conversationId,
				topBarHeight = joined.topBarHeight,
				networkErrorText = localization.networkErrorText,
				navigateToToast = joined.navigateToToast,
				wideMode = joined.wideMode,
				onConversationUnmount = onConversationUnmount,
				navigateBack = joined.navigateBack,
			})
		end
		return React.createElement(
			ChatConversation,
			Cryo.Dictionary.join(joined, mapDispatch, localization, {
				moreMenuEnabled = getCanAccessParty,
				conversation = conversation,
				conversationTitle = conversationTitle,
				itemList = itemList,
				localUserId = localUserId,
				openGameDetailsPage = joined.openGameDetailsPage,
				openViewProfile = openViewProfile,
				readingMessagesIsEnabled = joined.getReadingMessagesIsEnabled(),
				Users = users,
				usersTyping = usersTyping,
				displayNamesAvailable = displayNamesAvailable,
				onConversationUnmount = onConversationUnmount,
				recipientIdsSerialized = recipientIdsSerialized,
				chatIsVisible = chatIsVisible,
				chatInputPlaceholder = chatInputPlaceholder,
				replyingToMessageId = replyingToMessageId,
				shouldShowChatInputBar = shouldShowChatInputBar,
				shouldShowLegacyBottomModal = shouldShowLegacyBottomModal,
				shouldDisableChatInputBar = isTimedOut,
				onChatInputBarReady = if FFlagAppChatPerfTracking then callback2 else nil,
				inputBarDisabledEndTimestampDisplay = timeoutEndTimestamp,
				onDisabledInputBarActivated = onDisabledInputBarActivated,
				scrollToTopOnInitialOsaLoad = osaState.shouldShowOsaCardOnInitialLoad and osaState.fetchedOldestMessage,
				openMessageListAtStart = osaState.shouldShowOsaCardOnInitialLoad,
				navigateToSquadLobby = if getCanAccessParty then joined.navigateToSquadLobby else nil,
				shouldHideMoreMenuButton = if getCanAccessParty then not shouldShowChatInputBar else nil,
				isInitialMessageLoading = if FFlagAppChatConversationLoadingSkeleton then v2 else nil,
			})
		)
	end

	if not state then
		return nil
	elseif joined.isFocused and not joined.isFocused() then
		return nil
	elseif isUserPending then
		return React.createElement(PendingStateConversationPage, {
			conversationId = joined.conversationId,
			topBarHeight = joined.topBarHeight,
			networkErrorText = localization.networkErrorText,
			navigateToToast = joined.navigateToToast,
			wideMode = joined.wideMode,
			onConversationUnmount = onConversationUnmount,
			navigateBack = joined.navigateBack,
			style = joined.style,
		})
	end
	return React.createElement(
		ChatConversation,
		Cryo.Dictionary.join(joined, mapDispatch, localization, {
			moreMenuEnabled = getCanAccessParty,
			conversation = conversation,
			conversationTitle = conversationTitle,
			itemList = itemList,
			localUserId = localUserId,
			openGameDetailsPage = joined.openGameDetailsPage,
			openViewProfile = openViewProfile,
			readingMessagesIsEnabled = joined.getReadingMessagesIsEnabled(),
			Users = users,
			usersTyping = usersTyping,
			displayNamesAvailable = displayNamesAvailable,
			onConversationUnmount = onConversationUnmount,
			recipientIdsSerialized = recipientIdsSerialized,
			chatIsVisible = chatIsVisible,
			chatInputPlaceholder = chatInputPlaceholder,
			replyingToMessageId = replyingToMessageId,
			shouldShowChatInputBar = shouldShowChatInputBar,
			shouldShowLegacyBottomModal = shouldShowLegacyBottomModal,
			shouldDisableChatInputBar = isTimedOut,
			onChatInputBarReady = if FFlagAppChatPerfTracking then callback2 else nil,
			inputBarDisabledEndTimestampDisplay = timeoutEndTimestamp,
			onDisabledInputBarActivated = onDisabledInputBarActivated,
			scrollToTopOnInitialOsaLoad = osaState.shouldShowOsaCardOnInitialLoad and osaState.fetchedOldestMessage,
			openMessageListAtStart = osaState.shouldShowOsaCardOnInitialLoad,
			navigateToSquadLobby = if getCanAccessParty then joined.navigateToSquadLobby else nil,
			shouldHideMoreMenuButton = if getCanAccessParty then not shouldShowChatInputBar else nil,
			isInitialMessageLoading = if FFlagAppChatConversationLoadingSkeleton then v2 else nil,
		})
	)
end

return UniversalAppPolicy.connect(function(p)
	return {
		viewProfileOnAvatarPressed = p.getChatTapConversationThumbnail(),
		getCanAccessParty = p.getCanAccessParty(),
	}
end)(ChatConversationContainer)