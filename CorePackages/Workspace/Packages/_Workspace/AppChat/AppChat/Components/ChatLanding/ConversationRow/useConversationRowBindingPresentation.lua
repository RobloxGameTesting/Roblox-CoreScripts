local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local GetConversationViewModelStore = require(AppChat.Stores.GetConversationViewModelStore)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagAppChatUseActivationOnFocus = require(parent.SharedFlags).FFlagAppChatUseActivationOnFocus
local conversationFocusActivationDelaySeconds = require(AppChat.Flags.conversationFocusActivationDelaySeconds)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagAppChatUseBindingConversationFacePile = require(AppChat.Flags.FFlagAppChatUseBindingConversationFacePile)

local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local useActivationOnFocus = require(parent.FocusNavigationUtils).useActivationOnFocus
local useConversationRowActivation = require(script.Parent.useConversationRowActivation)
local useRelativeTimestampSignalBinding = require(script.Parent.useRelativeTimestampSignalBinding)
local normalizeConversationForTelemetry = require(script.Parent.normalizeConversationForTelemetry)

local function useSubscriptionBadgeVisibility(itemSignal, conversationStore)
	local state, setState = React.useBinding(false)
	local userProfileStore = UserProfiles.Stores.UserProfileStore.get()

	React.useLayoutEffect(function()
		if not FFlagEnableBlackbirdCheck or not FFlagAppChatUseBindingConversationFacePile then
			return
		end

		local lastOtherParticipant
		local namesByUserIds
		local lastValue = false

		return Signals.createEffect(function(p)
			local result = itemSignal(p)
			local conversation = conversationStore.getConversation(result.id, p)
			local presentationSignal = result.presentationSignal(p)
			local otherParticipants = getOtherParticipants(conversation, presentationSignal.localUserId)
			local otherParticipant
			if conversation ~= nil and conversation.type == "one_to_one" and #otherParticipants == 1 then
				otherParticipant = tostring(otherParticipants[1])
			end

			if otherParticipant ~= lastOtherParticipant then
				lastOtherParticipant = otherParticipant
				if otherParticipant ~= nil then
					namesByUserIds = userProfileStore.fetchNamesByUserIds({ otherParticipant })
				else
					namesByUserIds = nil
				end
			end

			local flag = false
			if namesByUserIds ~= nil then
				local success, result2 = pcall(namesByUserIds, p)
				if success and result2.status == "success" and #result2.data > 0 then
					local entry = result2.data[1]
					flag = entry.getHasRobloxSubscription ~= nil and entry.getHasRobloxSubscription(p) == true
				end
			end

			if flag ~= lastValue then
				lastValue = flag
				setState(flag)
			end
		end)
	end, { conversationStore, itemSignal, setState, userProfileStore })

	return state
end

local function useConversationRowBindingPresentation(p)
	local conversationStore = GetConversationStore(false)
	local conversationViewModelStore = GetConversationViewModelStore(false)
	local localization = useLocalization({ pendingSubtitleText = "Feature.Chat.Message.MessageUnavailable" })
	local pendingSubtitleText = localization.pendingSubtitleText

	local result = React.useMemo(
		function()
			local function getConversationId(p2) -- 6 equivalent calls inferred from this helper
				return p.itemSignal(p2).id
			end

			return {
				conversationId = Signals.createComputed(getConversationId),
				presentation = Signals.createComputed(function(p2)
					return p.itemSignal(p2).presentationSignal(p2)
				end),
				hasConversation = Signals.createComputed(function(p)
					return conversationViewModelStore.getTitle(getConversationId(p))(p) ~= nil -- inferred equivalent call
				end),
				shouldShowOSA = Signals.createComputed(function(p)
					return conversationViewModelStore.getShouldShowOSA(getConversationId(p))(p) -- inferred equivalent call
				end),
				shouldShowU13ChatOptIn = Signals.createComputed(function(p)
					return conversationViewModelStore.getShouldShowU13ChatOptIn(getConversationId(p))(p) -- inferred equivalent call
				end),
				conversationType = Signals.createComputed(function(p)
					return conversationViewModelStore.getConversationType(getConversationId(p))(p) -- inferred equivalent call
				end),
				testId = Signals.createComputed(function(p)
					if FFlagDebugAppChatEnableDomLocators then
						return (conversationViewModelStore.getTestId(getConversationId(p))(p)) -- inferred equivalent call
					end
					return nil
				end),
				locatorTitle = Signals.createComputed(function(p)
					if FFlagDebugAppChatEnableDomLocators then
						return (conversationViewModelStore.getLocatorTitle(getConversationId(p))(p)) -- inferred equivalent call
					end
					return nil
				end),
				showSquadButton = Signals.createComputed(function(p2): boolean
					local itemSignal = p.itemSignal(p2)
					local presentationSignal = itemSignal.presentationSignal(p2)
					return presentationSignal.isSquadEnabled == true
						and conversationViewModelStore.getTitle(itemSignal.id)(p2) ~= nil
						and conversationViewModelStore.getHasGroupUp(itemSignal.id)(p2) == true
				end),
			}
		end,
		{
			conversationViewModelStore,
			p.itemSignal,
		}
	)

	local signalState = SignalsReact.useSignalState(result.presentation)
	local hasConversation = SignalsReact.useSignalState(result.hasConversation)
	local shouldShowOSA = SignalsReact.useSignalState(result.shouldShowOSA)
	local shouldShowU13ChatOptIn = SignalsReact.useSignalState(result.shouldShowU13ChatOptIn)
	local conversationType = SignalsReact.useSignalState(result.conversationType)
	local testId = SignalsReact.useSignalState(result.testId)
	local locatorTitle = SignalsReact.useSignalState(result.locatorTitle)
	local showSquadButton = SignalsReact.useSignalState(result.showSquadButton)

	local callback = React.useCallback(function(p, p2)
		return conversationViewModelStore.getTitle(p.id)(p2) or ""
	end, { conversationViewModelStore })
	local callback2 = React.useCallback(function(p, p2)
		local title = conversationViewModelStore.getTitle(p.id)
		local isSubtitlePending = conversationViewModelStore.getIsSubtitlePending(p.id)
		if title(p2) == nil then
			return ""
		end
		if isSubtitlePending(p2) then
			return pendingSubtitleText
		end
		return conversationViewModelStore.getSubtitle(p.id)(p2) or ""
	end, { conversationViewModelStore, pendingSubtitleText })
	local callback3 = React.useCallback(function(p, p2)
		return conversationViewModelStore.getTitle(p.id)(p2) ~= nil
			and conversationViewModelStore.getHasUnreadMessages(p.id)(p2) == true
			and not conversationViewModelStore.getIsSubtitlePending(p.id)(p2)
	end, { conversationViewModelStore })
	local callback4 = React.useCallback(function(p, p2)
		return conversationViewModelStore.getUnixTime(p.id)(p2)
	end, { conversationViewModelStore })
	local callback5 = React.useCallback(function(p)
		return p.id
	end, {})
	local title = SignalsReact.useSignalBinding(function(p2)
		return callback(p.itemSignal(p2), p2)
	end)
	local subtitleText = SignalsReact.useSignalBinding(function(p2)
		return callback2(p.itemSignal(p2), p2)
	end)
	local showUnread = SignalsReact.useSignalBinding(function(p2)
		return callback3(p.itemSignal(p2), p2)
	end)
	local timestampText = useRelativeTimestampSignalBinding(p.itemSignal, callback4)
	local showTimestamp = not showSquadButton
	local showSubscriptionBadge = useSubscriptionBadgeVisibility(p.itemSignal, conversationStore)
	local signalBinding = SignalsReact.useSignalBinding(function(p2)
		return callback5(p.itemSignal(p2))
	end)

	local chatPagePadding = useChatPagePadding()
	local chatPlacementContext = ChatPlacementContext.useChatPlacementContext()
	local hasThemeBackground = useThemeBackground() ~= nil
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local getCurrentOptions = React.useCallback(function()
		local itemSignal = p.itemSignal(false)
		local id = itemSignal.id
		local presentationSignal = itemSignal.presentationSignal(false)
		return {
			conversationId = id,
			hasConversation = conversationViewModelStore.getTitle(id)(false) ~= nil,
			shouldShowOSA = conversationViewModelStore.getShouldShowOSA(id)(false),
			shouldShowU13ChatOptIn = conversationViewModelStore.getShouldShowU13ChatOptIn(id)(false),
			conversationType = conversationViewModelStore.getConversationType(id)(false),
			onActivated = presentationSignal.onActivated,
			onSquadJoinButtonActivated = presentationSignal.onSquadJoinButtonActivated,
			fireClickEvent = presentationSignal.fireClickEvent,
		}
	end, { conversationViewModelStore, p.itemSignal })

	local conversationRowActivation = useConversationRowActivation({
		conversationId = result.conversationId(false),
		hasConversation = hasConversation,
		shouldShowOSA = shouldShowOSA,
		shouldShowU13ChatOptIn = shouldShowU13ChatOptIn,
		conversationType = conversationType,
		onActivated = signalState.onActivated,
		onSquadJoinButtonActivated = signalState.onSquadJoinButtonActivated,
		fireClickEvent = signalState.fireClickEvent,
		telemetry = telemetry,
		getCurrentOptions = getCurrentOptions,
	})

	local ref = React.useRef(nil)
	local onActivated = conversationRowActivation.onActivated
	local isWideMode = signalState.isWideMode == true
	if FFlagAppChatUseActivationOnFocus then
		local callback6 = React.useCallback(function()
			return p.itemSignal(false).id
		end, { p.itemSignal })
		useActivationOnFocus(
			isWideMode,
			ref,
			onActivated,
			nil,
			callback6,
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
					onActivated()
				end
			end)
			return function()
				result:unsubscribe()
			end
		end, { onActivated, isWideMode, focusNavigation, ref })
	end

	local ref2 = React.useRef(nil)
	React.useEffect(function()
		return Signals.createEffect(function(p2)
			local itemSignal = p.itemSignal(p2)
			local presentationSignal = itemSignal.presentationSignal(p2)
			local fireImpressionEvent = presentationSignal.fireImpressionEvent
			if fireImpressionEvent == nil or ref2.current == itemSignal.id then
				return
			end

			local conversation = conversationStore.getConversation(itemSignal.id, p2)
			if conversation == nil then
				return
			end

			ref2.current = itemSignal.id
			fireImpressionEvent(normalizeConversationForTelemetry(conversation))
		end)
	end, { conversationStore, p.itemSignal })

	return {
		hasConversation = hasConversation,
		title = title,
		testId = testId,
		locatorTitle = locatorTitle,
		entryHeight = signalState.entryHeight or 64,
		pagePaddingLeft = chatPagePadding.left,
		pagePaddingRight = chatPagePadding.right,
		timestampText = timestampText,
		subtitleText = subtitleText,
		showSubscriptionBadge = showSubscriptionBadge,
		showSquadButton = showSquadButton,
		showTimestamp = showTimestamp,
		showUnread = showUnread,
		squadLocation = chatPlacementContext.chatPlacement,
		rowRef = ref,
		onRowActivated = onActivated,
		onSquadActivated = conversationRowActivation.onSquadActivated,
		showBackground = if signalState.showBackground ~= nil
			then signalState.showBackground
			else not ChatPlacementContext.isPlacementInExperience(chatPlacementContext.chatPlacement) and not hasThemeBackground,
		debugCellValue = if signalState.isDebugEnabled then signalBinding else nil,
	}
end

return useConversationRowBindingPresentation