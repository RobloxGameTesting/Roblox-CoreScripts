local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local AppChatNetworking = require(parent.AppChatNetworking)
local SharedFlags = require(parent.SharedFlags)

local buildConversationMessageFromApi = require(AppChat.Stores.Ingestion.buildConversationMessageFromApi)
local ingestBatch = require(AppChat.Stores.Ingestion.ingestBatch)
local IngestOperation = require(AppChat.Stores.Ingestion.IngestOperation)

local Conversations = require(AppChat.Conversations)
local ReceivedMessages = Conversations.Actions.ReceivedMessages
local ReconciledPushHistory = require(AppChat.Conversations.Actions.ReconciledPushHistory)
local SendingMessage = Conversations.Actions.SendingMessage
local SentMessage = Conversations.Actions.SentMessage
local MessageModerated = Conversations.Actions.MessageModerated
local MessageFailedToSend = Conversations.Actions.MessageFailedToSend
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local ReloadedMessagesForConversations = require(AppChat.Conversations.Actions.ReloadedMessagesForConversations)

local Types = require(AppChat.MessageData.Types)
local Enums = require(AppChat.MessageData.Enums)
local MessageStatus = Enums.MessageStatus
local MessageType = Enums.MessageType
local MessageVisibility = Enums.MessageVisibility
local GetFFlagEnableSocialCards = SharedFlags.GetFFlagEnableSocialCards

local GetConversationMessageViewModelStore = require(AppChat.Stores.GetConversationMessageViewModelStore)
local GetMessageReactionsStore = require(AppChat.Stores.GetMessageReactionsStore)
local GetMessageReactionsViewModelStore = require(AppChat.Stores.GetMessageReactionsViewModelStore)
local parseIsoDateUnixMillis = require(AppChat.Utils.parseIsoDateUnixMillis)

local FFlagAppChatIncrementalPaginationProjection = require(AppChat.Flags.FFlagAppChatIncrementalPaginationProjection)
local FFlagAppChatEnableReactions = SharedFlags.FFlagAppChatEnableReactions
local FFlagAppChatRefreshHistoryOnPush = SharedFlags.FFlagAppChatRefreshHistoryOnPush

local function determineStatus(isSending: boolean?, failed: boolean?, moderated: boolean?, visibility: string?) -- 1 equivalent call inferred from this helper
	if isSending then
		return MessageStatus.Pending
	elseif failed then
		return MessageStatus.Failed
	elseif moderated then
		return MessageStatus.Moderated
	elseif visibility == MessageVisibility.Hidden then
		return MessageStatus.Hidden
	end
	return MessageStatus.Default
end

local function extractLegacyTimestamp(sent)
	if sent == nil or typeof(sent) ~= "table" then
		return nil
	end
	if sent.ToIsoDate then
		return sent:ToIsoDate()
	end
	local unixTimestamp
	if sent.GetUnixTimestamp then
		unixTimestamp = sent:GetUnixTimestamp()
	elseif sent.UnixTimestamp then
		unixTimestamp = sent.UnixTimestamp
	end
	if unixTimestamp and unixTimestamp > 0 then
		local success, result = pcall(DateTime.fromUnixTimestamp, unixTimestamp)
		if success and result then
			return result:ToIsoDate()
		end
	end
	return nil
end

local function buildFromLegacy(message, conversationId: string)
	local replies_to
	if message.repliesTo and message.repliesTo.id then
		replies_to = {
			id = message.repliesTo.id,
			content = message.repliesTo.content,
			sender_user_id =
				if message.repliesTo.senderTargetId then tonumber(message.repliesTo.senderTargetId) else nil,
			created_at = extractLegacyTimestamp(message.repliesTo.sent),
			type = if message.repliesTo.messageType == "System" then MessageType.System else MessageType.User,
		}
	end

	return {
		id = message.id or message.messageId,
		type = if message.messageType == "System" then MessageType.System else MessageType.User,
		content = message.content,
		created_at = extractLegacyTimestamp(message.sent),
		sender_user_id = if message.senderTargetId then tonumber(message.senderTargetId) else nil,
		moderation_type = message.moderationType,
		visibility = message.visibility,
		preview_content = message.previewContent,
		content_to_display = message.contentToDisplay or message.content,
		replies_to = replies_to,
		cards = if GetFFlagEnableSocialCards() then message.cards else nil,
		filtered_for_receivers = message.filteredForReceivers,
		is_previewable = message.isPreviewable,

		conversationId = conversationId,
		status = determineStatus(message.isSending, message.failed, message.moderated, message.visibility), -- inferred equivalent call
		stableKey = message.stableKey or message.stable_key or message.id or message.messageId,
	}
end

local function clearConversationStores(data, conversationId: string)
	local orderedIds = data.conversationMessageListStore.getOrderedIds(conversationId)
	for _, orderedId in orderedIds do
		data.conversationMessageStore.removeMessage(orderedId)
	end
	if FFlagAppChatEnableReactions then
		GetMessageReactionsStore(false).evictMessageReactions(orderedIds)
		GetMessageReactionsViewModelStore(false).evictMessages(orderedIds)
	end
	data.conversationMessageViewModelStore.evictConversation(conversationId)
	data.conversationMessageListStore.clearConversation(conversationId)
end

local function handleReceivedMessages(p, _)
	local conversationId = p.conversationId
	local messages = p.messages
	if messages and conversationId then
		local filteredMap = Cryo.List.filterMap(messages, function(message)
			return if message and message.id then buildFromLegacy(message, conversationId) else nil
		end)
		ingestBatch(conversationId, filteredMap, IngestOperation.Prepend)
	end
end

local function messageTimestamp(message) -- 2 equivalent calls inferred from this helper
	return if message then message.createdAtUnixMillis or parseIsoDateUnixMillis(message.created_at) else nil
end

local function handleReconciledPushHistory(data, p)
	local conversationId = data.conversationId
	local list = {}
	local conversationMessageFromApisById = {}
	for _, message in data.messages do
		table.insert(list, message.id)
		conversationMessageFromApisById[message.id] = buildConversationMessageFromApi(message, conversationId)
	end
	if #list == 0 then
		return
	end

	local conversationMessageStore = p.conversationMessageStore
	local conversationMessageListStore = p.conversationMessageListStore
	local newerBoundaryId = data.newerBoundaryId
	if
		newerBoundaryId
		and not conversationMessageFromApisById[newerBoundaryId]
		and conversationMessageListStore.getIndex(conversationId, newerBoundaryId, false)
	then
		table.insert(list, 1, newerBoundaryId)
	end
	conversationMessageListStore.batchMutations(function()
		conversationMessageStore.upsertMessages(conversationMessageFromApisById)
		conversationMessageListStore.reconcileHistory(conversationId, list, function(a: string, b: string): boolean?
			local message = conversationMessageStore.getMessage(a, false)
			if message and message.status == MessageStatus.Pending then
				return true
			end
			local messageTimestamp2 = messageTimestamp(message) -- inferred equivalent call
			local messageTimestamp3 = messageTimestamp(conversationMessageStore.getMessage(b, false)) -- inferred equivalent call
			if messageTimestamp2 and messageTimestamp3 and messageTimestamp2 ~= messageTimestamp3 then
				return messageTimestamp2 > messageTimestamp3
			end
			return nil
		end)
		if FFlagAppChatEnableReactions then
			GetMessageReactionsStore(false).ingestMessageReactions(data.messages)
		end
	end)
end

local function handleSendingMessage(err, _)
	local conversationId = err.conversationId
	local message = err.message
	if message and message.id and conversationId then
		local result = buildFromLegacy(message, conversationId)
		result.status = MessageStatus.Pending
		ingestBatch(conversationId, { result }, IngestOperation.Prepend)
	end
end

local function handleSentMessage(p, p2)
	local conversationId = p.conversationId
	local messageId = p.messageId
	if conversationId and messageId then
		p2.conversationMessageListStore.removeMessage(conversationId, messageId)
		p2.conversationMessageStore.removeMessage(messageId)
	end
end

local function handleMessageModerated(p, p2)
	local messageId = p.messageId
	if messageId then
		p2.conversationMessageStore.updateMessage(messageId, { status = MessageStatus.Moderated })
		if FFlagAppChatIncrementalPaginationProjection and p.conversationId then
			p2.conversationMessageListStore.publishMessageUpdates(p.conversationId, { messageId })
		end
	end
end

local function handleMessageFailedToSend(p, p2)
	local messageId = p.messageId
	if messageId then
		p2.conversationMessageStore.updateMessage(messageId, { status = MessageStatus.Failed })
		if FFlagAppChatIncrementalPaginationProjection and p.conversationId then
			p2.conversationMessageListStore.publishMessageUpdates(p.conversationId, { messageId })
		end
	end
end

local function handleGetOlderMessagesSucceeded(p, p2)
	local conversation_id = p.queryArgs and p.queryArgs.conversation_id
	local responseBody = p.responseBody
	if conversation_id and responseBody and responseBody.messages then
		local filteredMap = Cryo.List.filterMap(responseBody.messages, function(message)
			return if message and message.id then buildConversationMessageFromApi(message, conversation_id) else nil
		end)
		local next_cursor = responseBody.next_cursor
		local result = ingestBatch(
			conversation_id,
			filteredMap,
			IngestOperation.AppendAndAdvanceCursor,
			if next_cursor ~= "" then next_cursor else nil
		)
		if FFlagAppChatRefreshHistoryOnPush then
			p2.conversationMessageListStore.confirmHistoryPage(
				conversation_id,
				p.queryArgs.cursor,
				result,
				responseBody.messages
			)
		end
	end
end

local function handleGetNewerMessagesSucceeded(p, p2)
	local conversation_id = p.queryArgs and p.queryArgs.conversation_id
	local responseBody = p.responseBody
	if conversation_id and responseBody and responseBody.messages then
		local filteredMap = Cryo.List.filterMap(responseBody.messages, function(message)
			return if message and message.id then buildConversationMessageFromApi(message, conversation_id) else nil
		end)
		local result = ingestBatch(conversation_id, filteredMap, IngestOperation.Prepend)
		if FFlagAppChatRefreshHistoryOnPush then
			p2.conversationMessageListStore.confirmHistoryPage(
				conversation_id,
				p.queryArgs.cursor,
				result,
				responseBody.messages
			)
		end
	end
end

local function ingestConversationsFromResponse(responseBody, _)
	if not responseBody or not responseBody.conversations then
		return
	end
	for _, conversation in responseBody.conversations do
		local id = conversation.id
		if id and conversation.messages then
			local filteredMap = Cryo.List.filterMap(conversation.messages, function(message)
				return if message and message.id then buildConversationMessageFromApi(message, id) else nil
			end)
			ingestBatch(id, filteredMap, IngestOperation.Prepend)
		end
	end
end

local function handleGetUserConversationsSucceeded(p, userId)
	ingestConversationsFromResponse(p.responseBody, userId)
end

local function handleGetConversationDetailsSucceeded(p, p2)
	ingestConversationsFromResponse(p.responseBody, p2)
end

local function handleMultiGetConversationDetailsSucceeded(p, p2)
	ingestConversationsFromResponse(p.responseBody, p2)
end

local function handleRemovedConversation(p, data)
	local conversationId = p.conversationId
	if conversationId then
		clearConversationStores(data, conversationId)
	end
end

local function handleReloadedMessagesForConversations(p, data)
	local conversationIds = p.conversationIds
	if conversationIds then
		for _, conversationId in conversationIds do
			clearConversationStores(data, conversationId)
		end
	end
end

local values = {
	[ReceivedMessages.name] = handleReceivedMessages,
	[SendingMessage.name] = handleSendingMessage,
	[SentMessage.name] = handleSentMessage,
	[MessageModerated.name] = handleMessageModerated,
	[MessageFailedToSend.name] = handleMessageFailedToSend,
	[AppChatNetworking.rodux.GetOlderMessages.Succeeded.name] = handleGetOlderMessagesSucceeded,
	[AppChatNetworking.rodux.GetNewerMessages.Succeeded.name] = handleGetNewerMessagesSucceeded,
	[AppChatNetworking.rodux.GetUserConversations.Succeeded.name] = handleGetUserConversationsSucceeded,
	[AppChatNetworking.rodux.GetConversationDetails.Succeeded.name] = handleGetConversationDetailsSucceeded,
	[AppChatNetworking.rodux.MultiGetConversationDetails.Succeeded.name] = handleMultiGetConversationDetailsSucceeded,
	[RemovedConversation.name] = handleRemovedConversation,
	[ReloadedMessagesForConversations.name] = handleReloadedMessagesForConversations,
}

if FFlagAppChatRefreshHistoryOnPush then
	values[ReconciledPushHistory.name] = handleReconciledPushHistory
end

local function SignalsMessageIngestionMiddleware(callback, _)
	return function(p)
		local result = callback(p)

		local value = values[p.type]
		if value then
			local conversationMessageViewModelStore = GetConversationMessageViewModelStore(false)
			value(p, {
				conversationMessageStore = conversationMessageViewModelStore.conversationMessageStore,
				conversationMessageListStore = conversationMessageViewModelStore.conversationMessageListStore,
				conversationMessageViewModelStore = conversationMessageViewModelStore,
			})
		end

		return result
	end
end

return SignalsMessageIngestionMiddleware