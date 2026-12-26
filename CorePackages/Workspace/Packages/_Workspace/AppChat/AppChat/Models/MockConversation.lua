local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local GenerateStringId = require(parent.AppCommonLib).GenerateStringId
local OrderedMap = require(parent.AppCommonLib).OrderedMap
local Constants = require(AppChat.Constants)
local DateTime = require(parent.Time).DateTime

local Conversation = require(script.Parent.Conversation)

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

local MockConversation = {}
MockConversation.__index = MockConversation

function MockConversation.mock(items)
	local conversation = Conversation.new()

	conversation.messages = OrderedMap.new(getMessageId, messageSortPredicate)
	conversation.sendingMessages = OrderedMap.new(getMessageId, sendingMessageSortPredicate)
	conversation.id = GenerateStringId()

	conversation.clientId = GenerateStringId()
	conversation.title = ""
	conversation.initiator = GenerateStringId()
	conversation.hasUnreadMessages = false
	conversation.conversationType = Conversation.Type.MULTI_USER_CONVERSATION
	conversation.participants = {}
	conversation.usersTyping = {}
	conversation.isUserLeaving = false
	conversation.fetchingOlderMessages = false
	conversation.fetchedOldestMessage = false
	conversation.serverState = Constants.ServerState.NONE
	conversation.pinnedGame = {}
	conversation.pinnedGame.universeId = GenerateStringId()
	conversation.pinnedGame.rootPlaceId = GenerateStringId()

	conversation.lastUpdated = DateTime.now()

	conversation.titleForViewer = "title"
	conversation.isDefaultTitle = true

	if items ~= nil then
		for k, item in pairs(items) do
			conversation[k] = item
		end
	end

	setmetatable(conversation, { __index = Conversation })

	return conversation
end

return MockConversation