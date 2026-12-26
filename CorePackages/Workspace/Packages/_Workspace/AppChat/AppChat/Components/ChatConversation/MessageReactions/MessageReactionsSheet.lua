local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local UserInputService = game:GetService("UserInputService")

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local useLocalization = require(parent.Localization).Hooks.useLocalization
local React = require(parent.React)
local ReactionsUserList = require(parent.ReactionsUserList)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local BackHandlerContext = require(AppChat.Contexts.BackHandlerContext)
local Enums = require(AppChat.MessageData.Enums)
local GetConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore)
local GetMessageReactionsSheetStore = require(AppChat.Stores.GetMessageReactionsSheetStore)
local sendMessageReaction = require(AppChat.Stores.GetMessageReactionsStore.sendMessageReaction)
local ReactionTelemetryConstants = require(script.Parent.ReactionTelemetryConstants)
local getViewerEmoteId = require(script.Parent.getViewerEmoteId)
local useReactionTelemetry = require(script.Parent.useReactionTelemetry)
local useSheetUserReactions = require(script.Parent.useSheetUserReactions)

local Component = ReactionTelemetryConstants.Component
local EventType = ReactionTelemetryConstants.EventType
local ReactionSource = ReactionTelemetryConstants.ReactionSource

local function closeSheet()
	GetMessageReactionsSheetStore(false).closeSheet()
end

local function OpenSheet(props)
	local userReactions = useSheetUserReactions(props.messageId)
	local signalState = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)
	local localization = useLocalization({
		title = "Feature.Chat.Label.Reactions",
		removeHint = UserInputService.TouchEnabled
			and not UserInputService.MouseEnabled
			and "Feature.Chat.Label.TapToRemove"
			or "Feature.Chat.Label.SelectToRemove",
	})

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p): boolean
			local message = GetConversationMessageStore(false).getMessage(props.messageId, p)
			return message == nil or message.visibility == Enums.MessageVisibility.Hidden
		end)
	end, { props.messageId })
	local signalState2 = SignalsReact.useSignalState(computed)

	local backHandler = React.useContext(BackHandlerContext)
	React.useLayoutEffect(function()
		return backHandler(closeSheet)
	end, { backHandler })

	local reactionTelemetry = useReactionTelemetry(props.conversationId, props.messageId)

	React.useEffect(function()
		reactionTelemetry(EventType.Show, Component.WhoReactedList)
	end, {})

	local onRemoveReaction = React.useCallback(function()
		local viewerEmoteId = getViewerEmoteId(props.messageId)
		sendMessageReaction(props.conversationId, props.messageId, nil)
		reactionTelemetry(EventType.Remove, Component.ReactionEmoji, viewerEmoteId, {
			reaction_source = ReactionSource.WhoReactedList,
		})
	end, { props.conversationId, props.messageId, reactionTelemetry })

	return React.createElement(ReactionsUserList.ReactionsUserListSheet, {
		title = localization.title,
		userReactions = userReactions,
		localUserId = if signalState2 then nil else signalState,
		tapToRemoveText = localization.removeHint,
		onRemoveReaction = onRemoveReaction,
		onClose = closeSheet,
	})
end

local function MessageReactionsSheet()
	local signalState = SignalsReact.useSignalState(GetMessageReactionsSheetStore(false).getOpenSheet)

	if signalState == nil then
		return nil
	end

	return React.createElement(OpenSheet, {
		key = signalState.messageId,
		conversationId = signalState.conversationId,
		messageId = signalState.messageId,
	})
end

return React.memo(MessageReactionsSheet)