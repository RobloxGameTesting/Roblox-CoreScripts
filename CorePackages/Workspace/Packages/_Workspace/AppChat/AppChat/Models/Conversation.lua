local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local GenerateStringId = require(parent.AppCommonLib).GenerateStringId
local OrderedMap = require(parent.AppCommonLib).OrderedMap
local Constants = require(AppChat.Constants)
local DateTime = require(parent.Time).DateTime
local AppChatNetworking = require(parent.AppChatNetworking)

local Players = game:GetService("Players")

local function getMessageId(p)
	return p.id
end

local function messageSortPredicate(a, b): boolean
	local unixTimestamp = a.sent:GetUnixTimestamp()
	local sentUnixTimestamp = b.sent:GetUnixTimestamp()

	return unixTimestamp < sentUnixTimestamp
end

local function sendingMessageSortPredicate(a, b): boolean
	return a.order < b.order
end

local Conversation = {}

Conversation.Type = {
	MULTI_USER_CONVERSATION = "MultiUserConversation",
	ONE_TO_ONE_CONVERSATION = "OneToOneConversation",
}

Conversation.OsaAcknowledgementStatus = AppChatNetworking.Constants.OsaAcknowledgementStatusResponse
Conversation.UserOptedIntoChatMessagesStatus = AppChatNetworking.Constants.UserOptedIntoChatMessagesStatusResponse

function Conversation.IdForFakeOneOnOne(participants)
	local ONE_TO_ONE_CONVERSATION = Conversation.Type.ONE_TO_ONE_CONVERSATION
	table.sort(participants)
	for _, participant in ipairs(participants) do
		ONE_TO_ONE_CONVERSATION ..= "-" .. tostring(participant)
	end
	return ONE_TO_ONE_CONVERSATION
end

function Conversation.new()
	return {}
end

function Conversation.fromUser(data)
	local conversation = Conversation.new()

	conversation.messages = OrderedMap.new(getMessageId, messageSortPredicate)
	conversation.sendingMessages = OrderedMap.new(getMessageId, sendingMessageSortPredicate)
	conversation.clientId = GenerateStringId()
	conversation.initiator = nil
	conversation.hasUnreadMessages = false
	conversation.conversationType = Conversation.Type.ONE_TO_ONE_CONVERSATION
	conversation.participants = { tostring(Players.LocalPlayer.UserId), data.id }
	conversation.usersTyping = {}
	conversation.isUserLeaving = false
	conversation.fetchingOlderMessages = false
	conversation.fetchedOldestMessage = false
	conversation.serverState = Constants.ServerState.NONE

	conversation.id = Conversation.IdForFakeOneOnOne(conversation.participants)
	conversation.lastUpdated = nil

	conversation.isDefaultTitle = true

	conversation.title = data.displayName or data.name

	return conversation
end

function Conversation.empty(items)
	local conversation = Conversation.new()

	conversation.id = "-1"
	conversation.messages = OrderedMap.new(getMessageId, messageSortPredicate)
	conversation.sendingMessages = OrderedMap.new(getMessageId, sendingMessageSortPredicate)
	conversation.title = ""
	conversation.initiator = "0"
	conversation.hasUnreadMessages = false
	conversation.conversationType = Conversation.Type.MULTI_USER_CONVERSATION
	conversation.participants = {}
	conversation.usersTyping = {}
	conversation.isUserLeaving = false
	conversation.fetchingOlderMessages = false
	conversation.serverState = Constants.ServerState.NONE
	conversation.pinnedGame = {}

	conversation.lastUpdated = DateTime.now()

	conversation.isDefaultTitle = true

	conversation.osaAcknowledgementStatus = Conversation.OsaAcknowledgementStatus.NotApplicable
	conversation.userOptedIntoChatMessages = Conversation.UserOptedIntoChatMessagesStatus.NotApplicable

	if items ~= nil then
		for k, item in pairs(items) do
			conversation[k] = item
		end
	end

	return conversation
end

function Conversation.fromWeb(data, clientId)
	local conversation = Conversation.new()

	conversation.messages = OrderedMap.new(getMessageId, messageSortPredicate)
	conversation.sendingMessages = OrderedMap.new(getMessageId, sendingMessageSortPredicate)
	conversation.id = tostring(data.id)
	conversation.clientId = clientId or GenerateStringId()
	conversation.title = data.title
	conversation.initiator = tostring(data.initiator.targetId)
	conversation.hasUnreadMessages = data.hasUnreadMessages
	conversation.conversationType = data.conversationType
	conversation.participants = {}
	conversation.usersTyping = {}
	conversation.isUserLeaving = false
	conversation.fetchingOlderMessages = false
	conversation.serverState = Constants.ServerState.CREATED
	conversation.pinnedGame = {}
	if data.conversationUniverse ~= nil then
		conversation.pinnedGame.universeId = tostring(data.conversationUniverse.universeId)
		conversation.pinnedGame.rootPlaceId = tostring(data.conversationUniverse.rootPlaceId)
	end

	conversation.lastUpdated = DateTime.fromIsoDate(data.lastUpdated)

	conversation.titleForViewer = data.conversationTitle.titleForViewer
	conversation.isDefaultTitle = data.conversationTitle.isDefaultTitle

	for _, participant in ipairs(data.participants) do
		table.insert(conversation.participants, tostring(participant.targetId))
	end

	return conversation
end

return Conversation