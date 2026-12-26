local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local Promise = require(parent.Promise)
local result = require(AppChat.Logger):new(script.Name)

local GetMessageReactionsStore = require(AppChat.Stores.GetMessageReactionsStore)
local applyPendingReaction = require(AppChat.Stores.GetMessageReactionsViewModelStore.applyPendingReaction)
local queueMessageReactionsFetch = require(script.Parent.queueMessageReactionsFetch)

local states = {}

local function getStoredEmoteId(p: string) -- 1 equivalent call inferred from this helper
	local messageReactions = GetMessageReactionsStore(false).getMessageReactions(p, false)
	if messageReactions == nil then
		return nil
	end
	for _, reaction in messageReactions.reactions do
		if reaction.has_user_reacted then
			return reaction.emote_id
		end
	end
	return nil
end

local function sendRequest(conversationId: string, key: string, sentEmoteId: string?)
	local storedEmoteId = getStoredEmoteId(key) -- inferred equivalent call
	if sentEmoteId ~= nil then
		return AppChatNetworking.http.SetMessagesReactions(nil, conversationId, key, sentEmoteId, storedEmoteId)
	end
	return AppChatNetworking.http.RemoveMessagesReactions(nil, conversationId, key, storedEmoteId)
end

local function clearPendingAfterRefetch(key: string, state) -- 1 equivalent call inferred from this helper
	queueMessageReactionsFetch(state.conversationId, key):finally(function()
		if states[key] ~= state then
			return
		end
		states[key] = nil

		GetMessageReactionsStore(false).setPendingReaction(key, nil)
	end)
end

local fn

local function onRequestFinished(key: string, state, flag: boolean) -- 1 equivalent call inferred from this helper
	state.isSending = false

	local messageReactionsStore = GetMessageReactionsStore(false)
	local messageReactions = messageReactionsStore.getMessageReactions(key, false)
	local pending = if messageReactions then messageReactions.pending else nil
	if messageReactions == nil or pending == nil then
		states[key] = nil
		return
	end

	if flag then
		local currentUserId = tonumber(LocalUserIdStore.getCurrentUserId(false))
		local v = { reactions = messageReactions.reactions, pending = { emoteId = state.sentEmoteId } }
		messageReactionsStore.setConfirmedReactions(key, applyPendingReaction(v, currentUserId))
	end

	if pending.emoteId ~= state.sentEmoteId then
		fn(key, state, pending.emoteId)
	elseif flag then
		clearPendingAfterRefetch(key, state) -- inferred equivalent call
	else
		states[key] = nil
		messageReactionsStore.setPendingReaction(key, nil)
		queueMessageReactionsFetch(state.conversationId, key)
	end
end

fn = function(key: string, state, sentEmoteId: string?)
	state.isSending = true
	state.sentEmoteId = sentEmoteId
	Promise.try(function()
		return sendRequest(state.conversationId, key, sentEmoteId)
	end):andThen(function()
		onRequestFinished(key, state, true)
	end, function(err)
		result:warning(
			"Failed to update reaction for conversationId: {}, messageId: {}, emoteId: {}, error: {}",
			state.conversationId,
			key,
			sentEmoteId,
			tostring(err)
		)
		onRequestFinished(key, state) -- inferred equivalent call
	end)
end

local function sendMessageReaction(conversationId: string, key: string, emoteId: string?)
	GetMessageReactionsStore(false).setPendingReaction(key, { emoteId = emoteId })

	local state = states[key]
	if state and state.isSending then
		return
	end

	local state2 = {
		conversationId = conversationId,
		isSending = false,
		sentEmoteId = nil,
	}
	states[key] = state2
	fn(key, state2, emoteId)
end

return sendMessageReaction