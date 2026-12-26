local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Reactions = require(parent.Reactions)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Constants = require(AppChat.Stores.GetEmojiSetsStore.Constants)
local GetEmojiSetsStore = require(AppChat.Stores.GetEmojiSetsStore)
local GetMessageReactionPickerStore = require(AppChat.Stores.GetMessageReactionPickerStore)
local GetMessageReactionsViewModelStore = require(AppChat.Stores.GetMessageReactionsViewModelStore)
local sendMessageReaction = require(AppChat.Stores.GetMessageReactionsStore.sendMessageReaction)
local ReactionTelemetryConstants = require(script.Parent.ReactionTelemetryConstants)
local getViewerEmoteId = require(script.Parent.getViewerEmoteId)
local useReactionTelemetry = require(script.Parent.useReactionTelemetry)

local ClickAction = ReactionTelemetryConstants.ClickAction
local Component = ReactionTelemetryConstants.Component
local EventType = ReactionTelemetryConstants.EventType
local ReactionSource = ReactionTelemetryConstants.ReactionSource

local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local function useViewerReactionType(messageId: string)
	local computed = React.useMemo(function()
		local displayReactions = GetMessageReactionsViewModelStore(false).getDisplayReactions(messageId)
		return (Signals.createComputed(function(p)
			for _, v in displayReactions(p) do
				if v.has_user_reacted then
					return GetEmojiSetsStore(p).getReactionType(v.emote_id, p)
				end
			end
			return nil
		end))
	end, { messageId })
	SignalsReact.useSignalState(computed)
	return computed(false)
end

local function useMessageReactionPickerViewModel(data, isOpen: boolean, anchorRef)
	local tokens = Foundation.Hooks.useTokens()
	local messageReactionPickerStore = GetMessageReactionPickerStore(false)
	local conversationId = data.conversationId
	local messageId = data.messageId

	local reactionTelemetry = useReactionTelemetry(conversationId, messageId)

	React.useEffect(function()
		if isOpen then
			reactionTelemetry(EventType.Show, Component.ReactionBar, nil, {
				open_source = data.openSource,
			})
		end
	end, { data, isOpen })

	local onDismiss = React.useCallback(function()
		if messageReactionPickerStore.getOpenPicker(false) == nil then
			return
		end
		reactionTelemetry(EventType.Dismiss, Component.ReactionBar)
		messageReactionPickerStore.closePicker()
	end, { messageReactionPickerStore, reactionTelemetry })

	local viewerReactionType = useViewerReactionType(messageId)
	local selectedReactions = React.useMemo(function()
		if viewerReactionType == nil then
			return nil
		end
		local viewerReactionTypeSet = {}
		viewerReactionTypeSet[viewerReactionType] = true
		return viewerReactionTypeSet
	end, { viewerReactionType })

	local onReactionSelected = React.useCallback(function(p, _: Vector2)
		messageReactionPickerStore.closePicker()

		local emojiSetsStore = GetEmojiSetsStore(false)
		local flag = p == viewerReactionType
		local emoteId = if flag then nil else emojiSetsStore.getEmoteId(p, false)
		if not flag and emoteId == nil then
			return
		end
		local viewerEmoteId = getViewerEmoteId(messageId)
		sendMessageReaction(conversationId, messageId, emoteId)

		local action
		if flag then
			action = ClickAction.RemoveExisting
		elseif viewerEmoteId ~= nil then
			action = ClickAction.ReplaceExisting
		else
			action = ClickAction.AttachNew
		end
		reactionTelemetry(EventType.Click, Component.ReactionEmoji, emoteId or viewerEmoteId, {
			action = action,
		})
		if flag then
			reactionTelemetry(EventType.Remove, Component.ReactionEmoji, viewerEmoteId, {
				reaction_source = ReactionSource.ReactionBar,
			})
		else
			reactionTelemetry(EventType.Sent, Component.ReactionEmoji, emoteId, {
				reaction_source = ReactionSource.ReactionBar,
				previous_reaction_emoji_id = viewerEmoteId,
			})
		end
	end, { messageReactionPickerStore, conversationId, messageId, viewerReactionType, reactionTelemetry })

	return {
		isOpen = isOpen,
		anchorRef = anchorRef,
		onReactionSelected = onReactionSelected,
		onDismiss = onDismiss,
		reactions = Constants.PICKER_REACTION_ORDER,
		reactionSize = Reactions.Enums.ReactionSize.Medium,
		selectedReactions = selectedReactions,
		side = { position = PopoverSide.Top, offset = tokens.Size.Size_300 },
		align = if data.isIncoming then PopoverAlign.Start else PopoverAlign.End,
	}
end

return useMessageReactionPickerViewModel