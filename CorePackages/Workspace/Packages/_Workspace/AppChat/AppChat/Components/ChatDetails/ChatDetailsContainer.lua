local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Promise = require(parent.Promise)
local getDeepValue = require(AppChat.Utils.getDeepValue)
local UserProfiles = require(parent.UserProfiles)

local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useIsGroupChatEnabled = require(AppChat.Hooks.useIsGroupChatEnabled)
local useState = React.useState
local useStyle = UIBlox.Core.Style.useStyle
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch
local userProfilesCombinedNameAndUsernameByUserIds = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local LuaAppNavigationContext = require(AppChat.LuaAppNavigationContext)
local useNavigation = require(parent.Navigation).useNavigation
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local useChatPlacementContext = ChatPlacementContext.useChatPlacementContext
local isPlacementInExperience = ChatPlacementContext.isPlacementInExperience

local getConversationTitle = require(AppChat.Conversations.getConversationTitle)

local selectChatUserEntryModelList = require(script.Parent.Selectors.selectChatUserEntryModelList)
local ParticipantDialogContainer = require(script.Parent.ParticipantDialog.ParticipantDialogContainer)

local ChatDetailsPage = require(script.Parent.ChatDetailsPage)
local GenericDialogType = require(script.Parent.Dialogs.GenericDialogType)

local AppChatNetworking = require(parent.AppChatNetworking)

local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatDetailsTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDetailsTelemetryLayer)
local ChatDetailsTelemetryEvents = require(AppChat.Components.ChatDetails.ChatDetailsTelemetryEvents)
local ChatConversationTelemetryState = require(AppChat.Contexts.TelemetryState.ChatConversationTelemetryState)
local ChatDetailsTelemetryState = require(AppChat.Contexts.TelemetryState.ChatDetailsTelemetryState)
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local useProfileNames = require(AppChat.Hooks.useProfileNames)
local getCombinedNameFromProfileNames = require(AppChat.Users.getCombinedNameFromProfileNames)
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local v = {
	topBarHeight = 0,
	wideMode = false,
	participants = nil,
	isGroupConversation = nil,
	isGroupOwner = nil,
	conversationId = nil,
	conversation = nil,

	navigateBack = function() end,
	navigateToEditChatMembers = function() end,
	navigateToDialog = function() end,
	navigateToToast = function() end,
	navigateToConversation = function() end,
	navigateToChatLanding = function() end,
}

local function getParticipantProfiles(profileNames, participants)
	local participantProfiles = {}
	for k, participant in participants do
		local combinedName = getCombinedNameFromProfileNames(profileNames, participant)
		if combinedName then
			participantProfiles[k] = { names = { combinedName = combinedName } }
		end
	end
	return participantProfiles
end

local function ChatDetailsContainer(options)
	local joined = Cryo.Dictionary.join(v, options or {})
	local style = useStyle()
	local localization = useLocalization({
		pageHeaderText = GetFFlagIsSquadEnabled() and "Feature.Chat.Label.Details" or "Feature.Chat.Label.ChatDetails",
		generalText = "Feature.Chat.Label.General",
		titleNotSetText = "Feature.Chat.Label.NotSet",
		membersText = "Feature.Chat.Label.Members",
		addFriendsText = "Feature.Chat.Label.AddFriends",
		leaveGroupText = "Feature.Chat.Heading.LeaveGroup",

		chatGroupText = GetFFlagIsSquadEnabled() and "Feature.Chat.Label.GroupName"
			or "Feature.Chat.Label.ChatGroupName",
		onlinePresenceText = "Common.Presence.Label.Online",
		offlinePresenceText = "Common.Presence.Label.Offline",

		tooManyPeopleText = {
			GetFFlagIsSquadEnabled() and "Feature.Chat.Message.AddFriendsPartyLimit"
				or "Feature.Chat.Message.AddFriendsLimit",

			friendNum = 5,
			connectionsNum = 5,
		},
		networkErrorToastText = "Feature.Toast.NetworkingError.SomethingIsWrong",
		conversationTypeHeaderText = "Feature.Chat.Label.ExpandedChatFeatures",
		enabledText = "Feature.Chat.Label.Available",
		disabledText = "Feature.Chat.Label.Unavailable",
		createUnfilteredChatText = "Feature.Chat.Label.CreateUnfilteredChat",
		createUnfilteredChatSubtitleText = "Feature.Chat.Description.CreateUnfilteredChatCell",
	})

	local luaAppNavigation = React.useContext(LuaAppNavigationContext)
	local dispatch = useDispatch()
	local isCreateUnfilteredChatLoading, setIsCreateUnfilteredChatLoading = useState(false)
	local state, setState = useState(nil)
	local anchorRef, setAnchorRef = useState(nil)
	local navigation = useNavigation()
	local shouldShowAddFriends = useIsGroupChatEnabled()
	local isChatEnabled = useIsChatEnabled()
	useEffect(function()
		if not isChatEnabled then
			joined.navigateToChatLanding()
		end
	end, { isChatEnabled, joined.navigateToChatLanding })

	local conversation = useSelector(function(p)
		return getDeepValue(p, `ChatAppReducer.Conversations.{joined.conversationId or ""}`) or Conversation.empty()
	end)
	local metadatas = useSelector(function(p)
		return getDeepValue(p, `ChatAppReducer.ParticipantMetadata.{joined.conversationId or ""}`)
	end)
	local source = conversation and conversation.source

	useEffect(function()
		if source ~= "channels" then
			return
		end
		dispatch(AppChatNetworking.rodux.GetConversationsParticipantsMetadata.API({ joined.conversationId })):catch(function()
			warn("Error in ChatDetailsContainer -> GetConversationsParticipantsMetadata")
		end)
	end, { joined.conversationId, joined.participants, source })

	local userProfilesFetch, profileNames
	if FFlagAppChatUseUserProfileHydration then
		profileNames = useProfileNames(conversation.participants)
	else
		userProfilesFetch = useUserProfilesFetch({
			userIds = conversation.participants,
			query = userProfilesCombinedNameAndUsernameByUserIds,
		})
	end

	local telemetry = useTelemetry(ChatDetailsTelemetryLayer.Context)

	local participants
	local isGroupOwner
	local isGroupConversation
	local conversationTitle
	local shouldHideGroupChatFunctionality
	local isUserPending, isTrustedComms
	if conversation then
		participants = useSelector(function(p)
			return selectChatUserEntryModelList(
				p,
				conversation.participants,
				if FFlagAppChatUseUserProfileHydration then getParticipantProfiles(
					profileNames,
					conversation.participants
				) elseif userProfilesFetch and userProfilesFetch.data then userProfilesFetch.data.userProfiles else nil
			)
		end)

		isGroupConversation = conversation.conversationType == Conversation.Type.MULTI_USER_CONVERSATION
		isGroupOwner = useSelector(function(p)
			return isGroupConversation and conversation.initiator == p.LocalUserId
		end)
		conversationTitle = getConversationTitle(conversation)

		if metadatas then
			for k, participant in participants do
				participants[k] = Cryo.Dictionary.join(participant, { metadata = metadatas[k] })
			end
		end
		isUserPending = useIsUserPending(conversation)
		shouldHideGroupChatFunctionality = isGroupConversation and isUserPending
		if shouldHideGroupChatFunctionality then
			shouldShowAddFriends = false
		end
		isTrustedComms = conversation.moderationType == ConversationChannels.ModerationType.TrustedComms
	end
	local len = participants and #participants or 0
	local text = if isTrustedComms then localization.enabledText else localization.disabledText

	if conversation.isDefaultTitle then
		conversationTitle = localization.titleNotSetText
	end

	local function fn(conversation) -- 1 equivalent call inferred from this helper
		return Promise.new(function(resolve, reject)
			if #conversation.participants > 5 then
				reject()
			else
				resolve()
			end
		end)
	end

	local function onGroupNameEntryCellActivated()
		joined.navigateToDialog(GenericDialogType.EditChatGroupNameDialog, {
			conversationId = joined.conversationId,
		})
	end
	local function onLeaveGroupCellActivated()
		local param = false
		if navigation then
			param = navigation.getParam("isRooted", false)
		end
		joined.navigateToDialog(GenericDialogType.LeaveGroupDialog, {
			conversationId = joined.conversationId,
			isRooted = param,
		})
		telemetry.emit(ChatDetailsTelemetryEvents.ChatDetailsLeaveGroupBtnClicked, {})
	end
	local onConversationTypeIconActivated = useCallback(function()
		if navigation then
			luaAppNavigation.navigateToUnfilteredThreadsLearnMore(navigation.navigate)
		else
			luaAppNavigation.navigateToUnfilteredThreadsLearnMore()
		end
	end, { luaAppNavigation, navigation })
	local onCreateUnfilteredChatCellActivated = useCallback(
		function()
			telemetry.emit(ChatDetailsTelemetryEvents.ChatDetailsCreateUnfilteredChatCellClicked, {})
			setIsCreateUnfilteredChatLoading(true)
			dispatch(AppChatNetworking.rodux.DuplicateConversation.API(joined.conversationId, "trusted_comms"))
				:andThen(function(p)
					local responseBody = p.responseBody

					local id = responseBody
						and responseBody.conversations
						and responseBody.conversations[1]
						and responseBody.conversations[1].id
					if id then
						joined.navigateToConversation(id)
					else
						joined.navigateToToast({
							toastProps = {
								toastContent = { toastTitle = localization.networkErrorToastText },
							},
						})
					end
				end)
				:catch(function()
					joined.navigateToToast({
						toastProps = {
							toastContent = { toastTitle = localization.networkErrorToastText },
						},
					})
				end)
				:finally(function()
					setIsCreateUnfilteredChatLoading(false)
				end)
		end,
		{
			dispatch,
			setIsCreateUnfilteredChatLoading,
			joined.navigateToToast,
			joined.navigateToConversation,
			joined.conversationId,
			len,
			isGroupOwner,
			telemetry,
		}
	)

	local function onDismiss() -- 1 equivalent call inferred from this helper
		setState(nil)
		setAnchorRef(nil)
	end

	local function onParticipantCellActivated(p, p2)
		local text = tostring(p)

		if state == text then
			onDismiss() -- inferred equivalent call
		else
			setState(text)
			setAnchorRef(p2)
		end
	end

	local function fn2(toastTitle)
		joined.navigateToToast({
			toastProps = {
				toastContent = { toastTitle = toastTitle },
			},
		})
	end

	local function fn3(tooManyPeopleText)
		fn(conversation):andThen(function() -- inferred equivalent call
			joined.navigateToEditChatMembers(conversation)
		end, function()
			fn2(tooManyPeopleText)
		end)
		telemetry.emit(ChatDetailsTelemetryEvents.ChatDetailsAddFriendsBtnClicked, {})
	end

	local shouldShowConversationTypeInfo = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)
	local chatPlacement = useChatPlacementContext().chatPlacement
	local placementInExperience = isPlacementInExperience(chatPlacement)

	local moderationType = conversation and conversation.moderationType or Cryo.None
	local userPendingStatus = conversation and conversation.userPendingStatus or Cryo.None
	local mergeState = ChatConversationTelemetryState.useMergeState()
	useEffect(function()
		mergeState({
			conversationId = joined.conversationId,
			moderationType = moderationType,
			userPendingStatus = userPendingStatus,
		})
	end, { joined.conversationId, moderationType, userPendingStatus })
	local mergeState2 = ChatDetailsTelemetryState.useMergeState()
	useEffect(function()
		mergeState2({
			participantsCount = #conversation.participants,
			isGroupOwner = isGroupOwner,
		})
	end, { #conversation.participants, isGroupOwner })

	useEffectOnMount(function()
		telemetry.emit(ChatDetailsTelemetryEvents.ScreenRendered, {
			isGroupConversation = isGroupConversation,
		})
	end)

	local joined2 = Cryo.Dictionary.join({
		navigateBack = joined.navigateBack,
		onGroupNameEntryCellActivated = onGroupNameEntryCellActivated,
		onLeaveGroupCellActivated = onLeaveGroupCellActivated,
		onParticipantCellActivated = onParticipantCellActivated,
		onAddFriendsCellActivated = function()
			return fn3(localization.tooManyPeopleText)
		end,
		onConversationTypeIconActivated = onConversationTypeIconActivated,
		onCreateUnfilteredChatCellActivated = onCreateUnfilteredChatCellActivated,
		conversationTitle = conversationTitle,
		conversation = conversation,
		conversationId = joined.conversationId,
		participants = participants,
		isGroupConversation = isGroupConversation,
		wideMode = joined.wideMode,
		shouldHideGroupChatFunctionality = shouldHideGroupChatFunctionality,
		shouldShowAddFriends = shouldShowAddFriends,
		shouldShowCreateUnfilteredChat = false,
		shouldShowConversationTypeInfo = shouldShowConversationTypeInfo or placementInExperience,

		conversationTypeText = text,
		isCreateUnfilteredChatLoading = isCreateUnfilteredChatLoading,
		topBarHeight = joined.topBarHeight,
		LayoutOrder = 2,

		style = style,
	}, localization)
	joined2.activeParticipantId = state

	return React.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Active = true,
		AutoButtonColor = false,
		Selectable = false,
	}, {
		ChatDetailsPage = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			Content = React.createElement(ChatDetailsPage, joined2),
		}),
		ParticipantDialog = if state ~= nil
			then React.createElement(ParticipantDialogContainer, {
				anchorRef = anchorRef,
				conversationId = joined.conversationId,
				isWideMode = joined.wideMode,
				navigateToDialog = joined.navigateToDialog,
				onDismiss = onDismiss,
				participantId = state,
				showRemoveUserButton = not isUserPending and isGroupConversation and isGroupOwner,
			})
			else nil,
	})
end

return ChatDetailsContainer