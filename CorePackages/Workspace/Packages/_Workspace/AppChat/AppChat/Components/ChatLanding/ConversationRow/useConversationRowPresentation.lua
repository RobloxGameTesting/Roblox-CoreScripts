local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local useRelativeTimestampBinding = require(AppChat.Hooks.useRelativeTimestampBinding)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local GetConversationViewModelStore = require(AppChat.Stores.GetConversationViewModelStore)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagAppChatUseActivationOnFocus = require(parent.SharedFlags).FFlagAppChatUseActivationOnFocus
local conversationFocusActivationDelaySeconds = require(AppChat.Flags.conversationFocusActivationDelaySeconds)
local useIsRobloxSubscriber = require(parent.UserProfiles).Hooks.useIsRobloxSubscriber

local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)
local useActivationOnFocus = require(parent.FocusNavigationUtils).useActivationOnFocus
local useConversationRowActivation = require(script.Parent.useConversationRowActivation)
local normalizeConversationForTelemetry = require(script.Parent.normalizeConversationForTelemetry)

local function isShowingSquadButton(hasConversation: boolean, signalState: boolean, isSquadEnabled: boolean?): boolean -- 1 equivalent call inferred from this helper
	return isSquadEnabled == true and hasConversation and signalState
end

local function useConversationRowPresentation(data)
	local conversationStore = GetConversationStore(false)
	local conversationViewModelStore = GetConversationViewModelStore(false)
	local result = React.useMemo(function()
		return {
			title = conversationViewModelStore.getTitle(data.conversationId),
			subtitle = conversationViewModelStore.getSubtitle(data.conversationId),
			isSubtitlePending = conversationViewModelStore.getIsSubtitlePending(data.conversationId),
			hasUnreadMessages = conversationViewModelStore.getHasUnreadMessages(data.conversationId),
			hasGroupUp = conversationViewModelStore.getHasGroupUp(data.conversationId),
			shouldShowOSA = conversationViewModelStore.getShouldShowOSA(data.conversationId),
			shouldShowU13ChatOptIn = conversationViewModelStore.getShouldShowU13ChatOptIn(data.conversationId),
			conversationType = conversationViewModelStore.getConversationType(data.conversationId),
			unixTime = conversationViewModelStore.getUnixTime(data.conversationId),
			testId = conversationViewModelStore.getTestId(data.conversationId),
			locatorTitle = conversationViewModelStore.getLocatorTitle(data.conversationId),
		}
	end, { conversationViewModelStore, data.conversationId })
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return conversationStore.getConversation(data.conversationId, p)
		end)
	end, { conversationStore, data.conversationId })
	local signalState = SignalsReact.useSignalState(computed)
	local title = SignalsReact.useSignalState(result.title)
	local signalState2 = SignalsReact.useSignalState(result.subtitle)
	local signalState3 = SignalsReact.useSignalState(result.isSubtitlePending)
	local signalState4 = SignalsReact.useSignalState(result.hasUnreadMessages)
	local signalState5 = SignalsReact.useSignalState(result.hasGroupUp)
	local shouldShowOSA = SignalsReact.useSignalState(result.shouldShowOSA)
	local shouldShowU13ChatOptIn = SignalsReact.useSignalState(result.shouldShowU13ChatOptIn)
	local conversationType = SignalsReact.useSignalState(result.conversationType)
	local signalState6 = SignalsReact.useSignalState(result.unixTime)
	local testId = SignalsReact.useSignalState(result.testId)
	local locatorTitle = SignalsReact.useSignalState(result.locatorTitle)
	local hasConversation = title ~= nil
	local chatPagePadding = useChatPagePadding()
	local chatPlacementContext = ChatPlacementContext.useChatPlacementContext()
	local hasThemeBackground = useThemeBackground() ~= nil
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local timestampText = useRelativeTimestampBinding(signalState6)
	local localization = useLocalization({ pendingSubtitleText = "Feature.Chat.Message.MessageUnavailable" })
	local getOneToOneFriendIdFromConversationId = useGetOneToOneFriendIdFromConversationId(data.conversationId)
	local showSubscriptionBadge = useIsRobloxSubscriber(if FFlagEnableBlackbirdCheck then getOneToOneFriendIdFromConversationId else nil)

	local conversationRowActivation = useConversationRowActivation({
		conversationId = data.conversationId,
		hasConversation = hasConversation,
		shouldShowOSA = shouldShowOSA,
		shouldShowU13ChatOptIn = shouldShowU13ChatOptIn,
		conversationType = conversationType,
		onActivated = data.onActivated,
		onSquadJoinButtonActivated = data.onSquadJoinButtonActivated,
		fireClickEvent = data.fireClickEvent,
		telemetry = telemetry,
	})

	local showingSquadButton = isShowingSquadButton(hasConversation, signalState5, data.isSquadEnabled) -- inferred equivalent call
	local showTimestamp = not showingSquadButton
	local showUnread = hasConversation and signalState4 and not signalState3

	local subtitleText
	if hasConversation and signalState3 then
		subtitleText = localization.pendingSubtitleText
	elseif hasConversation then
		subtitleText = signalState2
	else
		subtitleText = ""
	end

	local ref = React.useRef(nil)
	local onRowActivated = React.useCallback(function()
		conversationRowActivation.onActivated()
	end, { conversationRowActivation.onActivated })

	local isWideMode = data.isWideMode == true

	if FFlagAppChatUseActivationOnFocus then
		local callback = React.useCallback(function()
			return data.conversationId
		end, { data.conversationId })
		useActivationOnFocus(
			isWideMode,
			ref,
			onRowActivated,
			nil,
			callback,
			nil,
			conversationFocusActivationDelaySeconds
		)
	else
		local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
		React.useEffect(function()
			if not isWideMode or not focusNavigation then
				return function() end
			end
			local result = focusNavigation.focusedGuiObject:subscribe(function(current)
				if ref.current and current == ref.current then
					onRowActivated()
				end
			end)
			return function()
				result:unsubscribe()
			end
		end, { onRowActivated, isWideMode, focusNavigation })
	end

	local ref2 = React.useRef(data.fireImpressionEvent)
	local ref3 = React.useRef(nil)
	ref2.current = data.fireImpressionEvent

	React.useEffect(function()
		if ref2.current == nil or not hasConversation then
			return
		end
		if ref3.current == data.conversationId then
			return
		end
		local conversation = conversationStore.getConversation(data.conversationId, false)
		if conversation == nil then
			return
		end
		ref3.current = data.conversationId
		ref2.current(normalizeConversationForTelemetry(conversation))
	end, { data.conversationId, hasConversation, conversationStore })

	return {
		hasConversation = hasConversation,
		conversationId = data.conversationId,
		title = title or "",
		testId = testId,
		locatorTitle = locatorTitle,
		entryHeight = data.entryHeight or 64,
		pagePaddingLeft = chatPagePadding.left,
		pagePaddingRight = chatPagePadding.right,
		timestampText = timestampText,
		subtitleText = subtitleText,
		showSubscriptionBadge = showSubscriptionBadge,
		showSquadButton = showingSquadButton,
		showTimestamp = showTimestamp,
		showUnread = showUnread,
		showBackground = if data.showBackground ~= nil
			then data.showBackground
			else not ChatPlacementContext.isPlacementInExperience(chatPlacementContext.chatPlacement) and not hasThemeBackground,
		squadLocation = chatPlacementContext.chatPlacement,
		participants = if signalState ~= nil then signalState.participants else nil,
		rowRef = ref,
		onRowActivated = onRowActivated,
		onSquadActivated = conversationRowActivation.onSquadActivated,
	}
end

return useConversationRowPresentation