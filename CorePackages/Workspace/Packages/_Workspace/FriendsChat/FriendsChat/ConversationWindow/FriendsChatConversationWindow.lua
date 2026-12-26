local Players = game:GetService("Players")

local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local AppChatNetworking = require(parent.AppChatNetworking)
local ChatUIPrimitives = require(parent.ChatUIPrimitives)
local SharedFlags = require(parent.SharedFlags)

local ConversationChannels = require(parent.AppChat.ConversationChannels)
local GetConversationMessageListStore = require(parent.AppChat.GetConversationMessageListStore)
local GetConversationStore = require(parent.AppChat.GetConversationStore)

local FFlagDebugFriendsChat = require(script.Parent.Parent.Flags.FFlagDebugFriendsChat)
local FFlagFriendsChatBubbleMessages = require(script.Parent.Parent.Flags.FFlagFriendsChatBubbleMessages)
local FFlagFriendsChatMessageListHeaderFade = require(script.Parent.Parent.Flags.FFlagFriendsChatMessageListHeaderFade)
local FFlagFriendsChatPaginateOlderMessages = require(script.Parent.Parent.Flags.FFlagFriendsChatPaginateOlderMessages)
local FIntFriendsChatBubbleMaxMessages = require(script.Parent.Parent.Flags.FIntFriendsChatBubbleMaxMessages)
local FFlagFriendsChatConversationListFocusNav = SharedFlags.FFlagFriendsChatConversationListFocusNav
local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV
local FStringDebugFriendsChatConversationId = require(script.Parent.Parent.Flags.FStringDebugFriendsChatConversationId)

local useInterpolatedClientSettings = require(parent.ExpChatIntegration.useInterpolatedClientSettings)
local useChatWindowSettings = require(parent.ExpChatIntegration.useChatWindowSettings)
local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)
local FriendsChatConversationHeaderBar = require(script.Parent.Parent.HeaderBar.FriendsChatConversationHeaderBar)
local FriendsChatBubbleMessageListContainer = require(script.Parent.FriendsChatBubbleMessageListContainer)
local FriendsChatChatWindowSlot = require(script.Parent.FriendsChatChatWindowSlot)
local FriendsChatInputBarHost = require(script.Parent.FriendsChatInputBarHost)
local useFocusInputBarOnWindowEnter = require(script.Parent.useFocusInputBarOnWindowEnter)
local FriendsChatOsaAcknowledgement = require(script.Parent.FriendsChatOsaAcknowledgement)
local useConversationHeaderFadeLayout = require(script.Parent.useConversationHeaderFadeLayout)
local useConversationHeaderProps = require(script.Parent.useConversationHeaderProps)
local useConversationModerationType = require(script.Parent.useConversationModerationType)
local useFetchAllOlderMessages = require(script.Parent.useFetchAllOlderMessages)
local useFetchNewestMessagePage = require(script.Parent.useFetchNewestMessagePage)
local resolveFade = require(script.Parent.Parent.Utils.resolveFade)
local LayoutConstants = require(FriendsChat.LayoutConstants)

local useFriendsChatConversationTelemetry = require(script.Parent.Parent.Telemetry.ChatConversation.useFriendsChatConversationTelemetry)

local function FriendsChatConversationWindow(props)
	local chatWindowSettings = useChatWindowSettings()
	local result = React.useMemo(function()
		return {
			BackgroundColor3 = chatWindowSettings.ChatWindowBackgroundColor3,
			BackgroundTransparency = chatWindowSettings.ChatWindowBackgroundTransparency,
		}
	end, { chatWindowSettings })
	local propsChatWindowSettings = props.chatWindowSettings or result
	local interpolatedClientSettings = useInterpolatedClientSettings(propsChatWindowSettings)

	local conversationId = props.conversationId or ""
	if conversationId == "" and FFlagDebugFriendsChat then
		conversationId = FStringDebugFriendsChatConversationId
	end
	local hasConversationId = conversationId ~= ""

	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then localPlayer.UserId else 0

	local friendPlaceholder = ExpChatConversationListAdapter.isFriendPlaceholder(conversationId)
	local isRealConversation = hasConversationId and not friendPlaceholder
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local conversation = GetConversationStore(p).getConversation(conversationId, p)
			return if conversation then conversation.osaAcknowledgementStatus else nil
		end)
	end, { conversationId })
	local signalState = SignalsReact.useSignalState(computed)
	local shouldOpenToOsaSystemMessage = false
	if signalState == AppChatNetworking.Constants.OsaAcknowledgementStatusResponse.Unacknowledged then
		shouldOpenToOsaSystemMessage = not FriendsChatOsaAcknowledgement.hasSubmitted(conversationId)
	end
	local conversationHeaderProps = useConversationHeaderProps({
		conversationId = conversationId,
		hasConversationId = hasConversationId,
		localUserId = userId,
	})

	local conversationModerationType = useConversationModerationType({
		conversationId = conversationId,
		hasConversationId = hasConversationId,
	})
	React.useEffect(function()
		if hasConversationId then
			ExpChatConversationListAdapter.markConversationRead(conversationId)
		end
	end, { conversationId, hasConversationId })

	local fetchNewestMessagePage = useFetchNewestMessagePage(
		conversationId,
		isRealConversation,
		FFlagFriendsChatBubbleMessages
	)

	local v = FFlagFriendsChatPaginateOlderMessages
		and FFlagFriendsChatBubbleMessages
		and FIntFriendsChatBubbleMaxMessages == 0
		and isRealConversation
		and shouldOpenToOsaSystemMessage

	local v2 = not FFlagFriendsChatPaginateOlderMessages
		or useFetchAllOlderMessages(conversationId, v and fetchNewestMessagePage)

	local getLoadedMessageCount = React.useCallback(function()
		if not hasConversationId then
			return 0
		end
		return #GetConversationMessageListStore(false).getOrderedIds(conversationId, false)
	end, { conversationId, hasConversationId })

	local friendsChatConversationTelemetry = useFriendsChatConversationTelemetry({
		conversationId = conversationId,
		getLoadedMessageCount = getLoadedMessageCount,
	})

	local parentLayoutOrder = props.parentLayoutOrder or 1

	local onOpenDetails = props.onOpenDetails
	local fireInfoButtonClicked = friendsChatConversationTelemetry.fireInfoButtonClicked
	local callback = React.useCallback(function()
		fireInfoButtonClicked()
		onOpenDetails(conversationId)
	end, { fireInfoButtonClicked, onOpenDetails, conversationId })

	local fadeLayout = useConversationHeaderFadeLayout({
		transparencyValue = props.transparencyValue,
		conversationId = conversationId,
	})

	local ref = React.useRef(nil)
	local backButtonRef = if FFlagFriendsChatConversationListFocusNav then ref else nil
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = if FFlagFriendsChatConversationListFocusNav then ref2 else nil
	local rootRef = if FFlagFriendsChatConversationListFocusNav then ref3 else nil
	useFocusInputBarOnWindowEnter(ref2, ref3)

	local header = React.createElement(FriendsChatConversationHeaderBar, {
		layoutOrder = 1,
		backButtonRef = backButtonRef,
		localUserId = userId,
		participantUserIds = if conversationHeaderProps then conversationHeaderProps.participantUserIds else nil,
		titleText = if conversationHeaderProps then conversationHeaderProps.titleText else nil,
		chatWindowSettings = propsChatWindowSettings,
		suppressBackground = true,

		transparencyValue = props.transparencyValue,
		onHovered = props.onHovered,
		onUnhovered = props.onUnhovered,
		onBack = props.onBack,
		conversationId = if FFlagFriendsCallingClientGate_DEV and hasConversationId then conversationId else nil,
		onActivated = if props.onOpenDetails and isRealConversation then callback else nil,
		onAbsoluteSizeChanged = fadeLayout.onHeaderAbsoluteSizeChanged,
		interactable = fadeLayout.headerInteractable,
		zIndex = 2,
	})

	local windowSlot
	if FFlagFriendsChatBubbleMessages then
		windowSlot = React.createElement(FriendsChatBubbleMessageListContainer, {
			layoutOrder = 2,
			conversationId = conversationId,
			hasConversationId = hasConversationId,
			isRealConversation = isRealConversation,
			hasLoadedNewestPage = fetchNewestMessagePage and v2,
			shouldOpenToOsaSystemMessage = shouldOpenToOsaSystemMessage,
			topInset = if FFlagFriendsChatMessageListHeaderFade and ChatUIPrimitives.Flags.FFlagExpChatMessageListScrollParity
				then fadeLayout.headerVisibleHeight
				else fadeLayout.headerHeight,
			chatWindowSettings = propsChatWindowSettings,
			isSpatialUIEnabled = props.isSpatialUIEnabled,
			textTransparency = props.textTransparency,
			onHovered = props.onHovered,
			onUnhovered = props.onUnhovered,
			onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
			onAbsolutePositionChanged = props.onAbsolutePositionChanged,
		})
	else
		windowSlot = React.createElement(FriendsChatChatWindowSlot, {
			layoutOrder = 2,
			conversationId = conversationId,
			hasConversationId = hasConversationId,
			fadeLayout = fadeLayout,
			hostChatWindowSettings = props.chatWindowSettings,
			chatWindowSettings = propsChatWindowSettings,
			transparencyValue = props.transparencyValue,
			textTransparency = props.textTransparency,
			isSpatialUIEnabled = props.isSpatialUIEnabled,
			isChannelBarVisible = props.isChannelBarVisible,
			shouldOpenToOsaSystemMessage = shouldOpenToOsaSystemMessage,
			onHovered = props.onHovered,
			onUnhovered = props.onUnhovered,
			onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
			onAbsolutePositionChanged = props.onAbsolutePositionChanged,
		})
	end

	return React.createElement(React.Fragment, nil, {
		friendsChatHeaderWindow = React.createElement("Frame", {
			Name = "FriendsChatHeaderWindow",
			LayoutOrder = parentLayoutOrder,
			BackgroundColor3 = interpolatedClientSettings.BackgroundColor3
				or chatWindowSettings.ChatWindowBackgroundColor3,
			BackgroundTransparency = resolveFade(
				interpolatedClientSettings.BackgroundTransparency,
				props.transparencyValue
			),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, LayoutConstants.PanelTopSpacerHeight),
			ref = ref4,
		}, {
			layout = React.createElement("UIListLayout", {
				Name = "FriendsChatHeaderWindowLayout",
				FillDirection = Enum.FillDirection.Vertical,
				Padding = fadeLayout.headerLayoutPadding,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			header = header,
			windowSlot = windowSlot,
		}),
		friendsChatInput = React.createElement(FriendsChatInputBarHost, {
			LayoutOrder = parentLayoutOrder + 1,
			conversationId = conversationId,
			conversationModerationType = conversationModerationType,
			onFriendPlaceholderConversationCreated = props.onFriendPlaceholderConversationCreated,
			chatWindowSettings = props.chatWindowSettings,
			transparencyValue = props.transparencyValue,
			isSpatialUIEnabled = props.isSpatialUIEnabled,
			onHovered = props.onHovered,
			onUnhovered = props.onUnhovered,
			backButtonRef = backButtonRef,
			rootRef = rootRef,
		}),
	})
end

return FriendsChatConversationWindow