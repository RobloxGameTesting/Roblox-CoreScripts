local Players = game:GetService("Players")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local Rodux = require(parent.Rodux)
local LuauPolyfill = require(parent.LuauPolyfill)

local Conversations = require(AppChat.Conversations)

local ChangedParticipants = require(AppChat.Conversations.Actions.ChangedParticipants)
local MessageFailedToSend = Conversations.Actions.MessageFailedToSend
local MessageModerated = Conversations.Actions.MessageModerated
local ReceivedConversation = require(AppChat.Conversations.Actions.ReceivedConversation)
local ReceivedMessages = Conversations.Actions.ReceivedMessages
local ReconciledPushHistory = require(AppChat.Conversations.Actions.ReconciledPushHistory)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local ReceivedChannelsMigrationConflict = require(AppChat.Conversations.Actions.ReceivedChannelsMigrationConflict)
local RenamedGroupConversation = require(AppChat.Conversations.Actions.RenamedGroupConversation)
local SendingMessage = Conversations.Actions.SendingMessage
local SentMessage = Conversations.Actions.SentMessage
local SetUserTyping = require(AppChat.Conversations.Actions.SetUserTyping)
local FriendConversationCreated = require(AppChat.Conversations.Actions.FriendConversationCreated)
local FriendshipDestroyed = require(AppChat.Actions.FriendshipDestroyed)
local ReloadedMessagesForConversations = require(AppChat.Conversations.Actions.ReloadedMessagesForConversations)
local ConversationModerationTypeChanged = require(AppChat.Conversations.Actions.ConversationModerationTypeChanged)

local NetworkingChat = require(AppChat.Http.NetworkingChat)
local NetworkingBlocking = require(AppChat.Http.NetworkingBlocking)

local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local Immutable = require(parent.AppCommonLib).Immutable
local OrderedMap = require(parent.AppCommonLib).OrderedMap
local MessageModel = require(AppChat.Models.MessageModel)
local Cryo = require(parent.Cryo)

local addConversation = require(AppChat.Utils.addConversation)

local getFFlagAppChatPCMFixBlocking = require(parent.SharedFlags).getFFlagAppChatPCMFixBlocking
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local updateConversationReducer = require(script.Parent.updateConversationReducer)
local getOneToOneConversationIdFromFriendId = require(AppChat.Utils.getOneToOneConversationIdFromFriendId)

local getFFlagAppChatEnableManualTranslation = require(AppChat.Flags.getFFlagAppChatEnableManualTranslation)
local FFlagAppChatEnableU13ChatOptIn = require(parent.SharedFlags).FFlagAppChatEnableU13ChatOptIn

local Constants = require(AppChat.Constants)

local dict = {
	[Constants.OptInVariant.OsaContextCard] = {
		field = "osaAcknowledgementStatus",
		value = ConversationChannels.OsaAcknowledgementStatus.Acknowledged,
	},
	[Constants.OptInVariant.ChatOptInInfoCard] = if FFlagAppChatEnableU13ChatOptIn
		then {
			field = "userOptedIntoChatMessages",
			value = ConversationChannels.UserOptedIntoChatMessagesStatus.OptedIn,
		}
		else nil,
}

local function markConversationAndMessagesAsRead(dict, conversation_id: string)
	local entry = dict[conversation_id]

	if not entry then
		warn("Conversation " .. conversation_id .. " not found when marking conversation as read")
		return dict
	end
	assert(entry, "FFlagLuauTinyControlFlowAnalysis")

	local mapped = entry.messages:Map(function(p)
		if p.read then
			return p
		end
		return Immutable.Set(p, "read", true)
	end)

	local result = Immutable.Set(entry, "messages", mapped)
	result = Immutable.Set(result, "hasUnreadMessages", false)

	dict = Immutable.Set(dict, result.id, result)
	return dict
end

local function addMessagesToConversation(byId, id: string, data)
	local v = byId[id]

	if v then
		local foundMessage
		local id2 = v.previewMessageId
		local unixTimestamp = 0
		if id2 and v.messages then
			local message = v.messages:Get(id2)
			if message then
				unixTimestamp = message.sent:GetUnixTimestamp()
			end
		end
		for i = 1, #data.messages do
			local message = data.messages[i]
			local message2 = v.messages:Get(message.id)
			if message2 then
				if foundMessage then
					foundMessage.previousMessageId = message2.id
				end
				if message.previousMessageId == nil and message2.previousMessageId ~= nil then
					message.previousMessageId = message2.previousMessageId
				end
				message.read = message.read or message2.read
			elseif message.isPreviewable and unixTimestamp < message.sent:GetUnixTimestamp() then
				id2 = message.id
				unixTimestamp = message.sent:GetUnixTimestamp()
			end

			foundMessage = message
		end
		v = Immutable.JoinDictionaries(v, { previewMessageId = id2 })

		local messages = OrderedMap.Insert(v.messages, unpack(data.messages))

		if data.exclusiveStartMessageId and #data.messages > 0 and messages:Get(data.exclusiveStartMessageId) then
			local message = data.messages[1]
			local message2 = messages:Get(data.exclusiveStartMessageId)
			message2 = Immutable.Set(message2, "previousMessageId", message.id)
			messages = messages:Insert(message2)
		end

		local message = id2 and messages and messages:Get(id2)
		local lastUpdated = v.lastUpdated
		if message then
			lastUpdated = (lastUpdated and lastUpdated:GetUnixTimestamp() or 0) < message.sent:GetUnixTimestamp()
				and message.sent
				or v.lastUpdated
		end

		local shouldMarkConversationUnread = data.shouldMarkConversationUnread or v.hasUnreadMessages
		local joinedDictionaries = Immutable.JoinDictionaries(v, {
			messages = messages,
			lastUpdated = lastUpdated,
			hasUnreadMessages = shouldMarkConversationUnread,
			nextCursor = data.nextCursor,
			previousCursor = data.previousCursor,
		})

		joinedDictionaries = Immutable.Set(joinedDictionaries, "usersTyping", {})
		return Immutable.Set(byId, joinedDictionaries.id, joinedDictionaries)
	end
	return byId
end

local function updateMessageContentToDisplay(
	dict,
	conversation_id: string,
	message_id: string,
	content_to_display: string
)
	local entry = dict[conversation_id]
	if entry then
		local message = entry.messages:Get(message_id)
		if message then
			local result = Immutable.Set(message, "contentToDisplay", content_to_display)
			local result2 = entry.messages:Insert(result)
			local result3 = Immutable.Set(entry, "messages", result2)
			return Immutable.Set(dict, result3.id, result3)
		end
	end
	return dict
end

local function messagesFromResponseOfChannelsApi(id: string, messages)
	if not messages then
		return {}
	end
	local messageModelId

	local messageModels = {}

	for i = #messages, 1, -1 do
		local message = messages[i]
		local messageModel = MessageModel.fromChannelsApi(message, id, messageModelId)
		if messageModel then
			table.insert(messageModels, messageModel)
			messageModelId = messageModel.id
		end
	end

	return messageModels
end

local function getMessagesFromConversationResponse(conversation) -- 3 equivalent calls inferred from this helper
	return conversation.messages or {}
end

local function getShouldMarkConversationUnread(p, messages): boolean
	if not p or not p.messages or not messages then
		return false
	end

	local key = p.messages.keys[#p.messages.keys]
	local value = p.messages.values[key]
	local unixTimestamp = value and value.sent and value.sent:GetUnixTimestamp() or 0

	for i = #messages, 1, -1 do
		local message = messages[i]
		if not message then
			continue
		end

		if message.sent:GetUnixTimestamp() <= unixTimestamp then
			return false
		end

		if message.senderTargetId ~= tostring(Players.LocalPlayer.UserId) and message.isBadgeable then
			return true
		end
	end

	return false
end

local function reconcilePushHistory(dict, data)
	local entry = dict[data.conversationId]
	if not entry then
		return dict
	end

	local list = messagesFromResponseOfChannelsApi(data.conversationId, data.messages)
	if #list == 0 then
		return dict
	end
	local getPushHistoryPreviewUpdate = require(AppChat.Utils.getPushHistoryPreviewUpdate)
	local message = entry.previewMessageId and entry.messages:Get(entry.previewMessageId)

	local pushHistoryPreviewUpdate = getPushHistoryPreviewUpdate(
		data.messages,
		if message then message.sent else nil,
		entry.lastUpdated
	)
	local message2 = if data.newerBoundaryId then entry.messages:Get(data.newerBoundaryId) else nil
	for _, item in list do
		local message3 = entry.messages:Get(item.id)
		if message3 then
			item.read = message3.read
			item.stableKey = message3.stableKey or item.stableKey
			item.previousMessageId = item.previousMessageId or message3.previousMessageId
		end
		if item.id == data.newerBoundaryId then
			message2 = nil
		end
	end
	if message2 then
		table.insert(list, Immutable.Set(message2, "previousMessageId", list[#list].id))
	end
	local result = Immutable.Set(entry, "messages", entry.messages:Insert(unpack(list)))
	if pushHistoryPreviewUpdate then
		result = Immutable.JoinDictionaries(result, pushHistoryPreviewUpdate)
	end
	return Immutable.Set(dict, data.conversationId, result)
end

return Rodux.createReducer(
	{},
	{
		[ReceivedConversation.name] = function(p, p2)
			return updateConversationReducer(p, p2.conversation)
		end,
		[AppChatNetworking.rodux.CreateConversation.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			if
				responseBody
				and responseBody.conversations
				and responseBody.conversations[1]
				and responseBody.conversations[1].status == "success"
			then
				local conversationChannels = ConversationChannels.fromChannelsApi(responseBody.conversations[1])
				p = updateConversationReducer(p, conversationChannels)
			end

			return p
		end,
		[AppChatNetworking.rodux.DuplicateConversation.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			if responseBody and responseBody.conversations and responseBody.conversations[1] then
				local conversationChannels = ConversationChannels.fromChannelsApi(responseBody.conversations[1])
				p = addConversation(p, conversationChannels)
			end

			return p
		end,
		[ReceivedMessages.name] = function(p, data)
			return addMessagesToConversation(p, data.conversationId, data)
		end,
		[ReconciledPushHistory.name] = if FFlagAppChatRefreshHistoryOnPush then reconcilePushHistory else nil,
		[SendingMessage.name] = function(dict, err)
			local conversationId = err.conversationId
			local entry = dict[conversationId]

			if entry then
				local result = OrderedMap.Insert(entry.sendingMessages, err.message)
				local result2 = Immutable.Set(entry, "sendingMessages", result)
				dict = Immutable.Set(dict, result2.id, result2)
			end
			return dict
		end,
		[SentMessage.name] = function(dict, p)
			local conversationId = p.conversationId
			local entry = dict[conversationId]

			if entry then
				local result = OrderedMap.Delete(entry.sendingMessages, p.messageId)
				local result2 = Immutable.Set(entry, "sendingMessages", result)
				dict = Immutable.Set(dict, result2.id, result2)
			end
			return dict
		end,
		[RenamedGroupConversation.name] = function(dict, data)
			local conversationId = data.conversationId

			local entry = dict[conversationId]

			if entry then
				local joinedDictionaries = Immutable.JoinDictionaries(entry, {
					lastUpdated = data.lastUpdated,
					title = data.title,
					isDefaultTitle = data.isDefaultTitle,
				})
				dict = Immutable.Set(dict, conversationId, joinedDictionaries)
			end
			return dict
		end,
		[ChangedParticipants.name] = function(dict, data)
			local conversationId = data.conversationId
			local participants = data.participants

			local entry = dict[conversationId]

			if entry then
				local joinedDictionaries = Immutable.JoinDictionaries(entry, {
					participants = participants,
					lastUpdated = data.lastUpdated,
					title = data.title,
				})
				dict = Immutable.Set(dict, conversationId, joinedDictionaries)
			end
			return dict
		end,
		[RemovedConversation.name] = function(p, p2)
			local conversationId = p2.conversationId
			return Immutable.Set(p, conversationId, nil)
		end,
		[SetUserTyping.name] = function(dict, data)
			local entry = dict[data.conversationId]

			if entry then
				local usersTyping = entry.usersTyping
				local result = Immutable.Set(usersTyping, data.userId, data.value)
				local result2 = Immutable.Set(entry, "usersTyping", result)
				dict = Immutable.Set(dict, result2.id, result2)
			end
			return dict
		end,
		[MessageModerated.name] = function(dict, p)
			local entry = dict[p.conversationId]
			if entry then
				local sendingMessage = entry.sendingMessages:Get(p.messageId)

				if sendingMessage then
					local result = Immutable.Set(sendingMessage, "moderated", true)
					local result2 = entry.sendingMessages:Insert(result)
					local result3 = Immutable.Set(entry, "sendingMessages", result2)
					dict = Immutable.Set(dict, result3.id, result3)
				end
			end
			return dict
		end,
		[MessageFailedToSend.name] = function(dict, p)
			local entry = dict[p.conversationId]
			if entry then
				local sendingMessage = entry.sendingMessages:Get(p.messageId)

				if sendingMessage then
					local result = Immutable.Set(sendingMessage, "failed", true)
					local result2 = entry.sendingMessages:Insert(result)
					local result3 = Immutable.Set(entry, "sendingMessages", result2)
					dict = Immutable.Set(dict, result3.id, result3)
				end
			end
			return dict
		end,
		[NetworkingChat.GetUserConversations.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody

			for _, v in ipairs(responseBody) do
				local conversation = Conversation.fromWeb(v)
				p = updateConversationReducer(p, conversation)
			end
			return p
		end,
		[AppChatNetworking.rodux.GetUserConversations.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody

			if responseBody and responseBody.conversations then
				for _, conversation in responseBody.conversations do
					local conversationChannels = ConversationChannels.fromChannelsApi(conversation)
					p = updateConversationReducer(p, conversationChannels)
					local messages = getMessagesFromConversationResponse(conversation) -- inferred equivalent call
					if messages and #messages > 0 then
						local mapped = LuauPolyfill.Array.map(messages, function(message)
							return MessageModel.fromChannelsApi(message, conversationChannels.id)
						end)

						local data = { messages = mapped }

						p = addMessagesToConversation(p, conversationChannels.id, data)
					end
				end
			end

			return p
		end,
		[AppChatNetworking.rodux.GetOlderMessages.Succeeded.name] = function(dict, p)
			local conversation_id = p.queryArgs.conversation_id
			local responseBody = p.responseBody

			local entry = dict[conversation_id]
			if not entry then
				return dict
			end
			assert(entry, "FFlagLuauTinyControlFlowAnalysis")

			local cursor = entry.previousCursor or nil
			local nextCursor = entry.nextCursor or nil

			if not responseBody then
				return dict
			end

			local messages = messagesFromResponseOfChannelsApi(conversation_id, responseBody.messages)

			local next_cursor = if responseBody.next_cursor ~= "" then responseBody.next_cursor else nil

			if next_cursor then
				nextCursor = next_cursor
			end

			if cursor == nil then
				cursor = if responseBody.previous_cursor ~= "" then responseBody.previous_cursor else nil
			end

			local data = {
				messages = messages,
				nextCursor = nextCursor,
				previousCursor = cursor,
			}

			dict = addMessagesToConversation(dict, conversation_id, data)

			if not next_cursor then
				local entry2 = dict[conversation_id]
				if entry2 then
					local result = Immutable.Set(entry2, "fetchedOldestMessage", true)
					dict = Immutable.Set(dict, result.id, result)
				end
			end

			return dict
		end,
		[AppChatNetworking.rodux.GetNewerMessages.Succeeded.name] = function(dict, p)
			local conversation_id = p.queryArgs.conversation_id
			local responseBody = p.responseBody

			local entry = dict[conversation_id]
			if not entry then
				return dict
			end
			assert(entry, "FFlagLuauTinyControlFlowAnalysis")

			local previousCursor = entry.previousCursor or nil
			local cursor = entry.nextCursor or nil

			if not responseBody then
				return dict
			end

			local messages = messagesFromResponseOfChannelsApi(conversation_id, responseBody.messages)

			if cursor == nil then
				cursor = if responseBody.next_cursor ~= "" then responseBody.next_cursor else nil
			end

			local previous_cursor = if responseBody.previous_cursor ~= "" then responseBody.previous_cursor else nil
			if previous_cursor then
				previousCursor = previous_cursor
			end

			local data = {
				messages = messages,
				nextCursor = cursor,
				previousCursor = previousCursor,
				shouldMarkConversationUnread = getShouldMarkConversationUnread(entry, messages),
			}

			dict = addMessagesToConversation(dict, conversation_id, data)
			return dict
		end,
		[AppChatNetworking.rodux.GetConversationDetails.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody

			local conversation = responseBody.conversations[1]
			if not conversation then
				return p
			end

			local conversationChannels = ConversationChannels.fromChannelsApi(conversation)
			p = updateConversationReducer(p, conversationChannels)
			local messages = getMessagesFromConversationResponse(conversation) -- inferred equivalent call
			if messages and #messages > 0 then
				local mapped = LuauPolyfill.Array.map(messages, function(message)
					return MessageModel.fromChannelsApi(message, conversationChannels.id)
				end)

				local data = { messages = mapped }

				p = addMessagesToConversation(p, conversationChannels.id, data)
			end

			return p
		end,
		[AppChatNetworking.rodux.MultiGetConversationDetails.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			if not responseBody or not responseBody.conversations then
				return p
			end

			for _, conversation in responseBody.conversations do
				local conversationChannels = ConversationChannels.fromChannelsApi(conversation)
				p = updateConversationReducer(p, conversationChannels)
				local messages = getMessagesFromConversationResponse(conversation) -- inferred equivalent call
				if messages and #messages > 0 then
					local mapped = LuauPolyfill.Array.map(messages, function(message)
						return MessageModel.fromChannelsApi(message, conversationChannels.id)
					end)
					local data = { messages = mapped }

					p = addMessagesToConversation(p, conversationChannels.id, data)
				end
			end

			return p
		end,
		[AppChatNetworking.rodux.MarkConversation.Succeeded.name] = function(p, p2)
			local conversation_id = p2.postBody.conversation_ids[1]
			return markConversationAndMessagesAsRead(p, conversation_id)
		end,
		[AppChatNetworking.rodux.TranslateUserMessage.Succeeded.name] = if getFFlagAppChatEnableManualTranslation()
			then function(p, p2)
				local content_to_display = p2.responseBody.content_to_display
				if p2.postBody.conversation_id and p2.postBody.message_id then
					return updateMessageContentToDisplay(
						p,
						p2.postBody.conversation_id,
						p2.postBody.message_id,
						content_to_display
					)
				end
				return p
			end
			else nil,

		[ReceivedChannelsMigrationConflict.name] = function(_, _)
			return {}
		end,
		[FriendConversationCreated.name] = function(dict, p)
			if dict[p.oldFriendConversationId] then
				return Immutable.Set(dict, p.oldFriendConversationId, nil)
			end
			return dict
		end,

		[FriendshipDestroyed.name] = function(dict, p)
			local userId
			if p.userId1 ~= "localUserId" then
				userId = p.userId1
			elseif p.userId2 ~= "localUserId" then
				userId = p.userId2
			end

			if not userId then
				return dict
			end
			assert(userId, "FFlagLuauTinyControlFlowAnalysis")

			local friendConversationId = ConversationChannels.getFriendConversationId({ userId })
			if dict[friendConversationId] then
				return Immutable.Set(dict, friendConversationId, nil)
			end
			return dict
		end,

		[NetworkingBlocking.BlockUserById.Succeeded.name] = if getFFlagAppChatPCMFixBlocking()
			then function(dict, p)
				local users = tostring(p.namedIds.users)
				if not users then
					return dict
				end

				local oneToOneConversationId = getOneToOneConversationIdFromFriendId(dict, users)
				local v = dict

				if oneToOneConversationId and dict[oneToOneConversationId] then
					v = Immutable.Set(v, oneToOneConversationId, nil)
				end

				local friendConversationId = ConversationChannels.getFriendConversationId({ users })

				if friendConversationId and dict[friendConversationId] then
					v = Immutable.Set(dict, friendConversationId, nil)
				end

				return v
			end
			else nil,

		[ReloadedMessagesForConversations.name] = function(p, p2)
			local v = p
			for _, conversationId in p2.conversationIds do
				local entry = v[conversationId]
				v = Cryo.Dictionary.join(v, {
					[conversationId] = Cryo.Dictionary.join(entry, {
						messages = ConversationChannels.getEmptyMessages(),
						sendingMessages = ConversationChannels.getEmptySendingMessages(),
						previousCursor = Cryo.None,
						nextCursor = Cryo.None,
						fetchedOldestMessage = false,
					}),
				})
			end
			return v
		end,
		[ConversationModerationTypeChanged.name] = function(dict, p)
			local conversationId = p.conversationId
			local moderationType = p.moderationType
			local entry = dict[conversationId]
			if entry then
				local result = Immutable.Set(entry, "moderationType", moderationType)
				return Immutable.Set(dict, conversationId, result)
			end
			return dict
		end,
		[AppChatNetworking.rodux.RecordModalSequenceResponse.Succeeded.name] = function(dict2, p)
			local postBody = p.postBody
			if postBody.action_type ~= Constants.ModalAction.Accept then
				return dict2
			end

			local entry = dict[postBody.modal_variant]
			if not entry then
				return dict2
			end

			local conversation_id = postBody.conversation_id
				or ConversationChannels.getFriendConversationId({ postBody.friend_id })

			local v = conversation_id and dict2[conversation_id]
			if not v then
				return dict2
			end

			return Immutable.Set(dict2, conversation_id, Immutable.Set(v, entry.field, entry.value))
		end,
	}
)