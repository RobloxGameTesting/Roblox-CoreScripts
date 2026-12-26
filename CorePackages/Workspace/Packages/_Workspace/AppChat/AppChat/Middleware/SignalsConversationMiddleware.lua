local Players = game:GetService("Players")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)
local SignalsExperimental = require(parent.SignalsExperimental)

local Constants = require(AppChat.Constants)
local Conversations = require(AppChat.Conversations)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local Conversation = require(AppChat.Models.Conversation)
local GetConversationMessageViewModelStore = require(AppChat.Stores.GetConversationMessageViewModelStore)
local GetConversationListStore = require(AppChat.Stores.GetConversationListStore)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local GetConversationSearchDataHydration = require(AppChat.Stores.GetConversationSearchDataHydration)
local searchIntroducedConversationIds = require(AppChat.Stores.searchIntroducedConversationIds)
local NetworkingBlocking = require(AppChat.Http.NetworkingBlocking)
local NetworkingChat = require(AppChat.Http.NetworkingChat)
local getMessageSentUnixSeconds = require(AppChat.Utils.getMessageSentUnixSeconds)
local getUnixTimestampMillis = require(AppChat.Utils.getUnixTimestampMillis)
local getUnixTimestampSeconds = require(AppChat.Utils.getUnixTimestampSeconds)
local Types = require(AppChat.AppChatData.Types)
local findNewestPreviewableMessage = require(AppChat.AppChatData.Conversations.findNewestPreviewableMessage)
local hasPreviewableMessageNewerThan = require(AppChat.AppChatData.Conversations.hasPreviewableMessageNewerThan)
local shouldMarkUnread = require(AppChat.AppChatData.Unread.shouldMarkUnread)

local ChangedParticipants = require(AppChat.Conversations.Actions.ChangedParticipants)
local ConversationModerationTypeChanged = require(AppChat.Conversations.Actions.ConversationModerationTypeChanged)
local FriendConversationCreated = require(AppChat.Conversations.Actions.FriendConversationCreated)
local FriendshipDestroyed = require(AppChat.Actions.FriendshipDestroyed)
local ReceivedChannelsMigrationConflict = require(AppChat.Conversations.Actions.ReceivedChannelsMigrationConflict)
local ReceivedConversation = require(AppChat.Conversations.Actions.ReceivedConversation)
local ReceivedPageConversations = require(AppChat.Conversations.Actions.ReceivedPageConversations)
local ReconciledPushHistory = require(AppChat.Conversations.Actions.ReconciledPushHistory)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local RenamedGroupConversation = require(AppChat.Conversations.Actions.RenamedGroupConversation)
local RequestPageConversations = require(AppChat.Conversations.Actions.RequestPageConversations)
local ReceivedMessages = Conversations.Actions.ReceivedMessages
local SetUserTyping = require(AppChat.Conversations.Actions.SetUserTyping)

local FFlagAppChatConversationLoadRetry = require(AppChat.Flags.FFlagAppChatConversationLoadRetry)
local FFlagAppChatAnyServerSideConversationSearch = require(AppChat.Flags.FFlagAppChatAnyServerSideConversationSearch)
local defineFastFlag = game:DefineFastFlag("AppChatBatchConversationPageUpsert", false)

local FFlagAppChatDerivedConversationLatestActivity = require(AppChat.Flags.FFlagAppChatDerivedConversationLatestActivity)
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local dict = {
	[Constants.OptInVariant.OsaContextCard] = {
		field = "osaAcknowledgementStatus",
		value = ConversationChannels.OsaAcknowledgementStatus.Acknowledged,
	},
	[Constants.OptInVariant.ChatOptInInfoCard] = {
		field = "userOptedIntoChatMessages",
		value = ConversationChannels.UserOptedIntoChatMessagesStatus.OptedIn,
	},
}

local function upsertConversationResponse(p, conversation)
	if conversation == nil or conversation.status == "failed" then
		return
	end
	local conversationChannels = ConversationChannels.fromChannelsApi(conversation)

	if FFlagAppChatAnyServerSideConversationSearch then
		SignalsExperimental.batch(function()
			p.upsertConversation(conversationChannels)
			searchIntroducedConversationIds.remove(conversationChannels.id)
		end)
	else
		p.upsertConversation(conversationChannels)
	end
end

local function upsertConversationResponses(p, responseBody)
	if responseBody == nil or responseBody.conversations == nil then
		return
	end
	if defineFastFlag then
		SignalsExperimental.batch(function()
			for _, conversation in responseBody.conversations do
				upsertConversationResponse(p, conversation)
			end
		end)
	else
		for _, conversation in responseBody.conversations do
			upsertConversationResponse(p, conversation)
		end
	end
end

local function updateConversation(p, id: string?, p2) -- 9 equivalent calls inferred from this helper
	if id == nil then
		return
	end
	local conversation = p.getConversation(id, false)
	if conversation == nil then
		return
	end
	p.upsertConversation(Cryo.Dictionary.join(conversation, p2), false)
end

local function getNewestMessageUnixSeconds(conversation_id: string?)
	if conversation_id == nil then
		return 0
	end

	local conversationMessageViewModelStore = GetConversationMessageViewModelStore(false)

	local orderedId = conversationMessageViewModelStore.conversationMessageListStore.getOrderedIds(
		conversation_id,
		false
	)[1]

	local message = orderedId
		and conversationMessageViewModelStore.conversationMessageStore.getMessage(orderedId, false)
	return message and getMessageSentUnixSeconds(message) or 0
end

local function shouldMarkConversationUnreadFromMessages(conversation_id: string?, messages)
	if messages == nil then
		return false
	end

	return shouldMarkUnread(
		messages,
		getNewestMessageUnixSeconds(conversation_id),
		tostring(Players.LocalPlayer.UserId)
	)
end

local function getPreviewMessageUnixSeconds(conversation) -- 1 equivalent call inferred from this helper
	if conversation.previewMessageId == nil then
		return 0
	end

	local conversationMessageStore = GetConversationMessageViewModelStore(false).conversationMessageStore
	local message = conversationMessageStore.getMessage(conversation.previewMessageId, false)
	return message and getMessageSentUnixSeconds(message) or 0
end

local function updateConversationLastUpdatedFromMessages(p, id: string?, messages, flag: boolean?)
	if id == nil or messages == nil then
		return
	end

	local conversation = p.getConversation(id, false)
	if conversation == nil then
		return
	end

	local newestPreviewableMessage = findNewestPreviewableMessage(messages, getPreviewMessageUnixSeconds(conversation)) -- inferred equivalent call
	local unixTimestampSeconds = getUnixTimestampSeconds(conversation.lastUpdated) or 0

	if newestPreviewableMessage ~= nil then
		local v = { previewMessageId = newestPreviewableMessage.messageId }
		if unixTimestampSeconds < newestPreviewableMessage.sentUnixSeconds then
			v.lastUpdated = newestPreviewableMessage.sentDateTime

			if FFlagAppChatAnyServerSideConversationSearch then
				searchIntroducedConversationIds.remove(id)
			end
		end

		if flag then
			v.hasUnreadMessages = true
		end
		updateConversation(p, id, v) -- inferred equivalent call
	elseif flag then
		updateConversation(p, id, { hasUnreadMessages = true }) -- inferred equivalent call
	end
end

local function updateConversationFromMessages(p, id: string?, messages, flag: boolean?)
	if id == nil or messages == nil then
		return
	end

	local conversation = p.getConversation(id, false)
	if conversation == nil then
		return
	end

	local flag2 = false

	if
		FFlagAppChatAnyServerSideConversationSearch
		and searchIntroducedConversationIds.has(id)
		and hasPreviewableMessageNewerThan(messages, getUnixTimestampMillis(conversation.lastUpdated) or 0)
	then
		searchIntroducedConversationIds.remove(id)
		flag2 = true
	end

	local v = {}
	if flag then
		v.hasUnreadMessages = true
	end

	if flag2 or flag then
		updateConversation(p, id, v) -- inferred equivalent call
	end
end

local function handleCreateConversationSucceeded(p, p2) -- 1 equivalent call inferred from this helper
	local responseBody = p.responseBody
	local conversation = responseBody and responseBody.conversations and responseBody.conversations[1]
	upsertConversationResponse(p2, conversation)

	if FFlagAppChatAnyServerSideConversationSearch then
		GetConversationSearchDataHydration(false).invalidate()
	end
end

local function handleDuplicateConversationSucceeded(a, b)
	handleCreateConversationSucceeded(a, b) -- inferred equivalent call
end

local function isInitialConversationPage(p): boolean -- 2 equivalent calls inferred from this helper
	local queryArgs = if p ~= nil then p.queryArgs else nil
	if type(queryArgs) ~= "table" then
		return true
	end
	if queryArgs.pageNumber ~= nil then
		return queryArgs.pageNumber == 1
	end
	local cursor = queryArgs.cursor
	return cursor == nil or cursor == ""
end

local function applyConversationLoadSuccessStatus(p, listStatus) -- 2 equivalent calls inferred from this helper
	if not FFlagAppChatConversationLoadRetry then
		return
	end
	listStatus.error = Cryo.None
	listStatus.isFetchingNextPage = false
	if isInitialConversationPage(p) then -- inferred equivalent call
		listStatus.hasFetchedInitialPage = true
	end
end

local function applyConversationLoadFailureStatus(p, listStatus) -- 1 equivalent call inferred from this helper
	if not FFlagAppChatConversationLoadRetry then
		return
	end
	listStatus.isFetchingNextPage = false
	if isInitialConversationPage(p) then -- inferred equivalent call
		listStatus.error = p == nil or p.error == nil or p.error
	end
end

local function handleGetUserConversationsSucceeded(p, userId)
	upsertConversationResponses(userId, p.responseBody)
	local next_cursor = p.responseBody and p.responseBody.next_cursor
	local listStatus = { isFetchingConversations = false }
	if next_cursor == nil or next_cursor == "" then
		listStatus.oldestConversationIsFetched = true
	end
	applyConversationLoadSuccessStatus(p, listStatus) -- inferred equivalent call
	userId.setListStatus(listStatus)
end

local function handleGetUserConversationsFailed(p, userId)
	local listStatus = { isFetchingConversations = false }
	applyConversationLoadFailureStatus(p, listStatus) -- inferred equivalent call

	userId.setListStatus(listStatus)
end

local function handleGetConversationDetailsSucceeded(p, p2)
	upsertConversationResponses(p2, p.responseBody)
end

local function handleLegacyGetUserConversationsSucceeded(p, userId)
	local responseBody = p.responseBody
	if responseBody == nil then
		return
	end
	for _, v in ipairs(responseBody) do
		userId.upsertConversation(Conversation.fromWeb(v))
	end
	local listStatus = { isFetchingConversations = false }
	applyConversationLoadSuccessStatus(p, listStatus) -- inferred equivalent call

	userId.setListStatus(listStatus)
	local pageSize = p.queryArgs and p.queryArgs.pageSize
	if pageSize ~= nil and pageSize > #responseBody then
		userId.setListStatus({ oldestConversationIsFetched = true })
	end
end

local function handleReceivedConversation(p, p2)
	p2.upsertConversation(p.conversation)
end

local function handleRemovedConversation(p, p2)
	if p.conversationId then
		p2.removeConversation(p.conversationId)
	end
end

local function handleRenamedGroupConversation(data, p)
	updateConversation(p, data.conversationId, { -- inferred equivalent call
		lastUpdated = data.lastUpdated,
		title = data.title,
		isDefaultTitle = data.isDefaultTitle,
	})
end

local function handleChangedParticipants(data, p)
	updateConversation(p, data.conversationId, { -- inferred equivalent call
		participants = data.participants,
		lastUpdated = data.lastUpdated,
		title = data.title,
	})
end

local function handleMarkConversationSucceeded(p, p2)
	local conversation_ids = p.postBody and p.postBody.conversation_ids
	if conversation_ids == nil then
		return
	end
	for _, conversation_id in conversation_ids do
		updateConversation(p2, conversation_id, { hasUnreadMessages = false }) -- inferred equivalent call
	end
end

local function handleSetUserTyping(data, userId)
	local conversation = data.conversationId and userId.getConversation(data.conversationId, false)
	if conversation == nil then
		return
	end
	local clone = table.clone(conversation.usersTyping or {})
	clone[data.userId] = data.value
	userId.setUsersTyping(data.conversationId, clone)
end

local function handleConversationModerationTypeChanged(p, p2)
	updateConversation(p2, p.conversationId, { moderationType = p.moderationType }) -- inferred equivalent call
end

local function handleRecordModalSequenceResponseSucceeded(p, p2)
	local postBody = p.postBody
	if postBody == nil or postBody.action_type ~= Constants.ModalAction.Accept then
		return
	end
	local entry = dict[postBody.modal_variant]
	if entry == nil then
		return
	end

	updateConversation( -- inferred equivalent call
		p2,
		postBody.conversation_id or ConversationChannels.getFriendConversationId({ postBody.friend_id }),
		{ [entry.field] = entry.value }
	)
end

local function handleFriendConversationCreated(p, p2)
	if p.oldFriendConversationId then
		p2.removeConversation(p.oldFriendConversationId)
	end

	if FFlagAppChatAnyServerSideConversationSearch then
		GetConversationSearchDataHydration(false).invalidate()
	end
end

local function handleFriendshipDestroyed(p, p2)
	local userId
	if p.userId1 ~= "localUserId" then
		userId = p.userId1
	elseif p.userId2 ~= "localUserId" then
		userId = p.userId2
	end

	if userId == nil then
		return
	end
	p2.removeConversation(ConversationChannels.getFriendConversationId({ userId }))
end

local function handleBlockUserByIdSucceeded(p, userId)
	local users = p.namedIds and p.namedIds.users
	if users == nil then
		return
	end
	users = tostring(users)

	for _, conversation in userId.getConversations(false) do
		local participants = conversation.participants or {}
		if conversation.type == ConversationChannels.Type.OneToOne and table.find(participants, users) then
			userId.removeConversation(conversation.id)
		end
	end
	userId.removeConversation(ConversationChannels.getFriendConversationId({ users }))
end

local function handleParticipantMetadataSucceeded(p, p2)
	local responseBody = p.responseBody
	if responseBody == nil or responseBody.conversation_participants_metadata == nil then
		return
	end

	for k, value in responseBody.conversation_participants_metadata do
		local dict = {}
		for k2, value2 in value.participants_metadata do
			dict[k2] = {
				isPending = value2.is_pending,
				isBlocked = value2.is_blocked,
				isInviter = value2.is_inviter,
				isInvited = value2.is_invited,
			}
		end
		p2.setParticipantMetadata(k, dict)
	end
end

local function handleRequestPageConversations(_, p)
	p.setListStatus({ isFetchingConversations = true })
end

local function handleReceivedPageConversations(_, p)
	p.setListStatus({ isFetchingConversations = false })
end

local function handleReceivedMessages(data, p)
	if FFlagAppChatDerivedConversationLatestActivity then
		updateConversationFromMessages(
			p,
			data.conversationId,
			data.messages,
			data.shouldMarkConversationUnread
		)
		return
	end
	updateConversationLastUpdatedFromMessages(
		p,
		data.conversationId,
		data.messages,
		data.shouldMarkConversationUnread
	)
end

local function handleGetNewerMessagesSucceeded(p, p2)
	local conversation_id = p.queryArgs and p.queryArgs.conversation_id
	local responseBody = p.responseBody
	local messages = responseBody and responseBody.messages
	if FFlagAppChatDerivedConversationLatestActivity then
		updateConversationFromMessages(
			p2,
			conversation_id,
			messages,
			shouldMarkConversationUnreadFromMessages(conversation_id, messages)
		)
		return
	end
	updateConversationLastUpdatedFromMessages(
		p2,
		conversation_id,
		messages,
		shouldMarkConversationUnreadFromMessages(conversation_id, messages)
	)
end

local function handleReconciledPushHistory(p, p2)
	local conversation = p2.getConversation(p.conversationId, false)
	if not conversation then
		return
	end
	local getPushHistoryPreviewUpdate = require(AppChat.Utils.getPushHistoryPreviewUpdate)
	local message = conversation.previewMessageId
		and GetConversationMessageViewModelStore(false).conversationMessageStore.getMessage(
			conversation.previewMessageId,
			false
		)
	local pushHistoryPreviewUpdate = getPushHistoryPreviewUpdate(
		p.messages,
		if message then message.created_at else nil,
		conversation.lastUpdated
	)
	if pushHistoryPreviewUpdate then
		updateConversation(p2, p.conversationId, pushHistoryPreviewUpdate) -- inferred equivalent call
	end
end

local function handleReceivedChannelsMigrationConflict(_, p)
	p.clear()
	GetConversationListStore(false).setLatestMessagesFetching(false)
end

local values = {
	[AppChatNetworking.rodux.CreateConversation.Succeeded.name] = handleCreateConversationSucceeded,
	[AppChatNetworking.rodux.DuplicateConversation.Succeeded.name] = handleDuplicateConversationSucceeded,
	[AppChatNetworking.rodux.GetUserConversations.Succeeded.name] = handleGetUserConversationsSucceeded,
	[AppChatNetworking.rodux.GetUserConversations.Failed.name] = handleGetUserConversationsFailed,
	[AppChatNetworking.rodux.GetConversationDetails.Succeeded.name] = handleGetConversationDetailsSucceeded,
	[AppChatNetworking.rodux.MultiGetConversationDetails.Succeeded.name] = handleGetConversationDetailsSucceeded,
	[AppChatNetworking.rodux.MarkConversation.Succeeded.name] = handleMarkConversationSucceeded,
	[AppChatNetworking.rodux.GetConversationsParticipantsMetadata.Succeeded.name] = handleParticipantMetadataSucceeded,
	[AppChatNetworking.rodux.RecordModalSequenceResponse.Succeeded.name] = handleRecordModalSequenceResponseSucceeded,
	[NetworkingChat.GetUserConversations.Succeeded.name] = handleLegacyGetUserConversationsSucceeded,
	[NetworkingChat.GetUserConversations.Failed.name] = handleGetUserConversationsFailed,
	[NetworkingBlocking.BlockUserById.Succeeded.name] = handleBlockUserByIdSucceeded,
	[ReceivedConversation.name] = handleReceivedConversation,
	[ReceivedMessages.name] = handleReceivedMessages,
	[RemovedConversation.name] = handleRemovedConversation,
	[RenamedGroupConversation.name] = handleRenamedGroupConversation,
	[ChangedParticipants.name] = handleChangedParticipants,
	[SetUserTyping.name] = handleSetUserTyping,
	[ConversationModerationTypeChanged.name] = handleConversationModerationTypeChanged,
	[FriendConversationCreated.name] = handleFriendConversationCreated,
	[FriendshipDestroyed.name] = handleFriendshipDestroyed,
	[RequestPageConversations.name] = handleRequestPageConversations,
	[ReceivedPageConversations.name] = handleReceivedPageConversations,
	[AppChatNetworking.rodux.GetNewerMessages.Succeeded.name] = handleGetNewerMessagesSucceeded,
	[ReceivedChannelsMigrationConflict.name] = handleReceivedChannelsMigrationConflict,
}

if FFlagAppChatRefreshHistoryOnPush and not FFlagAppChatDerivedConversationLatestActivity then
	values[ReconciledPushHistory.name] = handleReconciledPushHistory
end

local function SignalsConversationMiddleware(callback, _)
	return function(p)
		local result = callback(p)

		local value = values[p.type]
		if value then
			value(p, GetConversationStore(false))
		end

		return result
	end
end

return SignalsConversationMiddleware